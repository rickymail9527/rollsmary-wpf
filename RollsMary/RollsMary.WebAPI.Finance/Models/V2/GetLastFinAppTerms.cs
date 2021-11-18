using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {

    public class GetLastFinAppTermsRt : BaseRt {
        [JsonProperty(PropertyName = "termType")]
        public string pTermType { get; set; }

    }

    public class GetLastFinAppTermsApiRt : BaseReq {
        [JsonProperty(PropertyName = "termType")]
        public string TermType { get; set; }

    }
   
    public class GetLastFinAppTermsRp : BaseReponseModel {
        private List<GetLastFinAppTermsModel> _Lst = new List<GetLastFinAppTermsModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<GetLastFinAppTermsModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class GetLastFinAppTermsModel {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "dtlRid")]
        public long DtlRid { get; set; }

        [JsonProperty(PropertyName = "termsVer")]
        public int TermsVer { get; set; }

        [JsonProperty(PropertyName = "termType")]
        public string TermType { get; set; }

        [JsonProperty(PropertyName = "termTypeDesc")]
        public string TermTypeDesc { get; set; }

        [JsonProperty(PropertyName = "crtTimestamp")]
        public DateTime CrtTimestamp { get; set; }

        [JsonProperty(PropertyName = "recStatus")]
        public char RecStatus { get; set; }

        [JsonProperty(PropertyName = "langCode")]
        public string LangCode { get; set; }

        [JsonProperty(PropertyName = "termsValue")]
        public string TermsValue { get; set; }

        [JsonProperty(PropertyName = "isConfirm")]
        public char IsConfirm { get; set; }        

        [JsonProperty(PropertyName = "updBy")]
        public long UpdBy { get; set; }

        [JsonProperty(PropertyName = "updByName")]
        public string UpdByName { get; set; }

        [JsonProperty(PropertyName = "updDT")]
        public DateTime UpdDT { get; set; }
    }


    public class GetLastFinAppTermsResult : CoreBaseResult {
        [JsonProperty(PropertyName = "result")]
        public List<GetLastFinAppTermsModel> Result { get; set; }
    }

}



