using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.MarketingContext {
    public partial class GetMDTeamList_MDD_V2Result {

        private bool _wIsChecked = false;

        [DataMember]
        public bool wIsChecked {
            get { return _wIsChecked; }
            set { _wIsChecked = value; }
        }
    }
}
