using Newtonsoft.Json;
using System;

namespace RollsMary.Share.Models.SMS {

    public class APISMSModel {
        [JsonProperty(PropertyName = "prefix")]
        public string wDialCode { get; set; }

        [JsonProperty(PropertyName = "number")]
        public string wTel { get; set; }

        [JsonProperty(PropertyName = "service")]
        public string wService { get; set; }

        [JsonProperty(PropertyName = "ref_id")]
        public long wRequestID { get; set; }

        [JsonProperty(PropertyName = "ref_system")]
        public string wSystem { get; set; }

        [JsonProperty(PropertyName = "ref_group")]
        public string wGroup { get; set; }

        [JsonProperty(PropertyName = "content")]
        public APISMSContentModel wContent { get; set; }
    }

    public class APISMSContentModel {

        [JsonProperty(PropertyName = "sms_type")]
        public string wSMSType { get; set; }

        [JsonProperty(PropertyName = "verification_code")]
        public string wOneTimePassword { get; set; }

        [JsonProperty(PropertyName = "check_digit")]
        public string wRequestID2 { get; set; }

        [JsonProperty(PropertyName = "send_datetime")]
        public DateTime wSendDT { get; set; }

        [JsonProperty(PropertyName = "lang")]
        public string wLang { get; set; }

        [JsonProperty(PropertyName = "message")]
        public string wMessage { get; set; }
    }
}