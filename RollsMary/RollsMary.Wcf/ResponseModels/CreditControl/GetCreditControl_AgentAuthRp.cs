using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControl_AgentAuthRp : BaseListRp {

        [DataMember]
        public List<GetCreditControl_AgentAuthResult> wLst { get; set; }
    }
}