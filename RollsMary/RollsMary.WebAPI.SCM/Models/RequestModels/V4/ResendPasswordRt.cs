using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V4 {
    public class ResendPasswordRt {
        [JsonProperty(PropertyName = "customerRid")]
        public long CustomerRID { get; set; }
    }
}