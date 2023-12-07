using System.Runtime.Serialization;
// 4.2   Get Agent Marker Detail by Type (貸款批額-Marker明細)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_AgentMarkerDetailByTypeRt {
        [DataMember]
        public string show_type { get; set; }
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string currency_code { get; set; }

    }

}