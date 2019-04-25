using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels {
    public class NewTelebetRollingRequestRt {
        [JsonProperty(PropertyName = "compNo")]
        public int pCompNo { get; set; }

        [JsonProperty(PropertyName = "cageCodeIn")]
        public string pCageCodeIn { get; set; }

        [JsonProperty(PropertyName = "tranNo")]
        public string pTranNo { get; set; }

        [JsonProperty(PropertyName = "customerRid")]
        public long pCustomerRid { get; set; }

        [JsonProperty(PropertyName = "rollTranRid")]
        public long pRollTranRid { get; set; }

        [JsonProperty(PropertyName = "chipCode")]
        public string pChipCode { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }

        [JsonProperty(PropertyName = "amount")]
        public decimal pAmount { get; set; }

        [JsonProperty(PropertyName = "tableDesc")]
        public string pTableDesc { get; set; }

        [JsonProperty(PropertyName = "updBy")]
        public long pUpdBy { get; set; }

        [JsonProperty(PropertyName = "requestUpdBy")]
        public long pRequestUpdBy { get; set; }



    }
}