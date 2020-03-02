using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerTranCentreResponse_ByRowIDRp : BaseListRp {
        [DataMember]
        public List<GetPokerTranCentreResponse_ByRowIDResult> wLst { get; set; }
    }
}