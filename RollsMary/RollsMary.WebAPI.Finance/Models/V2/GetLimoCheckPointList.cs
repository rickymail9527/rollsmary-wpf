using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetLimoCheckPointListRt : BaseRt {
        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }
        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }

    }

    public class GetLimoCheckPointListApiRt : BaseReq {
        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }
        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }

    }

    public class GetLimoCheckPointListRp : BaseReponseModel {
        private List<GetLimoCheckPointListModel> _Lst = new List<GetLimoCheckPointListModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<GetLimoCheckPointListModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class GetLimoCheckPointListModel {

        [JsonProperty(PropertyName = "checkPointId")]
        public long CheckPointId { get; set; }

        [JsonProperty(PropertyName = "domainCd")]
        public string DomainCd { get; set; }
        [JsonProperty(PropertyName = "lastUpdatedDatetime")]
        public string LastUpdatedDatetime { get; set; }
        [JsonProperty(PropertyName = "longitude")]
        public decimal Longitude { get; set; }
        [JsonProperty(PropertyName = "latitude")]
        public decimal Latitude { get; set; }

        [JsonProperty(PropertyName = "nameSet")]
        public List<LimoPointNameSet> NameSet { get; set; }

    }

    public class LimoPointNameSet {
        [JsonProperty(PropertyName = "lang")]
        public string Lang { get; set; }
        [JsonProperty(PropertyName = "value")]
        public string Value { get; set; }
    }

    public class GetLimoCheckPointListResult : CoreBaseResult {
        [JsonProperty(PropertyName = "result")]
        public List<GetLimoCheckPointListModel> Result { get; set; }
    }
}