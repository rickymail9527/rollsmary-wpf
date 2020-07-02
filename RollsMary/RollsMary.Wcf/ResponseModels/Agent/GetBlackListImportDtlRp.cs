using RollsMary.Data.DataContext.SUNERP.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetBlackListImportDtlRp : BaseListRp {

        [DataMember]
        public List<GetBlackListImportDtlResult> wLst { get; set; }
    }
}