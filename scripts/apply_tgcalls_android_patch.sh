#!/usr/bin/env bash
set -euo pipefail

HEADER="TMessagesProj/jni/tgcalls/tgcalls/platform/android/AndroidInterface.h"
SOURCE="TMessagesProj/jni/tgcalls/tgcalls/platform/android/AndroidInterface.cpp"

python3 - "$HEADER" "$SOURCE" <<'PY'
import pathlib
import sys

header = pathlib.Path(sys.argv[1])
source = pathlib.Path(sys.argv[2])

header_text = header.read_text()
header_text = header_text.replace(
    "makeVideoEncoderFactory() override;",
    "makeVideoEncoderFactory(bool preferHardwareEncoding = false, bool isScreencast = false) override;",
)
header_text = header_text.replace(
    "makeVideoCapturer(rtc::scoped_refptr<webrtc::VideoTrackSourceInterface> source, std::string deviceId, std::function<void(VideoState)> stateUpdated, std::shared_ptr<PlatformContext> platformContext, std::pair<int, int> &outResolution) override;",
    "makeVideoCapturer(rtc::scoped_refptr<webrtc::VideoTrackSourceInterface> source, std::string deviceId, std::function<void(VideoState)> stateUpdated, std::function<void(PlatformCaptureInfo)> captureInfoUpdated, std::shared_ptr<PlatformContext> platformContext, std::pair<int, int> &outResolution) override;",
)
header.write_text(header_text)

source_text = source.read_text()
source_text = source_text.replace(
    '#include "api/video_track_source_proxy.h"',
    '#include "pc/video_track_source_proxy.h"',
)
source_text = source_text.replace(
    "makeVideoEncoderFactory()",
    "makeVideoEncoderFactory(bool preferHardwareEncoding, bool isScreencast)",
)
old_capture = "std::unique_ptr<VideoCapturerInterface> AndroidInterface::makeVideoCapturer(rtc::scoped_refptr<webrtc::VideoTrackSourceInterface> source, std::string deviceId, std::function<void(VideoState)> stateUpdated, std::shared_ptr<PlatformContext> platformContext) {"
new_capture = "std::unique_ptr<VideoCapturerInterface> AndroidInterface::makeVideoCapturer(rtc::scoped_refptr<webrtc::VideoTrackSourceInterface> source, std::string deviceId, std::function<void(VideoState)> stateUpdated, std::function<void(PlatformCaptureInfo)> captureInfoUpdated, std::shared_ptr<PlatformContext> platformContext, std::pair<int, int> &outResolution) {\n    outResolution = std::make_pair(1280, 720);"
source_text = source_text.replace(old_capture, new_capture)
source.write_text(source_text)
PY
