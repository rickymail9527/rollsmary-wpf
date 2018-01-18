using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.BaseContext;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetAgentLock_ByAgentActionRp : BaseListRp {

        [DataMember]
        public List<GetAgentLock_ByAgentActionResult> wLst { get; set; }
    }
}