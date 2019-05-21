using Newtonsoft.Json;
using System;

namespace RollsMary.Share.WebAPI.Models {
    public class ResponseBaseModel {
        [JsonProperty(PropertyName = "code")]
        public string Code { get; set; }

        [JsonProperty(PropertyName = "message")]
        public string Message { get; set; }

        public ResponseBaseModel() {
            this.Reset();
        }

        public virtual void Reset() {
            this.Code = "999";
            this.Message = "";
        }

        public bool ThrowException(Exception ex) {
            this.Reset();

            this.Code = "999";
            this.Message = ex.Message.Substring(0, ex.Message.Length > 500 ? 500 : ex.Message.Length);

            return false;
        }
    }
}
