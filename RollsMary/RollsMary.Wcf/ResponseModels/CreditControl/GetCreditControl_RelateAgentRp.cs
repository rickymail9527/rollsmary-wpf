using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControl_RelateAgentRp : BaseListRp {

        [DataMember]
        public List<GetCreditControl_RelateAgentResult> wLst { get; set; }
    }
}