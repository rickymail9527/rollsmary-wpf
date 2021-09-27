using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    /// <summary>
    /// 
    /// </summary>
    [DataContract]
    public class GetIOUPenalty_ByMTypeRp : BaseListRp {
        [DataMember]
        public List<GetIOUPenalty_ByMTypeResult> wLst { get; set; }
    }
}