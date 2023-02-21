using System.Runtime.Serialization;
// 1.14   Get Agent Marker In HKD (戶口總貸款-折算成HKD)
namespace RollsMary.Data.RequestModels.WebApi {
    public class SUN_GetAgentMarkerInHKDRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string yearmth { get; set; }
    }
}
