using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerLevelRp : BaseListRp {
        [DataMember]
        public List<GetPokerLevelResult> wLst { get; set; }
    }
}
