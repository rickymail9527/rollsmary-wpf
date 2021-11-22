using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class ClearLimoPointRedisRt : BaseRt {
    }

    public class ClearLimoPointRedisApiRt : BaseReq {
    }

    public class ClearLimoPointRedisRp : BaseReponseModel {
        private List<ClearLimoPointRedisModel> _Lst = new List<ClearLimoPointRedisModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<ClearLimoPointRedisModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class ClearLimoPointRedisModel {

    }



    public class ClearLimoPointRedisResult : CoreBaseResult {
        [JsonProperty(PropertyName = "result")]
        public List<ClearLimoPointRedisModel> Result { get; set; }
    }
}