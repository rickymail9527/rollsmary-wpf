using RollsMary.Data.DataContext.SettlementContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {

    [DataContract]
    public class GetBFTran_ByRowIDRp : BaseListRp {

        [DataMember]
        public GetBFTran_ByRowIDResult wResult { get; set; }
    }
}