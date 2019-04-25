using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControlAgentRp : BaseListRp {

        [DataMember]
        public List<GetCreditControlAgentResult> wLst { get; set; }
    }
}