using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetSettleItemDrinkSetRp : BaseListRp{
        [DataMember]
        public List<GetSettleItemDrinkSetResult> wLst { get; set; }
    }
}