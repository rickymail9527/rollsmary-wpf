using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControlAgentIOUOutstandingRp : BaseListRp {

        [DataMember]
        public List<GetCreditControlAgentIOUOutstandingResult> wLst { get; set; }
    }
}