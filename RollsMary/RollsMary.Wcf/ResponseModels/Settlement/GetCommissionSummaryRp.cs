using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetCommissionSummaryRp : BaseListRp {
        [DataMember]
        public List<GetCommissionSummaryResult> wLst { get; set; }
    }
}