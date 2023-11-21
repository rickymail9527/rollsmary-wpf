using System.Collections.Generic;

namespace RollsMary.Rolling.RollingService {
    public partial class GetRollingCenterLstResult {
        private bool __wIsSelected = false;
        public bool wIsSelected { get { return __wIsSelected; } set { __wIsSelected = value; RaisePropertyChanged("wIsSelected"); } }

        private List<GetRollingCenterDetailsLstResult> _wRollingCardSubList;
        public List<GetRollingCenterDetailsLstResult> wRollingCardSubList {
            get {

                return _wRollingCardSubList;
            }
            set {
                _wRollingCardSubList = value;
                RaisePropertyChanged("wRollingCardSubList");
            }
        }
    }

}
