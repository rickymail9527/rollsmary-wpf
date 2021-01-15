using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {

    [DataContract]
    public class GetSettleInstantCardSetLst_ByAgentRp : BaseListRp {
        [DataMember]
        public List<GetSettleInstantCardSetLst_ByAgentResult> wLst { get; set; }
    }
}