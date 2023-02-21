using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerBetLimitSetByRowIDRp : BaseListRp {
        [DataMember]
        public List<GetPokerBetLimitSetByRowIDResult> wLst { get; set; }
    }
}
