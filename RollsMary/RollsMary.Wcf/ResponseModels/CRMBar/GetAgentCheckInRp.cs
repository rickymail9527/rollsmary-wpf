using RollsMary.Data.DataContext.CRMBarContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CRMBar {
    [DataContract]
    public class GetAgentCheckInRp : BaseRp {

        [DataMember]
        public List<SUNCRM_GetAgentCheckInResult> wData { get; set; }

    }
}