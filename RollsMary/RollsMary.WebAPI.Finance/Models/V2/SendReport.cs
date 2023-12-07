using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {

    public class SendReportRt {
        [JsonIgnore]
        public byte[] pRtnArr { get; set; }

        [JsonProperty(PropertyName = "rtnArrLength")]
        public int pRtnArrLength { get; set; }

        [JsonProperty(PropertyName = "chatRoomId")]
        public string pChatRoomId { get; set; }

        [JsonProperty(PropertyName = "reportType")]
        public string pReportType { get; set; }

        [JsonProperty(PropertyName = "userExternalId")]
        public string pUserExternalId { get; set; }

        [JsonProperty(PropertyName = "message")]
        public string pMessage { get; set; }
    }

    public class SendReportRp {

    }

    public class AgentFollowSendReportRt {
        [JsonProperty(PropertyName = "fileStr")]
        //public byte[] fileStr { get; set; }
        public string fileStr { get; set; }

        [JsonProperty(PropertyName = "messageId")]
        public string messageId { get; set; }

        [JsonProperty(PropertyName = "chatRoomId")]
        public string chatRoomId { get; set; }

        [JsonProperty(PropertyName = "filename")]
        public string filename { get; set; }

        [JsonProperty(PropertyName = "fileType")]
        public string fileType { get; set; }

        [JsonProperty(PropertyName = "userExternalId")]
        public string userExternalId { get; set; }
    }

    public class AgentFollowSendReportRp : BaseReponseModel {

    }
}