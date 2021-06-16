using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GeteSettleTranAdditionalFeeRp : BaseListRp {
        [DataMember]
        public List<GeteSettleTranAdditionalFeeResult> wLst { get; set; }
    }
}