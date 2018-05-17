using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    
    [DataContract]
    public class SetSMSAgentWelcomeRp : BaseListRp {

        [DataMember]
        public List<string> wLst { get; set; }
    }
}