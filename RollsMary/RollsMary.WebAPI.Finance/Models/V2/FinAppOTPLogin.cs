using Newtonsoft.Json;
using System.Collections.Generic;


namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class FinAppOTPLoginModel {
        [JsonProperty(PropertyName = "isPrivate")]
        public bool IsPrivate { get; set; }

        [JsonProperty(PropertyName = "dataList")]
        public List<FinAppTelLoginModel> DataList { get; set; } //json格式
    }
}