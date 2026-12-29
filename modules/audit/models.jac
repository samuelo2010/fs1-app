# FSDMS Audit Models

node MarketWardAudit {

    # Required attributes
    has audit_id: str;
    has market_id: str;
    has previous_ward_id: str;
    has new_ward_id: str;
    has timestamp: str;
    has performed_by: str;
    has reason: str;

    # Attribute with default value
    has action: str = "market_reassignment";
}