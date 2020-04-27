using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetWynnPointByAgentRp : BaseListRp {
        [DataMember]
        public List<GetWynnPointByAgentResult> wLst { get; set; }
    }
}