using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetSettleItemSetOtherRp : BaseListRp {
        [DataMember]
        public List<GetSettleItemSetOtherResult> wLst { get; set; }
    }
}