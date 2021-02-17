using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentLangRp : BaseListRp {

        [DataMember]
        public List<GetAgentLangResult> wLst { get; set; }
    }
}