.PHONY: simulator run release apk clear

# API_BASE_URL must be set in environment
DART_DEFINES := $(if $(API_BASE_URL),--dart-define=API_BASE_URL=$(API_BASE_URL),)

simulator:
	open -a Simulator

run:
	@if [ -z "$(API_BASE_URL)" ]; then \
		echo "Error: API_BASE_URL environment variable is not set"; \
		exit 1; \
	fi
	@IPHONE_ID=$$(flutter devices 2>/dev/null | grep -i iphone | head -1 | awk -F'•' '{print $$2}' | xargs); \
	if [ -z "$$IPHONE_ID" ]; then \
		echo "No iPhone found. Available devices:"; \
		flutter devices; \
		exit 1; \
	fi; \
	flutter run -d "$$IPHONE_ID" $(DART_DEFINES)

release:
	@if [ -z "$(API_BASE_URL)" ]; then \
		echo "Error: API_BASE_URL environment variable is not set"; \
		exit 1; \
	fi
	@IPHONE_ID=$$(flutter devices 2>/dev/null | grep -i iphone | head -1 | awk -F'•' '{print $$2}' | xargs); \
	if [ -z "$$IPHONE_ID" ]; then \
		echo "No iPhone found. Available devices:"; \
		flutter devices; \
		exit 1; \
	fi; \
	flutter run --release -d "$$IPHONE_ID" $(DART_DEFINES)

clear:
	flutter clean

apk: clear
	@if [ -z "$(API_BASE_URL)" ]; then \
		echo "Error: API_BASE_URL environment variable is not set"; \
		exit 1; \
	fi
	flutter build apk --release $(DART_DEFINES)
