using System;

namespace RollsMary.Share.Models {
    public class SUNPOS_BaseModel {
        public int wMsgNo { get; set; }

        public string wMsg { get; set; }

        public SUNPOS_BaseModel() {
            Reset();
        }

        public virtual void Reset() {
            this.wMsgNo = 0;
            this.wMsg = "";
        }

        public bool ThrowException(Exception ex) {
            this.Reset();

            this.wMsgNo = 999;
            this.wMsg = ex.Message.Substring(0, ex.Message.Length > 500 ? 500 : ex.Message.Length);

            return false;
        }
    }
}
