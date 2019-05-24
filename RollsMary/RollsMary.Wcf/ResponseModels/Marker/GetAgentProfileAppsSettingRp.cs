using RollsMary.Data.DataContext.SUNERP.MarkerContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetAgentProfileAppsSettingRp : BaseListRp {
        [DataMember]
        public List<GetAgentProfileAppsSettingResult> wLst { get; set; }
    }
}