using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class AgentRocketChatMessageRt {
        [JsonProperty(PropertyName = "appsId")]
        public string appsId { get; set; }

        [JsonProperty(PropertyName = "chatRoomId")]
        public string chatRoomId { get; set; }

        [JsonProperty(PropertyName = "messageId")]
        public string messageId { get; set; }

        [JsonProperty(PropertyName = "languageCd")]
        public string languageCd { get; set; }

        [JsonProperty(PropertyName = "message")]
        public string message { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string type { get; set; }

        [JsonProperty(PropertyName = "maryKey")]
        public string maryKey { get; set; }
    }

    public class AgentRocketChatMessageRp : BaseReponseModel {
        [JsonProperty(PropertyName = "detail")]
        public string detail { get; set; }
    }

    public class AgentFollowRocketChatMessageRt {

        [JsonProperty(PropertyName = "userExternalId")]
        public string userExternalId { get; set; }

        [JsonProperty(PropertyName = "chatRoomId")]
        public string chatRoomId { get; set; }

        [JsonProperty(PropertyName = "messageId")]
        public string messageId { get; set; }

        [JsonProperty(PropertyName = "message")]
        public string message { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string type { get; set; }

    }

    public class AgentFollowRocketChatMessageRp : BaseReponseModel {

    }
}