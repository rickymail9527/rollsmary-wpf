using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V3 {
    public class GetCageDetailsRt {
        [JsonProperty(PropertyName = "cageUserId")]
        public string pUsrId { get; set; }
    }
}