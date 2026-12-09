pub fn dispatch_zendro_order(order: &str, user_name: &str) -> String {
    let trimmed = order.trim();
    let lower = trimmed.to_lowercase();
    let who = if user_name.trim().is_empty() {
        "Hassan Ansari"
    } else {
        user_name.trim()
    };

    if lower.is_empty() {
        return format!("IDLE|{}", who);
    }
    if lower.contains("hello zendro") || lower.contains("hi zendro") || lower.contains("hey zendro") {
        return format!("WAKE|{}", who);
    }
    if lower.contains("call") {
        return format!("ACTION_CALL|{}", trimmed);
    }
    if lower.contains("camera") || lower.contains("pic") || lower.contains("photo") || lower.contains("video") || lower.contains("gallery") {
        return format!("ACTION_MEDIA|{}", trimmed);
    }
    if lower.contains("youtube") {
        return format!("ACTION_YOUTUBE|{}", trimmed);
    }
    if lower.contains("play store") || lower.contains("playstore") {
        return format!("ACTION_PLAYSTORE|{}", trimmed);
    }
    if lower.contains("whatsapp") {
        return format!("ACTION_WHATSAPP|{}", trimmed);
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
    if lower.contains("google") || lower.contains("chrome") || lower.contains("email") || lower.contains("gmail") || lower.contains("microsoft") {
        return format!("ACTION_WORKSPACE|{}", trimmed);
    }
    if lower.contains("fesco") || lower.contains("bill") || lower.contains("hisab") || lower.contains("payment") {
        return format!("ACTION_FINANCE_FESCO|{}", trimmed);
    }
    format!("KNOWLEDGE_AND_TASK|{}", trimmed)
}
