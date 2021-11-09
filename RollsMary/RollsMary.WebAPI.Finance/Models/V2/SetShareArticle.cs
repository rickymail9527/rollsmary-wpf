

using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class SetShareArticleRt : BaseRt {

        [JsonProperty(PropertyName = "articleRID")]
        public long ArticleRID { get; set; }
    }

    public class SetShareArticleApiRt : BaseReq {

        [JsonProperty(PropertyName = "articleRID")]
        public long ArticleRID { get; set; }
    }


    public class SetShareArticleRp : BaseReponseModel {
        private List<SetShareArticleModel> _Lst = new List<SetShareArticleModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<SetShareArticleModel> Lst { get { return _Lst; } set { _Lst = value; } }


    }

    public class SetShareArticleModel {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }
        

    }

    public class SetShareArticleResult : CoreBaseResult {
        [JsonProperty(PropertyName = "result")]
        public List<SetShareArticleModel> Result { get; set; }
    }

}