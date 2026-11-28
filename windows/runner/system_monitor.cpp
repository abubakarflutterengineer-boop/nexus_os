
#include "system_monitor.h"

#include <windows.h>
#include <pdh.h>
#include <pdhmsg.h>

#include <algorithm>
#include <cstdlib>
#include <map>
#include <memory>
#include <string>
#include <vector>

namespace {

using EncodableValue = flutter::EncodableValue;
using EncodableMap = flutter::EncodableMap;
using EncodableList = flutter::EncodableList;

constexpr PDH_STATUS kPdhMoreData =
    static_cast<PDH_STATUS>(0x800007D2L);

constexpr DWORD kPdhValidData = 0;
constexpr DWORD kPdhNewData = 1;

struct MonitorCounters {
  PDH_HQUERY query = nullptr;

  PDH_HCOUNTER processor_time = nullptr;
  PDH_HCOUNTER interrupt_time = nullptr;
  PDH_HCOUNTER dpc_time = nullptr;
  PDH_HCOUNTER interrupts_per_second = nullptr;
  PDH_HCOUNTER dpcs_per_second = nullptr;

  PDH_HCOUNTER disk_read_bytes = nullptr;
  PDH_HCOUNTER disk_write_bytes = nullptr;
  PDH_HCOUNTER cache_copy_read_hits = nullptr;

  bool initialized = false;
};

MonitorCounters g_counters;

bool AddCounter(
    PDH_HQUERY query,
    const wchar_t* path,
    PDH_HCOUNTER* counter) {
  return PdhAddEnglishCounterW(
      query,
      path,
      0,
      counter) == ERROR_SUCCESS;
}

void InitializeCounters() {
  if (g_counters.initialized) {
    return;
  }

  g_counters.initialized = true;

  if (PdhOpenQueryW(
      nullptr,
      0,
      &g_counters.query) != ERROR_SUCCESS) {
    g_counters.query = nullptr;
    return;
  }

  AddCounter(
      g_counters.query,
      L"\\Processor(*)\\% Processor Time",
      &g_counters.processor_time);

  AddCounter(
      g_counters.query,
      L"\\Processor(*)\\% Interrupt Time",
      &g_counters.interrupt_time);

  AddCounter(
      g_counters.query,
      L"\\Processor(*)\\% DPC Time",
      &g_counters.dpc_time);

  AddCounter(
      g_counters.query,
      L"\\Processor(*)\\Interrupts/sec",
      &g_counters.interrupts_per_second);

  AddCounter(
      g_counters.query,
      L"\\Processor(*)\\DPCs Queued/sec",
      &g_counters.dpcs_per_second);

  AddCounter(
      g_counters.query,
      L"\\PhysicalDisk(_Total)\\Disk Read Bytes/sec",
      &g_counters.disk_read_bytes);

  AddCounter(
      g_counters.query,
      L"\\PhysicalDisk(_Total)\\Disk Write Bytes/sec",
      &g_counters.disk_write_bytes);

  AddCounter(
      g_counters.query,
      L"\\Cache\\Copy Read Hits %",
      &g_counters.cache_copy_read_hits);

  PdhCollectQueryData(g_counters.query);
}

bool IsValidCounterStatus(DWORD status) {
  return status == kPdhValidData ||
         status == kPdhNewData;
}

std::map<int, double> ReadWildcardCounter(
    PDH_HCOUNTER counter) {
  std::map<int, double> values;

  if (counter == nullptr) {
    return values;
  }

  DWORD buffer_size = 0;
  DWORD item_count = 0;

  PDH_STATUS status = PdhGetFormattedCounterArrayW(
      counter,
      PDH_FMT_DOUBLE,
      &buffer_size,
      &item_count,
      nullptr);

  if (status != kPdhMoreData || buffer_size == 0) {
    return values;
  }

  std::vector<unsigned char> buffer(buffer_size);

  auto* items =
      reinterpret_cast<PDH_FMT_COUNTERVALUE_ITEM_W*>(
          buffer.data());

  status = PdhGetFormattedCounterArrayW(
      counter,
      PDH_FMT_DOUBLE,
      &buffer_size,
      &item_count,
      items);

  if (status != ERROR_SUCCESS) {
    return values;
  }

  for (DWORD i = 0; i < item_count; ++i) {
    if (!IsValidCounterStatus(
        items[i].FmtValue.CStatus)) {
      continue;
    }

    if (items[i].szName == nullptr) {
      continue;
    }

    wchar_t* end = nullptr;

    const long processor_index =
        std::wcstol(items[i].szName, &end, 10);

    if (end == items[i].szName ||
        *end != L'\0' ||
        processor_index < 0) {
      continue;
    }

    values[static_cast<int>(processor_index)] =
        items[i].FmtValue.doubleValue;
  }

  return values;
}

double ReadSingleCounter(PDH_HCOUNTER counter) {
  if (counter == nullptr) {
    return 0.0;
  }

  PDH_FMT_COUNTERVALUE value{};

  const PDH_STATUS status =
      PdhGetFormattedCounterValue(
          counter,
          PDH_FMT_DOUBLE,
          nullptr,
          &value);

  if (status != ERROR_SUCCESS ||
      !IsValidCounterStatus(value.CStatus)) {
    return 0.0;
  }

  return std::max(0.0, value.doubleValue);
}

double ClampPercentage(double value) {
  return std::clamp(value, 0.0, 100.0);
}

ULONGLONG FileTimeToUInt64(
    const FILETIME& file_time) {
  ULARGE_INTEGER value{};

  value.LowPart = file_time.dwLowDateTime;
  value.HighPart = file_time.dwHighDateTime;

  return value.QuadPart;
}

double GetSystemCpuUsage() {
  static ULONGLONG previous_idle = 0;
  static ULONGLONG previous_kernel = 0;
  static ULONGLONG previous_user = 0;
  static bool has_previous_sample = false;

  FILETIME idle_time{};
  FILETIME kernel_time{};
  FILETIME user_time{};

  if (!GetSystemTimes(
      &idle_time,
      &kernel_time,
      &user_time)) {
    return 0.0;
  }

  const ULONGLONG idle =
      FileTimeToUInt64(idle_time);

  const ULONGLONG kernel =
      FileTimeToUInt64(kernel_time);

  const ULONGLONG user =
      FileTimeToUInt64(user_time);

  if (!has_previous_sample) {
    previous_idle = idle;
    previous_kernel = kernel;
    previous_user = user;
    has_previous_sample = true;
    return 0.0;
  }

  const ULONGLONG idle_delta =
      idle - previous_idle;

  const ULONGLONG kernel_delta =
      kernel - previous_kernel;

  const ULONGLONG user_delta =
      user - previous_user;

  previous_idle = idle;
  previous_kernel = kernel;
  previous_user = user;

  const ULONGLONG total_delta =
      kernel_delta + user_delta;

  if (total_delta == 0 ||
      idle_delta > total_delta) {
    return 0.0;
  }

  const double usage =
      100.0 *
      static_cast<double>(
          total_delta - idle_delta) /
      static_cast<double>(total_delta);

  return ClampPercentage(usage);
}

EncodableMap GetSystemInformation() {
  EncodableMap information;

  InitializeCounters();

  if (g_counters.query != nullptr) {
    PdhCollectQueryData(g_counters.query);
  }

  const double cpu_usage = GetSystemCpuUsage();

  MEMORYSTATUSEX memory_status{};
  memory_status.dwLength = sizeof(MEMORYSTATUSEX);

  double total_ram_mb = 0.0;
  double used_ram_mb = 0.0;
  double available_ram_mb = 0.0;
  double ram_usage = 0.0;

  if (GlobalMemoryStatusEx(&memory_status)) {
    total_ram_mb =
        static_cast<double>(
            memory_status.ullTotalPhys) /
        (1024.0 * 1024.0);

    available_ram_mb =
        static_cast<double>(
            memory_status.ullAvailPhys) /
        (1024.0 * 1024.0);

    used_ram_mb =
        std::max(0.0, total_ram_mb - available_ram_mb);

    ram_usage =
        static_cast<double>(
            memory_status.dwMemoryLoad);
  }

  SYSTEM_INFO system_info{};
  GetSystemInfo(&system_info);

  const int processor_count =
      static_cast<int>(
          system_info.dwNumberOfProcessors);

  const auto processor_usage =
      ReadWildcardCounter(
          g_counters.processor_time);

  const auto interrupt_time =
      ReadWildcardCounter(
          g_counters.interrupt_time);

  const auto dpc_time =
      ReadWildcardCounter(
          g_counters.dpc_time);

  const auto interrupts_per_second =
      ReadWildcardCounter(
          g_counters.interrupts_per_second);

  const auto dpcs_per_second =
      ReadWildcardCounter(
          g_counters.dpcs_per_second);

  EncodableList processors;

  for (int i = 0; i < processor_count; ++i) {
    EncodableMap processor;

    const double usage =
        processor_usage.count(i)
            ? ClampPercentage(processor_usage.at(i))
            : 0.0;

    const double interrupt =
        interrupt_time.count(i)
            ? ClampPercentage(interrupt_time.at(i))
            : 0.0;

    const double dpc =
        dpc_time.count(i)
            ? ClampPercentage(dpc_time.at(i))
            : 0.0;

    const double interrupts =
        interrupts_per_second.count(i)
            ? std::max(
                0.0,
                interrupts_per_second.at(i))
            : 0.0;

    const double dpcs =
        dpcs_per_second.count(i)
            ? std::max(
                0.0,
                dpcs_per_second.at(i))
            : 0.0;

    processor[EncodableValue("index")] =
        EncodableValue(i);

    processor[EncodableValue("name")] =
        EncodableValue(
            "CPU " + std::to_string(i));

    processor[EncodableValue("usage")] =
        EncodableValue(usage);

    processor[EncodableValue("interruptTime")] =
        EncodableValue(interrupt);

    processor[EncodableValue("dpcTime")] =
        EncodableValue(dpc);

    processor[EncodableValue("interruptsPerSecond")] =
        EncodableValue(interrupts);

    processor[EncodableValue("dpcsPerSecond")] =
        EncodableValue(dpcs);

    processors.push_back(
        EncodableValue(processor));
  }

  const double disk_read_bytes =
      ReadSingleCounter(
          g_counters.disk_read_bytes);

  const double disk_write_bytes =
      ReadSingleCounter(
          g_counters.disk_write_bytes);

  const double cache_copy_read_hits =
      ReadSingleCounter(
          g_counters.cache_copy_read_hits);

  information[EncodableValue("cpuUsage")] =
      EncodableValue(cpu_usage);

  information[EncodableValue("totalCpuUsage")] =
      EncodableValue(cpu_usage);

  information[EncodableValue("ramUsage")] =
      EncodableValue(ram_usage);

  information[EncodableValue("totalRamMb")] =
      EncodableValue(total_ram_mb);

  information[EncodableValue("usedRamMb")] =
      EncodableValue(used_ram_mb);

  information[EncodableValue("availableRamMb")] =
      EncodableValue(available_ram_mb);

  information[EncodableValue("processorCount")] =
      EncodableValue(processor_count);

  information[EncodableValue("logicalProcessorCount")] =
      EncodableValue(processor_count);

  information[EncodableValue("logicalProcessors")] =
      EncodableValue(processor_count);

  information[EncodableValue("processors")] =
      EncodableValue(processors);

  information[EncodableValue("diskReadBytesPerSec")] =
      EncodableValue(disk_read_bytes);

  information[EncodableValue("diskWriteBytesPerSec")] =
      EncodableValue(disk_write_bytes);

  information[EncodableValue("memoryAvailable")] =
      EncodableValue(available_ram_mb > 0.0);

  if (g_counters.cache_copy_read_hits != nullptr) {
    information[
        EncodableValue("cacheCopyReadHitPercent")] =
        EncodableValue(
            ClampPercentage(cache_copy_read_hits));
  }

  return information;
}

}

std::unique_ptr<
    flutter::MethodChannel<flutter::EncodableValue>>
RegisterSystemMonitorChannel(
    flutter::BinaryMessenger* messenger) {
  auto channel = std::make_unique<
      flutter::MethodChannel<flutter::EncodableValue>>(
      messenger,
      "nexus_os/system",
      &flutter::StandardMethodCodec::GetInstance());

  channel->SetMethodCallHandler(
      [](const auto& call, auto result) {
        if (call.method_name() == "getSystemInfo") {
          result->Success(
              EncodableValue(
                  GetSystemInformation()));
          return;
        }

        result->NotImplemented();
      });

  return channel;
}
