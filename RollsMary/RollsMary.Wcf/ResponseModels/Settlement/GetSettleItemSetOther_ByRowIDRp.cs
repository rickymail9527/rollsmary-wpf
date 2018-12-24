using RollsMary.Data.DataContext.SettlementContext;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetSettleItemSetOther_ByRowIDRp : BaseRp {
        [DataMember]
        public GetSettleItemSetOther_ByRowIDResult wLst { get; set; }
    }
}