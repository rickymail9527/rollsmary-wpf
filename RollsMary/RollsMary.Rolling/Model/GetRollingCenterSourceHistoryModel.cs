using System;
using System.ComponentModel;

namespace RollsMary.Rolling.Model {
    public class GetRollingCenterSourceHistoryModel : INotifyPropertyChanged {

        private string _wRowId;
        public string wRowId {
            get { return _wRowId; }
            set {
                _wRowId = value;
                OnPropertyChanged("wRowId");
            }
        }



        private string _wAgentCodeIn;
        public string wAgentCodeIn {
            get { return _wAgentCodeIn; }
            set {
                _wAgentCodeIn = value;
                OnPropertyChanged("wAgentCodeIn");
            }
        }

        private string _wAgentCode_Display;
        public string wAgentCode_Display {
            get { return _wAgentCode_Display; }
            set {
                _wAgentCode_Display = value;
                OnPropertyChanged("wAgentCode_Display");
            }
        }

        private string _wAgentCode;
        public string wAgentCode {
            get { return _wAgentCode; }
            set {
                _wAgentCode = value;
                OnPropertyChanged("wAgentCode");
            }
        }

        private string _wAgentCName;
        public string wAgentCName {
            get { return _wAgentCName; }
            set {
                _wAgentCName = value;
                OnPropertyChanged("wAgentCName");
            }
        }

        private string _wCurrCode;
        public string wCurrCode {
            get { return _wCurrCode; }
            set {
                _wCurrCode = value;
                OnPropertyChanged("wCurrCode");
            }
        }
        private string _wCardCode;
        public string wCardCode {
            get { return _wCardCode; }
            set {
                _wCardCode = value;
                OnPropertyChanged("wCardCode");
            }
        }
        private string _wCardStatus;
        public string wCardStatus {
            get { return _wCardStatus; }
            set {
                _wCardStatus = value;
                OnPropertyChanged("wCardStatus");
            }
        }

        private DateTime? _wInDateTime;
        public DateTime? wInDateTime {
            get { return _wInDateTime; }
            set {
                _wInDateTime = value;
                OnPropertyChanged("wInDateTime");
            }
        }

        private DateTime? _wOutDateTime;
        public DateTime? wOutDateTime {
            get { return _wOutDateTime; }
            set {
                _wOutDateTime = value;
                OnPropertyChanged("wOutDateTime");
            }
        }

        private DateTime? _wCurDateTime;
        public DateTime? wCurDateTime {
            get { return _wCurDateTime; }
            set {
                _wCurDateTime = value;
                OnPropertyChanged("wCurDateTime");
            }
        }
        private string _wType;
        public string wType {
            get { return _wType; }
            set {
                _wType = value;
                OnPropertyChanged("wType");
            }
        }

        private string _wSourceType;
        public string wSourceType {
            get { return _wSourceType; }
            set {
                _wSourceType = value;
                OnPropertyChanged("wSourceType");
            }
        }

        private decimal _wAmount;
        public decimal wAmount {
            get { return _wAmount; }
            set {
                _wAmount = value;
                OnPropertyChanged("wAmount");
            }
        }

        private decimal _wTotSetAmt;
        public decimal wTotSetAmt {
            get { return _wTotSetAmt; }
            set {
                _wTotSetAmt = value;
                OnPropertyChanged("wTotSetAmt");
            }
        }


        private decimal _wRollingKey;
        public decimal wRollingKey {
            get { return _wRollingKey; }
            set {
                _wRollingKey = value;
                OnPropertyChanged("wRollingKey");
            }
        }

        private decimal _wRolling;
        public decimal wRolling {
            get { return _wRolling; }
            set {
                _wRolling = value;
                OnPropertyChanged("wRolling");
            }
        }


        private string _wTranNo;
        public string wTranNo {
            get { return _wTranNo; }
            set {
                _wTranNo = value;
                OnPropertyChanged("wTranNo");
            }
        }
        private string _wGuid;
        public string wGuid {
            get { return _wGuid; }
            set {
                _wGuid = value;
                OnPropertyChanged("wGuid");
            }
        }

        private bool _IsSelected = false;
        public bool IsSelected {
            get { return _IsSelected; }
            set {
                _IsSelected = value;
                OnPropertyChanged("IsSelected");
                OnPropertyChanged("wTmpStatus");
            }
        }

        private bool _IsSuspend = false;
        public bool IsSuspend {
            get { return _IsSuspend; }
            set {
                _IsSuspend = value;
                OnPropertyChanged("IsSuspend");
                OnPropertyChanged("wTmpStatus");
            }
        }

        private char _wStatus;
        public char wStatus {
            get { return _wStatus; }
            set {
                _wStatus = value;
                OnPropertyChanged("wStatus");
            }
        }

        private string __wTmpStatus;
        public string wTmpStatus {
            get {
                if (IsSuspend && wCardStatus == "O") {
                    __wTmpStatus = "OR";
                } else {
                    __wTmpStatus = (wCardStatus ?? string.Empty).ToString();
                }

                return __wTmpStatus;
            }
            set { }
        }

        private string _wCanRtnLastMthRolling;
        public string wCanRtnLastMthRolling {
            get { return _wCanRtnLastMthRolling; }
            set {
                _wCanRtnLastMthRolling = value;
                OnPropertyChanged("wCanRtnLastMthRolling");
            }
        }

        private string _wIsCheckOutSettle;
        public string wIsCheckOutSettle {
            get { return _wIsCheckOutSettle; }
            set {
                _wIsCheckOutSettle = value;
                OnPropertyChanged("wIsCheckOutSettle");
            }
        }

        private string _wExchangeGuid;
        public string wExchangeGuid {
            get { return _wExchangeGuid; }
            set {
                _wExchangeGuid = value;
                OnPropertyChanged("wExchangeGuid");
            }
        }

        private bool _VisExchangeLogBtn;
        public bool VisExchangeLogBtn {
            get { return _VisExchangeLogBtn; }
            set {
                _VisExchangeLogBtn = value;
                OnPropertyChanged("VisExchangeLogBtn");
            }
        }

        private bool _VisReExchangeLogBtn;
        public bool VisReExchangeLogBtn {
            get { return _VisReExchangeLogBtn; }
            set {
                _VisReExchangeLogBtn = value;
                OnPropertyChanged("VisReExchangeLogBtn");
            }
        }

        private string _wRefNoBPlay;
        public string wRefNoBPlay {
            get { return _wRefNoBPlay; }
            set {
                _wRefNoBPlay = value;
                OnPropertyChanged("wRefNoBPlay");
            }
        }

        private string _wRefNoOperate;
        public string wRefNoOperate {
            get { return _wRefNoOperate; }
            set {
                _wRefNoOperate = value;
                OnPropertyChanged("wRefNoOperate");
            }
        }

        private string _wRefNoForeign;
        public string wRefNoForeign {
            get { return _wRefNoForeign; }
            set {
                _wRefNoForeign = value;
                OnPropertyChanged("wRefNoForeign");
            }
        }

        private bool _wIsSelected = false;
        public bool wIsSelected {
            get { return _wIsSelected; }
            set {
                _wIsSelected = value;
                OnPropertyChanged("wIsSelected");
            }
        }

        private bool _wHasPrint = false;
        public bool wHasPrint {
            get { return _wHasPrint; }
            set {
                _wHasPrint = value;
                OnPropertyChanged("wHasPrint");
            }
        }

        private string _wProgramName;
        public string wProgramName {
            get { return _wProgramName; }
            set {
                _wProgramName = value;
                OnPropertyChanged("wProgramName");
            }
        }

        private decimal _wNewAmt;
        public decimal wNewAmt {
            get { return _wNewAmt; }
            set {
                _wNewAmt = value;
                OnPropertyChanged("wNewAmt");
            }
        }

        private decimal _wOldAmt;
        public decimal wOldAmt {
            get { return _wOldAmt; }
            set {
                _wOldAmt = value;
                OnPropertyChanged("wOldAmt");
            }
        }

        public event PropertyChangedEventHandler PropertyChanged;

        private void OnPropertyChanged(string propertyName) {
            PropertyChangedEventHandler changed = PropertyChanged;
            if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
        }



    }
}
