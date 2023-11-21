using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V3 {
    public class StartTeleBettingSMSRt {
        /* 傳參數ParamIn
            customerRid : 3300020144
            capitalAmt : 1000000
            gunner : "電投員工test1"
            
        */
        [JsonProperty(PropertyName = "customerRid")]
        public long CustomerRID { get; set; }

        [JsonProperty(PropertyName = "capitalAmt")]
        public decimal CapitalAmt { get; set; }

        [JsonProperty(PropertyName = "gunner")]
        public string Gunner { get; set; }
    }
}