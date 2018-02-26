using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetCustWinLossTranListRp : BaseListRp {

        [DataMember]
        public List<GetCustWinLossTranListResult> wLst { get; set; }
    }
}