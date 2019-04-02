using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class SetSettleItemSetRp : BaseListRp {
        [DataMember]
        public List<SetSettleItemSetResult> wLst { get; set; }
    }
}