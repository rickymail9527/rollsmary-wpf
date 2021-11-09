using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class SetToggleLikeArticleRt : BaseRt {

        [JsonProperty(PropertyName = "articleRID")]
        public long ArticleRID { get; set; }
        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }
        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }

    }

    public class SetToggleLikeArticleApiRt : BaseReq {

        [JsonProperty(PropertyName = "articleRID")]
        public long ArticleRID { get; set; }
        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }
        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }
    }


    public class SetToggleLikeArticleRp : BaseReponseModel {
        private List<SetToggleLikeArticleModel> _Lst = new List<SetToggleLikeArticleModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<SetToggleLikeArticleModel> Lst { get { return _Lst; } set { _Lst = value; } }


    }

    public class SetToggleLikeArticleModel {

        [JsonProperty(PropertyName = "articleRID")]
        public long ArticleRID { get; set; }
        [JsonProperty(PropertyName = "likeCount")]
        public int LikeCount { get; set; }
        [JsonProperty(PropertyName = "isLiked")]
        public bool IsLiked { get; set; }
        

    }

    public class SetToggleLikeArticleResult : CoreBaseResult {
        [JsonProperty(PropertyName = "result")]
        public List<SetToggleLikeArticleModel> Result { get; set; }
    }

}