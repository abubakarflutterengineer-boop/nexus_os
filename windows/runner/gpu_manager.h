
#ifndef RUNNER_GPU_MANAGER_H_
#define RUNNER_GPU_MANAGER_H_

#include <memory>

#include <flutter/binary_messenger.h>
#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>

std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
RegisterGpuChannel(flutter::BinaryMessenger* messenger);

#endif
