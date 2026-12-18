/*
 * Copyright (C) 2017 The Android Open Source Project
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

#define LOG_TAG "audio_hw_primary"

#include <aidl/android/hardware/power/IPower.h>
#include <android/binder_manager.h>
#include <android/log.h>
#include <mutex>

#include "audio_perf.h"

using aidl::android::hardware::power::Boost;
using aidl::android::hardware::power::IPower;
using aidl::android::hardware::power::Mode;

namespace {
std::mutex powerMutex;
std::shared_ptr<IPower> power;
bool launchSupported = false;
bool lowLatencySupported = false;

// Don't wait for an optional service on the audio path. Reconnect after a HAL restart.
bool connectPowerLocked() {
    if (power && AIBinder_isAlive(power->asBinder().get())) return true;

    ndk::SpAIBinder binder(AServiceManager_checkService("android.hardware.power.IPower/default"));
    if (!binder.get()) return false;
    power = IPower::fromBinder(binder);
    if (!power) return false;

    launchSupported = false;
    lowLatencySupported = false;
    if (!power->isBoostSupported(Boost::AUDIO_LAUNCH, &launchSupported).isOk() ||
        !power->isModeSupported(Mode::AUDIO_STREAMING_LOW_LATENCY, &lowLatencySupported).isOk()) {
        __android_log_print(ANDROID_LOG_WARN, LOG_TAG, "Failed to query audio power hints");
        power.reset();
        return false;
    }
    return true;
}

bool setLowLatency(bool enabled) {
    std::lock_guard<std::mutex> lock(powerMutex);
    return connectPowerLocked() && lowLatencySupported &&
           power->setMode(Mode::AUDIO_STREAMING_LOW_LATENCY, enabled).isOk();
}

bool setLaunchBoost(int durationMs) {
    std::lock_guard<std::mutex> lock(powerMutex);
    return connectPowerLocked() && launchSupported &&
           power->setBoost(Boost::AUDIO_LAUNCH, durationMs).isOk();
}
}  // namespace

int audio_streaming_hint_start() {
    // Zero selects the HAL's default duration for stream setup.
    return setLaunchBoost(0);
}

int audio_streaming_hint_end() {
    return setLaunchBoost(-1);
}

int audio_low_latency_hint_start() {
    return setLowLatency(true);
}

int audio_low_latency_hint_end() {
    return setLowLatency(false);
}
