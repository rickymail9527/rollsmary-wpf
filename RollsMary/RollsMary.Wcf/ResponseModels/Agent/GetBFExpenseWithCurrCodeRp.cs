using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetBFExpenseWithCurrCodeRp : BaseListRp {
        [DataMember]
        public List<GetBFExpenseWithCurrCodeResult> wLst { get; set; }
    }
}