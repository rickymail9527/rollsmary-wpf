using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1
{
    public class GetPopupPostRt
    {
        [JsonProperty(PropertyName = "langCd")]
        public string pLangCd { get; set; }

        [JsonProperty(PropertyName = "token")]
        public string pToken { get; set; }
    }

    public class GetPopupPostRp
    {
        [JsonProperty(PropertyName = "postId")]
        public int PostId { get; set; }

        [JsonProperty(PropertyName = "createTime")]
        public string CreateTime { get; set; }

        [JsonProperty(PropertyName = "title")]
        public string Title { get; set; }

        [JsonProperty(PropertyName = "popupFile")]
        public string PopupFile { get; set; }

        [JsonProperty(PropertyName = "likeCount")]
        public int LikeCount { get; set; }

        [JsonProperty(PropertyName = "isLiked")]
        public bool IsLiked { get; set; }
    }

    public class GetAgentPopupPostRt
    {
        [JsonProperty(PropertyName = "agentExternalId")]
        public string AgentExternalId { get; set; }

        [JsonProperty(PropertyName = "languageCd")]
        public string LanguageCd { get; set; }
    }

    public class GetAgentPopupPostRp : BaseReponseModel
    {
        [JsonProperty(PropertyName = "postId")]
        public int PostId { get; set; }

        [JsonProperty(PropertyName = "createTime")]
        public string CreateTime { get; set; }

        [JsonProperty(PropertyName = "title")]
        public string Title { get; set; }

        [JsonProperty(PropertyName = "popupFile")]
        public string PopupFile { get; set; }

        [JsonProperty(PropertyName = "likeCount")]
        public int LikeCount { get; set; }

        [JsonProperty(PropertyName = "isLiked")]
        public bool IsLiked { get; set; }
    }
    
}