using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Place.PlaceService {
    public partial class GetCompWinLossTranDtl_ByCompWLTranRIDResult {

        private bool _CompEditable;

        public bool wCompEditable {
            get {
                return _CompEditable;
            }
            set {
                _CompEditable = value;
            }
        }

    }
}
