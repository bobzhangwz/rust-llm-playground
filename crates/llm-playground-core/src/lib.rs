//! Core library for the llm-playground workspace.
//!
//! Domain logic lives here so it can be reused by the CLI and any future
//! crates (servers, workers, examples) without depending on a binary.

/// Returns a friendly greeting for `name`.
#[must_use]
pub fn greet(name: &str) -> String {
    format!("Hello, {name}!")
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn greet_contains_the_name() {
        let message = greet("world");
        assert!(message.contains("world"));
        assert_eq!(message, "Hello, world!");
    }
}
