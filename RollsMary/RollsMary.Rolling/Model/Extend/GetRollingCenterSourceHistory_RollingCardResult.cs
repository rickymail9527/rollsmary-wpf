namespace RollsMary.Rolling.RollingService {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public partial class GetRollingCenterSourceHistory_RollingCardResult {

        private string __wRemark;
        public string wRemark {
            get { return __wRemark; }
            set {
                __wRemark = value; RaisePropertyChanged("wRemark");
            }
        }


    }
}