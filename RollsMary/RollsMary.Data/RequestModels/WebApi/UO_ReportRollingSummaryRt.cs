using System;
using System.Runtime.Serialization;
// 6.4   Get Rolling Summary Report (報表- 轉碼總數表)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class UO_ReportRollingSummaryRt {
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
        
        public UO_ReportRollingSummaryRt() {
            this.company_no = "0";
        }
    }
}