using System.Runtime.Serialization;
//1.4   Get Agent Card Balance(戶口結餘)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_AgentCardBalRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string yearmth { get; set; }
    }

}
