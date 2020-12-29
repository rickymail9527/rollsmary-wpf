using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerNewsRp : BaseListRp {
        [DataMember]
        public List<GetPokerNewsResult> wLst { get; set; }
    }
}
