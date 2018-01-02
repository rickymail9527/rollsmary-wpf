
using RollsMary.Data.DataContext.CRMBarContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.CRMBar {
    [DataContract]
    public class SUNCRM_GetAgentActivityDateRp : BaseRp {
        [DataMember]
        public List<SUNCRM_GetAgentActivityDateResult> wData { get; set; }
    }
}

