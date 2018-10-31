using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetProfileAgent_BPlayDtlListRp : BaseListRp {
        [DataMember]
        public List<GetProfileAgent_BPlayDtlListResult> wLst { get; set; }
    }
}