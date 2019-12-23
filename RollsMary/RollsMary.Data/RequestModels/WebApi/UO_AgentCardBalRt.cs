using System.Runtime.Serialization;
// 1.1   Get Agent Summary (戶口概況)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class UO_AgentCardBalRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string yearmth { get; set; }
    }

}
