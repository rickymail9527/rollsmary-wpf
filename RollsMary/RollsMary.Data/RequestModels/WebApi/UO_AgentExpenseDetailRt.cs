using System.Runtime.Serialization;
// 	1.5   Get Agent Saving Detail
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class UO_AgentExpenseDetailRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string currency_code { get; set; }
        [DataMember]
        public string yearmth { get; set; }
    }
}
