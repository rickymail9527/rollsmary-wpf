namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication {
    public class GetCreditApplicationResultRp : GetCreditApplicationBaseRp {
        public System.Nullable<bool> CanBeCancelled { get; set; }

        public System.Nullable<bool> CanBeReviewed { get; set; }

        public System.Nullable<bool> CanBeApproved { get; set; }

        public System.Nullable<bool> CanBeResubmitted { get; set; }

        public System.Nullable<System.DateTime> EffectiveDate { get; set; }

        public System.Nullable<System.DateTime> CreditExpiryDate { get; set; }

        public string AppliedReason { get; set; }

        public string ExaminedReason { get; set; }

        public System.Nullable<System.DateTime> ExaminedDt { get; set; }

        public System.Nullable<long> ExaminedBy { get; set; }

        public string ExaminerName { get; set; }

        public System.Nullable<System.DateTime> UpdDt { get; set; }

        public System.Nullable<long> UpdBy { get; set; }

        public string UpdByName { get; set; }
    }
}