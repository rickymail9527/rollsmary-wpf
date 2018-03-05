using System;
using System.Runtime.Serialization;
// 4.3  Get Agent Credit Interest Calc  (貸款批額-計算利息小工具)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_AgentInterestCalcRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public DateTime? credit_date { get; set; }
        [DataMember]
        public DateTime? return_date { get; set; }
        [DataMember]
        public string currency_code { get; set; }
        [DataMember]
        public decimal credit_amount { get; set; }

        public SUN_AgentInterestCalcRt() {
            this.credit_date = DateTime.MinValue;
            this.return_date = DateTime.MinValue;
        }
    }

}
