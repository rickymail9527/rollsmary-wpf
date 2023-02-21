using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetOutstandingBFPointListByAgent_SettlementRp : BaseListRp {
        [DataMember]
        public List<GetOutstandingBFPointListByAgent_SettlementResult> wLst { get; set; }
    }
}