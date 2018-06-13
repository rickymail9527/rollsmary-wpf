using System.Runtime.Serialization;
// 	1.11   Get Agent Point Summary (積分概況)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_AgentPointRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string yearmth { get; set; }
    }
}
