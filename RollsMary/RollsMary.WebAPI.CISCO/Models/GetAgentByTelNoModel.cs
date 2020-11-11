using Newtonsoft.Json;
using RollsMary.WebAPI.CISCO.DataContext;
using System.Collections.Generic;

namespace RollsMary.WebAPI.CISCO.Models {

    public class GetAgentByTelNoRt {
        [JsonProperty(PropertyName = "license_key")]
        public string LicenseKey { get; set; }
        [JsonProperty(PropertyName = "country_code")]
        public string DialCode { get; set; }
        [JsonProperty(PropertyName = "tel_no")]
        public string Tel { get; set; }
    }

    public class GetAgentByTelNoRp {
        [JsonProperty(PropertyName = "data_list")]
        public List<GetAgentByTelNoModel> DataList { get; set; }
        [JsonProperty(PropertyName = "code")]
        public string Code { get; set; }
        [JsonProperty(PropertyName = "msg")]
        public string Msg { get; set; }
    }

    public class GetAgentByTelNoModel {
        [JsonProperty(PropertyName = "c_name")]
        public string wCName { get; set; }
        [JsonProperty(PropertyName = "e_name")]
        public string wEName { get; set; }
        [JsonProperty(PropertyName = "agent_code_in")]
        public string wAgentCodeIn { get; set; }
        [JsonProperty(PropertyName = "agent_code_src")]
        public string wAgentCode_Src { get; set; }
        [JsonProperty(PropertyName = "agent_type")]
        public string wType { get; set; }
        [JsonProperty(PropertyName = "account_type")]
        public string wAccountType { get; set; }
    }
}