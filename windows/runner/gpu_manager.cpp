
#include "gpu_manager.h"

#include <flutter/standard_method_codec.h>

#include <windows.h>
#include <pdh.h>
#include <pdhmsg.h>
#include <dxgi1_4.h>
#include <wrl/client.h>

#include <algorithm>
#include <cstdint>
#include <memory>
#include <string>
#include <vector>

#pragma comment(lib, "pdh.lib")
#pragma comment(lib, "dxgi.lib")

using Microsoft::WRL::ComPtr;

namespace {

using EncodableValue = flutter::EncodableValue;
using EncodableMap = flutter::EncodableMap;

void AddValue(EncodableMap& map, const std::string& key, double value) {
  map[EncodableValue(key)] = EncodableValue(value);
}

void AddValue(EncodableMap& map, const std::string& key, int64_t value) {
  map[EncodableValue(key)] = EncodableValue(value);
}

void AddValue(EncodableMap& map, const std::string& key, bool value) {
  map[EncodableValue(key)] = EncodableValue(value);
}

void AddValue(
    EncodableMap& map,
    const std::string& key,
    const std::string& value) {
  map[EncodableValue(key)] = EncodableValue(value);
}

std::string WideToUtf8(const std::wstring& value) {
  if (value.empty()) {
    return {};
  }

  int size = WideCharToMultiByte(
      CP_UTF8,
      0,
      value.c_str(),
      -1,
      nullptr,
      0,
      nullptr,
      nullptr);

  if (size <= 1) {
    return {};
  }

  std::string result(static_cast<size_t>(size), '\0');

  WideCharToMultiByte(
      CP_UTF8,
      0,
      value.c_str(),
      -1,
      result.data(),
      size,
      nullptr,
      nullptr);

  result.resize(static_cast<size_t>(size - 1));

  return result;
}

std::string GetManufacturer(UINT vendorId) {
  switch (vendorId) {
    case 0x10DE:
      return "NVIDIA";
    case 0x1002:
    case 0x1022:
      return "AMD";
    case 0x8086:
      return "Intel";
    case 0x1414:
      return "Microsoft";
    default:
      return "Unknown";
  }
}

class GpuMonitor {
 public:
  GpuMonitor() {
    if (PdhOpenQueryW(nullptr, 0, &query_) != ERROR_SUCCESS) {
      return;
    }

    if (PdhAddEnglishCounterW(
            query_,
            L"\\GPU Engine(*)\\Utilization Percentage",
            0,
            &gpu_counter_) == ERROR_SUCCESS) {
      utilization_available_ = true;
      PdhCollectQueryData(query_);
    }
  }

  ~GpuMonitor() {
    if (query_ != nullptr) {
      PdhCloseQuery(query_);
      query_ = nullptr;
      gpu_counter_ = nullptr;
    }
  }

  GpuMonitor(const GpuMonitor&) = delete;
  GpuMonitor& operator=(const GpuMonitor&) = delete;

  void ReadUtilization(
      double& total,
      double& three_d,
      double& copy,
      double& video_decode,
      double& video_encode,
      double& compute,
      bool& available) {
    total = 0.0;
    three_d = 0.0;
    copy = 0.0;
    video_decode = 0.0;
    video_encode = 0.0;
    compute = 0.0;
    available = false;

    if (!utilization_available_ || query_ == nullptr ||
        gpu_counter_ == nullptr) {
      return;
    }

    if (PdhCollectQueryData(query_) != ERROR_SUCCESS) {
      return;
    }

    DWORD buffer_size = 0;
    DWORD item_count = 0;

    PDH_STATUS status = PdhGetFormattedCounterArrayW(
        gpu_counter_,
        PDH_FMT_DOUBLE,
        &buffer_size,
        &item_count,
        nullptr);

    if (status != PDH_MORE_DATA || buffer_size == 0) {
      return;
    }

    std::vector<BYTE> buffer(buffer_size);

    auto items =
        reinterpret_cast<PPDH_FMT_COUNTERVALUE_ITEM_W>(buffer.data());

    status = PdhGetFormattedCounterArrayW(
        gpu_counter_,
        PDH_FMT_DOUBLE,
        &buffer_size,
        &item_count,
        items);

    if (status != ERROR_SUCCESS) {
      return;
    }

    for (DWORD i = 0; i < item_count; ++i) {
      const PDH_FMT_COUNTERVALUE& value = items[i].FmtValue;

      if (value.CStatus != PDH_CSTATUS_VALID_DATA &&
          value.CStatus != PDH_CSTATUS_NEW_DATA) {
        continue;
      }

      double usage = std::clamp(value.doubleValue, 0.0, 100.0);

      total = std::max(total, usage);

      std::wstring instance_name = items[i].szName;

      if (instance_name.find(L"engtype_3D") != std::wstring::npos) {
        three_d = std::max(three_d, usage);
      } else if (instance_name.find(L"engtype_Copy") !=
                 std::wstring::npos) {
        copy = std::max(copy, usage);
      } else if (instance_name.find(L"engtype_VideoDecode") !=
                 std::wstring::npos) {
        video_decode = std::max(video_decode, usage);
      } else if (instance_name.find(L"engtype_VideoEncode") !=
                 std::wstring::npos) {
        video_encode = std::max(video_encode, usage);
      } else if (instance_name.find(L"engtype_Compute") !=
                 std::wstring::npos) {
        compute = std::max(compute, usage);
      }
    }

    available = item_count > 0;
  }

 private:
  PDH_HQUERY query_ = nullptr;
  PDH_HCOUNTER gpu_counter_ = nullptr;
  bool utilization_available_ = false;
};

EncodableMap GetGpuInfo() {
  EncodableMap result;

  AddValue(result, "available", false);
  AddValue(result, "name", std::string("Unknown GPU"));
  AddValue(result, "manufacturer", std::string("Unknown"));
  AddValue(result, "vendorId", static_cast<int64_t>(0));
  AddValue(result, "deviceId", static_cast<int64_t>(0));

  AddValue(result, "utilization", 0.0);
  AddValue(result, "dedicatedMemoryUsed", static_cast<int64_t>(0));
  AddValue(result, "dedicatedMemoryTotal", static_cast<int64_t>(0));
  AddValue(result, "dedicatedMemoryBudget", static_cast<int64_t>(0));
  AddValue(result, "sharedMemoryUsed", static_cast<int64_t>(0));
  AddValue(result, "sharedMemoryBudget", static_cast<int64_t>(0));

  AddValue(result, "threeD", 0.0);
  AddValue(result, "copy", 0.0);
  AddValue(result, "videoDecode", 0.0);
  AddValue(result, "videoEncode", 0.0);
  AddValue(result, "compute", 0.0);

  AddValue(result, "utilizationAvailable", false);
  AddValue(result, "memoryAvailable", false);

  double utilization = 0.0;
  double three_d = 0.0;
  double copy = 0.0;
  double video_decode = 0.0;
  double video_encode = 0.0;
  double compute = 0.0;
  bool utilization_available = false;

  static GpuMonitor monitor;

  monitor.ReadUtilization(
      utilization,
      three_d,
      copy,
      video_decode,
      video_encode,
      compute,
      utilization_available);

  AddValue(result, "utilization", utilization);
  AddValue(result, "threeD", three_d);
  AddValue(result, "copy", copy);
  AddValue(result, "videoDecode", video_decode);
  AddValue(result, "videoEncode", video_encode);
  AddValue(result, "compute", compute);
  AddValue(result, "utilizationAvailable", utilization_available);

  ComPtr<IDXGIFactory1> factory;

  HRESULT factory_result = CreateDXGIFactory1(
      IID_PPV_ARGS(&factory));

  if (FAILED(factory_result)) {
    return result;
  }

  for (UINT adapter_index = 0;; ++adapter_index) {
    ComPtr<IDXGIAdapter1> adapter;

    HRESULT adapter_result =
        factory->EnumAdapters1(adapter_index, &adapter);

    if (adapter_result == DXGI_ERROR_NOT_FOUND) {
      break;
    }

    if (FAILED(adapter_result)) {
      continue;
    }

    DXGI_ADAPTER_DESC1 description{};

    if (FAILED(adapter->GetDesc1(&description))) {
      continue;
    }

    if ((description.Flags & DXGI_ADAPTER_FLAG_SOFTWARE) != 0) {
      continue;
    }

    AddValue(result, "available", true);
    AddValue(result, "name", WideToUtf8(description.Description));
    AddValue(
        result,
        "manufacturer",
        GetManufacturer(description.VendorId));

    AddValue(
        result,
        "vendorId",
        static_cast<int64_t>(description.VendorId));

    AddValue(
        result,
        "deviceId",
        static_cast<int64_t>(description.DeviceId));

    ComPtr<IDXGIAdapter3> adapter3;

    if (SUCCEEDED(adapter.As(&adapter3))) {
      DXGI_QUERY_VIDEO_MEMORY_INFO local_memory{};
      DXGI_QUERY_VIDEO_MEMORY_INFO non_local_memory{};

      bool local_available =
          SUCCEEDED(adapter3->QueryVideoMemoryInfo(
              0,
              DXGI_MEMORY_SEGMENT_GROUP_LOCAL,
              &local_memory));

      bool shared_available =
          SUCCEEDED(adapter3->QueryVideoMemoryInfo(
              0,
              DXGI_MEMORY_SEGMENT_GROUP_NON_LOCAL,
              &non_local_memory));

      if (local_available) {
        AddValue(
            result,
            "dedicatedMemoryUsed",
            static_cast<int64_t>(local_memory.CurrentUsage));

        AddValue(
            result,
            "dedicatedMemoryBudget",
            static_cast<int64_t>(local_memory.Budget));

        AddValue(
            result,
            "dedicatedMemoryTotal",
            static_cast<int64_t>(description.DedicatedVideoMemory));

        AddValue(result, "memoryAvailable", true);
      }

      if (shared_available) {
        AddValue(
            result,
            "sharedMemoryUsed",
            static_cast<int64_t>(non_local_memory.CurrentUsage));

        AddValue(
            result,
            "sharedMemoryBudget",
            static_cast<int64_t>(non_local_memory.Budget));
      }
    }

    break;
  }

  return result;
}

}

std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
RegisterGpuChannel(flutter::BinaryMessenger* messenger) {
  if (messenger == nullptr) {
    return nullptr;
  }

  auto channel =
      std::make_unique<
          flutter::MethodChannel<flutter::EncodableValue>>(
          messenger,
          "nexus_os/gpu",
          &flutter::StandardMethodCodec::GetInstance());

  channel->SetMethodCallHandler(
      [](const flutter::MethodCall<flutter::EncodableValue>& call,
         std::unique_ptr<
             flutter::MethodResult<flutter::EncodableValue>> result) {
        if (call.method_name() == "getGpuInfo") {
          result->Success(
              flutter::EncodableValue(GetGpuInfo()));
          return;
        }

        result->NotImplemented();
      });

  return channel;
}
