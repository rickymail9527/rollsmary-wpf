using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetAgentSummary_BAmountByCurrCodeRp : BaseListRp {

        [DataMember]
        public List<GetAgentSummary_BAmountByCurrCodeResult> wLst { get; set; }
    }
}