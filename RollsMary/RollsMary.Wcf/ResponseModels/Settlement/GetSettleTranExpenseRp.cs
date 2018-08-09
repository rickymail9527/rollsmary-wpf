using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetSettleTranExpenseRp : BaseListRp {
        [DataMember]
        public List<GetSettleTranExpenseResult> wLst { get; set; }
    }
}