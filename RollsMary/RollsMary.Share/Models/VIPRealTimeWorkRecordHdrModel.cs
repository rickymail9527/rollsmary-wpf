
using System;

namespace RollsMary.Share.Models {
    public class VIPRealTimeWorkRecordHdrModel : ModelBase {

        public long RowID { get; set; }
        public decimal wLatitude { get; set; }
        public decimal wLongitude { get; set; }
        public string wPublicIP { get; set; }
        public DateTime? wCurDateTime { get; set; }
        public DateTime? wUpdDt { get; set; }
        public long wUpdBy { get; set; }
        public char wIsAPI { get; set; }
        public long wUsrRid { get; set; }
    }
}