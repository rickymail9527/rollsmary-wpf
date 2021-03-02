using RollsMary.Data.DataContext.SettlementContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {

    [DataContract]
    public class GetBFTranTransfer_ByRowIDRp : BaseListRp {
        [DataMember]
        public GetBFTranTransfer_ByRowIDResult wResult { get; set; }
    }
}