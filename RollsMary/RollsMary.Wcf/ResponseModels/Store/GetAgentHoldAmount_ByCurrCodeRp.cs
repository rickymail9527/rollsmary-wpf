using RollsMary.Data.DataContext.StoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class GetAgentHoldAmount_ByCurrCodeRp : BaseListRp {
        [DataMember]
        public List<GetAgentHoldAmount_ByCurrCodeResult> wLst { get; set; }
    }
}