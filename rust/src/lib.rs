pub struct SaasTaskRequest {
    pub org_id: String,
    pub module: String,
    pub prompt: String,
}

pub fn build_b2b_payload(org_id: &str, module: &str, prompt: &str) -> Result<String, String> {
    let clean_org = org_id.trim();
    let clean_module = module.trim();
    let clean_prompt = prompt.trim();

    if clean_org.is_empty() {
        return Err("Organization / Workspace ID required hai.".to_string());
    }
    if clean_prompt.is_empty() {
        return Err("Prompt ya task input khali nahi ho sakta.".to_string());
    }

    let safe_prompt = clean_prompt.replace('"', "'");
    Ok(format!(
        "{{\"org_id\":\"{}\",\"module\":\"{}\",\"task\":\"{}\",\"engine\":\"rust-core-v1\"}}",
        clean_org, clean_module, safe_prompt
    ))
}
