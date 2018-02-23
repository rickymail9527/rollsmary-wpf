using System;
using System.Runtime.Serialization;
// 6.5   Get Rolling Detail Report (報表- 轉碼細數表)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_ReportRollingDetailRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public int company_no { get; set; }
        [DataMember]
        public string period { get; set; }
        [DataMember]
        public string language { get; set; }
        [DataMember]
        public string currency_code { get; set; }
       
        public SUN_ReportRollingDetailRt() {
            this.company_no = 0;
        }
    }
}