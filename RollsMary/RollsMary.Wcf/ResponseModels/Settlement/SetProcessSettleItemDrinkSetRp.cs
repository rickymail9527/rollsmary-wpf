using RollsMary.Data.DataContext.SettlementContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class SetProcessSettleItemDrinkSetRp : BaseRp {
        [DataMember]
        public SetProcessSettleItemDrinkSetResult wResult { get; set; }
    }
}