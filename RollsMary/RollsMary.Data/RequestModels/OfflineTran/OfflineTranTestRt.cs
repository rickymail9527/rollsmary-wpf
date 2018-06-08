using System;

namespace RollsMary.Data.RequestModels.OfflineTran {
    public class OfflineTranTestRt {
        public long? pRowID { get; set; }
        public int? pCompNo { get; set; }
        public long? pBatchID { get; set; }
        public string pOARefNo { get; set; }
        public string pRefNo { get; set; }
        public char? pStatus { get; set; }
        public DateTime? pUpdDt { get; set; }
    }
}
