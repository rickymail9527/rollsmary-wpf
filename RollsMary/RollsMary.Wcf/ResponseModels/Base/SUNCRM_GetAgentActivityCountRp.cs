using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    public class SUNCRM_GetAgentActivityCountRp : BaseListRp {
        [DataMember]
        public Dictionary<string, SUNCRM_GetAgentActivityCountResult> wResult { get; set; }
    }
}