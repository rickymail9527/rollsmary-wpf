using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    [DataContract]
    public class GetBirthdayMonthSummaryRp : BaseRp {
        [DataMember]
        public int wTotalCount { get; set; }

        [DataMember]
        public int wApprovedCount { get; set; }

        [DataMember]
        public int wUnApprovedCount { get; set; }

        [DataMember]
        public int wUnSendCount { get; set; }

        [DataMember]
        public decimal wTotalBudgetAmt { get; set; }

        [DataMember]
        public decimal wApprovedBudgetAmt { get; set; }

        [DataMember]
        public decimal wBalanceBudgetAmt { get; set; }
    }
}