using RollsMary.Data.DataContext.AgentContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class SetAgentRp : BaseRp {

        [DataMember]
        public GetAgent_ByKeyResult wResult { get; set; }
    }
}