using System;
using System.Collections.Generic;
using System.Linq;
using Newtonsoft.Json;
using System.Collections.Generic;


namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class CoreFilterReq : BaseReq {
        [JsonProperty(PropertyName = "filters")]
        public List<FilterItemModel> Filters { get; set; } = new List<FilterItemModel>();
        [JsonProperty(PropertyName = "sortBy")]
        public List<SortingModel> SortBy { get; set; } = new List<SortingModel>();
        [JsonProperty(PropertyName = "pageNum")]
        public int PageNum { get; set; } = 1;
        [JsonProperty(PropertyName = "pageSize")]
        public int PageSize { get; set; } = 10;
    }
}