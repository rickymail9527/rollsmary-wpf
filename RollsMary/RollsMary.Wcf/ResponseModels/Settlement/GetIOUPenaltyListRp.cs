using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetIOUPenaltyListRp : BaseListRp {
        [DataMember]
        public List<GetIOUPenaltyListResult> wLst { get; set; }
    }
}