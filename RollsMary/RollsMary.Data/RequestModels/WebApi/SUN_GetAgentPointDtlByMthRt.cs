using System.Runtime.Serialization;
// 	1.8 Get Agent B/F Detail Summary (本月積分明細)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_AgentPointDtlByMthRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string currency_code { get; set; }
        [DataMember]
        public int points_type { get; set; }
        [DataMember]
        public string yearmth { get; set; }
    }
}
