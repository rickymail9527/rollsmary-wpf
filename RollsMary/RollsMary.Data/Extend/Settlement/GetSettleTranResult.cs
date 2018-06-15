using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.SettlementContext {

    public partial class GetSettleTranResult {
        private string _wCommStr;

        [DataMember]
        public string wCommStr {
            get { return _wCommStr; }
            set { _wCommStr = value; }
        }

        private bool _wIsChecked;

        [DataMember]
        public bool wIsChecked {
            get { return this._wIsChecked; }
            set { this._wIsChecked = value; }
        }
    }
}