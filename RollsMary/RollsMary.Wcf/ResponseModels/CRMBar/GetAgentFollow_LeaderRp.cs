using RollsMary.Data.DataContext.CRMBarContext;
using System.Collections.Generic;
using System.Runtime.Serialization;
namespace RollsMary.Wcf.ResponseModels.CRMBar {
    [DataContract]
    public class GetAgentFollow_LeaderRp : BaseRp {
        [DataMember]
        public List<SUNCRM_GetAgentFollow_LeaderResult> wData { get; set; }
    }
}