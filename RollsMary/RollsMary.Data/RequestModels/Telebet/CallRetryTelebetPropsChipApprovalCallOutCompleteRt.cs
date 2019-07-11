using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class CallRetryTelebetPropsChipApprovalCallOutCompleteRt : BaseRt {
        [DataMember]
        public long fundInOutId { get; set; }

        [DataMember]
        public long externalFundInOutId { get; set; }

        [DataMember]
        public bool isApproved { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }
    }
}
