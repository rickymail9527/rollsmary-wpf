using RollsMary.Data.DataContext.SUNERP.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetBlackListListRp : BaseListRp {

        [DataMember]
        public List<GetBlackListListResult> wLst { get; set; }
    }
}