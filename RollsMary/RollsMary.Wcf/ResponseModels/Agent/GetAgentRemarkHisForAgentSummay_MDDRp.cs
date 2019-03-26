using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentRemarkHisForAgentSummay_MDDRp : BaseListRp {
        [DataMember]
        public List<GetAgentRemarkHisForAgentSummay_MDDResult> mLst { get; set; }
    }
}