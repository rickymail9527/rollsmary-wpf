using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    public class CheckForSetAgentProfileDownConditionSetRt {

        private List<CheckForSetAgentProfileDownConditionSetModel> _agentProfileDownConditionSetData = new List<CheckForSetAgentProfileDownConditionSetModel>();
        [JsonProperty(PropertyName = "agentProfileDownConditionSetData")]
        public List<CheckForSetAgentProfileDownConditionSetModel> AgentProfileDownConditionSetData { get { return _agentProfileDownConditionSetData; } set { _agentProfileDownConditionSetData = value; } }

    }

    public class CheckForSetAgentProfileDownConditionSetModel {
        public string AgentCodeIn { get; set; }
        public string IsDefaultSetting { get; set; }
        public string IsBeforeMarkerNotify { get; set; }
        public decimal CreditAmt { get; set; }
        public string CreditStatus { get; set; }
        public string IsHoldCredit { get; set; }
        public int MarkerReturnDay { get; set; }
        public string IsMappingAssistantContact { get; set; }
        public string IsChipIOrCashNotify { get; set; }
        public string IsReceiveCashCheckInSMS { get; set; }
        // public string IsReceiveCashCheckOutSMS { get; set; }
        public string IsReceivePromoSMS { get; set; }

    }
}