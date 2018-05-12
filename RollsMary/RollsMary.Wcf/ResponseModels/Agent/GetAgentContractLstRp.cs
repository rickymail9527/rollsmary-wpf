using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentContractLstRp : BaseListRp {

        [DataMember]
        public List<GetAgentContractLstResult> wLst { get; set; }
    }
}