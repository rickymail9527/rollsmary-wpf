using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class GetMDCashAgentInfoRp : BaseListRp {
        [DataMember]
        public List<GetMDCashAgentInfoResult> wLst { get; set; }
    }
}