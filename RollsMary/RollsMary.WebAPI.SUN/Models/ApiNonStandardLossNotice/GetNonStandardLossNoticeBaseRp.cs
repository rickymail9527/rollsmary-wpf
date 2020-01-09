using Newtonsoft.Json;
using System;

namespace RollsMary.WebAPI.SUN.Models.ApiNonStandardLossNotice {
    public class GetNonStandardLossNoticeBaseRp {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("compNo")]
        public int CompNo { get; set; }
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [JsonProperty("refNo")]
        public string RefNo { get; set; }
        [JsonProperty("title")]
        public string Title { get; set; }
        [JsonProperty("reason")]
        public string Reason { get; set; }
        [JsonProperty("recType")]
        public string RecType { get; set; }
        [JsonProperty("recDate")]
        public DateTime? RecDate { get; set; }

        [JsonProperty("recStatus")]
        public char RecStatus { get; set; }

        [JsonProperty("crtTimestamp")]
        public DateTime CrtTimestamp { get; set; }

        [JsonProperty("crtBy")]
        public long CrtBy { get; set; }

        [JsonProperty("crtByCName")]
        public string CrtByCName { get; set; }

        [JsonProperty("crtByUsrID")]
        public string CrtByUsrID { get; set; }

        [JsonProperty("updDT")]
        public DateTime UpdDT { get; set; }

        [JsonProperty("updBy")]
        public long UpdBy { get; set; }

        [JsonProperty("updByCName")]
        public string UpdByCName { get; set; }

        [JsonProperty("submittedDT")]
        public DateTime? SubmittedDT { get; set; }

        [JsonProperty("agentCode_Display")]
        public string AgentCode_Display { get; set; }

        [JsonProperty("agentCName")]
        public string AgentCName { get; set; }

        [JsonProperty("agentEName")]
        public string AgentEName { get; set; }

        [JsonProperty("agentNickName")]
        public string AgentNickName { get; set; }
    }
}