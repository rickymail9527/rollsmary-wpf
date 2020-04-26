using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class SUNCRM_GetAgentCalendarRp : BaseListRp {
        [DataMember]
        public List<SUNCRM_GetAgentCalendarResult> wLst { get; set; }
    }
}