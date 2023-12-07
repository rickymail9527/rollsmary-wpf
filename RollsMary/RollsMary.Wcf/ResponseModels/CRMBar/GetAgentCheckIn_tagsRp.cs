using RollsMary.Data.DataContext.CRMBarContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CRMBar {
    [DataContract]
    public class GetAgentCheckIn_tagsRp : BaseRp {
        [DataMember]
        public List<SUNCRM_GetAgentCheckIn_tagsResult> wData { get; set; }
    }
}