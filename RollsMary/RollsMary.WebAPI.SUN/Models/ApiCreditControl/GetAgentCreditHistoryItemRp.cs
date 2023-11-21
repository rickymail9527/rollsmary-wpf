using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditControl {
    public class GetAgentCreditHistoryItemRp {
        [JsonProperty("CreditTranType")]
        public string CreditTranType { get; set; }
        [JsonProperty("totalAmtHKD")]
        public System.Nullable<decimal> TotalAmtHKD { get; set; }
        [JsonProperty("totalAmtDiffHKD")]
        public System.Nullable<decimal> TotalAmtDiffHKD { get; set; }
        [JsonProperty("creditAmtHKD")]
        public System.Nullable<decimal> CreditAmtHKD { get; set; }
        [JsonProperty("creditCapitalAmtHKD")]
        public System.Nullable<decimal> CreditCapitalAmtHKD { get; set; }
        [JsonProperty("capitalAmtHKD")]
        public System.Nullable<decimal> CapitalAmtHKD { get; set; }
        [JsonProperty("foreignCapitalAmtHKD")]
        public System.Nullable<decimal> ForeignCapitalAmtHKD { get; set; }
        [JsonProperty("masterCasinoCreditAmtHKD")]
        public System.Nullable<decimal> MasterCasinoCreditAmtHKD { get; set; }
        [JsonProperty("mthInterestAmtHKD")]
        public System.Nullable<decimal> MthInterestAmtHKD { get; set; }
        [JsonProperty("creditCapitalPresetAmtHKD")]
        public System.Nullable<decimal> CreditCapitalPresetAmtHKD { get; set; }
        [JsonProperty("currCode")]
        public string CurrCode { get; set; }
        [JsonProperty("currCName")]
        public string CurrCName { get; set; }
        [JsonProperty("createDate")]
        public System.DateTime CreateDate { get; set; }
        [JsonProperty("curDateTime")]
        public System.DateTime CurDateTime { get; set; }
        [JsonProperty("uRemark")]
        public string URemark { get; set; }
        [JsonProperty("creditStartDate")]
        public System.Nullable<System.DateTime> CreditStartDate { get; set; }
        [JsonProperty("creditEndDate")]
        public System.Nullable<System.DateTime> CreditEndDate { get; set; }
        [JsonProperty("period_Mth")]
        public System.Nullable<int> Period_Mth { get; set; }
        [JsonProperty("creditIncreaseCnt")]
        public System.Nullable<int> CreditIncreaseCnt { get; set; }
        [JsonProperty("creditDecreaseCnt")]
        public System.Nullable<int> CreditDecreaseCnt { get; set; }
        [JsonProperty("creditPresetCnt")]
        public System.Nullable<int> CreditPresetCnt { get; set; }
        [JsonProperty("stopMCnt")]
        public System.Nullable<int> StopMCnt { get; set; }
        [JsonProperty("isFirst")]
        public string IsFirst { get; set; }
        [JsonProperty("agentCreateDT")]
        public System.DateTime AgentCreateDT { get; set; }
        [JsonProperty("appointmentContent")]
        public string AppointmentContent { get; set; }
    }
}