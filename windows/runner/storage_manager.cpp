
#include "storage_manager.h"

#include <windows.h>

#include <algorithm>
#include <cstdint>
#include <filesystem>
#include <map>
#include <string>
#include <thread>
#include <vector>

namespace {

using flutter::EncodableList;
using flutter::EncodableMap;
using flutter::EncodableValue;
using StorageChannel =
    flutter::MethodChannel<EncodableValue>;

namespace fs = std::filesystem;

std::string WideToUtf8(const std::wstring& value) {
  if (value.empty()) {
    return "";
  }

  int size = WideCharToMultiByte(
      CP_UTF8, 0, value.c_str(), -1, nullptr, 0, nullptr, nullptr);

  if (size <= 0) {
    return "";
  }

  std::string result(static_cast<size_t>(size), '\0');

  WideCharToMultiByte(
      CP_UTF8, 0, value.c_str(), -1,
      result.data(), size, nullptr, nullptr);

  result.pop_back();
  return result;
}

std::wstring Utf8ToWide(const std::string& value) {
  if (value.empty()) {
    return L"";
  }

  int size = MultiByteToWideChar(
      CP_UTF8, 0, value.c_str(), -1, nullptr, 0);

  if (size <= 0) {
    return L"";
  }

  std::wstring result(static_cast<size_t>(size), L'\0');

  MultiByteToWideChar(
      CP_UTF8, 0, value.c_str(), -1, result.data(), size);

  result.pop_back();
  return result;
}

std::wstring NormalizeDrive(const std::wstring& value) {
  if (value.size() < 2 || value[1] != L':') {
    return L"";
  }

  return value.substr(0, 2) + L"\\";
}

std::string DriveTypeName(UINT type) {
  switch (type) {
    case DRIVE_FIXED:
      return "Local Disk";
    case DRIVE_REMOVABLE:
      return "Removable";
    case DRIVE_REMOTE:
      return "Network Drive";
    case DRIVE_CDROM:
      return "CD/DVD";
    case DRIVE_RAMDISK:
      return "RAM Disk";
    default:
      return "Unknown";
  }
}

EncodableList GetDrives() {
  EncodableList drives;

  DWORD drive_mask = GetLogicalDrives();

  if (drive_mask == 0) {
    return drives;
  }

  for (wchar_t letter = L'A'; letter <= L'Z'; ++letter) {
    DWORD bit = 1u << (letter - L'A');

    if ((drive_mask & bit) == 0) {
      continue;
    }

    std::wstring root = {
        letter, L':', L'\\'
    };

    ULARGE_INTEGER free_bytes{};
    ULARGE_INTEGER total_bytes{};
    ULARGE_INTEGER available_bytes{};

    if (!GetDiskFreeSpaceExW(
            root.c_str(),
            &available_bytes,
            &total_bytes,
            &free_bytes)) {
      continue;
    }

    wchar_t volume_name[MAX_PATH]{};
    wchar_t file_system[MAX_PATH]{};

    GetVolumeInformationW(
        root.c_str(),
        volume_name,
        MAX_PATH,
        nullptr,
        nullptr,
        nullptr,
        file_system,
        MAX_PATH);

    const uint64_t total = total_bytes.QuadPart;
    const uint64_t free = free_bytes.QuadPart;
    const uint64_t used = total > free ? total - free : 0;

    double percentage = total > 0
        ? static_cast<double>(used) /
              static_cast<double>(total) * 100.0
        : 0.0;

    std::wstring label = volume_name[0] != L'\0'
        ? volume_name
        : L"Local Disk";

    std::string drive_name =
        WideToUtf8(label) + " (" +
        std::string(1, static_cast<char>(letter)) + ":)";

    EncodableMap item;

    item[EncodableValue("name")] =
        EncodableValue(drive_name);

    item[EncodableValue("drive")] =
        EncodableValue(
            std::string(1, static_cast<char>(letter)) + ":");

    item[EncodableValue("root")] =
        EncodableValue(WideToUtf8(root));

    item[EncodableValue("type")] =
        EncodableValue(
            DriveTypeName(GetDriveTypeW(root.c_str())));

    item[EncodableValue("fileSystem")] =
        EncodableValue(WideToUtf8(file_system));

    item[EncodableValue("totalBytes")] =
        EncodableValue(static_cast<int64_t>(total));

    item[EncodableValue("usedBytes")] =
        EncodableValue(static_cast<int64_t>(used));

    item[EncodableValue("freeBytes")] =
        EncodableValue(static_cast<int64_t>(free));

    item[EncodableValue("percentage")] =
        EncodableValue(percentage);

    drives.emplace_back(item);
  }

  return drives;
}

struct LargestFile {
  std::wstring name;
  std::wstring path;
  uint64_t size;
};

EncodableMap ScanDrive(const std::wstring& requested_drive) {
  EncodableMap response;

  std::wstring root = NormalizeDrive(requested_drive);

  if (root.empty()) {
    response[EncodableValue("success")] =
        EncodableValue(false);

    response[EncodableValue("message")] =
        EncodableValue("Invalid drive.");

    return response;
  }

  DWORD attributes = GetFileAttributesW(root.c_str());

  if (attributes == INVALID_FILE_ATTRIBUTES ||
      (attributes & FILE_ATTRIBUTE_DIRECTORY) == 0) {

    response[EncodableValue("success")] =
        EncodableValue(false);

    response[EncodableValue("message")] =
        EncodableValue("Drive is not accessible.");

    return response;
  }

  std::map<std::wstring, uint64_t> folder_sizes;
  std::vector<LargestFile> largest_files;

  uint64_t scanned_files = 0;
  uint64_t skipped_files = 0;

  constexpr uint64_t max_entries = 50000;

  std::error_code error;

  fs::recursive_directory_iterator iterator(
      fs::path(root),
      fs::directory_options::skip_permission_denied,
      error);

  fs::recursive_directory_iterator end;

  while (iterator != end && scanned_files < max_entries) {
    std::error_code item_error;

    const fs::directory_entry entry = *iterator;

    if (entry.is_symlink(item_error)) {
      iterator.disable_recursion_pending();
      iterator.increment(error);
      continue;
    }

    if (entry.is_directory(item_error)) {
      ++scanned_files;
      iterator.increment(error);
      continue;
    }

    if (entry.is_regular_file(item_error)) {
      uint64_t size = entry.file_size(item_error);

      if (!item_error) {
        ++scanned_files;

        fs::path relative_path =
            fs::path(entry.path()).lexically_relative(fs::path(root));

        auto component = relative_path.begin();

        std::wstring folder_name = L"Other files";

        if (component != relative_path.end()) {
          folder_name = component->wstring();
        }

        folder_sizes[folder_name] += size;

        largest_files.push_back({
            entry.path().filename().wstring(),
            entry.path().wstring(),
            size
        });
      } else {
        ++skipped_files;
      }
    }

    iterator.increment(error);

    if (error) {
      error.clear();
    }
  }

  std::sort(
      largest_files.begin(),
      largest_files.end(),
      [](const LargestFile& a, const LargestFile& b) {
        return a.size > b.size;
      });

  EncodableList folders;

  uint64_t total_scanned_size = 0;

  for (const auto& folder : folder_sizes) {
    total_scanned_size += folder.second;

    EncodableMap item;

    item[EncodableValue("name")] =
        EncodableValue(WideToUtf8(folder.first));

    item[EncodableValue("path")] =
        EncodableValue(
            WideToUtf8(root + folder.first));

    item[EncodableValue("sizeBytes")] =
        EncodableValue(
            static_cast<int64_t>(folder.second));

    item[EncodableValue("percentage")] =
        EncodableValue(0.0);

    folders.emplace_back(item);
  }

  for (auto& item_value : folders) {
    auto& item = std::get<EncodableMap>(item_value);

    auto size_iterator =
        item.find(EncodableValue("sizeBytes"));

    if (size_iterator != item.end()) {
      int64_t size =
          std::get<int64_t>(size_iterator->second);

      double percentage = total_scanned_size > 0
          ? static_cast<double>(size) /
                static_cast<double>(total_scanned_size) * 100.0
          : 0.0;

      item[EncodableValue("percentage")] =
          EncodableValue(percentage);
    }
  }

  EncodableList files;

  const size_t file_count =
      std::min<size_t>(largest_files.size(), 20);

  for (size_t index = 0; index < file_count; ++index) {
    const auto& file = largest_files[index];

    EncodableMap item;

    item[EncodableValue("name")] =
        EncodableValue(WideToUtf8(file.name));

    item[EncodableValue("path")] =
        EncodableValue(WideToUtf8(file.path));

    item[EncodableValue("sizeBytes")] =
        EncodableValue(static_cast<int64_t>(file.size));

    item[EncodableValue("type")] =
        EncodableValue("File");

    files.emplace_back(item);
  }

  response[EncodableValue("success")] =
      EncodableValue(true);

  response[EncodableValue("folders")] =
      EncodableValue(folders);

  response[EncodableValue("largestFiles")] =
      EncodableValue(files);

  response[EncodableValue("scannedEntries")] =
      EncodableValue(static_cast<int64_t>(scanned_files));

  response[EncodableValue("skippedEntries")] =
      EncodableValue(static_cast<int64_t>(skipped_files));

  response[EncodableValue("scanLimitReached")] =
      EncodableValue(scanned_files >= max_entries);

  return response;
}

const EncodableValue* FindValue(
    const EncodableMap& map,
    const std::string& key) {

  auto found = map.find(EncodableValue(key));

  return found == map.end() ? nullptr : &found->second;
}

bool ReadString(
    const EncodableMap& map,
    const std::string& key,
    std::string* value) {

  const EncodableValue* item = FindValue(map, key);

  if (item == nullptr || value == nullptr) {
    return false;
  }

  const auto* text = std::get_if<std::string>(item);

  if (text == nullptr) {
    return false;
  }

  *value = *text;
  return true;
}

}

std::unique_ptr<StorageChannel> RegisterStorageChannel(
    flutter::FlutterEngine* engine) {

  auto channel = std::make_unique<StorageChannel>(
      engine->messenger(),
      "nexus_os/storage",
      &flutter::StandardMethodCodec::GetInstance());

  channel->SetMethodCallHandler(
      [](const flutter::MethodCall<EncodableValue>& call,
         std::unique_ptr<flutter::MethodResult<EncodableValue>> result) {

        if (call.method_name() == "getDrives") {
          result->Success(EncodableValue(GetDrives()));
          return;
        }

        if (call.method_name() == "scanDrive") {
          const auto* arguments =
              std::get_if<EncodableMap>(call.arguments());

          if (arguments == nullptr) {
            result->Error(
                "INVALID_ARGUMENTS",
                "Drive information is missing.");
            return;
          }

          std::string drive;

          if (!ReadString(*arguments, "drive", &drive)) {
            result->Error(
                "INVALID_ARGUMENTS",
                "Drive name is missing.");
            return;
          }

          std::thread(
              [drive, result = std::move(result)]() mutable {
                EncodableMap scan_result =
                    ScanDrive(Utf8ToWide(drive));

                result->Success(
                    EncodableValue(scan_result));
              }).detach();

          return;
        }

        result->NotImplemented();
      });

  return channel;
}
