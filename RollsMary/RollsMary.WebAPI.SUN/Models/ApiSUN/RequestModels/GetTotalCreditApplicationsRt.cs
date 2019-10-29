using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiSUN.RequestModels {
    public class GetTotalCreditApplicationsRt {
        [JsonProperty("userID")]
        public long UsrID { get; set; }

        [JsonProperty("keywords")]
        public string keywords { get; set; }

    }
}