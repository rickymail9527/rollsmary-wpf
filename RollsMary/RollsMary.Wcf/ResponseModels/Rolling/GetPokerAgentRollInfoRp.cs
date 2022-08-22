using RollsMary.Data.DataContext.SUNERP.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    [DataContract]
    public class GetPokerAgentRollInfoRp : BaseListRp {
        [DataMember]
        public List<GetPokerAgentRollInfoResult> wLst { get; set; }
    }
}
