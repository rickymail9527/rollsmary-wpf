using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 18.6.5 Check For SetAgentProfileCreditSet   (Check 批額設定）
    /// </summary>
    public class CheckForSetAgentProfileCreditSetRt {
        private List<CheckForSetAgentProfileCreditSetModel> _agentProfileCreditSetData = new List<CheckForSetAgentProfileCreditSetModel>();
        [JsonProperty(PropertyName = "agentProfileCreditSetData")]
        public List<CheckForSetAgentProfileCreditSetModel> AgentProfileCreditSetData { get { return _agentProfileCreditSetData; } set { _agentProfileCreditSetData = value; } }
    }
    public class CheckForSetAgentProfileCreditSetModel {
        public string AgentCodeIn { get; set; }

        private List<CheckForSetAgentProfileCreditSetListModel> _List = new List<CheckForSetAgentProfileCreditSetListModel>();
        public List<CheckForSetAgentProfileCreditSetListModel> List { get { return _List; } set { _List = value; } }
    }
    public class CheckForSetAgentProfileCreditSetListModel {
        public string CurrCode { get; set; }
        public decimal? CreditAmtTemp { get; set; }
        public string CreditStatus { get; set; }
    }
}