using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.AgentContext;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetGroupMarkerSetRp : BaseListRp {
        [DataMember]
        public List<GetGroupMarkerSetResult> wLst { get; set; }
    }
}