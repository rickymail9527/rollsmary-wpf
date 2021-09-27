using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetStaffFollowDtlRp : BaseListRp {

        [DataMember]
        public List<GetStaffFollowDtlResult> wLst { get; set; }
    }
}