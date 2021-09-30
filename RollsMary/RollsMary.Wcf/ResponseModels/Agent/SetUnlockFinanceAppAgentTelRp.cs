using RollsMary.Data.DataContext.SUNERP.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class SetUnlockFinanceAppAgentTelRp : BaseListRp {

        [DataMember]
        public List<SetUnlockFinanceAppAgentTelResult> wLst { get; set; }
    }
}