# Audit history API

import from .models { MarketWardAudit }

walker:pub list_market_ward_audits {
    has market_id: str;

    can list_all with Root entry;
}

