using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetStaffFollowLstRp : BaseListRp {

        [DataMember]
        public List<GetStaffFollowLstResult> wLst { get; set; }
    }
}