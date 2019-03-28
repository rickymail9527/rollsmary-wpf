using RollsMary.Data.DataContext.SUNERP.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    [DataContract]
    public class GetAgentProfileAppsSettingRp : BaseListRp {
        [DataMember]
        public List<GetAgentProfileAppsSettingResult> wLst { get; set; }
    }
}