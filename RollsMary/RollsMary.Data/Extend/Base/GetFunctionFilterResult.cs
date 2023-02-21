using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.BaseContext {

    public partial class GetFunctionFilterResult {
        private string _wName_Display = "";

        [DataMember]
        public string wName_Display {
            get {
                if (string.IsNullOrEmpty(_wName_Display)) {
                    _wName_Display = "[" + wFilterGrp + "] " + wSeq + ". " + wName;
                }
                return _wName_Display;
            }
            set { _wName_Display = value; }
        }
    }
}