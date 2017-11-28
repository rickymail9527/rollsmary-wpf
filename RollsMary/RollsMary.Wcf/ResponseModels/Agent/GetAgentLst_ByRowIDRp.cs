using System.Runtime.Serialization;
using RollsMary.Data.DataContext.AgentContext;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentLst_ByRowIDRp : BaseRp
    {
        [DataMember]
        public GetAgentLst_ByRowIDResult wLst { get; set; }
    }
}