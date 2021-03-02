using RollsMary.Data.DataContext.CRMBarContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.CRMBar {
    [DataContract]
    public class GetAgentWinLossDtlRp : BaseRp {
        [DataMember]
        public List<SUNCRM_GetAgentWinLossDtlResult> wData { get; set; }
    }
}