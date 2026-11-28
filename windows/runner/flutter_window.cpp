
#include "flutter_window.h"

#include <iterator>
#include <algorithm>
#include <cstdint>
#include <cwctype>
#include <memory>
#include <string>
#include <unordered_map>
#include <unordered_set>
#include <vector>

#include "gpu_manager.h"
#include "storage_manager.h"
#include "system_monitor.h"

#include <windows.h>
#include <tlhelp32.h>
#include <psapi.h>

#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>

#include "flutter/generated_plugin_registrant.h"

namespace {

using flutter::EncodableMap;
using flutter::EncodableValue;
using ProcessChannel =
    flutter::MethodChannel<EncodableValue>;

struct CpuSample {
  ULONGLONG creation_time;
  ULONGLONG cpu_time;
  ULONGLONG timestamp;
};

std::unordered_map<DWORD, CpuSample> previous_samples;

ULONGLONG FileTimeValue(const FILETIME& value) {
  ULARGE_INTEGER result{};
  result.LowPart = value.dwLowDateTime;
  result.HighPart = value.dwHighDateTime;
  return result.QuadPart;
}

std::string WideToUtf8(const std::wstring& value) {
  if (value.empty()) {
    return "";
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

  if (size <= 0) {
    return "";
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

  result.pop_back();
  return result;
}

std::wstring Utf8ToWide(const std::string& value) {
  if (value.empty()) {
    return L"";
  }

  int size = MultiByteToWideChar(
      CP_UTF8,
      0,
      value.c_str(),
      -1,
      nullptr,
      0);

  if (size <= 0) {
    return L"";
  }

  std::wstring result(static_cast<size_t>(size), L'\0');

  MultiByteToWideChar(
      CP_UTF8,
      0,
      value.c_str(),
      -1,
      result.data(),
      size);

  result.pop_back();
  return result;
}

std::wstring BaseName(const std::wstring& path) {
  size_t position = path.find_last_of(L"\\/");

  if (position == std::wstring::npos) {
    return path;
  }

  return path.substr(position + 1);
}

std::wstring ToLower(const std::wstring& value) {
  std::wstring result = value;

  std::transform(
      result.begin(),
      result.end(),
      result.begin(),
      [](wchar_t character) {
        return static_cast<wchar_t>(std::towlower(character));
      });

  return result;
}

std::unordered_set<DWORD> GetVisibleWindowProcesses() {
  std::unordered_set<DWORD> process_ids;

  EnumWindows(
      [](HWND window, LPARAM parameter) -> BOOL {
        if (IsWindowVisible(window)) {
          DWORD process_id = 0;
          GetWindowThreadProcessId(window, &process_id);

          if (process_id != 0) {
            auto* ids =
                reinterpret_cast<std::unordered_set<DWORD>*>(
                    parameter);

            ids->insert(process_id);
          }
        }

        return TRUE;
      },
      reinterpret_cast<LPARAM>(&process_ids));

  return process_ids;
}

double CalculateCpuUsage(
    DWORD process_id,
    const FILETIME& creation,
    const FILETIME& kernel,
    const FILETIME& user) {

  ULONGLONG creation_value =
      FileTimeValue(creation);

  ULONGLONG cpu_value =
      FileTimeValue(kernel) + FileTimeValue(user);

  ULONGLONG now = GetTickCount64();

  SYSTEM_INFO system_info{};
  GetSystemInfo(&system_info);

  DWORD processor_count =
      std::max<DWORD>(
          1,
          system_info.dwNumberOfProcessors);

  auto found = previous_samples.find(process_id);

  double usage = 0.0;

  if (found != previous_samples.end()) {
    const CpuSample& previous = found->second;

    if (previous.creation_time == creation_value &&
        now > previous.timestamp &&
        cpu_value >= previous.cpu_time) {

      ULONGLONG elapsed =
          now - previous.timestamp;

      ULONGLONG cpu_delta =
          cpu_value - previous.cpu_time;

      double cpu_milliseconds =
          static_cast<double>(cpu_delta) / 10000.0;

      usage =
          (cpu_milliseconds /
           (static_cast<double>(elapsed) *
            processor_count)) *
          100.0;
    }
  }

  previous_samples[process_id] = {
      creation_value,
      cpu_value,
      now
  };

  return std::clamp(usage, 0.0, 100.0);
}

flutter::EncodableList GetProcesses() {
  flutter::EncodableList processes;

  HANDLE snapshot =
      CreateToolhelp32Snapshot(
          TH32CS_SNAPPROCESS,
          0);

  if (snapshot == INVALID_HANDLE_VALUE) {
    return processes;
  }

  auto visible_processes =
      GetVisibleWindowProcesses();

  PROCESSENTRY32W entry{};
  entry.dwSize = sizeof(PROCESSENTRY32W);

  if (Process32FirstW(snapshot, &entry)) {
    do {
      DWORD process_id =
          entry.th32ProcessID;

      std::wstring process_name =
          entry.szExeFile;

      std::string name =
          WideToUtf8(process_name);

      double cpu_usage = 0.0;
      double memory_mb = 0.0;

      HANDLE process = OpenProcess(
          PROCESS_QUERY_LIMITED_INFORMATION |
              PROCESS_VM_READ,
          FALSE,
          process_id);

      if (process != nullptr) {
        FILETIME creation{};
        FILETIME exit_time{};
        FILETIME kernel{};
        FILETIME user{};

        if (GetProcessTimes(
                process,
                &creation,
                &exit_time,
                &kernel,
                &user)) {

          cpu_usage = CalculateCpuUsage(
              process_id,
              creation,
              kernel,
              user);
        }

        PROCESS_MEMORY_COUNTERS_EX memory{};
        memory.cb = sizeof(memory);

        if (GetProcessMemoryInfo(
                process,
                reinterpret_cast<
                    PROCESS_MEMORY_COUNTERS*>(&memory),
                sizeof(memory))) {

          memory_mb =
              static_cast<double>(
                  memory.WorkingSetSize) /
              (1024.0 * 1024.0);
        }

        CloseHandle(process);
      }

      std::string type =
          visible_processes.count(process_id) > 0
              ? "App"
              : "Background";

      EncodableMap item;

      item[EncodableValue("name")] =
          EncodableValue(name);

      item[EncodableValue("pid")] =
          EncodableValue(
              static_cast<int32_t>(process_id));

      item[EncodableValue("type")] =
          EncodableValue(type);

      item[EncodableValue("cpu")] =
          EncodableValue(cpu_usage);

      item[EncodableValue("memory")] =
          EncodableValue(memory_mb);

      item[EncodableValue("status")] =
          EncodableValue("Running");

      item[EncodableValue("description")] =
          EncodableValue(
              type == "App"
                  ? "Application process"
                  : "Windows background process");

      processes.emplace_back(item);

    } while (Process32NextW(snapshot, &entry));
  }

  CloseHandle(snapshot);

  return processes;
}

const EncodableValue* FindValue(
    const EncodableMap& map,
    const std::string& key) {

  auto found =
      map.find(EncodableValue(key));

  if (found == map.end()) {
    return nullptr;
  }

  return &found->second;
}

bool ReadInteger(
    const EncodableMap& map,
    const std::string& key,
    int64_t* value) {

  const EncodableValue* item =
      FindValue(map, key);

  if (item == nullptr || value == nullptr) {
    return false;
  }

  if (const auto* number =
          std::get_if<int32_t>(item)) {
    *value = *number;
    return true;
  }

  if (const auto* number =
          std::get_if<int64_t>(item)) {
    *value = *number;
    return true;
  }

  return false;
}

bool ReadString(
    const EncodableMap& map,
    const std::string& key,
    std::string* value) {

  const EncodableValue* item =
      FindValue(map, key);

  if (item == nullptr || value == nullptr) {
    return false;
  }

  const auto* string_value =
      std::get_if<std::string>(item);

  if (string_value == nullptr) {
    return false;
  }

  *value = *string_value;
  return true;
}

bool IsProtectedProcess(
    const std::wstring& name) {

  static const std::unordered_set<std::wstring>
      protected_names = {
          L"system",
          L"registry",
          L"system idle process",
          L"csrss.exe",
          L"wininit.exe",
          L"services.exe",
          L"lsass.exe",
          L"smss.exe",
          L"winlogon.exe",
          L"svchost.exe"
      };

  return protected_names.count(
      ToLower(name)) > 0;
}

EncodableMap EndProcess(
    int64_t requested_pid,
    const std::string& requested_name) {

  EncodableMap response;

  auto set_response =
      [&response](
          bool success,
          const std::string& message) {

        response[EncodableValue("success")] =
            EncodableValue(success);

        response[EncodableValue("message")] =
            EncodableValue(message);
      };

  if (requested_pid <= 4 ||
      requested_pid >
          static_cast<int64_t>(MAXDWORD) ||
      requested_pid == GetCurrentProcessId()) {

    set_response(
        false,
        "This process is protected.");

    return response;
  }

  if (requested_name.empty()) {
    set_response(
        false,
        "Process name is missing.");

    return response;
  }

  DWORD process_id =
      static_cast<DWORD>(requested_pid);

  std::wstring expected_name =
      Utf8ToWide(requested_name);

  if (IsProtectedProcess(expected_name)) {
    set_response(
        false,
        "This Windows process is protected.");

    return response;
  }

  HANDLE process = OpenProcess(
      PROCESS_TERMINATE |
          PROCESS_QUERY_LIMITED_INFORMATION,
      FALSE,
      process_id);

  if (process == nullptr) {
    set_response(
        false,
        "Windows denied access. Error code: " +
            std::to_string(GetLastError()));

    return response;
  }

  wchar_t path_buffer[32768]{};

  DWORD path_size =
      static_cast<DWORD>(
          std::size(path_buffer));

  if (!QueryFullProcessImageNameW(
          process,
          0,
          path_buffer,
          &path_size)) {

    DWORD error = GetLastError();
    CloseHandle(process);

    set_response(
        false,
        "Could not verify process identity. Error code: " +
            std::to_string(error));

    return response;
  }

  std::wstring actual_name =
      BaseName(
          std::wstring(path_buffer, path_size));

  if (ToLower(actual_name) !=
      ToLower(expected_name)) {

    CloseHandle(process);

    set_response(
        false,
        "Process identity changed. Refresh and try again.");

    return response;
  }

  if (!TerminateProcess(process, 1)) {
    DWORD error = GetLastError();
    CloseHandle(process);

    set_response(
        false,
        "Windows could not terminate this process. Error code: " +
            std::to_string(error));

    return response;
  }

  CloseHandle(process);

  set_response(
      true,
      "Process termination requested.");

  return response;
}

std::unique_ptr<ProcessChannel>
RegisterProcessChannel(
    flutter::FlutterEngine* engine) {

  auto channel =
      std::make_unique<ProcessChannel>(
          engine->messenger(),
          "nexus_os/processes",
          &flutter::StandardMethodCodec::GetInstance());

  channel->SetMethodCallHandler(
      [](
          const flutter::MethodCall<EncodableValue>& call,
          std::unique_ptr<
              flutter::MethodResult<EncodableValue>> result) {

        if (call.method_name() == "getProcesses") {
          result->Success(
              EncodableValue(GetProcesses()));
          return;
        }

        if (call.method_name() == "endProcess") {
          const auto* arguments =
              std::get_if<EncodableMap>(
                  call.arguments());

          if (arguments == nullptr) {
            result->Error(
                "INVALID_ARGUMENTS",
                "Invalid process information.");
            return;
          }

          int64_t pid = 0;
          std::string name;

          if (!ReadInteger(
                  *arguments,
                  "pid",
                  &pid) ||
              !ReadString(
                  *arguments,
                  "name",
                  &name)) {

            result->Error(
                "INVALID_ARGUMENTS",
                "Process ID or name is missing.");

            return;
          }

          result->Success(
              EncodableValue(
                  EndProcess(pid, name)));

          return;
        }

        result->NotImplemented();
      });

  return channel;
}

}

FlutterWindow::FlutterWindow(
    const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() = default;

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  flutter_controller_ =
      std::make_unique<
          flutter::FlutterViewController>(
          frame.right - frame.left,
          frame.bottom - frame.top,
          project_);

  if (!flutter_controller_->engine() ||
      !flutter_controller_->view()) {
    return false;
  }

  RegisterPlugins(
      flutter_controller_->engine());

  process_channel_ =
      RegisterProcessChannel(
          flutter_controller_->engine());

  storage_channel_ =
      RegisterStorageChannel(
          flutter_controller_->engine());

  gpu_channel_ =
      RegisterGpuChannel(
          flutter_controller_->engine()->messenger());

  system_channel_ =
      RegisterSystemMonitorChannel(
          flutter_controller_->engine()->messenger());

  SetChildContent(
      flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
  });

  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  system_channel_.reset();
  gpu_channel_.reset();
  storage_channel_.reset();
  process_channel_.reset();

  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT FlutterWindow::MessageHandler(
    HWND hwnd,
    UINT const message,
    WPARAM const wparam,
    LPARAM const lparam) noexcept {

  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(
            hwnd,
            message,
            wparam,
            lparam);

    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_FONTCHANGE:
      if (flutter_controller_) {
        flutter_controller_->engine()->ReloadSystemFonts();
      }
      break;
  }

  return Win32Window::MessageHandler(
      hwnd,
      message,
      wparam,
      lparam);
}
