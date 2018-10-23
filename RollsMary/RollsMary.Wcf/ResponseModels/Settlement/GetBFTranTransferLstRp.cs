using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetBFTranTransferLstRp : BaseListRp {
        [DataMember]
        public List<GetBFTranTransferLstResult> wLst { get; set; }
    }
}