using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class SetFinAppTermsRt {
        [JsonProperty(PropertyName = "dataList")]
        public List<SetFinAppTermsData> pDataList { get; set; }

        [JsonProperty(PropertyName = "actionCd")]
        public string pActionCode { get; set; }
    }

    public class SetFinAppTermsData {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "dtlRowID")]
        public long DtlRowID { get; set; }

        [JsonProperty(PropertyName = "termsVer")]
        public int TermsVer { get; set; }

        [JsonProperty(PropertyName = "recStatus")]
        public char RecStatus { get; set; }

        [JsonProperty(PropertyName = "termType")]
        public string TermType { get; set; }

        [JsonProperty(PropertyName = "isConfirm")]
        public char IsConfirm { get; set; }

        [JsonProperty(PropertyName = "termsValue")]
        public string TermsValue { get; set; }        

        [JsonProperty(PropertyName = "langCode")]
        public string LangCode { get; set; }

        [JsonProperty(PropertyName = "updBy")]
        public long UpdBy { get; set; }
    }

    public class SetFinAppTermsRp {
        [JsonProperty(PropertyName = "message")]
        public string Message { get; set; }
    }

    public class SetFinAppTermsModel {
        public long RowID { get; set; }
        public long DtlRowID { get; set; }
        public int TermsVer { get; set; }
        public char RecStatus { get; set; }
        public string TermType { get; set; }       
        public char IsConfirm { get; set; }
        public string TermsValue { get; set; }
        public string LangCode { get; set; }
        public long UpdBy { get; set; }
    }
}