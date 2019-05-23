using System;

namespace RollsMary.Share.Helper {
    public class APIMsg {
        public string code { get; set; }

        public string msg { get; set; }

        public APIMsg() {
            this.Reset();
        }

        public virtual void Reset() {
            this.code = "0";
            this.msg = "";
        }

        public bool ThrowException(Exception ex) {
            this.Reset();
            this.msg = ex.Message.Substring(0, ex.Message.Length > 500 ? 500 : ex.Message.Length);
            this.code = "0";

            return false;
        }
    }
}
