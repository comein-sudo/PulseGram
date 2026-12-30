#!/usr/bin/env bash
set -euo pipefail

CONTEXT="TMessagesProj/jni/tgcalls/tgcalls/platform/android/AndroidContext.h"
CAPTURER="TMessagesProj/jni/tgcalls/tgcalls/platform/android/VideoCapturerInterfaceImpl.cpp"

python3 - "$CONTEXT" "$CAPTURER" <<'PY'
import pathlib
import sys

context = pathlib.Path(sys.argv[1])
context_text = context.read_text()
task_list = "    std::vector<std::shared_ptr<BroadcastPartTask>> audioStreamTasks;\n    std::vector<std::shared_ptr<BroadcastPartTask>> videoStreamTasks;\n"
anchor = "    std::vector<std::shared_ptr<RequestMediaChannelDescriptionTask>> descriptionTasks;\n"
if task_list not in context_text:
    if anchor not in context_text:
        raise SystemExit(f"Expected task-list insertion point was not found in {context}")
    context_text = context_text.replace(anchor, task_list + anchor, 1)
context.write_text(context_text)

capturer = pathlib.Path(sys.argv[2])
capturer_text = capturer.read_text()
wrong_signature = "int VideoCapturerInterfaceImpl::VideoCapturerInterfaceImpl::getRotation()"
if wrong_signature in capturer_text:
    capturer_text = capturer_text.replace(
        wrong_signature,
        "int VideoCapturerInterfaceImpl::getRotation()",
        1,
    )
elif "int VideoCapturerInterfaceImpl::getRotation()" not in capturer_text:
    raise SystemExit(f"Expected getRotation implementation was not found in {capturer}")
capturer.write_text(capturer_text)
PY
