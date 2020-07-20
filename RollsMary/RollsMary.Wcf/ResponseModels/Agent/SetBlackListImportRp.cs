using RollsMary.Data.DataContext.SUNERP.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class SetBlackListImportRp : BaseListRp {

        [DataMember]
        public List<SetProcessBlackListImportResult> wLst { get; set; }
    }
}