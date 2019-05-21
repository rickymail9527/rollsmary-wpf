using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerTranAgentLstRp : BaseListRp {
        [DataMember]
        public List<GetPokerTranAgentLstResult> wLst { get; set; }
    }
}