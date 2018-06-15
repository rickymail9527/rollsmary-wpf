using System.Runtime.Serialization;
// 1.12   Get Agent Commission (戶口個人佣金)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_AgentCommissionRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string yearmth { get; set; }
    }

}
