.PHONY: init release start stop restart logs clean test

init:
	@if [ ! -f .env ]; then \
		./init.sh; \
	else \
		echo ".env already exists. Skipping."; \
	fi

start: init
	docker compose up -d
	@echo "PacketPilot Suite starting..."
	@echo "  License Server:  http://localhost:9000"
	@echo "  Analyze API:     http://localhost:8000"
	@echo "  Analyze UI:      http://localhost:3000"

stop:
	docker compose down

restart:
	docker compose restart

logs:
	docker compose logs -f

clean:
	docker compose down -v
	rm -rf data/

test:
	@echo "Testing license server..."
	@curl -s -X POST http://localhost:9000/licenses -H "Content-Type: application/json" -d '{"user":"Test","expiry":"2027-12-31","features":{}}' | grep -o '"key":"[^"]*"' || echo "License server not responding"
	@echo "Testing Analyze API..."
	@curl -s http://localhost:8000/health | grep -o '"status":"[^"]*"' || echo "Analyze API not responding"

release:
	@echo "Building release package..."
	rm -f packetpilot-suite.zip
	zip -r packetpilot-suite.zip docker-compose.yml Makefile init.sh init.bat release.bat README.md .env.example keys/ docs/
	@echo "Done: packetpilot-suite.zip"
