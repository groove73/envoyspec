use super::RequestProcessor;
use proxy_wasm::traits::HttpContext;
use proxy_wasm::types::Action;
use base64::{Engine as _, engine::general_purpose};
use serde_json::Value;
use chrono::Utc;

pub struct AuthProcessor;

impl RequestProcessor for AuthProcessor {
    fn process(&self, context: &mut dyn HttpContext) -> Action {
        let path = context.get_http_request_header(":path").unwrap_or_default();
        if !path.starts_with("/api/secure") {
            return Action::Continue;
        }

        let auth_header = match context.get_http_request_header("Authorization") {
            Some(h) => h,
            None => {
                context.send_http_response(401, vec![], Some(b"Unauthorized"));
                return Action::Pause;
            }
        };

        let token = auth_header.replace("Bearer ", "");
        let parts: Vec<&str> = token.split('.').collect();
        if parts.len() < 2 {
            context.send_http_response(403, vec![], Some(b"Forbidden: Invalid JWT format"));
            return Action::Pause;
        }

        let payload_raw = parts[1];
        let decoded = match general_purpose::URL_SAFE_NO_PAD.decode(payload_raw) {
            Ok(d) => d,
            Err(_) => {
                context.send_http_response(403, vec![], Some(b"Forbidden: Failed to decode payload"));
                return Action::Pause;
            }
        };

        let payload: Value = match serde_json::from_slice(&decoded) {
            Ok(v) => v,
            Err(_) => {
                context.send_http_response(403, vec![], Some(b"Forbidden: Invalid JSON payload"));
                return Action::Pause;
            }
        };

        if let Some(exp) = payload.get("exp").and_then(|v| v.as_i64()) {
            if exp < Utc::now().timestamp() {
                context.send_http_response(403, vec![], Some(b"Forbidden: Token expired"));
                return Action::Pause;
            }
        } else {
            context.send_http_response(403, vec![], Some(b"Forbidden: Missing exp claim"));
            return Action::Pause;
        }

        Action::Continue
    }
}
