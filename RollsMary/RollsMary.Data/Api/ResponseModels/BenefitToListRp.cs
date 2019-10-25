using Newtonsoft.Json;
using RollsMary.Share.Helper;
using System.Collections.Generic;
namespace RollsMary.Data.Api.ResponseModels {
    public class BenefitToListRp : CallApiRpMsg {
        public List<BenefitToList_Data> BenefitToList_Data { get; set; }
    }
    public class BenefitToList_Data {
        [JsonProperty(PropertyName = "zoneCd")]
        public string zoneCd { get; set; }
        [JsonProperty(PropertyName = "id")]
        public long id { get; set; }
        [JsonProperty(PropertyName = "user_condition_name")]
        public string user_condition_name { get; set; }
        [JsonProperty(PropertyName = "user_condition_value")]
        public string user_condition_value { get; set; }
        [JsonProperty(PropertyName = "benefit_category")]
        public string benefit_category { get; set; }
        [JsonProperty(PropertyName = "benefit_type_name")]
        public string benefit_type_name { get; set; }
        [JsonProperty(PropertyName = "benefit_type_icon_url")]
        public string benefit_type_icon_url { get; set; }
        [JsonProperty(PropertyName = "count_total")]
        public int count_total { get; set; }
        [JsonProperty(PropertyName = "count_unused")]
        public int count_unused { get; set; }
        [JsonProperty(PropertyName = "count_exchanging")]
        public int count_exchanging { get; set; }
        [JsonProperty(PropertyName = "count_exchanged")]
        public int count_exchanged { get; set; }
        [JsonProperty(PropertyName = "count_cancelled")]
        public int count_cancelled { get; set; }
    }
}
