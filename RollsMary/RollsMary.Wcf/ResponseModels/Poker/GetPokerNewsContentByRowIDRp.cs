using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerNewsContentByRowIDRp : BaseListRp {
        [DataMember]
        public List<GetPokerNewsContentByRowIDResult> wLst { get; set; }
    }
}
