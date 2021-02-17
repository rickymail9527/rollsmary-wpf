using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiSUN {
    public class GetCreditControlNotice_ByNoticeGrpRt {
        [JsonProperty("noticeGrp")]
        public string NoticeGrp { get; set; }
        [JsonProperty("usrID")]
        public int UsrID { get; set; }

    }
}