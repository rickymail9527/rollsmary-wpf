using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class CallRetryTelebetPropsChipApprovalCallOutCompleteRt : BaseRt {
        [DataMember]
        public long pFundInOutId { get; set; }

        [DataMember]
        public long pExternalFundInOutId { get; set; }

        [DataMember]
        public bool pIsApproved { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }
    }
}
