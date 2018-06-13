using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    public class GetCustomerBalChipTranDtlRp : BaseListRp {
        [DataMember]
        public List<GetCustomerBalChipTranDtlResult> wLst { get; set; }
    }
}