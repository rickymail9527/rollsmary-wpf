using System;

namespace RollsMary.Web.Models {
    /// <summary>
    /// for Sync get wRefRid because two system wRefRid not the same
    /// </summary>
    public partial class ApiCustomerPhoto : ApiBaseAgent {
        public string wCustCName { get; set; }
    }
    /// <summary>
    /// mCustomerPhoto
    /// </summary>
    public partial class ApiCustomerPhoto {
        public long wRefRid { get; set; }
        public string wPhoto { get; set; }
        public string wIDCopy { get; set; }
        public string wPassport { get; set; }
        public string wAppForm { get; set; }
        public long? wUpdBy { get; set; }
        public DateTime? wUpdDt { get; set; }
        public DateTime? wPhotoDt { get; set; }
        public DateTime? wIDCopyDt { get; set; }
        public DateTime? wPassportDt { get; set; }
        public DateTime? wAppFormDt { get; set; }
    }
}
