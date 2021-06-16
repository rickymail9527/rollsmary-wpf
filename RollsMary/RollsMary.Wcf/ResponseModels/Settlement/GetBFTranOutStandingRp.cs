using RollsMary.Data.DataContext.SettlementContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    public class GetBFTranOutStandingRp : BaseRp {
        [DataMember]
        public GetBFTranOutStandingResult wResult { get; set; }
    }
}