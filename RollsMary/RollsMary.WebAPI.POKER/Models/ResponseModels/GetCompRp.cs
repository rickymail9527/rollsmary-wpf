using Newtonsoft.Json;
using RollsMary.WebAPI.POKER.Models.ResponseModels;
using System.Collections.Generic;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {

    public class GetCompRp : ResponseBaseModel {

        [JsonProperty(PropertyName = "comp_list")]
        public List<CompItem> CompList { get; set; }
    }

    public class CompItem {
        [JsonProperty(PropertyName = "cage_id")]
        public string CageCodeIn { get; set; }

        [JsonProperty(PropertyName = "cage_cname")]
        public string CageCName { get; set; }

        [JsonProperty(PropertyName = "cage_ename")]
        public string CageEName { get; set; }

        [JsonProperty(PropertyName = "table_id")]
        public long TableRowID { get; set; }

        [JsonProperty(PropertyName = "table_cname")]
        public string TableCName { get; set; }

        [JsonProperty(PropertyName = "table_ename")]
        public string TableEName { get; set; }

        [JsonProperty(PropertyName = "location_cname")]
        public string LocationCName { get; set; }

        [JsonProperty(PropertyName = "location_ename")]
        public string LocationEName { get; set; }

        [JsonProperty(PropertyName = "comp_no")]
        public int CompNo { get; set; }
    }
}
