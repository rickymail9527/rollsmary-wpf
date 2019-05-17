using Newtonsoft.Json;

namespace RollsMary.WebAPI.POKER.Models.ResponseModels {
    public class CageLoginRp : ResponseBaseModel {
        [JsonProperty(PropertyName = "user_rowid")]
        public long CageUserRID { get; set; }

        [JsonProperty(PropertyName = "user_id")]
        public string CageUserID { get; set; }

        [JsonProperty(PropertyName = "cage_user_cname")]
        public string CageUserCName { get; set; }

    }
}