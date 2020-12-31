using System;
using System.Runtime.Serialization;
// 4.4   Get Agent Penalty Detail (貸款批額--罰息明細)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_GetPenaltySummaryRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string currency_code { get; set; }
        [DataMember]
        public string show_type { get; set; }
    }
}
