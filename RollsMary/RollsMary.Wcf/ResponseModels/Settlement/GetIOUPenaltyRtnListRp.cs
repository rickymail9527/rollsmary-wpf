using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetIOUPenaltyRtnListRp : BaseListRp {
        [DataMember]
        public List<GetIOUPenaltyRtnListResult> wLst { get; set; }
    }
}