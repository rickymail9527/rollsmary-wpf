using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class RetryTeleBetApprovalFundInCompleteRt : BaseRt {
        [DataMember]
        public long pTelebetTranDtlRowID { get; set; }
    }
}
