
namespace RollsMary.Base.BaseService {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public partial class GetFunctionSearchPanelResult {

        private string __wDisplayText = "";

        public string wDisplayText {
            get { return __wDisplayText; }
            set {
                if (!ReferenceEquals(__wDisplayText, value)) {
                    __wDisplayText = value;
                    this.RaisePropertyChanged("IsDisplay");
                }
            }
        }




    }
}