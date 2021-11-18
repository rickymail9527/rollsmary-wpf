using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {

    public class GetSupremeContactUsListRt : BaseRt {
        [JsonProperty(PropertyName = "langCode")]
        public string LangCode { get; set; }

    }

    public class GetSupremeContactUsListApiRt : BaseReq {
        [JsonProperty(PropertyName = "langCode")]
        public string LangCode { get; set; }

    }
   
    public class GetSupremeContactUsListRp : BaseReponseModel {
        private List<GetSupremeContactUsListModel> _Lst = new List<GetSupremeContactUsListModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<GetSupremeContactUsListModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class GetSupremeContactUsListModel {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }

        [JsonProperty(PropertyName = "dialCodeSMS")]
        public string DialCodeSMS { get; set; }

        [JsonProperty(PropertyName = "telSMS")]
        public string TelSMS { get; set; }

        [JsonProperty(PropertyName = "contactName")]
        public string ContactName { get; set; }

    }


    public class GetSupremeContactUsListResult : CoreBaseResult {
        [JsonProperty(PropertyName = "result")]
        public List<GetSupremeContactUsListModel> Result { get; set; }
    }

}



