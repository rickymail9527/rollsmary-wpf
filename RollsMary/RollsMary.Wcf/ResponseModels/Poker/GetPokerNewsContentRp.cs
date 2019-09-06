using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerNewsContentRp : BaseListRp {
        [DataMember]
        public List<GetPokerNewsContentResult> wLst { get; set; }
    }
}
