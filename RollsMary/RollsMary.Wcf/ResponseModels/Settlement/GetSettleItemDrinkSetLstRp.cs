using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetSettleItemDrinkSetLstRp : BaseListRp{
        [DataMember]
        public List<GetSettleItemDrinkSetLstResult> wLst { get; set; }
    }
}