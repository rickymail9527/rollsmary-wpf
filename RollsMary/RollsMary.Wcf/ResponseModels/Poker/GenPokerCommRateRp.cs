using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GenPokerCommRateRp : BaseListRp {
        [DataMember]
        public List<GenPokerCommRateResult> wLst { get; set; }
    }
}
