.PHONY: build run-agent run-mcp test clean

# Build both services
build:
	go build -o bin/agent ./cmd/agent
	go build -o bin/mcp ./cmd/mcp

# Run the Feishu Agent server
run-agent:
	go run ./cmd/agent

# Run the MCP Tool server  
run-mcp:
	go run ./cmd/mcp

# Run both services concurrently
run-all:
	go run ./cmd/mcp & go run ./cmd/agent

# Download dependencies
deps:
	go mod download
	go mod tidy

# Test the application
test:
	go test ./...

# Clean build artifacts
clean:
	rm -rf bin/ 