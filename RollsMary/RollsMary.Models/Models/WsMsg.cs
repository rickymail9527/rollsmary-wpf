using System;

namespace RollsMary.Models {

    public class WsMsg {

        public bool wSuccess { get; set; }

        public string wMsg { get; set; }

        public Int64 wRID { get; set; }

        public WsMsg() {
            this.Reset();
        }

        public virtual void Reset() {
            this.wSuccess = false;
            this.wMsg = "";
        }

        public bool ThrowException(Exception ex) {
            this.Reset();
            this.wMsg = ex.Message.Substring(0, ex.Message.Length > 50 ? 50 : ex.Message.Length);
            this.wSuccess = false;

            return false;
        }
    }

    public class WsOperateTranDtlPhoto {

        public Int64 RowID { get; set; }

        public byte[] Image { get; set; }

        public WsOperateTranDtlPhoto() {
            this.RowID = 0;
            this.Image = new byte[0];
        }
    }

    public class wsOperateTranComp {

        public Int64 wOperateTranRID { get; set; }

        public Int64 wOperateCompRID { get; set; }

        public decimal wRatio { get; set; }

        public string wCompGroup { get; set; }

        public bool wFromApp { get; set; }

        public wsOperateTranComp() {
            this.wOperateCompRID = 0;
            this.wOperateTranRID = 0;
            this.wRatio = 0;
            this.wCompGroup = "";
            this.wFromApp = false;
        }
    }
}