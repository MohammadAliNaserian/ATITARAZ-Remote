// The protocol entry point accepts a single literal URL, never CLI options.
// Validate before extraction, updates, or forwarding to the Flutter runtime.
pub fn activation(args: &[String]) -> Result<Option<&str>, &'static str> {
    let Some(first) = args.first() else {
        return Ok(None);
    };
    let flagged = first == "--dian-url";
    if !flagged && !first.get(..5).is_some_and(|p| p.eq_ignore_ascii_case("dian:")) {
        return Ok(None);
    }
    let url = match args {
        [_, url] if flagged => url.as_str(),
        [url] if !flagged => url.as_str(),
        _ => return Err("Invalid DIAN activation arguments"),
    };
    if url == "dian://test/" {
        return Ok(Some(url));
    }
    if let Some(id) = url.strip_prefix("dian://connect/") {
        if (1..=16).contains(&id.len()) && id.bytes().all(|c| c.is_ascii_digit())
            && id.bytes().any(|c| c != b'0')
        {
            return Ok(Some(url));
        }
    }
    Err("Invalid DIAN link")
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn only_a_single_numeric_target_or_local_test() {
        let args = |url: &str| vec!["--dian-url".to_string(), url.to_string()];
        for url in ["dian://connect/123456789", "dian://test/"] {
            assert_eq!(activation(&args(url)), Ok(Some(url)));
        }
        for suffix in ["", "000", "۱۲۳", "12\n", "12/3", "12?password=x", "12#x",
                       "12@host", "12&calc", "%31", "12345678901234567", "12\""] {
            assert!(activation(&args(&format!("dian://connect/{suffix}"))).is_err());
        }
        let mut extra = args("dian://connect/123");
        extra.push("--install".into());
        assert!(activation(&extra).is_err());
        assert!(activation(&args("rustdesk://connect/12")).is_err());
        assert!(activation(&args("dian://config/123")).is_err());
        assert_eq!(activation(&["--connect".into(), "123".into()]), Ok(None));
    }
}
