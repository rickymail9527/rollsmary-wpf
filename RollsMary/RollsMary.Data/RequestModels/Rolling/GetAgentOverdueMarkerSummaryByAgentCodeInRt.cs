using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Rolling {
    [DataContract]
    public class GetAgentOverdueMarkerSummaryByAgentCodeInRt {
        [DataMember]
    public string pAgentCodeIn { get; set; }

}
}
