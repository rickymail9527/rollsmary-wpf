using RollsMary.Data.DataContext.SUNERP.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetBlackListImportRp : BaseListRp {

        [DataMember]
        public List<GetBlackListImportResult> wLst { get; set; }
    }
}