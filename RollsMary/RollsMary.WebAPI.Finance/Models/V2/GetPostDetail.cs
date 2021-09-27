using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetPostDetailRt : BaseRt {
        [JsonProperty(PropertyName = "postId")]
        public int? pPostId { get; set; }

        [JsonProperty(PropertyName = "langCd")]
        public string pLangCd { get; set; }
    }

    public class GetPostDetailRp {
        [JsonProperty(PropertyName = "postId")]
        public int PostId { get; set; }

        [JsonProperty(PropertyName = "createTime")]
        public string CreateTime { get; set; }

        [JsonProperty(PropertyName = "title")]
        public string Title { get; set; }

        [JsonProperty(PropertyName = "subTitle")]
        public string SubTitle { get; set; }

        [JsonProperty(PropertyName = "likeCount")]
        public int LikeCount { get; set; }

        [JsonProperty(PropertyName = "isLiked")]
        public bool IsLiked { get; set; }

        [JsonProperty(PropertyName = "isPublic")]
        public bool IsPublic { get; set; }

        [JsonProperty(PropertyName = "isBanner")]
        public bool ISBanner { get; set; }
    }

    public class GetAgentPostDetailRt {
        [JsonProperty(PropertyName = "countryDialingCd")]
        public string DialCd { get; set; }

        [JsonProperty(PropertyName = "phoneNo")]
        public string Tel { get; set; }

        [JsonProperty(PropertyName = "postId")]
        public int? PostId { get; set; }

        [JsonProperty(PropertyName = "languageCd")]
        public string LanguageCd { get; set; }
    }

    public class GetAgentPostDetailRp : BaseReponseModel {
        [JsonProperty(PropertyName = "postId")]
        public int PostId { get; set; }

        [JsonProperty(PropertyName = "createTime")]
        public string CreateTime { get; set; }

        [JsonProperty(PropertyName = "title")]
        public string Title { get; set; }

        [JsonProperty(PropertyName = "subTitle")]
        public string SubTitle { get; set; }

        [JsonProperty(PropertyName = "likeCount")]
        public int LikeCount { get; set; }

        [JsonProperty(PropertyName = "isLiked")]
        public bool IsLiked { get; set; }

        [JsonProperty(PropertyName = "isPublic")]
        public bool IsPublic { get; set; }

        [JsonProperty(PropertyName = "isBanner")]
        public bool ISBanner { get; set; }
    }

}