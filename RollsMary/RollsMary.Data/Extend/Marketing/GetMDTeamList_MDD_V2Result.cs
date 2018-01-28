using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.MarketingContext {
    public partial class GetMDTeamList_MDD_V2Result {

        private string _wIsChecked = "N";

        [DataMember]
        public string wIsChecked {
            get { if (_wIsChecked == null) _wIsChecked = "N"; return _wIsChecked; }
            set { _wIsChecked = value; }
        }
    }
}
