using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class CoreFilterRt : BaseRt {
        [JsonProperty(PropertyName = "filters")]
        public List<FilterItemModel> Filters { get; set; } = new List<FilterItemModel>();
        [JsonProperty(PropertyName = "sortBy")]
        public List<SortingModel> SortBy { get; set; } = new List<SortingModel>();
        [JsonProperty(PropertyName = "pageNum")]
        public int PageNum { get; set; } = 1;
        [JsonProperty(PropertyName = "pageSize")]
        public int PageSize { get; set; } = 10;
    }

    public class FilterItemModel {
        [JsonProperty(PropertyName = "name")]
        public string Name { get; set; }
        [JsonProperty(PropertyName = "operator")]
        public string Operator { get; set; }
        [JsonProperty(PropertyName = "values")]
        public List<string> Values { get; set; }

    }

    public class SortingModel {
        [JsonProperty(PropertyName = "seq")]
        public int Seq { get; set; }
        [JsonProperty(PropertyName = "name")]
        public string Name { get; set; }
        [JsonProperty(PropertyName = "sortBy")]
        public string SortBy { get; set; }
    }
}