using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetSettleInstant_ChipTranGuidRp : BaseListRp {
        [DataMember]
        public List<GetSettleInstant_ChipTranGuidResult> wLst { get; set; }
    }
}