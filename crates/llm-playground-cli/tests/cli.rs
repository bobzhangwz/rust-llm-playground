use std::process::Command;

#[test]
fn binary_prints_greeting() {
    let output = Command::new(env!("CARGO_BIN_EXE_llm-playground-cli"))
        .output()
        .expect("the CLI binary should run");

    assert!(output.status.success(), "binary exited with failure");

    let stdout = String::from_utf8(output.stdout).expect("stdout should be UTF-8");
    assert!(
        stdout.contains("llm-playground"),
        "expected greeting in stdout, got: {stdout}"
    );
}
