using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerNewsGroupRp : BaseListRp {
        [DataMember]
        public List<GetPokerNewsGroupResult> wLst { get; set; }
    }
}
