using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetSettleInstantRollingRp : BaseListRp {
        [DataMember]
        public List<GetSettleInstantRollingResult> wLst { get; set; }
    }
}