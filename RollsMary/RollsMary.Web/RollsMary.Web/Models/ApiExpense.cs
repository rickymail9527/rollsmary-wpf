using System;

namespace RollsMary.Web.Models {
    public class ApiExpense : ApiBase {
        public string wCageCodeIn { get; set; }
        public string wExpTypeCode { get; set; }
        public string wExpTargetCode { get; set; }
        public string wExpCode { get; set; }
        public string wExpSubCode1 { get; set; }
        public string wExpParentCode { get; set; }
        public string wCName { get; set; }
        public string wEName { get; set; }
        public string wPrice { get; set; }
        public string wDeductType { get; set; }
        public string wStatus { get; set; }
        public DateTime? wTerminateDate { get; set; }
        public long? wUpdBy { get; set; }
        public int? wSortNo { get; set; }
        public string wPrtGrp { get; set; }
        public int? wLevel { get; set; }
        public string wType { get; set; }
        public string wCurrCode { get; set; }
        public decimal? wFxRate { get; set; }
    }
}
