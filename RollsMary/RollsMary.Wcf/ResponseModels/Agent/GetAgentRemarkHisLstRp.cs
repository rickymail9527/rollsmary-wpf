using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.AgentContext;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentRemarkHisLstRp: BaseListRp
    {
        [DataMember]
        public List<GetAgentRemarkHisResult> mLst { get; set; }
    }
}