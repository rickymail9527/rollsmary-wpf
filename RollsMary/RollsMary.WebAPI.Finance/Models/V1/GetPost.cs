using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1
{
    public class GetPostRt
    {
        [JsonProperty(PropertyName = "pageNo")]
        public int pPageNo { get; set; }

        [JsonProperty(PropertyName = "pageSize")]
        public int pPageSize { get; set; }

        [JsonProperty(PropertyName = "langCd")]
        public string pLangCd { get; set; }

        [JsonProperty(PropertyName = "token")]
        public string pToken { get; set; }
    }

    public class AgentPost
    {
        [JsonProperty(PropertyName = "postId")]
        public int PostId { get; set; }

        [JsonProperty(PropertyName = "createTime")]
        public string CreateTime { get; set; }

        [JsonProperty(PropertyName = "startShowTime")]
        public string StartShowTime { get; set; }

        [JsonProperty(PropertyName = "endShowTime")]
        public string EndShowTime { get; set; }

        [JsonProperty(PropertyName = "title")]
        public string Title { get; set; }

        [JsonProperty(PropertyName = "previewFile")]
        public string PreviewFile { get; set; }

        [JsonProperty(PropertyName = "likeCount")]
        public int LikeCount { get; set; }

        [JsonProperty(PropertyName = "isLiked")]
        public bool IsLiked { get; set; }

        [JsonProperty(PropertyName = "isPublic")]
        public bool IsPublic { get; set; }
    }

    public class GetAgentPostRt
    {
        [JsonProperty(PropertyName = "pageNo")]
        public int PageNo { get; set; }

        [JsonProperty(PropertyName = "pageSize")]
        public int PageSize { get; set; }

        [JsonProperty(PropertyName = "agentExternalId")]
        public string AgentExternalId { get; set; }

        [JsonProperty(PropertyName = "languageCd")]
        public string LanguageCd { get; set; }
    }
    public class GetAgentPostRp : BaseReponseModel
    {
        [JsonProperty(PropertyName = "banners")]
        public List<AgentPost> Banners { get; set; }

        [JsonProperty(PropertyName = "posts")]
        public List<AgentPost> Posts { get; set; }

        [JsonProperty(PropertyName = "total")]
        public int Total { get; set; }
    }

    public class GetPostRp
    {

        [JsonProperty(PropertyName = "banners")]
        public List<AgentPost> Banners { get; set; }

        [JsonProperty(PropertyName = "posts")]
        public List<AgentPost> Posts { get; set; }

        [JsonProperty(PropertyName = "total")]
        public int Total { get; set; }
    }


}