using System;

namespace RollsMary.Web.Models {
    /// <summary>
    /// Rollex To Rollex Api Class -8.SettlePeriod(mSettlePeriod)
    /// </summary>
    public class ApiSettlePeriod : ApiBase {
        public string wPeriodCodeIn { get; set; }
        public string wYear { get; set; }
        public string wMonth { get; set; }
        public string wPeriod { get; set; }
        public DateTime wStartDate { get; set; }
        public DateTime wEndDate { get; set; }
        public DateTime? wStartDateTime { get; set; }
        public DateTime? wEndDateTime { get; set; }
        public long wUpdBy { get; set; }
        public DateTime wUpdDt { get; set; }
    }
}
