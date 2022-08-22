using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControlAgentListRp : BaseListRp {

        [DataMember]
        public List<GetCreditControlAgentListResult> wLst { get; set; }
    }
}