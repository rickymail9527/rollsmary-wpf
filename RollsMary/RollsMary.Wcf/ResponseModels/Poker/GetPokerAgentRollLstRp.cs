using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerAgentRollLstRp : BaseListRp {
        [DataMember]
        public List<GetPokerAgentRollLstResult> wResult { get; set; }
    }
}
