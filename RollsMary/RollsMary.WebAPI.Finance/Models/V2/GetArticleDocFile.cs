using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetArticleDocFileRt : BaseRt {

        [JsonProperty(PropertyName = "fullName")]
        public string FullName { get; set; }


    }

    public class GetArticleDocFileApiRt : BaseReq {
        [JsonProperty(PropertyName = "fullName")]
        public string FullName { get; set; }

    }


    public class GetArticleDocFileRp : BaseReponseModel {
        private List<GetArticleDocFileModel> _Lst = new List<GetArticleDocFileModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<GetArticleDocFileModel> Lst { get { return _Lst; } set { _Lst = value; } }


    }

    public class GetArticleDocFileModel {
        [JsonProperty(PropertyName = "url")]
        public string Url { get; set; }
    }


    public class GetArticleDocFileResult : CoreBaseResult {
        [JsonProperty(PropertyName = "result")]
        public List<GetArticleDocFileModel> Result { get; set; }
    }

}
