using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerTranAgentLstForPlaceV2Rp : BaseListRp {
        [DataMember]
        public List<GetPokerTranAgentLstForPlaceV2Result> wLst { get; set; }
    }
}
