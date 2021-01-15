using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetSettleInstantPointExpenseRp : BaseListRp {
        [DataMember]
        public List<GetSettleInstantPointExpenseResult> wLst { get; set; }
    }
}