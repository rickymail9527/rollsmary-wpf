using GalaSoft.MvvmLight;
using System.Collections.Generic;
using System.ComponentModel;
using System.Runtime.CompilerServices;

namespace RollsMary.Accounting.Model {
    public class GrpValuesModel : ObservableObject {

        private long _wCompGrp;
        public long wCompGrp {
            get {
                return _wCompGrp;
            }
            set {
                Set(() => wCompGrp, ref _wCompGrp, value);
            }
        }

        private string _wCompGrpName;
        public string wCompGrpName {
            get {
                return _wCompGrpName;
            }
            set {
                Set(() => wCompGrpName, ref _wCompGrpName, value);
            }
        }

        private string _wDiplayGrpName;
        public string wDiplayGrpName {
            get {
                return _wDiplayGrpName;
            }
            set {
                Set(() => wDiplayGrpName, ref _wDiplayGrpName, value);
            }
        }
    }
}
