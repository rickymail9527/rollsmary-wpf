using RollsMary.Data.DataContext.SUNERP.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;
namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetBlackListInfoByMatchKeyRp : BaseListRp {
        [DataMember]
        public List<GetBlackListInfoByMatchKeyResult> wLst { get; set; }
    }
}