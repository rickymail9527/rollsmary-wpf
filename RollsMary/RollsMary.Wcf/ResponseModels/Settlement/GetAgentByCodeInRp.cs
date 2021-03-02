using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetAgentByCodeInRp : BaseListRp{
        [DataMember]
        public List<GetAgentByCodeInResult> wLst { get; set; }
    }
}