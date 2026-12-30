#!/usr/bin/env bash
set -euo pipefail

TGCALLS="TMessagesProj/jni/tgcalls"
ANDROID_PATHS=(
  tgcalls/platform/android/AndroidContext.cpp
  tgcalls/platform/android/AndroidContext.h
  tgcalls/platform/android/AndroidInterface.cpp
  tgcalls/platform/android/AndroidInterface.h
  tgcalls/platform/android/VideoCameraCapturer.cpp
  tgcalls/platform/android/VideoCameraCapturer.h
  tgcalls/platform/android/VideoCapturerInterfaceImpl.cpp
  tgcalls/platform/android/VideoCapturerInterfaceImpl.h
)
COMPAT_COMMIT=a734b90f633cd778d08cab8da32ff2185252b0a6

git -C "$TGCALLS" fetch --no-tags origin "$COMPAT_COMMIT"
for path in "${ANDROID_PATHS[@]}"; do
  git -C "$TGCALLS" show "$COMPAT_COMMIT:$path" > "$TGCALLS/$path"
done

python3 - "$TGCALLS/tgcalls/platform/android/AndroidContext.h" \
  "$TGCALLS/tgcalls/platform/android/VideoCapturerInterfaceImpl.cpp" <<'PY'
import pathlib
import sys

context = pathlib.Path(sys.argv[1])
context_text = context.read_text()
anchor = "    std::vector<std::shared_ptr<RequestMediaChannelDescriptionTask>> descriptionTasks;\n"
task_lists = (
    "    std::vector<std::shared_ptr<BroadcastPartTask>> audioStreamTasks;\n"
    "    std::vector<std::shared_ptr<BroadcastPartTask>> videoStreamTasks;\n"
)
if task_lists not in context_text:
    if anchor not in context_text:
        raise SystemExit(f"Expected task-list insertion point was not found in {context}")
    context_text = context_text.replace(anchor, task_lists + anchor, 1)
context.write_text(context_text)

capturer = pathlib.Path(sys.argv[2])
capturer_text = capturer.read_text()
capturer_text = capturer_text.replace(
    "int VideoCapturerInterfaceImpl::VideoCapturerInterfaceImpl::getRotation()",
    "int VideoCapturerInterfaceImpl::getRotation()",
)
capturer.write_text(capturer_text)
PY
