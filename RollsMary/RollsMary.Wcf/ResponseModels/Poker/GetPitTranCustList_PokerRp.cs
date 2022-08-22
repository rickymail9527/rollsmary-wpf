using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPitTranCustList_PokerRp : BaseListRp {
        [DataMember]
        public List<GetPitTranCustList_PokerResult> wLst { get; set; }
    }
}
