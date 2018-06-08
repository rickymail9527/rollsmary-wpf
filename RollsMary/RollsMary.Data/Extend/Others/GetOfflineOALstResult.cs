using System;

namespace RollsMary.Data.DataContext.OthersContext {
    public partial class GetOfflineOALstResult {
        public DateTime? wReturnDateTime {
            get {
                if (wTranType == "SR" || wTranType == "IR" || wTranType == "CIR")
                    return wCurDateTime;
                else
                    return null;
            }
            set { }
        }

        public DateTime? wBorrowDatetime {
            get {
                if (wTranType == "SO" || wTranType == "IO" || wTranType == "CIO")
                    return wCurDateTime;
                else
                    return null;
            }
            set { }
        }
    }
}
