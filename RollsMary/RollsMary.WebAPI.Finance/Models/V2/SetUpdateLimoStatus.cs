using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class SetUpdateLimoStatusRt : BaseRt {
        [JsonProperty(PropertyName = "orderRID")]
        public long OrderRID { get; set; }
        [JsonProperty(PropertyName = "limoStatus")]
        public long LimoStatus { get; set; }

    }

    public class SetUpdateLimoStatusApiRt : BaseReq {
        [JsonProperty(PropertyName = "orderRID")]
        public long OrderRID { get; set; }
        [JsonProperty(PropertyName = "limoStatus")]
        public long LimoStatus { get; set; }


    }

    public class SetUpdateLimoStatusRp : BaseReponseModel {
        private List<SetUpdateLimoStatusModel> _Lst = new List<SetUpdateLimoStatusModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<SetUpdateLimoStatusModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class SetUpdateLimoStatusModel {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }
    }


    public class SetUpdateLimoStatusResult : CoreBaseResult {
        [JsonProperty(PropertyName = "result")]
        public List<SetUpdateLimoStatusModel> Result { get; set; }
    }

}