using RollsMary.Data.DataContext.CRMBarContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.CRMBar {
    [DataContract]
    public class GetAgentPreferenceAndInterestV2_DetailsRp : BaseRp {
        [DataMember]
        public List<SUNCRM_GetAgentPreferenceAndInterestV2_DetailsResult> wData { get; set; }
    }
}