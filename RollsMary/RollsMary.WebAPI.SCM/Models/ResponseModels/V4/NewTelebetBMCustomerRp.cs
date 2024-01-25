using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels.V4 {
    // 2023-12-14 Osborn add, BM 新開戶
    public class NewTelebetBMCustomerRp {
        [JsonProperty(PropertyName = "customerRid")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "telbCustomerId")]
        public string TelbCustomerID { get; set; }

        [JsonProperty(PropertyName = "telbCustomerNumId")]
        public string TelbCustomerNumID { get; set; }

        [JsonProperty(PropertyName = "loginPW")]
        public string TelebetCustomerPW { get; set; }
    }
}
