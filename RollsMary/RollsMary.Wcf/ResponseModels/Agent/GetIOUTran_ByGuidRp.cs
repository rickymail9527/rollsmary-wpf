using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetIOUTran_ByGuidRp : BaseListRp {
        [DataMember]
        public List<GetIOUTran_ByGuidResult> wLst { get; set; }
    }
}