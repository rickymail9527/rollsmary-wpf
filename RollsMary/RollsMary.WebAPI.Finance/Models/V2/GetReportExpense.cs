using Newtonsoft.Json;
using System;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetReportExpenseRt {
        [JsonProperty(PropertyName = "ivrPassword")]
        public string pIVRPassword { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public string pCompNo { get; set; }

        [JsonProperty(PropertyName = "fromDate")]
        public DateTime? pFDate { get; set; }

        [JsonProperty(PropertyName = "toDate")]
        public DateTime? pTDate { get; set; }

        [JsonProperty(PropertyName = "language")]
        public string pLanguage { get; set; }

        [JsonProperty(PropertyName = "chatRoomId")]
        public string pChatRoomId { get; set; }

        [JsonProperty(PropertyName = "userRid")]
        public string pUserRid { get; set; }

        public GetReportExpenseRt() {
            this.pFDate = DateTime.MinValue;
            this.pTDate = DateTime.MaxValue;
            this.pCompNo = "0";
        }
    }
}