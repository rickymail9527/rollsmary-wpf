using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerSettleItemSetRp : BaseListRp {
        [DataMember]
        public List<GetPokerSettleItemSetResult> wLst { get; set; }
    }
}