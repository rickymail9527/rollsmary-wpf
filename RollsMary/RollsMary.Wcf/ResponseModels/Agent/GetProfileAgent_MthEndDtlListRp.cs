using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetProfileAgent_MthEndDtlListRp : BaseListRp {
        [DataMember]
        public List<GetProfileAgent_MthEndDtlListResult> wLst { get; set; }
    }
}