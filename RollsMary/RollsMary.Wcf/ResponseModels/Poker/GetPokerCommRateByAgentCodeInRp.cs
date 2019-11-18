using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerCommRateByAgentCodeInRp : BaseListRp {
        [DataMember]
        public List<GetPokerCommRateByAgentCodeInResult> wLst { get; set; }
    }
}
