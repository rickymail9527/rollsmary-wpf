using System;
namespace RollsMary.Share.Models {
    /// <summary>
    /// 用於記錄Hit中的黑名單 
    /// </summary>
    public class AgentBlackListCheckModel {
        /*string pAgentName, string pAgentIDNo, DateTime? pAgentBirthDate, bool _pIsCheck*/
        public string pAgentName { get; set; }
        public string pAgentIDNo { get; set; }
        public DateTime? pAgentBirthDate { get; set; }
        public bool IsCheck { get; set; }
        public object CheckResult { get; set; }
    }
}
