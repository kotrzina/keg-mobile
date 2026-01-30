.PHONY: simulator run release apk clear

simulator:
	open -a Simulator

run:
	@IPHONE_ID=$$(flutter devices 2>/dev/null | grep -i iphone | head -1 | awk -F'•' '{print $$2}' | xargs); \
	if [ -z "$$IPHONE_ID" ]; then \
		echo "No iPhone found. Available devices:"; \
		flutter devices; \
		exit 1; \
	fi; \
	flutter run -d "$$IPHONE_ID"

release:
	@IPHONE_ID=$$(flutter devices 2>/dev/null | grep -i iphone | head -1 | awk -F'•' '{print $$2}' | xargs); \
	if [ -z "$$IPHONE_ID" ]; then \
		echo "No iPhone found. Available devices:"; \
		flutter devices; \
		exit 1; \
	fi; \
	flutter run --release -d "$$IPHONE_ID"

clear:
	flutter clean

apk: clear
	flutter build apk --release
