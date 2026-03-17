# Envoy Filter Implementation Walkthrough

## Overview
This project implements the same business logic in two different ways to compare performance within Envoy.

## 1. Lua Implementation (`lua-filter/`)
The Lua filter uses the built-in `envoy.filters.http.lua` extension.

### key libraries
- `lib/auth.lua`: Implements JWT parsing without external dependencies for maximum portability.
- `lib/tracing.lua`: Simple but efficient trace ID injection.

### Configuration
Loaded via `envoy.lua.yaml` using `default_source_code` pointed to the volume-mounted script.

## 2. Wasm Implementation (`wasm-filter/`)
The Wasm filter is written in Rust using the `proxy-wasm` SDK.

### Architecture
We followed a **Trait-based OOP pattern** to ensure the logic reflects a production-ready extensible design:
- `RequestProcessor` trait: Defines the interface for each logic block.
- `WasmFilter`: The main context that iterates through a vector of processors on each request.

### Build Process
Targeting `wasm32-wasi` to ensure compatibility with Envoy's V8 runtime.

## 3. Parity Checklist
| Feature | Lua | Wasm | Status |
| :--- | :--- | :--- | :--- |
| **Tracing** | `os.time()` based | `Utc::now()` based | Matched |
| **JWT** | Manual Decode + Exp Check | `base64` + `serde_json` | Matched |
| **JSON Schema** | Structural Check | Key Existence Check | Matched |
| **Routing** | Header Injection | Header Injection | Matched |

## 4. Operational Setup
- **Docker Compose**: Maps ports `10000` (Lua) and `10001` (Wasm) for simultaneous benchmarking.
- **Stress Test**: Uses `hey` to simulate heavy traffic and capture the results into `doc/performance_report.md`.
