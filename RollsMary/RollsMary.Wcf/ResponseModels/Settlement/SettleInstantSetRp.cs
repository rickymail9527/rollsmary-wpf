using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class SettleInstantSetRp : BaseListRp {
        [DataMember]
        public List<GetSettleInstantSetResult> wLst { get; set; }
    }
}