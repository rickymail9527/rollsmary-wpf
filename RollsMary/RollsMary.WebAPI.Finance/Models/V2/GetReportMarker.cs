using Newtonsoft.Json;
using System;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetReportMarkerRt {

        [JsonProperty(PropertyName = "ivrPassword")]
        public string pIVRPassword { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "date")]
        public DateTime? pDate { get; set; }

        [JsonProperty(PropertyName = "returnType")]
        public string pReturnType { get; set; }

        [JsonProperty(PropertyName = "markerType")]
        public string pMarkerType { get; set; }

        [JsonProperty(PropertyName = "showOverdueOnly")]
        public string pShowOverdueOnly { get; set; }

        [JsonProperty(PropertyName = "includeDown")]
        public string pIncludeDown { get; set; }

        [JsonProperty(PropertyName = "compNoStr")]
        public string pCompNoStr { get; set; }

        [JsonProperty(PropertyName = "language")]
        public string pLanguage { get; set; }

        [JsonProperty(PropertyName = "chatRoomId")]
        public string pChatRoomId { get; set; }

        [JsonProperty(PropertyName = "userRid")]
        public string pUserRid { get; set; }

        public GetReportMarkerRt() {
            this.pDate = DateTime.MinValue;
            this.pCompNoStr = "0";
        }
    }
}