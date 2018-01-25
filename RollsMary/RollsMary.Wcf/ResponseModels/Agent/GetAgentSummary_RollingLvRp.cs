using RollsMary.Data.DataContext.AgentContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentSummary_RollingLvRp : BaseListRp {

        [DataMember]
        public GetAgentSummary_RollingLvResult wData { get; set; }
    }
}