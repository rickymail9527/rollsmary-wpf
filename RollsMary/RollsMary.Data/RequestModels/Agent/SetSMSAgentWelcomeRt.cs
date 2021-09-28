using RollsMary.Data.DataContext.AgentContext;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class SetSMSAgentWelcomeRt : SetSMSBaseRt {

        [DataMember]
        public GetAgent_ByKeyResult pAgent { get; set; }
    }
}