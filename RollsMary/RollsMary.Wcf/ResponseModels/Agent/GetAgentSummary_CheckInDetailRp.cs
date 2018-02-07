using RollsMary.Data.DataContext.AgentContext;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentSummary_CheckInDetailRp : BaseRp {
        [DataMember]
        public GetAgentSummary_CheckInDetailResult wLst { get; set; }
    }
}