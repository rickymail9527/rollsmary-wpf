using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerTranCentreRequestByRowIDRp : BaseListRp {
        [DataMember]
        public List<GetPokerTranCentreRequestByRowIDResult> wLst { get; set; }
    }
}