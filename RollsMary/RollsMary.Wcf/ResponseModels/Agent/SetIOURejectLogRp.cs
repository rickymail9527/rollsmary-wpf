using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class SetIOURejectLogRp : BaseListRp {
        [DataMember]
        public List<SetIOURejectLogResult> wResult { get; set; }
    }
}