# Retrieve Market-to-Ward audit history
# Newest records appear first

impl list_market_ward_audits.list_all {
    

    # Step 1: Retrieve audit nodes
    audits = [root -->][?:MarketWardAudit];

    # Step 2: Prepare an empty list
    matching_audits: list[MarketWardAudit] = [];

    # Step 3: Filter by Market ID
    for audit in audits {

        if audit.market_id == self.market_id {
            matching_audits.append(audit);
        }
    }

    # Step 4: Sort by timestamp, newest first
    matching_audits.sort(
        key=lambda (audit:MarketWardAudit){audit.timestamp;}, 
        reverse=True
    );

    # Step 5: Report sorted history
    report {
        "message": "Market Ward audit history retrieved",
        "market_id": self.market_id,
        "total_records": len(matching_audits),
        "audits": matching_audits
    };
}