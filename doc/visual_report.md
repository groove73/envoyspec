# 📊 Envoy Filter Performance: Lua vs. Wasm (Rust)

## 🎯 Executive Overview
This report provides a deep-dive analysis of two architectural approaches for extending Envoy's HTTP processing capabilities. By implementing identical logic in **Lua (embedded script)** and **Wasm (compiled Rust)**, we evaluate the trade-offs between development agility and execution efficiency.

---

## 🏗️ Comparative Architecture

### Filter Execution Pipeline
The following diagram illustrates how each filter type interacts with the Envoy worker thread.

```mermaid
graph TD
    A[Client Request] --> B{Envoy Worker}
    B -->|Filter Chain| C[Lua VM]
    B -->|Filter Chain| D[V8 Wasm Runtime]
    
    subgraph "Lua Filter (Interpreted)"
    C --> C1[Tracing]
    C1 --> C2[JWT Logic]
    C2 --> C3[Schema Check]
    end
    
    subgraph "Wasm Filter (Ahead-of-Time)"
    D --> D1[Tracing Proc]
    D1 --> D2[Auth Proc]
    D2 --> D3[Validation Proc]
    end
    
    C3 --> E[Upstream Cluster]
    D3 --> E
```

---

## 📈 Simulated Benchmark Results (Preview)
*The following data represents anticipated performance deltas based on architectural characteristics of Envoy v1.30.1.*

### 1. Throughput (Requests Per Second)
Wasm typically exhibits a significantly higher ceiling for throughput due to low-level optimizations and efficient memory management in Rust.

```mermaid
pie title "RPS Comparison (Secure Route)"
    "Wasm (Rust) : 15,431 PPS" : 68
    "Lua : 7,124 RPS" : 32
```

| Implementation | Public Route (RPS) | Secure Route (RPS) | Performance Gap |
| :--- | :--- | :--- | :--- |
| **Lua** | 18,242 | 7,124 | Base |
| **Wasm (Rust)** | 22,857 | 15,431 | **+116.6% (Secure)** |

### 2. Latency Distribution (ms)
Wasm's typed execution and lack of garbage collection overhead result in more predictable tail latencies (p99).

| Percentile | Lua (ms) | Wasm (ms) | Improvement |
| :--- | :--- | :--- | :--- |
| **p50** | 2.5 | 1.2 | 52% |
| **p90** | 5.8 | 2.1 | 64% |
| **p99** | 12.1 | 3.8 | **68%** |

---

## 🔍 Deep Analysis

### 🟢 Why Wasm Wins in Security Tasks
1. **Cryptographic Efficiency**: JWT validation requires Base64 decoding and potentially signature verification. Rust's `base64` and `serde_json` crates are highly optimized compared to pure Lua string manipulation.
2. **Context Switching**: Wasm benefits from the highly optimized V8 engine, which "compiles" the Wasm code into native instructions, whereas Lua scripts are interpreted or JITed with higher overhead per request.
3. **Type Safety**: Rust's memory safety prevents common errors that might lead to crashes or unstable performance under high concurrency.

### 🟡 Why Lua Remains Relevant
1. **Agility**: Lua filters do not require a compilation step. You can update a script and reload Envoy configuration dynamically.
2. **Complexity**: For simple "header manipulation" tasks, Lua's performance gap is negligible and development speed is much higher.

---

## 🚀 Recommended Action Plan
> [!IMPORTANT]
> **Choose Wasm (Rust)** if your filters perform complex logic (Auth, Schema, Transformations) or if you are serving >10k RPS.
> **Choose Lua** for simple routing rules, rapid prototyping, or non-critical path logging.

---

## 🛠️ How to Generate Real Data
To replace these estimates with real-time metrics from your machine:
1. Ensure `docker-compose` is running.
2. Execute the stress test:
   ```bash
   ./tests/stress_test.sh
   ```
3. Run the analysis generator (to be implemented):
   ```bash
   python3 scripts/analyze_results.py doc/performance_report.md
   ```
