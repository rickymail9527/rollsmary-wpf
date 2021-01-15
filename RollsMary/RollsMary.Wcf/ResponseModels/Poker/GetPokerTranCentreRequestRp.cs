using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerTranCentreRequestRp : BaseListRp {
        [DataMember]
        public List<GetPokerTranCentreRequestResult> wLst { get; set; }
    }
}