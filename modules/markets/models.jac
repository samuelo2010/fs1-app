node Market {
    has market_id: str;
    has market_name: str;

    has market_type: str = "county";  # county | private | community
    has market_status: str = "active";

    has latitude: float = 0.0;
    has longitude: float = 0.0;
}