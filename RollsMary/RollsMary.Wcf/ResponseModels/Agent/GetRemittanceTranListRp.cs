using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    public class GetRemittanceTranListRp : BaseListRp {
        [DataMember]
        public List<GetRemittanceTranListResult> wLst { get; set; }
    }
}