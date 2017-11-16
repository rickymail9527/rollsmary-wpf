using RollsMary.Data.DataContext.AgentContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentCommentSituationByAgentRp : BaseRp {

        [DataMember]
        public GetAgentCommentSituationByAgentResult wLst { get; set; }
    }
}