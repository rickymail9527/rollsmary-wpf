using System.Runtime.Serialization;
// 2.3   Get Agent Dashboard Top5 Active (戶口簡報-五大最活躍戶口)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_AgentActiveRankRt {
        [DataMember]
        public string period { get; set; }
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public int recordNo { get; set; }
    }

}
