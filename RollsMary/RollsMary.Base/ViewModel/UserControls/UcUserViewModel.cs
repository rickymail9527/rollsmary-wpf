using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcUserViewModel : ViewModelBase, IShortItem {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcUserViewModel>(TypeKey);
        }

        #region private properties
        private string __wDisplayTitle = "";
        //private string __wAgentCodeIn = "";
        //private string __wUsrAgentCodeIn = null;
        private string __wDisplayName = "";
        private long? __wUsrRid = null;
        private string __wDeptCd = string.Empty;

        private Service.BaseRepository __repository = new Service.BaseRepository();
        #endregion private properties

        public UcUserViewModel() {
            GetUsrLst();
        }

        #region commands

        private RelayCommand __selectionChangedCommand;
        public RelayCommand SelectionChangedCommand {
            get {
                if (__selectionChangedCommand == null) {
                    __selectionChangedCommand = new RelayCommand(SelectionChanged);
                }
                return __selectionChangedCommand;
            }
        }

        private RelayCommand<object> __keyCommand;
        public RelayCommand<object> KeyCommand {
            get {
                if (__keyCommand == null) { __keyCommand = new RelayCommand<object>((prarm) => KeyPress(prarm as string)); }
                return __keyCommand;
            }
        }

        private RelayCommand __textLostfocusCommand;
        public RelayCommand TextLostFocusCommand {
            get {
                if (__textLostfocusCommand == null) {
                    __textLostfocusCommand = new RelayCommand(OnTextLostFocusCommand);
                }
                return __textLostfocusCommand;
            }
        }

        private RelayCommand __textFocusCommand;
        public RelayCommand TextFocusCommand {
            get {
                if (__textFocusCommand == null) {
                    __textFocusCommand = new RelayCommand(OnTextFocusCommand);
                }
                return __textFocusCommand;
            }
        }

        #endregion commands

        #region getters and setters
        public bool IsPopupList { get { return (IsFocusText || IsFocusBtn || IsFocusLst) && !__isLockPopup; } }

        private bool __isFocusText = false;
        public bool IsFocusText {
            get { return __isFocusText; }
            set {
                Set(() => IsFocusText, ref __isFocusText, value);
                TextChanged(wDisplayTitle);
                //RaisePropertyChanged("IsPopupList");
            }
        }

        private bool __isFocusBtn = false;
        public bool IsFocusBtn {
            get { return __isFocusBtn; }
            set {
                Set(() => IsFocusBtn, ref __isFocusBtn, value);
                RaisePropertyChanged("IsPopupList");
            }
        }

        private bool __isFocusLst = false;
        public bool IsFocusLst {
            get { return __isFocusLst; }
            set {
                Set(() => IsFocusLst, ref __isFocusLst, value);
                RaisePropertyChanged("IsPopupList");
            }
        }

        private bool __isLockPopup = false;
        public bool IsLockPopup {
            get { return __isLockPopup; }
            set { Set(() => IsLockPopup, ref __isLockPopup, value); }
        }

        //public string wAgentCodeIn {
        //    get { return __wAgentCodeIn; }
        //    set {
        //        if (__wAgentCodeIn == value)
        //            return;
        //        Set(() => wAgentCodeIn, ref __wAgentCodeIn, value);
        //        wDisplayTitle = "";
        //        __wUsrAgentCodeIn = null;
        //        //GetUsrLst();
        //    }
        //}

        public string wDisplayTitle {
            get { return __wDisplayTitle; }
            set {
                Set(() => wDisplayTitle, ref __wDisplayTitle, value);
                TextChanged(value);
                //RaisePropertyChanged("wUsrAgentCodeIn");
                //if (UsrData != null) {
                //    wDisplayName = UsrData.wUsrCName;
                //    wUsrRid = UsrData.RowID;
                //}                    
            }
        }

        public long? wUsrRid {
            get { return __wUsrRid; }
            set {
                Set(() => wUsrRid, ref __wUsrRid, value);
            }
        }

        public string wDeptCd {
            get { return __wDeptCd; }
            set {
                Set(() => wDeptCd, ref __wDeptCd, value);
            }
        }

        public string wDisplayName {
            get { return __wDisplayName; }
            set {
                Set(() => wDisplayName, ref __wDisplayName, value);
            }
        }

        //public string wUsrAgentCodeIn {
        //    get {
        //        if (UsrDataFullLst != null) {
        //            if (UsrDataFullLst.Where(q => q.wUsrCName == wUsrCName).Any()) {
        //                return UsrDataFullLst.Where(q => q.wUsrCName == wUsrCName).FirstOrDefault().wAgentCodeIn;
        //            } else {
        //                return null;
        //            }
        //        }
        //        return null;
        //    }
        //    set {
        //        Set(() => wUsrAgentCodeIn, ref __wUsrAgentCodeIn, value);

        //        if (UsrDataFullLst != null) {
        //            if (UsrDataFullLst.Where(q => q.wAgentCodeIn == value).Any()) {
        //                wUsrCName = UsrDataFullLst.Where(q => q.wAgentCodeIn == value).FirstOrDefault().wUsrCName;
        //            }
        //        }
        //    }
        //}

        private Visibility _VisNameLabel = Visibility.Visible;
        public Visibility VisNameLabel {
            get { return _VisNameLabel; }
            set { Set(() => VisNameLabel, ref _VisNameLabel, value); }
        }


        private bool _isEnabled = true;
        public bool wIsEnabled {
            get { return _isEnabled; }
            set { Set(() => wIsEnabled, ref _isEnabled, value); }
        }

        private string _DeptFilter;
        public string wDeptFilter {
            get { return _DeptFilter; }
            set {
                Set(() => wDeptFilter, ref _DeptFilter, value);

                RaisePropertyChanged("UsrDataLst");
                RaisePropertyChanged("UsrDataFullLst");
            }
        }
        private long _TeamFilter;
        public long wTeamFilter {
            get { return _TeamFilter; }
            set {
                Set(() => wTeamFilter, ref _TeamFilter, value);

                RaisePropertyChanged("UsrDataLst");
                RaisePropertyChanged("UsrDataFullLst");
            }
        }

        private List<GetUser_UserControlResult> __UsrDataFullLst;
        public List<GetUser_UserControlResult> UsrDataFullLst {
            get {
                return __UsrDataFullLst;
            }
            set {
                Set(() => UsrDataFullLst, ref __UsrDataFullLst, value);

                if (UsrDataFullLst == null) {
                    UsrDataLst = null;
                } else {
                    UsrDataLst = new ObservableCollection<GetUser_UserControlResult>(UsrDataFullLst.Where(m => (m.wDept == wDeptFilter && m.wTeamRID == wTeamFilter) || string.IsNullOrEmpty(wDeptFilter)).ToList());
                    UsrDataLst = new ObservableCollection<GetUser_UserControlResult>(UsrDataLst.GroupBy(i => i.wUsrId).Select(g => g.First()).ToList());

                }

                RaisePropertyChanged("UsrDataLst");
                //UsrData = null;
            }
        }

        private ObservableCollection<GetUser_UserControlResult> __UsrDataLst;
        public ObservableCollection<GetUser_UserControlResult> UsrDataLst {
            get { return __UsrDataLst; }
            set { Set(() => UsrDataLst, ref __UsrDataLst, value); }
        }

        private GetUser_UserControlResult __UsrData;
        public GetUser_UserControlResult UsrData {
            get { return __UsrData; }
            set {
                Set(() => UsrData, ref __UsrData, value);
            }
        }


        private int __UsrDataIndex = -1;
        public int UsrDataIndex { get { return __UsrDataIndex; } set { Set(() => UsrDataIndex, ref __UsrDataIndex, value); } }


        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "UCAGENTUSER";
        }

        #endregion public functions

        #region private functions
        private void TextChanged(string pText) {
            pText = pText ?? "";
            if (UsrDataFullLst != null) {
                UsrDataLst = new ObservableCollection<GetUser_UserControlResult>(UsrDataFullLst.Where(q => (q.wDisplayTitle + q.wUsrCName).ToLower().Contains(pText.ToLower()) && ((q.wDept == wDeptFilter && q.wTeamRID == wTeamFilter) || string.IsNullOrEmpty(wDeptFilter))).ToList());
                UsrDataLst = new ObservableCollection<GetUser_UserControlResult>(UsrDataLst.GroupBy(i => i.wUsrId).Select(g => g.First()).ToList());
                if (UsrDataLst.Count > 0 && !__isLockPopup && IsPopupList) {
                    UsrDataIndex = 0;
                    //IsFocusLst = true;
                    RaisePropertyChanged("IsPopupList");
                } else {
                    RaisePropertyChanged("IsPopupList");
                }

                if (string.IsNullOrEmpty(pText)) {
                    ResetOnEmpty();
                }
            }
        }

        private void SelectionChanged() {
        }

        private void OnTextFocusCommand() {
            IsFocusText = true;
        }

        private void OnTextLostFocusCommand() {
            IsFocusText = false;
        }

        private void ResetOnEmpty() {
            wDisplayName = "";
            wUsrRid = 0;
            wDeptCd = string.Empty;
            UsrDataIndex = -1;
            UsrData = null;
        }

        private void KeyPress(string pKey) {
            if (UsrDataFullLst != null) {
                switch (pKey) {
                    case "Down":
                        if (!IsPopupList) {
                            wDisplayTitle = "";
                            TextChanged("");
                            UsrDataIndex = -1;
                            IsFocusLst = true;
                        }
                        if (UsrDataIndex >= UsrDataLst.Count) {
                            UsrDataIndex = UsrDataLst.Count;
                        } else {
                            if (IsPopupList)
                                UsrDataIndex++;
                        }
                        break;
                    case "Up":
                        if (UsrDataIndex > 0) {
                            UsrDataIndex--;
                        }
                        break;
                    case "Enter":
                        if (UsrData != null && IsPopupList) {
                            SetUsrData(UsrData.RowID);

                            if (UsrData != null) {
                                IsFocusText = false;
                                IsFocusBtn = false;
                                IsFocusLst = false;
                            }
                        } else {
                            wDisplayTitle = "";
                            IsFocusText = true;
                        }

                        break;
                    case "ShowList":
                        if (IsPopupList) {
                            TextChanged("");
                        } else {
                            wDisplayTitle = "";
                            TextChanged("");
                        }
                        break;
                    case "Btn_GotFocus":
                        IsFocusBtn = true;
                        break;
                    case "Btn_LostFocus":
                        IsFocusBtn = false;
                        break;
                    case "Lst_GotFocus":
                        IsFocusLst = true;
                        break;
                    case "Lst_LostFocus":
                        IsFocusLst = false;
                        break;

                    default:
                        break;
                }
            }
        }

        private void GetUsrLst() {
            IsBusy = true;

            try {
                GetUser_UserControlRp _rtn = __repository.GetUser_UserControl();
                if (_rtn.wLst != null) {
                    UsrDataFullLst = _rtn.wLst.ToList();
                } else {
                    UsrDataFullLst = null;
                }
            } finally {
                IsBusy = false;
            }

        }
        #endregion private functions

        public async void SetUsrDataAsync(long UsrRid) {
            if (UsrDataFullLst == null) {
                GetUser_UserControlRp _rtn = await __repository.GetUser_UserControlAsync();

                if (_rtn.msg == "OK") {
                    UsrDataFullLst = _rtn.wLst.ToList();
                    UsrData = UsrDataFullLst.Where(u => u.RowID == UsrRid).FirstOrDefault();
                    if (UsrData != null) {
                        wDisplayTitle = UsrData.wDisplayTitle;
                        wDisplayName = UsrData.wUsrCName;
                        wUsrRid = UsrData.RowID;
                        wDeptCd = UsrData.wDept;
                    } else {
                        wDisplayTitle = "";
                        wDisplayName = "";
                        wUsrRid = 0;
                        wDeptCd = string.Empty;
                    }
                }
            } else {
                UsrData = UsrDataFullLst.Where(u => u.RowID == UsrRid).FirstOrDefault();
                wDisplayTitle = UsrData == null ? "" : UsrData.wDisplayTitle;
                wDisplayName = UsrData == null ? "" : UsrData.wUsrCName;
                wUsrRid = UsrData == null ? 0 : UsrData.RowID;
                wDeptCd = UsrData == null ? string.Empty : UsrData.wDept;
            }
        }

        public void SetUsrData(long UsrRid) {
            if (UsrDataFullLst == null) {
                GetUser_UserControlRp _rtn = __repository.GetUser_UserControl();

                if (_rtn.msg == "OK") {
                    UsrDataFullLst = _rtn.wLst.ToList();
                    UsrData = UsrDataFullLst.Where(u => u.RowID == UsrRid).FirstOrDefault();
                    if (UsrData != null) {
                        wDisplayTitle = UsrData.wDisplayTitle;
                        wDisplayName = UsrData.wUsrCName;
                        wUsrRid = UsrData.RowID;
                        wDeptCd = UsrData.wDept;
                    } else {
                        wDisplayTitle = "";
                        wDisplayName = "";
                        wUsrRid = 0;
                        wDeptCd = string.Empty;
                    }
                }
            } else {
                UsrData = UsrDataFullLst.Where(u => u.RowID == UsrRid).FirstOrDefault();
                wDisplayTitle = UsrData == null ? "" : UsrData.wDisplayTitle;
                wDisplayName = UsrData == null ? "" : UsrData.wUsrCName;
                wUsrRid = UsrData == null ? 0 : UsrData.RowID;
                wDeptCd = UsrData == null ? string.Empty : UsrData.wDept;
            }
        }
        public void Reset() {
            ResetOnEmpty();
        }
        public ShortSearchPanelItemModel ToShortItem() {
            return new ShortSearchPanelItemModel() { ItemTitle = "", ItemValue = wDisplayTitle };
        }
    }


}
