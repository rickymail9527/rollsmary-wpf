using System.Runtime.Serialization;
// 2.5   Get Agent Dashboard Top5 Marker (戶口簡報-五大下線貸款)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_AgentMarkerRankRt {
        [DataMember]
        public string period { get; set; }
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public int recordNo { get; set; }
    }

}
