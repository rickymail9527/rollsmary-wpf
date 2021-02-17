using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SUN.Models.RequestModels {
    [DataContract]
    public class SUN_GetAgentSpecDiffCommissionRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string yearmth { get; set; }
    }
}