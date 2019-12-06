using System;

namespace RollsMary.Share.Models {

    public class QNDataModel {
        public long RowID { get; set; }
        public int wCompNo { get; set; }
        public string wUsrId { get; set; }
        public string wMachineName { get; set; }
        public string wPushData { get; set; }
        public DateTime wUpdDt { get; set; }
    }
}