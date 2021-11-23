using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class SetCancelLimoOrderRt : BaseRt {
        [JsonProperty(PropertyName = "orderRid")]
        public long OrderRid { get; set; }
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }

    }

    public class SetCancelLimoOrderApiRt : BaseReq {
        [JsonProperty(PropertyName = "orderRid")]
        public long OrderRid { get; set; }
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }

    }

    public class SetCancelLimoOrderRp : BaseReponseModel {
        private List<SetCancelLimoOrderModel> _Lst = new List<SetCancelLimoOrderModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<SetCancelLimoOrderModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class SetCancelLimoOrderModel {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }
    }


    public class SetCancelLimoOrderResult : CoreBaseResult {
        [JsonProperty(PropertyName = "result")]
        public List<SetCancelLimoOrderModel> Result { get; set; }
    }

}