using System.Runtime.Serialization;
// 	1.6   Get Agent Saving Detail
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_AgentSavingDetailRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string currency_code { get; set; }
        [DataMember]
        public string yearmth { get; set; }

    }

}
