using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.Place_CRMContext {
    public partial class SUNCRM_GetAgentCheckinActivitiesResult {
        private List<SUNCRM_GetAgentCheckinActivitiesDtlResult> __DtlLst;

        [DataMember]
        public List<SUNCRM_GetAgentCheckinActivitiesDtlResult> DtlLst {
            get { return __DtlLst; }
            set { __DtlLst = value; }
        }
    }
}
