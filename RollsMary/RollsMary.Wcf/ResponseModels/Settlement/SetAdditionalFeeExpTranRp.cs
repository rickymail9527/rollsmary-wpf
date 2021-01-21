using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class SetAdditionalFeeExpTranRp : BaseListRp {
        [DataMember]
        public List<SetAdditionalFeeExpTranResult> wLst { get; set; }
    }
}