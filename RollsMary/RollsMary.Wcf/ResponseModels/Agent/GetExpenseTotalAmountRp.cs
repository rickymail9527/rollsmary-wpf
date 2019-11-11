using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetExpenseTotalAmountRp : BaseListRp {
        [DataMember]
        public List<GetExpenseTotalAmountResult> wLst { get; set; }
    }
}