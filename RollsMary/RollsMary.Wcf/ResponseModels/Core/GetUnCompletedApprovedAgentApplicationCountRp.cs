using RollsMary.Data.DataContext.SUNERP.CoreContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {
    [DataContract]
    public class GetUnCompletedApprovedAgentApplicationCountRp : BaseRp {

        [DataMember]
        public GetUnCompletedApprovedAgentApplicationCountResult Result { get; set; }
    }
}