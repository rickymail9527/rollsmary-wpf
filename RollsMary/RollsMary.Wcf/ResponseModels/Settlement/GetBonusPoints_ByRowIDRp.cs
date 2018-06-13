using RollsMary.Data.DataContext.SettlementContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetBonusPoints_ByRowIDRp : BaseRp {
         [DataMember]
         public GetBonusPoints_ByRowIDResult wLst { get; set; }
    }
}