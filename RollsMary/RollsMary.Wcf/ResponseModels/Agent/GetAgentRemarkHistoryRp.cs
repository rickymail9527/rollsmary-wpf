using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.AgentContext;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentRemarkHistoryRp : BaseListRp {

        [DataMember]
        public List<GetAgentRemarkHisForAgentSummayResult> mLst { get; set; }
    }
}