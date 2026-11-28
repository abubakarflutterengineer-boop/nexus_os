#ifndef RUNNER_SYSTEM_MONITOR_H_
#define RUNNER_SYSTEM_MONITOR_H_

#include <flutter/binary_messenger.h>
#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>

#include <memory>

std::unique_ptr<
    flutter::MethodChannel<flutter::EncodableValue>>
RegisterSystemMonitorChannel(
    flutter::BinaryMessenger* messenger);

#endif