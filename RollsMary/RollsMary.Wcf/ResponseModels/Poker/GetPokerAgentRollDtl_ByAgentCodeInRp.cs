using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerAgentRollDtl_ByAgentCodeInRp : BaseListRp {
        [DataMember]
        public List<GetPokerAgentRollDtl_ByAgentCodeInResult> wResult { get; set; }
    }
}
