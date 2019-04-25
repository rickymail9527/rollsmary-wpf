using RollsMary.Data.DataContext.SettlementContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class SetProcessIOUPenaltyRp : BaseRp {
        [DataMember]
        public SetProcessIOUPenaltyResult wResult { get; set; }
    }
}