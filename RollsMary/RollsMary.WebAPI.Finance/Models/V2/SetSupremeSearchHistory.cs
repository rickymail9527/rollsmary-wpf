using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class SetSupremeSearchHistoryRt : BaseRt {
        [JsonProperty(PropertyName = "json")]
        public List<SetSupremeSearchHistoryJsonModel> Json { get; set; }
    }

    public class SetSupremeSearchHistoryApiRt : BaseReq {
        [JsonProperty(PropertyName = "json")]
        public List<SetSupremeSearchHistoryJsonModel> Json { get; set; }
    }


    public class SetSupremeSearchHistoryRp : BaseReponseModel {
        private List<SetSupremeSearchHistoryModel> _Lst = new List<SetSupremeSearchHistoryModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<SetSupremeSearchHistoryModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }



    public class SetSupremeSearchHistoryJsonModel {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }
        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }
        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }
        [JsonProperty(PropertyName = "recType")]
        public string RecType { get; set; }

        [JsonProperty(PropertyName = "historyJson")]
        public List<SearchHistoryJson> HistoryJson { get; set; }
        [JsonProperty(PropertyName = "updDT")]
        public DateTime UpdDT { get; set; }


    }

    public class SearchHistoryJson {
        [JsonProperty(PropertyName = "checkPointId")]
        public long CheckPointId { get; set; }
        [JsonProperty(PropertyName = "pointName")]
        public string PointName { get; set; }
        [JsonProperty(PropertyName = "longitude")]
        public decimal Longitude { get; set; }
        [JsonProperty(PropertyName = "latitude")]
        public decimal Latitude { get; set; }

    }





    public class SetSupremeSearchHistoryModel {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }

    }


    public class SetSupremeSearchHistoryResult : CoreBaseResult {
        [JsonProperty(PropertyName = "result")]
        public List<SetSupremeSearchHistoryModel> Result { get; set; }
    }
}