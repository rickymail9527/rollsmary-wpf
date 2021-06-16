using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetAgentByCodeWithStatusRp : BaseListRp{
        [DataMember]
        public List<GetAgentByCodeWithStatusResult> wLst { get; set; }
    }
}