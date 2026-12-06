pub fn route_zendro_command(raw_cmd: &str) -> String {
    let cmd = raw_cmd.trim().to_lowercase();
    if cmd.is_empty() {
        return "IDLE".to_string();
    }
    if cmd.contains("hello zendro") || cmd.contains("hi zendro") {
        return "WAKE_HELLO_ZENDRO".to_string();
    }
    if cmd.contains("fesco") || cmd.contains("bill") {
        return "ACTION_FESCO_BILL".to_string();
    }
    if cmd.contains("call") {
        return "ACTION_CALL".to_string();
    }
    if cmd.contains("camera") || cmd.contains("pic") || cmd.contains("photo") {
        return "ACTION_CAMERA".to_string();
    }
    if cmd.contains("youtube") {
        return "ACTION_OPEN_YOUTUBE".to_string();
    }
    if cmd.contains("play store") || cmd.contains("playstore") {
        return "ACTION_OPEN_PLAYSTORE".to_string();
    }
    if cmd.contains("whatsapp") {
        return "ACTION_OPEN_WHATSAPP".to_string();
    }
    if cmd.contains("tiktok") {
        return "ACTION_OPEN_TIKTOK".to_string();
    }
    format!("ASK_AI:{}", raw_cmd.trim())
}
