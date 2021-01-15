using RollsMary.Share.Models;
using System.Windows;

namespace RollsMary.Base.Model
{
    public class AgentRelatedOutstandingItemModel {
        public string wAgentCodeIn { get; set; }
        public string wAgentCode_Display { get; set; }
        public string wRelatedCName { get; set; }
        public string wRecIdentity { get; set; }
        public string wRecIdentityDisplay { get; set; }
        public string wAgentType { get; set; }
        public string wIsSameIDNo { get; set; }
        public string wIsSameDOB { get; set; }
        public string wIsManual { get; set; }
        public string wRecRuleDisplay { get; set; }
        public string wCustIdentityDisplay { get; set; }

        public decimal wOutstandingHKD { get; set; }
        public int wDayPassed { get; set; }
        public decimal wFreezeAmtHKD { get; set; }
        public string wOutstandingDisplay { get; set; }

        public string wLabelDisplay { get; set; }

        public Visibility wLabelVisibility { get { return string.IsNullOrEmpty(wLabelDisplay) ? Visibility.Collapsed : Visibility.Visible; } }
    }
}
