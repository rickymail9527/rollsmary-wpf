using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetMDWinLossMthDtl_MDDRp : BaseListRp {

        [DataMember]
        public List<GetMDWinLossMthDtl_MDDResult> wLst { get; set; }
    }
}