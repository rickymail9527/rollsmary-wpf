using RollsMary.Data.DataContext.SUNERP.StoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class GetAgentProfileOthers_ByAgentCodeInRp : BaseListRp {
        [DataMember]
        public List<GetAgentProfileOthers_ByAgentCodeInResult> wLst { get; set; }
    }
}