using Newtonsoft.Json;
using RollsMary.WebAPI.POKER.Models.ResponseModels;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class GetOneTimePasswordRp : ResponseBaseModel {
        [JsonProperty(PropertyName = "opt")]
        public int OPT { get; set; }
    }
}
