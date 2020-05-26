using RollsMary.Data.DataContext.SUNERP.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class SetProcessImportManualAgentAccountTypeV4Rp : BaseRp {

        [DataMember]
        public List<SetProcessImportManualAgentAccountTypeV4Result> wLst { get; set; }
    }
}