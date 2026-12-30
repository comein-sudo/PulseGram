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
header_text = header_text.replace(
    "void configurePlatformAudio() override;",
    "void configurePlatformAudio(int numChannels = 1) override;",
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
source_text = source_text.replace(
    "void AndroidInterface::configurePlatformAudio()",
    "void AndroidInterface::configurePlatformAudio(int numChannels)",
)
old_capture = "std::unique_ptr<VideoCapturerInterface> AndroidInterface::makeVideoCapturer(rtc::scoped_refptr<webrtc::VideoTrackSourceInterface> source, std::string deviceId, std::function<void(VideoState)> stateUpdated, std::shared_ptr<PlatformContext> platformContext) {"
new_capture = "std::unique_ptr<VideoCapturerInterface> AndroidInterface::makeVideoCapturer(rtc::scoped_refptr<webrtc::VideoTrackSourceInterface> source, std::string deviceId, std::function<void(VideoState)> stateUpdated, std::function<void(PlatformCaptureInfo)> captureInfoUpdated, std::shared_ptr<PlatformContext> platformContext, std::pair<int, int> &outResolution) {\n    outResolution = std::make_pair(1280, 720);"
source_text = source_text.replace(old_capture, new_capture)
source.write_text(source_text)

impl_header = pathlib.Path(
    "TMessagesProj/jni/tgcalls/tgcalls/platform/android/VideoCapturerInterfaceImpl.h"
)
impl_text = impl_header.read_text()
impl_text = impl_text.replace(
    "void setUncroppedOutput(std::shared_ptr<rtc::VideoSinkInterface<webrtc::VideoFrame>> sink) override;",
    "void setUncroppedOutput(std::shared_ptr<rtc::VideoSinkInterface<webrtc::VideoFrame>> sink) override;\n\tint getRotation() override;",
)
impl_header.write_text(impl_text)

impl_source = pathlib.Path(
    "TMessagesProj/jni/tgcalls/tgcalls/platform/android/VideoCapturerInterfaceImpl.cpp"
)
impl_source_text = impl_source.read_text()
impl_source_text = impl_source_text.replace(
    "void VideoCapturerInterfaceImpl::setUncroppedOutput(std::shared_ptr<rtc::VideoSinkInterface<webrtc::VideoFrame>> sink) {\n\t_capturer->setUncroppedSink(sink);\n}",
    "void VideoCapturerInterfaceImpl::setUncroppedOutput(std::shared_ptr<rtc::VideoSinkInterface<webrtc::VideoFrame>> sink) {\n\t_capturer->setUncroppedSink(sink);\n}\n\nint VideoCapturerInterfaceImpl::getRotation() {\n\treturn 0;\n}",
)
impl_source.write_text(impl_source_text)
PY
