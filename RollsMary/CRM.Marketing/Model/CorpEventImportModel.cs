using CRM.Marketing.MarketingService;

namespace CRM.Marketing.Model {
    public class CorpEventImportModel {
        public string wAgentCode { get; set; }
        public string wCustomerName { get; set; }
        public int wGuestInvited { get; set; }
        public int wCfmGuestAttend { get; set; }
        public string wAgentCodeIn { get; set; }
        public string wAgentCode_Display { get; set; }
        public string wCName { get; set; }
        public GetCorpEventGuestLstResult GetCorpEventGuestLst { get; set; }
    }
}
