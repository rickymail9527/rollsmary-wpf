using System;
using System.Runtime.Serialization;
// 6.4   Get Rolling Summary Report (報表- 轉碼總數表)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_ReportRollingSummaryRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string company_no { get; set; }
        [DataMember]
        public string include_under { get; set; }
        [DataMember]
        public string period { get; set; }
        [DataMember]
        public string language { get; set; }

        [DataMember]
        public string currency_code { get; set; }
        
        public SUN_ReportRollingSummaryRt() {
            this.company_no = "0";
        }
    }
}