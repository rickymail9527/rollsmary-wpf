using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentTelListRt {
        [JsonProperty(PropertyName = "type")]
        public string pType { get; set; }

        [JsonProperty(PropertyName = "authIdentity")]
        public string pAuthIdentity { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string pStatus { get; set; }

        [JsonProperty(PropertyName = "searchOption")]
        public string pSearchOption { get; set; }

        [JsonProperty(PropertyName = "pageNo")]
        public int? pPageNo { get; set; }

        [JsonProperty(PropertyName = "pageSize")]
        public int? pPageSize { get; set; }
    }

    public class GetAgentTelListRp {
        private List<GetAgentTelListAgentModel> _Lst = new List<GetAgentTelListAgentModel>();

        [JsonProperty(PropertyName = "totalCount")]
        public int? TotalCount { get; set; }

        [JsonProperty(PropertyName = "dataList")]
        public List<GetAgentTelListAgentModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class GetAgentTelListAgentModel {
        private List<GetAgentTelListModel> _Lst = new List<GetAgentTelListModel>();

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentLoginId")]
        public string wAgentCode_Old { get; set; }

        [JsonProperty(PropertyName = "agentCode")]
        public string wAgentCode { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string wCName { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string wType { get; set; }

        [JsonProperty(PropertyName = "authIdentity")]
        public string wAuthIdentity { get; set; }

        [JsonProperty(PropertyName = "sex")]
        public char? wSex { get; set; }

        [JsonProperty(PropertyName = "status")]
        public char? wAccountStatus { get; set; }

        [JsonProperty(PropertyName = "accountType")]
        public string wAccountType { get; set; }

        [JsonProperty(PropertyName = "detailList")]
        public List<GetAgentTelListModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class GetAgentTelListModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "seq")]
        public int wSeq { get; set; }

        [JsonProperty(PropertyName = "countryCode")]
        public string wCountryCode { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string wDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string wTel { get; set; }

        [JsonProperty(PropertyName = "sunBinding")]
        public string SunBinding { get; set; }

        [JsonProperty(PropertyName = "appStatus")]
        public string AppsStatus { get; set; }

        [JsonProperty(PropertyName = "needSpecialOTP")]
        public string NeedSpecialOTP { get; set; }

        [JsonProperty(PropertyName = "isResetPW")]
        public string IsResetPW { get; set; }

        [JsonProperty(PropertyName = "isTempPW")]
        public string IsTempPW { get; set; }

        [JsonProperty(PropertyName = "requestId")]
        public long? RequestId { get; set; }

        [JsonProperty(PropertyName = "lastOTPProcessType")]
        public string LastOTPProcessType { get; set; }

        [JsonProperty(PropertyName = "haveApplication")]
        public string HaveApplication { get; set; }
    }
}