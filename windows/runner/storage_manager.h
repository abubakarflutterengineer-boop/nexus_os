
#ifndef RUNNER_STORAGE_MANAGER_H_
#define RUNNER_STORAGE_MANAGER_H_

#include <flutter/flutter_engine.h>
#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>

#include <memory>

std::unique_ptr<
    flutter::MethodChannel<flutter::EncodableValue>>
RegisterStorageChannel(flutter::FlutterEngine* engine);

#endif
