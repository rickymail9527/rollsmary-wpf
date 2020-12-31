using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    public class GetAgentFollowDtl_SMS_WELCOME_LVL4TO9Rp : BaseListRp {
        [DataMember]
        public List<GetAgentFollowDtl_SMS_WELCOME_LVL4TO9Result> wLst { get; set; }
    }
}