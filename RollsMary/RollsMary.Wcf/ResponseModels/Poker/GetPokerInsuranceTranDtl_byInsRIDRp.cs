using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerInsuranceTranDtl_byInsRIDRp : BaseListRp {
        [DataMember]
        public List<GetPokerInsuranceTranDtl_byInsRIDResult> wLst { get; set; }
    }
}