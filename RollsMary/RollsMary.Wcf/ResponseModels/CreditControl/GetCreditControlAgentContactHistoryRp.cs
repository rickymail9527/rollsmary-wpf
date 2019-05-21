using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControlAgentContactHistoryRp : BaseListRp {

        [DataMember]
        public List<GetCreditControlAgentContactHistoryResult> wLst { get; set; }
    }
}