using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Share.Helper {
    public class IVRMsg {
        public string code { get; set; }

        public string message { get; set; }

        public IVRMsg() {
            this.Reset();
        }

        public virtual void Reset() {
            this.code = "0";
            this.message = "";
        }

        public bool ThrowException(Exception ex) {
            this.Reset();
            this.message = ex.Message.Substring(0, ex.Message.Length > 500 ? 500 : ex.Message.Length);
            this.code = "0";

            return false;
        }
    }
}
