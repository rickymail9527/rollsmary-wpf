using System;

namespace RollsMary.Share.Helper {

    public class WsMsg {

        public bool wSuccess { get; set; }

        public int wMsgNo { get; set; }

        public string wMsg { get; set; }

        private string __wMachineName = System.Environment.MachineName;
        public string wMachineName {
            get {
                return __wMachineName;
            }
        }

        public WsMsg() {
            this.Reset();
        }

        public virtual void Reset() {
            this.wSuccess = false;
            this.wMsg = "";
        }

        public bool ThrowException(Exception ex) {
            this.Reset();
            // why constriant 50 char?
            //this.wMsg = ex.Message.Substring(0, ex.Message.Length > 50 ? 50 : ex.Message.Length);
            this.wMsg = ex.Message.Substring(0, ex.Message.Length > 500 ? 500 : ex.Message.Length);
            this.wSuccess = false;

            return false;
        }
    }
    public class WsOpMsg : WsMsg {

        public Int64 wRID { get; set; }

        public string wRefNo { get; set; }

        public override void Reset() {
            this.wRID = 0;
            this.wRefNo = string.Empty;
            base.Reset();
        }
    }

    public class BidOpMsg : WsMsg {

        public Int64 wRID { get; set; }

        public string wRefNo { get; set; }

        public decimal wBidRatio { get; set; }

        public override void Reset() {
            this.wRID = 0;
            this.wRefNo = string.Empty;
            this.wBidRatio = 0;
            base.Reset();
        }
    }
}