using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiSUN.RequestModels {
    public class SetCreditControlNoticeRt {
        
        [JsonProperty("RowID")]
        public long RowID { get; set; }
        [JsonProperty("CompNo")]
        public int CompNo { get; set; }
        [JsonProperty("CageCodeIn")]
        public string CageCodeIn { get; set; }
        [JsonProperty("AgentCodeIn")]
        public string AgentCodeIn { get; set; }
        [JsonProperty("NoticeGrp")]
        public string NoticeGrp { get; set; }
        [JsonProperty("Notice")]
        public string Notice { get; set; }
        [JsonProperty("NoticeDate")]
        public string NoticeDate { get; set; }
        [JsonProperty("ApprovalRemark")]
        public string ApprovalRemark { get; set; }

        [JsonProperty("ApprovalStatusKey")]
        public string ApprovalStatusKey { get; set; }

        [JsonProperty("ApprovalStatus")]
        public char ApprovalStatus { get; set; }

        [JsonProperty("ApprovedBy")]
        public long ApprovedBy { get; set; }
        [JsonProperty("UpdBy")]
        public long UpdBy { get; set; }
        [JsonProperty("RecordState")]
        public string RecordState { get; set; }
        

    }
}