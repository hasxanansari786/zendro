pub fn plan_action(command: &str) -> String {
    let cmd = command.trim().to_lowercase();
    if cmd.is_empty() {
        return "EMPTY_COMMAND".to_string();
    }
    if cmd.contains("hello zendro") || cmd.contains("hi zendro") {
        return "WAKE:HELLO_ZENDRO".to_string();
    }
    if cmd.contains("fesco") || cmd.contains("bill") {
        return "ACTION:FESCO_BILL".to_string();
    }
    if cmd.contains("call") {
        return "ACTION:CALL".to_string();
    }
    if cmd.contains("camera") || cmd.contains("pic") || cmd.contains("photo") {
        return "ACTION:CAMERA".to_string();
    }
    if cmd.contains("youtube") {
        return "ACTION:OPEN_YOUTUBE".to_string();
    }
    if cmd.contains("play store") || cmd.contains("playstore") {
        return "ACTION:OPEN_PLAYSTORE".to_string();
    }
    if cmd.contains("whatsapp") {
        return "ACTION:OPEN_WHATSAPP".to_string();
    }
    if cmd.contains("tiktok") {
        return "ACTION:OPEN_TIKTOK".to_string();
    }
    format!("AI_QUERY:{}", command.trim())
}
