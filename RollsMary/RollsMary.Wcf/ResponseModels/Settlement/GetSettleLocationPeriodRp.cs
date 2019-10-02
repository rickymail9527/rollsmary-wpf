using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetSettleLocationPeriodRp : BaseListRp {
        [DataMember]
        public List<GetSettleLocationPeriodResult> wLst { get; set; }
    }
}