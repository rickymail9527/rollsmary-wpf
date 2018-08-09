

using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.RollingContext {

    public partial class GetRollingCenterSourceHistoryResult {


        private bool _wIsSelected = false;
        [DataMember]
        public bool wIsSelected {
            get {

                return _wIsSelected;
            }
            set { _wIsSelected = value; }
        }
    }
}