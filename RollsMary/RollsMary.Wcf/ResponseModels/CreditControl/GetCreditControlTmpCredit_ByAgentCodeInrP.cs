using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControlTmpCredit_ByAgentCodeInRp : BaseListRp {

        [DataMember]
        public List<GetCreditControlTmpCredit_ByAgentCodeInResult> wLst { get; set; }
    }
}