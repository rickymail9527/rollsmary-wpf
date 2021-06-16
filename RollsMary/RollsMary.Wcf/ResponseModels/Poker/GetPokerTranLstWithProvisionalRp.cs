using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerTranLstWithProvisionalRp : BaseListRp {
        [DataMember]
        public List<GetPokerTranLstWithProvisionalResult> wLst { get; set; }
    }
}
