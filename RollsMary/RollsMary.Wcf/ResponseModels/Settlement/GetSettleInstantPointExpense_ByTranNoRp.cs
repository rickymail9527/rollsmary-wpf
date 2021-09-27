using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetSettleInstantPointExpense_ByTranNoRp : BaseListRp {
        [DataMember]
        public List<GetSettleInstantPointExpense_ByTranNoResult> wLst { get; set; }
    }
}