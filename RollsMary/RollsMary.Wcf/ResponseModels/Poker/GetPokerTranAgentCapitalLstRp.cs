

using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerTranAgentCapitalLstRp : BaseListRp {
        [DataMember]
        public List<GetPokerTranAgentCapitalLstResult> wLst { get; set; }
    }
}
