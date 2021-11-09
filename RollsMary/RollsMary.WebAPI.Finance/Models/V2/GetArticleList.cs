using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetArticleListRt : CoreFilterRt {
        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }
        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }
        [JsonProperty(PropertyName = "langCode")]
        public string LangCode { get; set; }

    }

    public class GetArticleListApiRt : CoreFilterReq {

        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }
        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }
        [JsonProperty(PropertyName = "langCode")]
        public string LangCode { get; set; }
    }


    public class GetArticleListRp : BaseReponseModel {
        private List<GetArticleListModel> _Lst = new List<GetArticleListModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<GetArticleListModel> Lst { get { return _Lst; } set { _Lst = value; } }


    }

    public class GetArticleListModel {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }
        [JsonProperty(PropertyName = "crtTimestamp")]
        public DateTime CrtTimestamp { get; set; }
        [JsonProperty(PropertyName = "startShowTime")]
        public DateTime StartShowTime { get; set; }
        [JsonProperty(PropertyName = "endShowTime")]
        public DateTime EndShowTime { get; set; }
        [JsonProperty(PropertyName = "seqNo")]
        public int SeqNo { get; set; }
        [JsonProperty(PropertyName = "isShown")]
        public bool IsShown { get; set; }
        [JsonProperty(PropertyName = "isBanner")]
        public bool IsBanner { get; set; }
        [JsonProperty(PropertyName = "isPopup")]
        public bool IsPopup { get; set; }
        [JsonProperty(PropertyName = "isPublic")]
        public bool IsPublic { get; set; }
        [JsonProperty(PropertyName = "likeCount")]
        public int LikeCount { get; set; }
        [JsonProperty(PropertyName = "shareCount")]
        public int ShareCount { get; set; }
        [JsonProperty(PropertyName = "showType")]
        public string ShowType { get; set; }
        [JsonProperty(PropertyName = "recStatus")]
        public string RecStatus { get; set; }
        [JsonProperty(PropertyName = "updBy")]
        public long UpdBy { get; set; }
        [JsonProperty(PropertyName = "updDT")]
        public DateTime UpdDT { get; set; }
        [JsonProperty(PropertyName = "title")]
        public string Title { get; set; }
        [JsonProperty(PropertyName = "docName")]
        public string DocName { get; set; }
        [JsonProperty(PropertyName = "isLiked")]
        public bool IsLiked { get; set; }

    }

    public class GetArticleListResult : CoreBaseResult {
        [JsonProperty(PropertyName = "result")]
        public List<GetArticleListModel> Result { get; set; }
    }

}