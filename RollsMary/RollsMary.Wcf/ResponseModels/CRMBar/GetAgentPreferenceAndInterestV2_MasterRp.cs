using RollsMary.Data.DataContext.CRMBarContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.CRMBar {
    [DataContract]
    public class GetAgentPreferenceAndInterestV2_MasterRp : BaseRp {
        [DataMember]
        public List<SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult> wData { get; set; }
    }
}