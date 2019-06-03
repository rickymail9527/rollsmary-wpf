using Newtonsoft.Json;
using System;

namespace RollsMary.Share.Models.SMS {

    public class APIOneTimePWModel {
        [JsonProperty(PropertyName = "prefix")]
        public string wDialCode { get; set; }

        [JsonProperty(PropertyName = "number")]
        public string wTel { get; set; }

        [JsonProperty(PropertyName = "s_id")]
        public long wRequestID { get; set; }

        [JsonProperty(PropertyName = "verification_code")]
        public string wOneTimePassword { get; set; }

        [JsonProperty(PropertyName = "check_digit")]
        public string wRequestID2 { get; set; }

        [JsonProperty(PropertyName = "send_datetime")]
        public DateTime wSendDT { get; set; }

        [JsonProperty(PropertyName = "lang")]
        public string wLang { get; set; }
    }
}