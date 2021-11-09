using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetArticleByRowIDRt : BaseRt {

        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }
        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }
        [JsonProperty(PropertyName = "langCode")]
        public string LangCode { get; set; }
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }

    }

    public class GetArticleByRowIDApiRt : BaseReq {
        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }
        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }
        [JsonProperty(PropertyName = "langCode")]
        public string LangCode { get; set; }
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }
    }


    public class GetArticleByRowIDRp : BaseReponseModel {
        private List<GetArticleByRowIDModel> _Lst = new List<GetArticleByRowIDModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<GetArticleByRowIDModel> Lst { get { return _Lst; } set { _Lst = value; } }


    }

    public class GetArticleByRowIDModel {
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
        [JsonProperty(PropertyName = "isLiked")]
        public bool IsLiked { get; set; }
        [JsonProperty(PropertyName = "contentList")]
        public List<ArticleContentModel> ContentList { get; set; }
        [JsonProperty(PropertyName = "fileList")]
        public List<ArticleFileModel> FileList { get; set; }
    }

    public class ArticleContentModel {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }
        [JsonProperty(PropertyName = "articleRID")]
        public long ArticleRID { get; set; }
        [JsonProperty(PropertyName = "title")]
        public string Title { get; set; }
        [JsonProperty(PropertyName = "subTitle")]
        public string SubTitle { get; set; }
        [JsonProperty(PropertyName = "langCode")]
        public string LangCode { get; set; }
        [JsonProperty(PropertyName = "recContent")]
        public string RecContent { get; set; }
        [JsonProperty(PropertyName = "recStatus")]
        public string RecStatus { get; set; }
        [JsonProperty(PropertyName = "updBy")]
        public long UpdBy { get; set; }
        [JsonProperty(PropertyName = "updDT")]
        public DateTime UpdDT { get; set; }
    }

    public class ArticleFileModel {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }
        [JsonProperty(PropertyName = "articleRID")]
        public long ArticleRID { get; set; }
        [JsonProperty(PropertyName = "langCode")]
        public string LangCode { get; set; }
        [JsonProperty(PropertyName = "docName")]
        public string DocName { get; set; }
        [JsonProperty(PropertyName = "fileSize")]
        public int FileSize { get; set; }
        [JsonProperty(PropertyName = "fileType")]
        public string FileType { get; set; }
        [JsonProperty(PropertyName = "fileCategory")]
        public string FileCategory { get; set; }
        [JsonProperty(PropertyName = "recStatus")]
        public string RecStatus { get; set; }
        [JsonProperty(PropertyName = "updBy")]
        public long UpdBy { get; set; }
        [JsonProperty(PropertyName = "updDT")]
        public DateTime UpdDT { get; set; }
        [JsonProperty(PropertyName = "docUrl")]
        public string DocUrl { get; set; }
    }

    public class GetArticleByRowIDResult : CoreBaseResult {
        [JsonProperty(PropertyName = "result")]
        public List<GetArticleByRowIDModel> Result { get; set; }
    }

}