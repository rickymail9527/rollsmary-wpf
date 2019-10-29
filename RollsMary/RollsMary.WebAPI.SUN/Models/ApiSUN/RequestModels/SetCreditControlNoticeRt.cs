using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiSUN.RequestModels {
    public class SetCreditControlNoticeRt {
        [JsonProperty("baseJson")]
        public string BaseJson { get; set; }
        [JsonProperty("json")]
        public string Json { get; set; }
        [JsonProperty("mainCompNo")]
        public int MainCompNo { get; set; }
        [JsonProperty("isReturnRID")]
        public char IsReturnRID { get; set; }

    }
}