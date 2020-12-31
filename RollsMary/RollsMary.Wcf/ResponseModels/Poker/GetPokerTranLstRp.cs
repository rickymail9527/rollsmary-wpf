using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerTranLstRp : BaseListRp {
        [DataMember]
        public List<GetPokerTranLstResult> wLst { get; set; }
    }
}