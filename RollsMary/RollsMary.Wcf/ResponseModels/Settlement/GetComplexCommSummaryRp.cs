using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetComplexCommSummaryRp : BaseListRp {
        [DataMember]
        public List<GetComplexCommSummaryResult> wLst { get; set; }
    }
}