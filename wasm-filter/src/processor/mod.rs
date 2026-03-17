use proxy_wasm::types::Action;

pub trait RequestProcessor {
    fn process(&self, context: &mut dyn proxy_wasm::traits::HttpContext) -> Action;
}

pub mod tracing;
pub mod auth;
pub mod validation;
pub mod routing;
