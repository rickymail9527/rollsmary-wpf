using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetSMSTotUnreadByTelRt : BaseRt {

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "appsId")]
        public string pAppsId { get; set; }


    }

    public class GetSMSTotUnreadByTelRp {
        [JsonProperty(PropertyName = "unreadMsgCount")]
        public int? wTotUnreadCnt { get; set; }
    }


}