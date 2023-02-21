using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V1
{
    public class SharePostRt
    {
        [JsonProperty(PropertyName = "postId")]
        public int? pPostId { get; set; }
    }

    public class SharePostRp
    {
    }

    public class ShareAgentPostRt
    {
        [JsonProperty(PropertyName = "agentExternalId")]
        public string AgentExternalId { get; set; }
        
        [JsonProperty(PropertyName = "postId")]
        public int? PostId { get; set; }
    }

    public class ShareAgentPostRp : BaseReponseModel
    {
    }

}