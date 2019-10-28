using RollsMary.Data.DataContext.SUNERP.StoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class GetAgentProfileAppsSettingRp : BaseListRp {
        [DataMember]
        public List<GetAgentProfileAppsSettingResult> wLst { get; set; }
    }
}