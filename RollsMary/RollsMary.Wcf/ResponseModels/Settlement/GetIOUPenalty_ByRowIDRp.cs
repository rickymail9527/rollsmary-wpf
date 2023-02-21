using RollsMary.Data.DataContext.SettlementContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetIOUPenalty_ByRowIDRp : BaseRp {
        [DataMember]
        public GetIOUPenalty_ByRowIDResult wResult { get; set; }
    }
}