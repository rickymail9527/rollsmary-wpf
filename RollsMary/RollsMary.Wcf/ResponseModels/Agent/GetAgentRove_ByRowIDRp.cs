using RollsMary.Data.DataContext.AgentContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentRove_ByRowIDRp : BaseRp {

        [DataMember]
        public GetAgentRove_ByRowIDResult wLst { get; set; }
    }
}