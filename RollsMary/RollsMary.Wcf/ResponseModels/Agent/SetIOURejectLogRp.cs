using RollsMary.Data.DataContext.AgentContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class SetIOURejectLogRp : BaseRp {
        [DataMember]
        public SetIOURejectLogResult wResult { get; set; }
    }
}