using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetRoveIdentity_ByTranNoRp : BaseListRp {

        [DataMember]
        public List<GetRoveIdentity_ByTranNoResult> wLst { get; set; }
    }
}