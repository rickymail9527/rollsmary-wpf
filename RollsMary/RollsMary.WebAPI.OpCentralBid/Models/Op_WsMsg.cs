using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.OpCentralBid.Models {
    public class Op_WsMsg {
        public bool wSuccess { get; set; }

        public string wMsg { get; set; }

        public Op_WsMsg() {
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

    public class Op_WsOpMsg: Op_WsMsg {
        public Int64 wRID { get; set; }
        public string wRefNo { get; set; }

        public override void Reset() {
            this.wRID = 0;
            this.wRefNo = string.Empty;
            base.Reset();
        }
    }
}