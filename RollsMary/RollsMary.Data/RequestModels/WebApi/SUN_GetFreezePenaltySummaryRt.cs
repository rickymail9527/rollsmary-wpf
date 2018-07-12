using System;
using System.Runtime.Serialization;
// 4.4   Get Agent Penalty Detail (貸款批額--罰息明細)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_GetFreezePenaltySummaryRt {
        [DataMember]
        public string agent_code { get; set; }
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string show_type { get; set; }
        [DataMember]
        public string agent_name { get; set; }
        [DataMember]
        public string reference_no { get; set; }
        [DataMember]
        public string currency_code { get; set; }
        [DataMember]
        public decimal freeze_amount { get; set; }
        [DataMember]
        public decimal penalty_freeze_amount { get; set; }
    }
}
