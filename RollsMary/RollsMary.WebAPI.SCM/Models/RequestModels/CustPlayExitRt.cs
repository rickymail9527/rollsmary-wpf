using Newtonsoft.Json;
using RollsMary.WebAPI.SCM.DataContext;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SCM.Models.RequestModels {
    public class CustPlayExitRt {
        [JsonProperty(PropertyName = "dataList")]
        public List<SCM_GetTelebetTranCheckOutResult> pDataList { get; set; }

        [JsonProperty(PropertyName = "wAgentTotCustCurTableBal_HKD")]
        public decimal wAgentTotCustCurTableBal_HKD { get; set; }

        [JsonProperty(PropertyName = "wAgentTotCustCurTableBal_CNY")]
        public decimal wAgentTotCustCurTableBal_CNY { get; set; }

        [JsonProperty(PropertyName = "wAgentTotCustCurTableBal_PHP")]
        public decimal wAgentTotCustCurTableBal_PHP { get; set; }

        [JsonProperty(PropertyName = "wCustCurTableBal")]
        public decimal wCustCurTableBal { get; set; }
    }

}
