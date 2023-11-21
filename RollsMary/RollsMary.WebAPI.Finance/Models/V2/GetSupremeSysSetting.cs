using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetSupremeSysSettingRp {
        private List<GetSupremeSysSettingModel> _Lst = new List<GetSupremeSysSettingModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<GetSupremeSysSettingModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class GetSupremeSysSettingModel {
        [JsonProperty(PropertyName = "itemCode")]
        public string ItemCode { get; set; }

        [JsonProperty(PropertyName = "itemValue")]
        public string ItemValue { get; set; }
    }

}