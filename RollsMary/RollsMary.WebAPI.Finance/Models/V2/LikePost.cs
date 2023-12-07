using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class LikePostRt : BaseRt {
        [JsonProperty(PropertyName = "postId")]
        public int? pPostId { get; set; }
    }

    public class LikePostRp {
        [JsonProperty(PropertyName = "postId")]
        public int? PostId { get; set; }

        [JsonProperty(PropertyName = "likeCount")]
        public int? LikeCount { get; set; }

        [JsonProperty(PropertyName = "isLiked")]
        public bool IsLiked { get; set; }
    }

    public class LikeAgentPostRt {
        [JsonProperty(PropertyName = "countryDialingCd")]
        public string CountryDialingCd { get; set; }

        [JsonProperty(PropertyName = "phoneNo")]
        public string PhoneNo { get; set; }

        [JsonProperty(PropertyName = "postId")]
        public int? PostId { get; set; }
    }

    public class LikeAgentPostRp : BaseReponseModel {
        [JsonProperty(PropertyName = "postId")]
        public int? PostId { get; set; }

        [JsonProperty(PropertyName = "likeCount")]
        public int? LikeCount { get; set; }

        [JsonProperty(PropertyName = "isLiked")]
        public bool IsLiked { get; set; }
    }

}