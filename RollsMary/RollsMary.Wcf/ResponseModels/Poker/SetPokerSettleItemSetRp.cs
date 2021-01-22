using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class SetPokerSettleItemSetRp : BaseListRp {
        [DataMember]
        public List<SetPokerSettleItemSetResult> wLst { get; set; }
    }
}