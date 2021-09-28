using System.Runtime.Serialization;
using RollsMary.Data.DataContext.AgentContext;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class SetGroupMarkerSetRp : BaseRp {
        [DataMember]
        public SetGroupMarkerSetResult wResult { get; set; }
    }
}