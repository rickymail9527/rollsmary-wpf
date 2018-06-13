using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetSettleInstantPrintOutRp : BaseListRp {
        [DataMember]
        public List<GetSettleInstantPrintOutResult> wLst { get; set; }
    }
}