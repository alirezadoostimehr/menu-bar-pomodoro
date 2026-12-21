APP := .build/Pomodoro.app
CONTENTS := $(APP)/Contents

.PHONY: app run test

app: .build/Pomodoro.icns
	swift build -c release --product Pomodoro
	mkdir -p "$(CONTENTS)/MacOS" "$(CONTENTS)/Resources"
	cp "$$(swift build -c release --show-bin-path)/Pomodoro" "$(CONTENTS)/MacOS/"
	cp Resources/Info.plist "$(CONTENTS)/"
	cp .build/Pomodoro.icns "$(CONTENTS)/Resources/"
	codesign --force --sign - "$(APP)"

.build/Pomodoro.icns: Tools/MakeIcon.swift Sources/Pomodoro/Tomato.swift
	mkdir -p .build
	xcrun swiftc -parse-as-library $^ -o .build/MakeIcon
	.build/MakeIcon
	iconutil --convert icns .build/Pomodoro.iconset --output "$@"

run: app
	open "$(APP)"

test:
	swift test
