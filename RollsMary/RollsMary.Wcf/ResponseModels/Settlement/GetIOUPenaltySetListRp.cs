using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetIOUPenaltySetListRp : BaseListRp {
        [DataMember]
        public List<GetIOUPenaltySetListResult> wLst { get; set; }
    }
}