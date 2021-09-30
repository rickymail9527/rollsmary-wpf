using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetInterestRateRp : BaseListRp {
        [DataMember]
        public List<GetInterestRateResult> wLst { get; set; }
    }
}