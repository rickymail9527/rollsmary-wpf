using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class SetSettleInstantRp : BaseListRp {
        [DataMember]
        public List<SetSettleInstantResult> wLst { get; set; }
    }
}