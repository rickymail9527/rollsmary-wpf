using RollsMary.Data.DataContext.CRMBarContext;
using System.Collections.Generic;
using System.Runtime.Serialization;
namespace RollsMary.Wcf.ResponseModels.CRMBar {
    [DataContract]
    public class GetAgentCheckinActivitiesDtlRp : BaseRp {
        [DataMember]
        public List<SUNCRM_GetAgentCheckinActivitiesDtlResult> wData { get; set; }
    }
}