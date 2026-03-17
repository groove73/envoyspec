# Envoy HTTP Filter Performance Specification

This specification defines the implementation and performance comparison of Envoy HTTP filters using Lua and Wasm (Rust).

**Goal**: Compare the efficiency, throughput, and resource utilization of Lua-based filters versus Rust-based Wasm filters for common API Gateway tasks.

**Notable Clients**: API Gateway infrastructure, DevOps teams evaluating filter technologies.

## Context
The project compares two filter implementations within an Envoy-based gateway:
- **Lua Filter**: A script-based filter for rapid development and flexibility.
- **Wasm Filter**: A Rust-compiled filter for high performance and type safety.

## Core Features
Both filter types must implement the following logic with exact feature parity:

### 1. Processing Logic
- **Tracing**: Generation and injection of a time-based trace ID (`xtid`).
- **Authentication**: JWT validation (Base64 payload decoding + expiration check).
- **Validation**: JSON Schema validation for request bodies.
- **Dynamic Routing**: Context-aware upstream cluster selection.

### 2. Architecture Constraints
- **Lua Organization**: Scripts must be modularized in the `lua-filter/` directory.
- **Rust Organization**: Wasm filter must follow a trait-based OOP architecture in `wasm-filter/src/processor/`.

## Performance Benchmarking

**Goal**: Generate reproducible metrics for automated comparison under simulated production load.

**Input**: 
- **Tool**: `hey` (load generator).
- **Concurrency**: 50 simultaneous connections.
- **Duration**: 30s per scenario.
- **Scenarios**:
  - `Public Route`: Tracing implementation only.
  - `Secure Route`: Tracing + Auth + Schema Validation.

**Output**: 
A `performance_report.md` specifying:
- **Throughput**: Requests Per Second (RPS).
- **Latency**: p50, p90, and p99 distributions.
- **Resource Usage**: Peak CPU (%) and Memory (MiB) utilization captured via `docker stats`.

## Rules
- **Environment**: Identical Envoy v1.30.1 containers orchestrated via `docker compose`.
- **Reproducibility**: All tests must be executed via the `tests/stress_test.sh` script.
- **Comparison**: Reports must include the relative performance delta (%) between Lua and Wasm.

## Deviations
- **Emulation**: Load generator should account for ARM64 (Apple Silicon) if applicable, noting any emulation overhead.
- **Payloads**: Secure route validation must use the `data_schema.json` and a standard JWT token.
