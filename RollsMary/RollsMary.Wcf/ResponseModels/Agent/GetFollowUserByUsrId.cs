using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetFollowUserByUsrIdRp : BaseListRp {

        [DataMember]
        public List<GetFollowUserByUsrIdResult> wLst { get; set; }
    }
}