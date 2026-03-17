use proxy_wasm::traits::*;
use proxy_wasm::types::*;

mod processor;
use processor::RequestProcessor;
use processor::tracing::TracingProcessor;
use processor::auth::AuthProcessor;
use processor::validation::ValidationProcessor;
use processor::routing::RoutingProcessor;

proxy_wasm::main! {{
    proxy_wasm::set_log_level(LogLevel::Trace);
    proxy_wasm::set_http_context(|context_id, _| -> Box<dyn HttpContext> {
        Box::new(WasmFilter {
            context_id,
            processors: vec![
                Box::new(TracingProcessor),
                Box::new(AuthProcessor),
                Box::new(ValidationProcessor),
                Box::new(RoutingProcessor),
            ],
        })
    });
}}

struct WasmFilter {
    context_id: u32,
    processors: Vec<Box<dyn RequestProcessor>>,
}

impl Context for WasmFilter {}

impl HttpContext for WasmFilter {
    fn on_http_request_headers(&mut self, _num_headers: usize, _end_of_stream: bool) -> Action {
        for processor in &self.processors {
            match processor.process(self) {
                Action::Continue => continue,
                Action::Pause => return Action::Pause,
            }
        }
        Action::Continue
    }

    fn on_http_request_body(&mut self, _body_size: usize, _end_of_stream: bool) -> Action {
        // Redundant for this logic if handled in headers with get_body, 
        // but often used here to re-evaluate headers or pass state.
        Action::Continue
    }
}
