using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.AgentContext;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class SetGroupMarkerSetRt : BaseListRt {
        [DataMember]
        public List<GetGroupMarkerSetResult> pData { get; set; }
    }
}
