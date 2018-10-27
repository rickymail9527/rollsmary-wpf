using Microstar.Navigator.MvvmSharp;
using System.Windows.Media;

namespace RollsMary.VIP.Model {
    public class BirthdayDailyModel : MvvmObserver {
        public string GiftTypeName { get; set; }

        public Brush GiftTypeColor { get; set; }

        public string AgentCode_Display { get; set; }

        public string AgentName { get; set; }

        public string PersonName { get; set; }

        public string GiftStatusName { get; set; }

        public Brush GiftStatusColor { get; set; }

        public string AgentIdentityName { get; set; }

        public Brush AgentIdentityColor { get; set; }

        public string FollowDeptName { get; set; }

        public Brush FollowDeptColor { get; set; }

        public string FollowTeamName { get; set; }

        public string FollowUsrName { get; set; }
    }
}
