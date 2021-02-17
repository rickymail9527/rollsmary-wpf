using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetAgentFollowGroupDetailRp : BaseListRp {

        [DataMember]
        public List<GetAgentFollowGroupDetail_CreditControlResult> wLst { get; set; }
    }
}