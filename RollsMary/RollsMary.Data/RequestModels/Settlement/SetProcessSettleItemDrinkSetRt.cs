using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class SetProcessSettleItemDrinkSetRt : BaseListRt {

        [DataMember]
        public List<GetSettleItemDrinkSetLstResult> pData { get; set; }
    }
}