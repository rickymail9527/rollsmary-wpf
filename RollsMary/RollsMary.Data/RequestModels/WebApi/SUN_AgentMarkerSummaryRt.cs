using System.Runtime.Serialization;
// 4.1   Get Agent Marker Summary (貸款批額)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_AgentMarkerSummaryRt {
        [DataMember]
        public string agent_codein { get; set; }
    }

}
