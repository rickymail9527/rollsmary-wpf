namespace CRM.Marketing.MarketingService {
    partial class GetCorpEventLstResult {
        public decimal wAttendedPercent {
            get {
                if (wGuestInvited == 0) {
                    return 0;
                } else {
                    return (wGuestAttend / (decimal)wGuestInvited) * 100;
                }
            }

        }
    }
}
