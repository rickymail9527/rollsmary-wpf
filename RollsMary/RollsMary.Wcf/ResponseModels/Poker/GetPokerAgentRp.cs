using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerAgentRp : BaseListRp {
        [DataMember]
        public List<GetPokerAgentResult> wLst { get; set; }
    }
}
