using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {
    [DataContract]
    public class GetAgentOverdueMarkerSummaryByAgentCodeInRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
