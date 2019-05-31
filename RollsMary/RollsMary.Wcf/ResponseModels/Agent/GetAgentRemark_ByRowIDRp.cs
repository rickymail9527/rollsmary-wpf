using System.Runtime.Serialization;
using RollsMary.Data.DataContext.AgentContext;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentRemark_ByRowIDRp : BaseRp
    {
        [DataMember]
        public GetAgentRemarkHis_ByRowIDResult wLst { get; set; }
    }
}