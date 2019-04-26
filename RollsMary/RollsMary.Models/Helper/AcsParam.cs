using System;
using System.ComponentModel;
using System.Net.NetworkInformation;

using System.Xml.Serialization;

namespace RollsMary.Models {

    public class DualMonData {

        [XmlElement("wAgentCode")]
        public string wAgentCode { get; set; }

        [XmlElement("wAgentCName")]
        public string wAgentCName { get; set; }

        [XmlElement("wType")]
        public string wType { get; set; }

        [XmlElement("wTranType")]
        public string wTranType { get; set; }

        [XmlElement("wCurDateTime")]
        public DateTime wCurDateTime { get; set; }

        [XmlElement("wAmount")]
        public decimal? wAmount { get; set; }

        [XmlElement("wTotalAmount")]
        public decimal? wTotalAmount { get; set; }
    }

    public class AcsGlobalSrcParam {

        public DateTime? wTranDate { get; set; }

        public String wShift { get; set; }

        public String wAgentL1 { get; set; }

        public String wAgentL2 { get; set; }

        public String wAgentL3 { get; set; }
    }

    public class AcsGlobalCompInfo {

        public int wCompNo { get; set; }

        public string wCompCName { get; set; }

        public string wCageCode { get; set; }

        public string wCageCodeIn { get; set; }

        public string wCounter { get; set; }

        public DateTime? wInputDate { get; set; }

        public string wInputShift { get; set; }
    }

    public class AcsLoginInfo : INotifyPropertyChanged {

        public int? wRowId { get; set; }

        public bool wIsEnableLicense { get; set; }

        public string wSuperRole { get; set; }

        public string wExternalIPSite1 { get; set; }

        public string wExternalIPSite2 { get; set; }

        public string wExternalIP { get; set; }

        //public string wMacAddr { get; set; }
        public string wMachineName { get; set; }

        public string wMachineCode { get; set; }

        public string wCompGroup { get; set; }

        public string wCompGroupEng { get; set; }

        public string wCompGroupID { get; set; }

        public Int32 wCompMainNo { get; set; }

        public String wCompMainCName { get; set; }

        public String wCompMainEName { get; set; }

        public String wCageMainCodeIn { get; set; }

        public String wCageMainCode { get; set; }

        public String wCageMainCName { get; set; }

        public String wCageMainEName { get; set; }

        public Int32 wCompNo { get; set; }

        public bool wIsCardReaderSoundOn { get; set; }

        public short wRoomId { get; set; }

        public string wTel { get; set; }

        public String wCompCName { get; set; }

        public String wCompEName { get; set; }

        public String wCageCodeIn { get; set; }

        public String wCageCode { get; set; }

        public String wCageCName { get; set; }

        public String wCageEName { get; set; }

        public String wLocation { get; set; }

        public String wLocationName { get; set; }

        public String wCurrCode { get; set; }

        public String wCurrCName { get; set; }

        public String wCurrEName { get; set; }

        public int? wCageCount { get; set; }

        public int? wCurrCount { get; set; }

        public long? wUserRid { get; set; }

        public String wUserId { get; set; }

        public String wRoleCd { get; set; }

        public String wUsrSysLang { get; set; }

        public String wCounter { get; set; }

        public String wPeriodCodeIn { get; set; }

        public DateTime? wLoginDateTime { get; set; }

        public String wNeedCounter { get; set; }

        public String wYearMth { get; set; }

        public int? wPrintRow_Roll { get; set; }

        public int? wPrintRow_Exp { get; set; }

        public String wCompMainShortName { get; set; }

        public String wCompShortName { get; set; }

        public String wRollVer { get; set; }

        public String wDataMode { get; set; }

        public DateTime? wDateStartTime { get; set; }

        public DateTime? wDateEndTime { get; set; }

        public String wLineGrp { get; set; }

        public string wPrinterChipI { get; set; }

        public string wPrinterChipB { get; set; }

        public string wPrinterRolling { get; set; }

        public string wPrinterIOU { get; set; }

        public string wPrinterReport { get; set; }

        public string wPrinterExp { get; set; }

        public string wProgramVersion { get; set; }

        public string wProgramTitle { get; set; }

        public string wGroupMessage { get; set; }

        public string wCompMessage { get; set; }

        public string wLineGrpCompCName { get; set; }

        public string wLineGrpCompEName { get; set; }

        public string wCompLocation { get; set; }

        public string wCompLocationCode { get; set; }

        public string wCompLocationGrp { get; set; }

        public string wNotForRolling { get; set; }

        public string wExtLineGrp { get; set; }

        public int? wPwdExpiryDays { get; set; }

        public int? wACExpiryDays { get; set; }

        public string wSHRDeptHiddenModeOn { get; set; }

        public string wIsOverseaLocation { get; set; }

        //
        public bool wIsEnabledElite { get; set; }

        public decimal wOperateCompCommRate { get; set; }

        public bool wIsEnableCashRollSMS { get; set; }

        public string wIVRAgentCodeIn { get; set; }

        public string wIVRAgentCodeIn_AuthPerson { get; set; }

        public DateTime? wIVRUpdDt { get; set; }

        public bool wIsReportByWCF { get; set; }

        public string wDept { get; set; }

        public Int16 wUTCZone { get; set; }

        public string wTimeZoneId { get; set; }

        //private Dictionary<string, string> _compControlDict = new Dictionary<string, string>();
        //public Dictionary<string, string> CompControlDict {
        //    get { return _compControlDict; }
        //    set {
        //        _compControlDict = value;
        //    }
        //}
        //
        private DateTime? _inputDate;

        public DateTime? wInputDate {
            get { return _inputDate; }
            set {
                _inputDate = value;
                NotifyPropertyChanged("wInputDate");
            }
        }

        private string _inputShift;

        public String wInputShift {
            get { return _inputShift; }
            set {
                _inputShift = value;
                NotifyPropertyChanged("wInputShift");
                //SetValueToShiftLst();
            }
        }

        //
        private DateTime? _placeDate;

        public DateTime? wPlaceDate {
            get { return _placeDate; }
            set {
                _placeDate = value;
                NotifyPropertyChanged("wPlaceDate");
            }
        }

        //private void SetValueToShiftLst()
        //{
        //    if (_inputShift != null)
        //    {
        //        ShiftLst _shiftLst = new ShiftLst();
        //        GeneralStatus _rec = _shiftLst.Where(q => q.Key == _inputShift).FirstOrDefault();
        //        wListOfShift = _rec;
        //    }
        //}

        //private GeneralStatus _listOfShift;
        //public GeneralStatus wListOfShift
        //{
        //    get { return _listOfShift; }
        //    set
        //    {
        //        if (_listOfShift == value) return;
        //        _listOfShift = value;
        //        NotifyPropertyChanged("wListOfShift");
        //    }
        //}

        private string _needSync;

        public string wNeedSync {
            get { return _needSync; }
            set {
                _needSync = value;
                NotifyPropertyChanged("wNeedSync");
            }
        }

        private string _mainOnline;

        public string wMainOnline {
            get { return _mainOnline; }
            set {
                _mainOnline = value;
                NotifyPropertyChanged("wMainOnline");
            }
        }

        private string _syncNormal;

        public string wSyncNormal {
            get { return _syncNormal; }
            set {
                _syncNormal = value;
                NotifyPropertyChanged("wSyncNormal");
            }
        }

        private bool _inputPrvMode;

        public bool wInputPrvMode {
            get { return _inputPrvMode; }
            set {
                _inputPrvMode = value;
                NotifyPropertyChanged("wInputPrvMode");
            }
        }

        private bool _needRefresh;

        public bool wNeedRefresh {
            get { return _needRefresh; }
            set {
                _needRefresh = value;
                NotifyPropertyChanged("wNeedRefresh");
            }
        }

        private bool _isCounter;

        public bool wIsCounter {
            get { return _isCounter; }
            set {
                _isCounter = value;
                NotifyPropertyChanged("wIsCounter");
            }
        }

        private string _lastMthEndYearMth;

        public string wLastMthEndYearMth {
            get { return _lastMthEndYearMth; }
            set {
                _lastMthEndYearMth = value;
                NotifyPropertyChanged("wLastMthEndYearMth");
            }
        }

        // Declare the PropertyChanged event
        public event PropertyChangedEventHandler PropertyChanged;

        // NotifyPropertyChanged will raise the PropertyChanged event passing the
        // source property that is being updated.
        public void NotifyPropertyChanged(string propertyName) {
            if (PropertyChanged != null) {
                PropertyChanged(this, new PropertyChangedEventArgs(propertyName));
            }
        }

        public AcsLoginInfo() {
            this.wIsReportByWCF = true;
        }
    }

    public class AcsNetworkAvail {
        private static bool _online = false;

        public static void Setup() {
            // Initialize the online variable and set a NetworkChange handler
            SetupNetworkChange();
            //AcsShared.LoginInfo.wNetworkOnline = _online;
        }

        // method that gets called when the network changes
        private static void OnNetworkChange(object sender, EventArgs e) {
            if (NetworkInterface.GetIsNetworkAvailable()) {
                if (!_online) {
                    _online = true;
                    // do what is needed to GoOnline();
                }
            }
            else {
                if (_online) {
                    _online = false;
                    // do what is needed to GoOffline();
                }
            }
            //AcsShared.LoginInfo.wNetworkOnline = _online;
        }

        private static void SetupNetworkChange() {
            // Get current network availalability and store the
            // initial value of the online variable
            if (NetworkInterface.GetIsNetworkAvailable()) {
                _online = true;
                // do what is needed to GoOnline();
            }
            else {
                _online = false;
                // do what is needed to GoOffline();
            }

            // Now add a network change event handler to indicate
            // network availability
            NetworkChange.NetworkAddressChanged += new NetworkAddressChangedEventHandler(OnNetworkChange);
        }
    }
}