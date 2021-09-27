using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetReportRollingDetailRt {
        [JsonProperty(PropertyName = "ivrPassword")]
        public string pIVRPassword { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "period")]
        public string pPeriod { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int pCompNo { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }

        [JsonProperty(PropertyName = "language")]
        public string pLanguage { get; set; }

        [JsonProperty(PropertyName = "chatRoomId")]
        public string pChatRoomId { get; set; }

        [JsonProperty(PropertyName = "userRid")]
        public string pUserRid { get; set; }

        public GetReportRollingDetailRt() {
            this.pCompNo = 0;
        }
    }
}