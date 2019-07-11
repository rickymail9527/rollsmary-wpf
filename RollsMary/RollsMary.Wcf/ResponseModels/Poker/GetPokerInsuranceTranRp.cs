using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerInsuranceTranRp : BaseListRp {
        [DataMember]
        public List<GetPokerInsuranceTranResult> wLst { get; set; }
    }
}