pub fn parse_zendro_intent(command: &str, user_name: &str) -> String {
    let trimmed = command.trim();
    let lower = trimmed.to_lowercase();
    let name = if user_name.trim().is_empty() {
        "Hassan Ansari"
    } else {
        user_name.trim()
    };

    if lower.is_empty() {
        return format!("IDLE|{}", name);
    }
    if lower.contains("hello zendro") || lower.contains("hi zendro") || lower.contains("hey zendro") {
        return format!("WAKE_GREET|{}", name);
    }
    if lower.contains("call") {
        return format!("ACTION_CALL|{}", trimmed);
    }
    if lower.contains("whatsapp") {
        return format!("ACTION_WHATSAPP|{}", trimmed);
    }
    if lower.contains("youtube") {
        return format!("ACTION_YOUTUBE|{}", trimmed);
    }
    if lower.contains("play store") || lower.contains("playstore") {
        return format!("ACTION_PLAYSTORE|{}", trimmed);
    }
    if lower.contains("tiktok") {
        return format!("ACTION_TIKTOK|{}", trimmed);
    }
    if lower.contains("snapchat") {
        return format!("ACTION_SNAPCHAT|{}", trimmed);
    }
    if lower.contains("facebook") {
        return format!("ACTION_FACEBOOK|{}", trimmed);
    }
    if lower.contains("gallery") || lower.contains("pic") || lower.contains("photo") || lower.contains("camera") || lower.contains("video") {
        return format!("ACTION_MEDIA_CAMERA|{}", trimmed);
    }
    if lower.contains("fesco") || lower.contains("bill") || lower.contains("hisab") || lower.contains("payment") {
        return format!("ACTION_FINANCE_BILL|{}", trimmed);
    }
    if lower.contains("email") || lower.contains("gmail") || lower.contains("google") || lower.contains("chrome") || lower.contains("microsoft") {
        return format!("ACTION_WEB_WORKSPACE|{}", trimmed);
    }
    format!("UNIVERSAL_AI|{}", trimmed)
}
