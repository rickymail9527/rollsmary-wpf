using RollsMary.Data.DataContext.StoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class GetIOUAllowFreeze_ByAgentRp : BaseListRp{
        [DataMember]
        public List<GetIOUAllowFreeze_ByAgentResult> wLst { get; set; }
    }
}