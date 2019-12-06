using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class CheckAgentIsCategoryInActiveWhiteListRp : BaseListRp {
        [DataMember]
        public List<CheckAgentIsCategoryInActiveWhiteListResult> wLst { get; set; }
    }
}