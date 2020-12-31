
using RollsMary.Data.DataContext.CRMBarContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.CRMBar {
    [DataContract]
    public class SUNCRM_GetAgentScheduleByDateRp : BaseRp {
        [DataMember]
        public List<SUNCRM_GetAgentScheduleByDateResult> wData { get; set; }
    }
}