using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetAgentListByAgentCodeInsRp : BaseListRp {
        [DataMember]
        public List<GetAgentListByAgentCodeInsResult> wLst { get; set; }
    }
}