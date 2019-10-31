using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiSUN.RequestModels {
    public class GetCreditControlNotice_ByNoticeGrpRt {
        [JsonProperty("noticeGrp")]
        public string NoticeGrp { get; set; }
        [JsonProperty("userID")]
        public long UsrID { get; set; }

        [JsonProperty("approveStatusKeys")]
        public string ApproveStatusKeys { get; set; }
        [JsonProperty("keywords")]
        public string Keywords { get; set; }
        [JsonProperty("page")]
        public int Page { get; set; }
        [JsonProperty("pageSize")]
        public int PageSize { get; set; }

    }
}