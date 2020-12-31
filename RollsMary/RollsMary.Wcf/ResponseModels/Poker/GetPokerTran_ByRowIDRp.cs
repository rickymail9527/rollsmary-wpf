using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerTran_ByRowIDRp : BaseListRp {
        [DataMember]
        public List<GetPokerTran_ByRowIDResult> wLst { get; set; }
    }
}