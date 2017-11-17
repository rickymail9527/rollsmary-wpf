using Newtonsoft.Json;
using RollsMary.WebAPI.SCM.DataContext;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SCM.Models.RequestModels {
    public class CustPlayExitRt {
        [JsonProperty(PropertyName = "dataList")]
        public List<SCM_GetTelebetTranCheckOutResult> pDataList { get; set; }

        [JsonProperty(PropertyName = "wAgentTotCustCurTableBal")]
        public decimal wAgentTotCustCurTableBal { get; set; }

        [JsonProperty(PropertyName = "wCustCurTableBal")]
        public decimal wCustCurTableBal { get; set; }
    }

}
