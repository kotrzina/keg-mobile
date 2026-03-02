.PHONY: simulator run-ios run-android release-ios release-android apk clear build-web

# Environment variables:
#   API_BASE_URL      - Required. Backend API URL
#   IOS_DEVICE_ID     - Optional. iOS device ID (auto-detects iPhone if not set)
#   ANDROID_DEVICE_ID - Optional. Android device ID

DART_DEFINES := $(if $(API_BASE_URL),--dart-define=API_BASE_URL=$(API_BASE_URL),)

simulator:
	open -a Simulator

run-ios:
	@if [ -z "$(API_BASE_URL)" ]; then \
		echo "Error: API_BASE_URL environment variable is not set"; \
		exit 1; \
	fi
	@if [ -n "$(IOS_DEVICE_ID)" ]; then \
		flutter run -d "$(IOS_DEVICE_ID)" $(DART_DEFINES); \
	else \
		IPHONE_ID=$$(flutter devices 2>/dev/null | grep -i iphone | head -1 | awk -F'•' '{print $$2}' | xargs); \
		if [ -z "$$IPHONE_ID" ]; then \
			echo "No iPhone found. Set IOS_DEVICE_ID or connect a device."; \
			flutter devices; \
			exit 1; \
		fi; \
		flutter run -d "$$IPHONE_ID" $(DART_DEFINES); \
	fi

run-android:
	@if [ -z "$(API_BASE_URL)" ]; then \
		echo "Error: API_BASE_URL environment variable is not set"; \
		exit 1; \
	fi
	@if [ -z "$(ANDROID_DEVICE_ID)" ]; then \
		echo "Error: ANDROID_DEVICE_ID environment variable is not set"; \
		exit 1; \
	fi
	flutter run -d "$(ANDROID_DEVICE_ID)" $(DART_DEFINES)

release-ios:
	@if [ -z "$(API_BASE_URL)" ]; then \
		echo "Error: API_BASE_URL environment variable is not set"; \
		exit 1; \
	fi
	@if [ -n "$(IOS_DEVICE_ID)" ]; then \
		flutter run --release -d "$(IOS_DEVICE_ID)" $(DART_DEFINES); \
	else \
		IPHONE_ID=$$(flutter devices 2>/dev/null | grep -i iphone | head -1 | awk -F'•' '{print $$2}' | xargs); \
		if [ -z "$$IPHONE_ID" ]; then \
			echo "No iPhone found. Set IOS_DEVICE_ID or connect a device."; \
			flutter devices; \
			exit 1; \
		fi; \
		flutter run --release -d "$$IPHONE_ID" $(DART_DEFINES); \
	fi

release-android:
	@if [ -z "$(API_BASE_URL)" ]; then \
		echo "Error: API_BASE_URL environment variable is not set"; \
		exit 1; \
	fi
	@if [ -z "$(ANDROID_DEVICE_ID)" ]; then \
		echo "Error: ANDROID_DEVICE_ID environment variable is not set"; \
		exit 1; \
	fi
	flutter run --release -d "$(ANDROID_DEVICE_ID)" $(DART_DEFINES)

build-web:
	@if [ -z "$(API_BASE_URL)" ]; then \
		echo "Error: API_BASE_URL environment variable is not set"; \
		exit 1; \
	fi
	flutter build web --release $(DART_DEFINES)

clear:
	flutter clean

apk: clear
	@if [ -z "$(API_BASE_URL)" ]; then \
		echo "Error: API_BASE_URL environment variable is not set"; \
		exit 1; \
	fi
	flutter build apk --release $(DART_DEFINES)
