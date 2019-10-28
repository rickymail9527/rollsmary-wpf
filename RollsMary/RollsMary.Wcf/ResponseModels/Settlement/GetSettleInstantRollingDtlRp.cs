using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetSettleInstantRollingDtlRp : BaseListRp {
        [DataMember]
        public List<GetSettleInstantRollingDtlResult> wLst { get; set; }
    }
}