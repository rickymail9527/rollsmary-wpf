using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    public class SUNCRM_GetAgentActivityListRp : BaseListRp {
        [DataMember]
        public List<SUNCRM_GetAgentActivityListResult> wLst { get; set; }

        [DataMember]
        public bool RedisKeyExist { get; set; }
    }
}