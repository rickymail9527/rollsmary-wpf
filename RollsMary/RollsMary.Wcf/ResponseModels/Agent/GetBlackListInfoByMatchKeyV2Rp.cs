using RollsMary.Data.DataContext.SUNERP.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;
namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetBlackListInfoByMatchKeyV2Rp : BaseListRp {
        [DataMember]
        public List<GetBlackListInfoByMatchKeyV2Result> wLst { get; set; }
    }
}