using RollsMary.Data.DataContext.CRMBarContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CRMBar {
    [DataContract]
    public class GetAgentPerformance_RollingRp : BaseRp {
        [DataMember]
        public List<SUNCRM_GetAgentPerformance_RollingResult> wData { get; set; }
    }
}