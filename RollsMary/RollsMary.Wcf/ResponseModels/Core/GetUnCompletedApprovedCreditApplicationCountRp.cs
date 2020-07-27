using RollsMary.Data.DataContext.SUNERP.CoreContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {
    [DataContract]
    public class GetUnCompletedApprovedCreditApplicationCountRp : BaseRp {

        [DataMember]
        public GetUnCompletedApprovedCreditApplicationCountResult Result { get; set; }
    }
}