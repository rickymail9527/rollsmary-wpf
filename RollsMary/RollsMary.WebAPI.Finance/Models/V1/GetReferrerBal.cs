using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetReferrerBalRt {
        [JsonProperty(PropertyName = "referrerID")]
        public string pReferrerID { get; set; }

        [JsonProperty(PropertyName = "location")]
        public string pLocation { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }
    }

    public class GetReferrerBalRp {
        private List<ReferrerBalModel> _Lst = new List<ReferrerBalModel>();

        [JsonProperty(PropertyName = "referrerID")]
        public string ReferrerID { get; set; }

        [JsonProperty(PropertyName = "totAmtHKD")]
        public decimal TotalAmountHKD { get; set; }

        [JsonProperty(PropertyName = "dataList")]
        public List<ReferrerBalModel> Lst { get { return _Lst; } set { _Lst = value; } }

    }
    public class ReferrerBalModel {
        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "amt")]
        public decimal Amount { get; set; }

    }
}