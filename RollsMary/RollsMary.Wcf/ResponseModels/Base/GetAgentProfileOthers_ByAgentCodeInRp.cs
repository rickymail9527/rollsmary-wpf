using RollsMary.Data.DataContext.SUNERP.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetAgentProfileOthers_ByAgentCodeInRp : BaseListRp {
        [DataMember]
        public List<GetAgentProfileOthers_ByAgentCodeInResult> wLst { get; set; }
    }
}