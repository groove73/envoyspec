use super::RequestProcessor;
use proxy_wasm::traits::HttpContext;
use proxy_wasm::types::Action;

pub struct RoutingProcessor;

impl RequestProcessor for RoutingProcessor {
    fn process(&self, context: &mut dyn HttpContext) -> Action {
        let path = context.get_http_request_header(":path").unwrap_or_default();
        
        let cluster = if path.starts_with("/api/secure") {
            "secure_cluster"
        } else if path.starts_with("/api/public") {
            "public_cluster"
        } else {
            "default_cluster"
        };

        context.add_http_request_header("x-envoy-upstream-cluster", cluster);
        Action::Continue
    }
}
