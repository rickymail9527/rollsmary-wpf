using GalaSoft.MvvmLight.Messaging;
using System;

namespace RollsMary.Base.Model {

    public class QNDataMessage : MessageBase {

        public enum QNDataType {
            CONNECTION_FAILED = 0
        }

        public long RowID { get; set; }
        public int wCompNo { get; set; }
        public string wUsrId { get; set; }
        public string wMachineName { get; set; }
        public string wPushData { get; set; }
        public DateTime wUpdDt { get; set; }
    }
}