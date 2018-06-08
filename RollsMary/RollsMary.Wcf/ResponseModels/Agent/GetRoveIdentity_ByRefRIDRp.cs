using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetRoveIdentity_ByRefRIDRp : BaseListRp {

        [DataMember]
        public List<GetRoveIdentity_ByRefRIDResult> wLst { get; set; }
    }
}