using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GeteSettleTranAdditionalFeeRp : BaseListRp {
        [DataMember]
        public List<GeteSettleTranAdditionalFeeResult> wLst { get; set; }
    }
}