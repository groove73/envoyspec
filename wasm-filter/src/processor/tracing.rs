use super::RequestProcessor;
use proxy_wasm::traits::HttpContext;
use proxy_wasm::types::Action;
use chrono::Utc;

pub struct TracingProcessor;

impl RequestProcessor for TracingProcessor {
    fn process(&self, context: &mut dyn HttpContext) -> Action {
        let timestamp = Utc::now().timestamp_nanos_opt().unwrap_or(0);
        let xtid = format!("{}-{}", timestamp, rand_suffix());
        context.add_http_request_header("x-trace-id", &xtid);
        Action::Continue
    }
}

fn rand_suffix() -> u32 {
    // Basic pseudo-random for benchmark purposes
    // In real app, use a proper RNG if available in wasm-env
    (Utc::now().timestamp_subsec_micros() % 9000) + 1000
}
