use super::RequestProcessor;
use proxy_wasm::traits::HttpContext;
use proxy_wasm::types::Action;

pub struct ValidationProcessor;

impl RequestProcessor for ValidationProcessor {
    fn process(&self, context: &mut dyn HttpContext) -> Action {
        let path = context.get_http_request_header(":path").unwrap_or_default();
        if !path.starts_with("/api/secure") {
            return Action::Continue;
        }

        let method = context.get_http_request_header(":method").unwrap_or_default();
        if method == "POST" || method == "PUT" {
            // In a real WASM filter, we often wait for on_http_request_body
            // But we can also check if body is already available or just signal we need it.
            // For the sake of this architectural demonstration:
            if let Some(body_bytes) = context.get_http_request_body(0, 4096) {
                let body_str = String::from_utf8_lossy(&body_bytes);
                if !body_str.contains("\"user\"") || !body_str.contains("\"action\"") {
                    context.send_http_response(400, vec![], Some(b"Bad Request: Invalid JSON structure"));
                    return Action::Pause;
                }
            }
        }

        Action::Continue
    }
}
