using System;

namespace RollsMary.Share.WebAPI.Models {
    public class LegacyResponseBaseModel {
        //[JsonProperty(PropertyName = "wErrCd")]
        public string code { get; set; }

        public string msg { get; set; }

        public LegacyResponseBaseModel() {
            this.Reset();
        }

        public virtual void Reset() {
            this.code = "999";
            this.msg = "";
        }

        public bool ThrowException(Exception ex) {
            this.Reset();

            this.code = "999";
            this.msg = ex.Message.Substring(0, ex.Message.Length > 500 ? 500 : ex.Message.Length);

            return false;
        }

    }
}
