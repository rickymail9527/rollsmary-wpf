using System.Runtime.Serialization;
using RollsMary.Data.DataContext.AgentContext;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentAnyTranRp : BaseRp {
        [DataMember]
        public GetAgentAnyTranResult wResult { get; set; }
    }
}