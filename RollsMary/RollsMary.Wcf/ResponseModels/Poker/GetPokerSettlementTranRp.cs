using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerSettlementTranRp : BaseListRp {
        [DataMember]
        public List<GetPokerSettlementTranResult> wLst { get; set; }
    }
}