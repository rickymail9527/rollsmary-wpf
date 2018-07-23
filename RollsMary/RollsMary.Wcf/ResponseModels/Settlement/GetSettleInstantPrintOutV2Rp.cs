using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetSettleInstantPrintOutV2Rp : BaseListRp {
        [DataMember]
        public List<GetSettleInstantPrintOutV2Result> wLst { get; set; }
    }
}