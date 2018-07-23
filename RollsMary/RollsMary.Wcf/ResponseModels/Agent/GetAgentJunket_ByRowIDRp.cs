using System.Runtime.Serialization;
using RollsMary.Data.DataContext.AgentContext;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentJunket_ByRowIDRp : BaseRp {
        [DataMember]
        public GetAgentJunket_ByRowIDResult wResult { get; set; }
    }
}