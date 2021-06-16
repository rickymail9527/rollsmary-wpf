using RollsMary.Data.DataContext.CRMBarContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CRMBar {

    [DataContract]
    public class GetAgentProfileRp : BaseRp {

        [DataMember]
        public SUNCRM_GetAgentProfileResult wData { get; set; }
    }
}