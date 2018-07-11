using RollsMary.Data.DataContext.AgentContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentContactSituationByAgentRp : BaseRp {

        [DataMember]
        public GetAgentContactSituationByAgentResult wLst { get; set; }
    }
}