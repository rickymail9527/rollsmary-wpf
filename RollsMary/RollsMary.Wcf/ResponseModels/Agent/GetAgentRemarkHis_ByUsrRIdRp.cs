using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.AgentContext;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentRemarkHis_ByUsrRIDRp : BaseListRp
    {
        [DataMember]
        public List<GetAgentRemarkHis_ByUsrRIDResult> mLst { get; set; }
    }
}