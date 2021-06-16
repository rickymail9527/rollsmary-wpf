using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SCM.Models.RequestModels {
    public class CustFundOutRt {
        [JsonProperty(PropertyName = "dataList")]
        public List<GetCustFundOutDataModel> pDataList { get; set; }

        [JsonProperty(PropertyName = "wAgentTotCustCurTableBal_HKD")]
        public decimal wAgentTotCustCurTableBal_HKD { get; set; }

        [JsonProperty(PropertyName = "wAgentTotCustCurTableBal_CNY")]
        public decimal wAgentTotCustCurTableBal_CNY { get; set; }

        [JsonProperty(PropertyName = "wAgentTotCustCurTableBal_PHP")]
        public decimal wAgentTotCustCurTableBal_PHP { get; set; }

        [JsonProperty(PropertyName = "wCustCurTableBal")]
        public decimal wCustCurTableBal { get; set; }

    }

    public class GetCustFundOutDataModel {
        [JsonProperty(PropertyName = "zoneCD")]
        public string wZoneCD { get; set; }

        [JsonProperty(PropertyName = "sessionId")]
        public long wSessionID { get; set; }

        [JsonProperty(PropertyName = "fundInOutRowId")]
        public long wRefRid { get; set; }

        [JsonProperty(PropertyName = "withdrawalCapital")]
        public decimal wWithdrawal_Capital { get; set; }

        [JsonProperty(PropertyName = "withdrawalWin")]
        public decimal wWithdrawal_Win { get; set; }

        [JsonProperty(PropertyName = "wCustCurTableBal")]
        public decimal wCustCurTableBal { get; set; }

        [JsonProperty(PropertyName = "wAgentTotCustCurTableBal_HKD")]
        public decimal wAgentTotCustCurTableBal_HKD { get; set; }

        [JsonProperty(PropertyName = "wAgentTotCustCurTableBal_CNY")]
        public decimal wAgentTotCustCurTableBal_CNY { get; set; }

        [JsonProperty(PropertyName = "wAgentTotCustCurTableBal_PHP")]
        public decimal wAgentTotCustCurTableBal_PHP { get; set; }
    }
}