using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetLimoRecentCheckPointListRt : BaseRt {
        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }
        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }

    }

    public class GetLimoRecentCheckPointListApiRt : BaseReq {
        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }
        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }

    }

    public class GetLimoRecentCheckPointListRp : BaseReponseModel {
        private List<GetLimoRecentCheckPointListModel> _Lst = new List<GetLimoRecentCheckPointListModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<GetLimoRecentCheckPointListModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class GetLimoRecentCheckPointListModel {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "seqNo")]
        public long SeqNo { get; set; }
        [JsonProperty(PropertyName = "checkPointId")]
        public long CheckPointId { get; set; }
        [JsonProperty(PropertyName = "pointName")]
        public string PointName { get; set; }
        [JsonProperty(PropertyName = "longitude")]
        public decimal Longitude { get; set; }
        [JsonProperty(PropertyName = "latitude")]
        public decimal Latitude { get; set; }

      


    }


    public class GetLimoRecentCheckPointListResult : CoreBaseResult {
        [JsonProperty(PropertyName = "result")]
        public List<GetLimoRecentCheckPointListModel> Result { get; set; }
    }
}