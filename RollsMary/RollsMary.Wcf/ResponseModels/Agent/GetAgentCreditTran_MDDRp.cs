using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAgentCreditTran_MDDRp : BaseListRp {
        [DataMember]
        public List<GetAgentCreditTran_MDDResult> wLst { get; set; }
    }
}