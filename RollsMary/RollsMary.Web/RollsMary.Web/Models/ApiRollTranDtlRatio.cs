using System;

namespace RollsMary.Web.Models {
    /// <summary>
    /// Rollex To Rollex Api Class -4.Roll(eRollTranDtlRatio)
    /// SELECT * FROM eRollTranDtlRatio WHERE wReferRID = eRollTranDtl.RowID
    /// </summary>
    public class ApiRollTranDtlRatio : ApiBase {
        public long wReferRID { get; set; }
        public string wRollTypeCode { get; set; }
        public decimal? wRollInput { get; set; }
        public decimal? wRollRatio { get; set; }
        public decimal? wRatio { get; set; }
        public long? wUpdBy { get; set; }
        public DateTime? wUpdDt { get; set; }
    }
}
