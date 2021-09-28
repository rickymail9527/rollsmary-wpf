using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetBFExpenseRp : BaseListRp {
        [DataMember]
        public List<GetBFExpenseResult> wLst { get; set; }
    }
}