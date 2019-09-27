using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class RetryTelebetPropsChipApprovalCallOutCompleteRt : BaseRt {
        [DataMember]
        public long pTelebetTranDtlRowID { get; set; }
    }
}
