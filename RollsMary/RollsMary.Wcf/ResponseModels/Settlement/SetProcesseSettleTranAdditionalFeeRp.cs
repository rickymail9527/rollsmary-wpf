using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class SetProcesseSettleTranAdditionalFeeRp : BaseListRp {
        [DataMember]
        public List<SetProcesseSettleTranAdditionalFeeResult> wLst { get; set; }
    }
}