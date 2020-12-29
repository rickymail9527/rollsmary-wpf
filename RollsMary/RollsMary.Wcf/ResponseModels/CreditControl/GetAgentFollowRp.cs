using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetAgentFollowRp : BaseListRp {

        [DataMember]
        public List<GetAgentFollowResult> wLst { get; set; }
    }
}
