using Newtonsoft.Json;

namespace RollsMary.WebAPI.RoliPad.Models.RequestModels {
    public class GetCountryItemListRt {

        [JsonProperty(PropertyName = "ItemStr")]
        public string pItemStr { get; set; }

        [JsonProperty(PropertyName = "pType")]
        public string pType { get; set; }

        [JsonProperty(PropertyName = "CountryCode")]
        public string CountryCode { get; set; }

        [JsonProperty(PropertyName = "CountryDtlCode")]
        public string CountryDtlCode { get; set; }

    }


}