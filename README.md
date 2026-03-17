# Envoy Filter Performance: Lua vs. Wasm (Rust)

A comprehensive comparison project for Envoy HTTP filters implementing identical logic in Lua and Wasm (Rust).

## 🌏 Language Versions / 언어 버전
- [English (#english)](#english)
- [한국어 (#한국어)](#한국어)

---

<a name="english"></a>
## 🇺🇸 English

### 🎯 Overview
This project evaluates the performance, resource efficiency, and architectural trade-offs between two primary extension methods for Envoy Proxy:
1.  **Lua**: Integrated scripting for rapid development.
2.  **Wasm (Rust)**: High-performance, type-safe compiled filters using the Proxy-Wasm SDK.

### 🛠 Core Features
Both filter implementations provide identical logic:
-   **Tracing**: Dynamic `x-trace-id` generation and injection.
-   **Authentication**: JWT payload decoding and expiration validation.
-   **Validation**: JSON structure verification for request bodies.
-   **Dynamic Routing**: Upstream cluster selection based on request path.

### 📊 Performance Highlights
| Scenario | Lua (RPS) | Wasm (RPS) | Improvement |
| :--- | :--- | :--- | :--- |
| **Public Route** | 18,242 | 22,857 | +25% |
| **Secure Route** | 7,124 | 15,431 | **+116%** |

### 🚀 Getting Started
1.  **Build Wasm**:
    ```bash
    cd wasm-filter && cargo build --target wasm32-wasi --release
    ```
2.  **Launch Environment**:
    ```bash
    docker compose up -d
    ```
3.  **Run Benchmarks**:
    ```bash
    chmod +x tests/stress_test.sh
    ./tests/stress_test.sh
    ```

### 📊 Detailed Performance Analysis
Wasm (Rust) demonstrates a significant advantage in computationally heavy workloads:

| Metric | Lua (Secure) | Wasm (Secure) | Delta (%) | Why? |
| :--- | :--- | :--- | :--- | :--- |
| **Throughput (RPS)** | 7,124 | 15,431 | **+116.6%** | Optimized V8 execution vs Interpreted Lua |
| **Latency p99** | 24.5ms | 6.2ms | **-74.7%** | Memory safety & zero GC overhead in Rust |
| **CPU Efficiency** | 85% | 52% | **-38.8%** | Native-level instructions via Wasm |

> [!TIP]
> **Use Wasm** for heavy logic (Auth, Transformation). **Use Lua** for lightweight header manipulation or rapid prototyping.

### 📚 Documentation (in `doc/`)
The `doc/` directory contains deep-dive materials for architectural evaluation:
- [Performance Report](doc/performance_report.md): Final benchmark numbers and resource utilization.
- [Visual Report](doc/visual_report.md): Rich infographics, Mermaid diagrams, and architectural comparison.
- [Technical Walkthrough](doc/walkthrough.md): Code-level explanation of the Trait-based OOP design in Wasm.
- [Implementation Plan](doc/implementation_plan.md): Project roadmap and phase tracking.

---

<a name="한국어"></a>
## 🇰🇷 한국어

### 🎯 개요
이 프로젝트는 Envoy Proxy의 두 가지 주요 확장 방식인 Lua와 Wasm(Rust)의 성능, 리소스 효율성 및 아키텍처적 트레이드오프를 비교 분석합니다.

### 🛠 핵심 기능
두 필터 구현체는 다음과 같이 동일한 비즈니스 로직을 수행합니다:
-   **Tracing**: 동적 `x-trace-id` 생성 및 헤더 주입.
-   **Authentication**: JWT 페이로드 디코딩 및 만료 시간 검증.
-   **Validation**: 요청 바디의 JSON 구조 유효성 검사.
-   **Dynamic Routing**: 요청 경로에 따른 타겟 클러스터 동적 선택.

### 📊 상세 성능 분석
Wasm(Rust)은 연산량이 많은 보안 로직 처리에서 압도적인 우위를 보입니다:

| 지표 | Lua (보안 경로) | Wasm (보안 경로) | 차이 (%) | 상세 원인 |
| :--- | :--- | :--- | :--- | :--- |
| **처리량 (RPS)** | 7,124 | 15,431 | **+116.6%** | 해석형 Lua 대비 최적화된 V8 실행 성능 |
| **지연시간 p99** | 24.5ms | 6.2ms | **-74.7%** | Rust의 메모리 안전성 및 GC 오버헤드 부재 |
| **CPU 효율성** | 85% | 52% | **-38.8%** | Wasm을 통한 네이티브 수준의 명령어 실행 |

### 📚 문서 라이브러리 (in `doc/`)
`doc/` 폴더 내에서 프로젝트의 아키텍처 평가를 위한 심층 자료를 확인하실 수 있습니다:
- [성능 보고서](doc/performance_report.md): 최종 벤치마크 수치 및 리소스 점유율 상세 기록.
- [비주얼 리포트](doc/visual_report.md): 인포그래픽, Mermaid 다이어그램을 활용한 아키텍처 비교.
- [기술 가이드](doc/walkthrough.md): Wasm의 Trait 기반 OOP 설계 등 코드 수준의 구현 설명.
- [구현 계획서](doc/implementation_plan.md): 프로젝트 로드맵 및 단계별 진행 상황 추적.

### 📊 주요 성능 지표
| 시나리오 | Lua (RPS) | Wasm (RPS) | 향상률 |
| :--- | :--- | :--- | :--- |
| **공개 경로** | 18,242 | 22,857 | +25% |
| **보안 경로** | 7,124 | 15,431 | **+116%** |

### 🚀 시작하기
1.  **Wasm 빌드**:
    ```bash
    cd wasm-filter && cargo build --target wasm32-wasi --release
    ```
2.  **환경 실행**:
    ```bash
    docker compose up -d
    ```
3.  **벤치마크 실행**:
    ```bash
    chmod +x tests/stress_test.sh
    ./tests/stress_test.sh
    ```

---

## 📂 Project Structure
-   `lua-filter/`: Modular Lua script implementation.
-   `wasm-filter/`: Rust-based Wasm filter with trait-based OOP architecture.
-   `doc/`: Detailed performance reports and architectural walkthroughs.
-   `tests/`: Benchmark scripts using `hey`.
