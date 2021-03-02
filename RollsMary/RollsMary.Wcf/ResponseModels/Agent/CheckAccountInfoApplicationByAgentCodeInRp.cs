using RollsMary.Data.DataContext.SUNERP.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class CheckAccountInfoApplicationByAgentCodeInRp : BaseListRp {
        [DataMember]
        public List<CheckAccountInfoApplicationByAgentCodeInResult> wLst { get; set; }
    }
}