using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.BaseContext {
    public partial class GetIVRAuthPersonResult {
        private bool _wHasAppCheck = false;

        [DataMember]
        public bool wHasAppCheck {
            get {
                return _wHasAppCheck;
            }
            set { _wHasAppCheck = value; }
        }
    }
}
