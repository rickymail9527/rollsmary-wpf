using RollsMary.Data.DataContext.AgentContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentRoveCntByAgentCodeInRp : BaseRp {
        [DataMember]
        public int pCount { get; set; }
    }
}