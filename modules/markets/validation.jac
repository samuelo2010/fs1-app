# Market data validation

def validate_market(
    market_name: str,
    market_type: str,
    market_status: str,
    latitude: float,
    longitude: float
) -> str | None {

    # Validate market name
    if not market_name.strip() {
        return "Market name cannot be empty";
    }

    # Validate market type
    if market_type not in ["county", "private", "community"] {
        return "Invalid market type";
    }

    # Validate market status
    if market_status not in ["active", "inactive"] {
        return "Invalid market status";
    }

    # Validate latitude
    if not (-90 <= latitude <= 90) {
        return "Latitude must be between -90 and 90";
    }

    # Validate longitude
    if not (-180 <= longitude <= 180) {
        return "Longitude must be between -180 and 180";
    }

    # All validation checks passed
    return None;
}