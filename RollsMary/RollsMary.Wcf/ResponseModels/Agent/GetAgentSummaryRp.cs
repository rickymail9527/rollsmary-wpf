using RollsMary.Data.DataContext.AgentContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentSummaryRp : BaseListRp {

        [DataMember]
        public GetAgentSummaryResult wData { get; set; }
    }
}