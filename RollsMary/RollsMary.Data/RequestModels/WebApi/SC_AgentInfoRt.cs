using System.Runtime.Serialization;
// 1.1   Agent Profile 戶口概況
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SC_AgentInfoRt {
        [DataMember]
        public string AgentCodeIn { get; set; }
        [DataMember]
        public string AgentCode { get; set; }
        [DataMember]
        public string Type { get; set; }
    }

}
