using Newtonsoft.Json;
using System;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetLatestLoginInfoRt : BaseRt {
        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }


    }

    public class GetLatestLoginInfoRp {
        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }

        [JsonProperty(PropertyName = "lastLoginDT")]
        public DateTime LoginDT { get; set; }

        [JsonProperty(PropertyName = "needResignTC")]
        public string NeedResignTC { get; set; }

    }
}