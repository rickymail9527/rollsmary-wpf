using System.Collections.Generic;
using System.Runtime.Serialization;
using System.Windows;

namespace RollsMary.Data.DataContext.VIPContext {
    public partial class GetVIPRollTranResult {
        [DataMember]
        private bool _wRollTranChecked = false;
        public bool wRollTranChecked {
            get { return _wRollTranChecked; }
            set { _wRollTranChecked = value; }
        }

    }
}
