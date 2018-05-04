using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControlAgentContactPersonRp : BaseListRp {

        [DataMember]
        public List<GetCreditControlAgentContactPersonResult> wLst { get; set; }
    }
}