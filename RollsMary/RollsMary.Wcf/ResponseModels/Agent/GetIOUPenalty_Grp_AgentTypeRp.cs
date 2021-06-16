using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    /// <summary>
    /// 
    /// </summary>
    [DataContract]
    public class GetIOUPenalty_Grp_AgentTypeRp : BaseRp {
        [DataMember]
        public List<GetIOUPenalty_Grp_AgentTypeResult> wLst { get; set; }
    }
}