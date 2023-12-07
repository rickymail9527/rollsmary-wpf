using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetSMSTotUnreadByTelRt {

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }


    }

    public class GetSMSTotUnreadByTelRp {
        [JsonProperty(PropertyName = "unreadMsgCount")]
        public int? wTotUnreadCnt { get; set; }
    }


}