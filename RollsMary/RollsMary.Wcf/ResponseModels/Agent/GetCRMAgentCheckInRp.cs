using System.Runtime.Serialization;
using RollsMary.Data.DataContext.AgentContext;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetCRMAgentCheckInRp : BaseRp {
        [DataMember]
        public GetCRMAgentCheckInResult wResult { get; set; }
    }
}