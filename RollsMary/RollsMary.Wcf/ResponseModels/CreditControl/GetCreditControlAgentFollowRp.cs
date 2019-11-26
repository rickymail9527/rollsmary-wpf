using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControlAgentFollowRp : BaseListRp {

        [DataMember]
        public List<GetCreditControlAgentFollowResult> wLst { get; set; }
    }
}
