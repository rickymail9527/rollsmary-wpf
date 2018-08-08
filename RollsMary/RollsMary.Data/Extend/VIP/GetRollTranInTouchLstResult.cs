using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.VIPContext {
    public partial class GetRollTranInTouchLstResult {
        [DataMember]
        private List<GetRollTranInTouchLst_HistoryResult> _wRollTranInTouchHistory;
        public List<GetRollTranInTouchLst_HistoryResult> wRollTranInTouchHistory {
            get { return _wRollTranInTouchHistory; }
            set { _wRollTranInTouchHistory = value; }
        }

        [DataMember]
        private bool _IsShowHistory = false;
        public bool IsShowHistory {
            get { return _IsShowHistory; }
            set { _IsShowHistory = value; }
        }

        [DataMember]
        private bool _wArrowUPVisible = false;
        public bool wArrowUPVisible {
            get {
                if (wWinLoss > 0)
                    _wArrowUPVisible = true;
                else
                    _wArrowUPVisible = false;

                return _wArrowUPVisible;
            }
            set { _wArrowUPVisible = value; }
        }

        [DataMember]
        private bool _wArrowDownVisible = false;
        public bool wArrowDownVisible {
            get {
                if (wWinLoss < 0)
                    _wArrowDownVisible = true;
                else
                    _wArrowDownVisible = false;

                return _wArrowDownVisible;
            }
            set { _wArrowDownVisible = value; }
        }

        [DataMember]
        private bool _wNoArrowVisible = false;
        public bool wNoArrowVisible {
            get {
                if (wWinLoss == 0)
                    _wNoArrowVisible = true;
                else
                    _wNoArrowVisible = false;

                return _wNoArrowVisible;
            }
            set { _wNoArrowVisible = value; }
        }


    }
}
