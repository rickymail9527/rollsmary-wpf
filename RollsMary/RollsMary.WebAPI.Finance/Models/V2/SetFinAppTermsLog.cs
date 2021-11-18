using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class SetFinAppTermsLogRt : BaseRt {

        [JsonProperty(PropertyName = "json")]
        public List<SetFinAppTermsLogData> pDataList { get; set; }
    }


    public class SetFinAppTermsLogApiRt : BaseReq {
        [JsonProperty(PropertyName = "json")]
        public List<SetFinAppTermsLogData> Json { get; set; }
        [JsonProperty(PropertyName = "actionType")]
        public string ActionType { get; set; }
        [JsonProperty(PropertyName = "mainCompNo")]
        public int MainCompNo { get; set; }
        [JsonProperty(PropertyName = "isReturnRID")]
        public string IsReturnRID { get; set; }

    }


    public class SetFinAppTermsLogData {
        [JsonProperty(PropertyName = "termsVer")]
        public int TermsVer { get; set; }

        [JsonProperty(PropertyName = "langCode")]
        public string LangCode { get; set; }

        [JsonProperty(PropertyName = "macAddress")]
        public string MacAddress { get; set; }

        [JsonProperty(PropertyName = "iPAddress")]
        public string IPAddress { get; set; }

        [JsonProperty(PropertyName = "machineName")]
        public string MachineName { get; set; }

        [JsonProperty(PropertyName = "nickName")]
        public string NickName { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }

        [JsonProperty(PropertyName = "appID")]
        public string AppID { get; set; }

        [JsonProperty(PropertyName = "termType")]
        public string TermType { get; set; }
    }


    public class SetFinAppTermsLogRp {
        [JsonProperty(PropertyName = "message")]
        public string Message { get; set; }

    }




    public class SetFinAppTermsLog_Rp : BaseReponseModel {
        private List<SetFinAppTermsLog_Model> _Lst = new List<SetFinAppTermsLog_Model>();

        [JsonProperty(PropertyName = "dataList")]
        public List<SetFinAppTermsLog_Model> Lst { get { return _Lst; } set { _Lst = value; } }
        [JsonProperty(PropertyName = "message")]
        public string Message { get; set; }
    }

    public class SetFinAppTermsLogModel {
        public int TermsVer { get; set; }
        public string LangCode { get; set; }
        public string MacAddress { get; set; }
        public string IPAddress { get; set; }
        public string MachineName { get; set; }
        public string NickName { get; set; }
        public string DialCode { get; set; }
        public string Tel { get; set; }
        public string AppID { get; set; }
        public string TermType { get; set; }
    }

    public class SetFinAppTermsLog_Model {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }
    }
    public class SetFinAppTermsLog_Result : CoreBaseResult {
        [JsonProperty(PropertyName = "result")]
        public List<SetFinAppTermsLog_Model> Result { get; set; }

    }

}