using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetAccountInfoSettingRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }
    }

    public class GetAccountInfoSettingRp {
        private List<AccountInfoSetting> _Lst = new List<AccountInfoSetting>();

        [JsonProperty(PropertyName = "dataList")]
        public List<AccountInfoSetting> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class AccountInfoSetting
    {
        [JsonProperty(PropertyName = "actionType")]
        public string ActionType { get; set; }

        [JsonProperty(PropertyName = "isActive")]
        public bool IsActive { get; set; }
    }
}