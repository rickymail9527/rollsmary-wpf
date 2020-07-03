using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetIOUPenaltyRtnRp : BaseListRp {
        [DataMember]
        public List<GetIOUPenaltyRtnResult> wLst { get; set; }
    }
}