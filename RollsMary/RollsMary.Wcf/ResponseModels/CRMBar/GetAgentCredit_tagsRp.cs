using RollsMary.Data.DataContext.CRMBarContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CRMBar {
    [DataContract]
    public class GetAgentCredit_tagsRp : BaseRp {

        [DataMember]
        public List<SUNCRM_GetAgentCredit_tagsResult> wData { get; set; }
    }
}