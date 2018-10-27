using System;
using System.Runtime.Serialization;
// 6.6   Get Expenses Report (報表-消費報表)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_ReportExpenseRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string company_no { get; set; }
        [DataMember]
        public DateTime? date_from { get; set; }
        [DataMember]
        public DateTime? date_to { get; set; }
        [DataMember]
        public string language { get; set; }
        
        public SUN_ReportExpenseRt() {
            this.date_from = DateTime.MinValue;
            this.date_to = DateTime.MinValue;
            this.company_no = "0";
        }
    }
}