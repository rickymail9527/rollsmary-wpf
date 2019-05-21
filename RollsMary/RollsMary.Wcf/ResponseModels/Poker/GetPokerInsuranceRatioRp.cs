using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerInsuranceRatioRp : BaseListRp {
        [DataMember]
        public List<GetPokerInsuranceRatioResult> wLst { get; set; }
    }
}