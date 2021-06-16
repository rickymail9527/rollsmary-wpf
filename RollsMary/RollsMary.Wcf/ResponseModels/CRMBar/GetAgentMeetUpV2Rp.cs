using RollsMary.Data.DataContext.CRMBarContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CRMBar {
    [DataContract]
    public class GetAgentMeetUpV2Rp : BaseRp {
        [DataMember]
        public List<SUNCRM_GetAgentMeetUpV2Result> wData { get; set; }
    }
}