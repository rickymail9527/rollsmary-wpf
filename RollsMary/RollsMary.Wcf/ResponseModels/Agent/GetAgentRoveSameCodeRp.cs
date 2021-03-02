using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentRoveSameCodeRp : BaseListRp {

        [DataMember]
        public List<GetAgentRoveSameCodeResult> wLst { get; set; }
    }
}