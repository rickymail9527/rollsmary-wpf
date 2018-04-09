using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    public class GetSettleInstantCommSetLstRp : BaseListRp {
        [DataMember]
        public List<GetSettleInstantCommSetLstResult> wLst { get; set; }
    }
}