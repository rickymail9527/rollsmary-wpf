using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Agent {
    public class GetExpenseDtl_CurrMTHRp : BaseListRp {

        [DataMember]
        public List<GetExpenseDtl_CurrMTHResult> wLst { get; set; }
    }
}