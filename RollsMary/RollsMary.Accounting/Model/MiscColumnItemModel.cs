using GalaSoft.MvvmLight;

namespace RollsMary.Accounting.Model {
    public class MiscColumnItemModel : ObservableObject {
        private long _wRid;
        public long wRid {
            get { return _wRid; }
            set { Set(() => wRid, ref _wRid, value); }
        }

        private int _wCompNo;
        public int wCompNo {
            get { return _wCompNo; }
            set { Set(() => wCompNo, ref _wCompNo, value); }
        }

        private string _wCompName;
        public string wCompName {
            get { return _wCompName; }
            set { Set(() => wCompName, ref _wCompName, value); }
        }

        private int _wSortSeq;
        public int wSortSeq {
            get { return _wSortSeq; }
            set { Set(() => wSortSeq, ref _wSortSeq, value); }
        }

        private long _wAccountingMiscItemRid;
        public long wAccountingMiscItemRid {
            get { return _wAccountingMiscItemRid; }
            set { Set(() => wAccountingMiscItemRid, ref _wAccountingMiscItemRid, value); }
        }

        private string _wItemCName;
        public string wItemCName {
            get { return _wItemCName; }
            set { Set(() => wItemCName, ref _wItemCName, value); }
        }

        private string _wCurrCode;
        public string wCurrCode {
            get { return _wCurrCode; }
            set { Set(() => wCurrCode, ref _wCurrCode, value); }
        }

        private string _wRollType;
        public string wRollType {
            get { return _wRollType; }
            set { Set(() => wRollType, ref _wRollType, value); }
        }

        private decimal _wAmt;
        public decimal wAmt {
            get { return _wAmt; }
            set { Set(() => wAmt, ref _wAmt, value); }
        }
        /*
        private string _wStringFormat;
        public string wStringFormat {
            get { return _wStringFormat; }
            set { Set(() => wStringFormat, ref _wStringFormat, value); }
        }*/
    }
}
