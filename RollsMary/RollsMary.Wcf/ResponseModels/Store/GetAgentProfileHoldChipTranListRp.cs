using RollsMary.Data.DataContext.SUNERP.StoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class GetAgentProfileHoldChipTranListRp : BaseListRp {
        [DataMember]
        public List<GetAgentProfileHoldChipTranListResult> wLst { get; set; }
    }
}