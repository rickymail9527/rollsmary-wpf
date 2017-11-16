using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcAgentAuthViewModel : ViewModelBase, IShortItem {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcAgentAuthViewModel>(TypeKey);
        }

        #region private properties
        private string __wAuthCName = "";
        private string __wAgentCodeIn = "";
        private string __wAuthAgentCodeIn = null;

        private Service.BaseRepository __repository = new Service.BaseRepository();
        #endregion private properties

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
                TextChanged(wAuthCName);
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

        public string wAgentCodeIn {
            get { return __wAgentCodeIn; }
            set {
                if (__wAgentCodeIn == value)
                    return;
                Set(() => wAgentCodeIn, ref __wAgentCodeIn, value);
                wAuthCName = "";
                __wAuthAgentCodeIn = null;
                GetAuthLst();
            }
        }

        public string wAuthCName {
            get { return __wAuthCName; }
            set {
                Set(() => wAuthCName, ref __wAuthCName, value);
                TextChanged(value);
                RaisePropertyChanged("wAuthAgentCodeIn");
            }
        }

        public string wAuthAgentCodeIn {
            get {
                if (AuthDataFullLst != null) {
                    if (AuthDataFullLst.Where(q => q.wAuthCName == wAuthCName).Any()) {
                        return AuthDataFullLst.Where(q => q.wAuthCName == wAuthCName).FirstOrDefault().wAgentCodeIn;
                    } else {
                        return null;
                    }
                }
                return null;
            }
            set {
                Set(() => wAuthAgentCodeIn, ref __wAuthAgentCodeIn, value);

                if (AuthDataFullLst != null) {
                    if (AuthDataFullLst.Where(q => q.wAgentCodeIn == value).Any()) {
                        wAuthCName = AuthDataFullLst.Where(q => q.wAgentCodeIn == value).FirstOrDefault().wAuthCName;
                    }
                }
            }
        }

        private bool _isEnabled = true;
        public bool wIsEnabled {
            get { return _isEnabled; }
            set { Set(() => wIsEnabled, ref _isEnabled, value); }
        }


        private List<GetAgentAuth_UserControlResult> __AuthDataFullLst;
        public List<GetAgentAuth_UserControlResult> AuthDataFullLst {
            get { return __AuthDataFullLst; }
            set {
                Set(() => AuthDataFullLst, ref __AuthDataFullLst, value);

                if (AuthDataFullLst == null) {
                    AuthDataLst = null;
                } else {
                    AuthDataLst = new List<GetAgentAuth_UserControlResult>(AuthDataFullLst.ToList());
                }
            }
        }

        private List<GetAgentAuth_UserControlResult> __AuthDataLst;
        public List<GetAgentAuth_UserControlResult> AuthDataLst { get { return __AuthDataLst; } set { Set(() => AuthDataLst, ref __AuthDataLst, value); } }

        private GetAgentAuth_UserControlResult __AuthData;
        public GetAgentAuth_UserControlResult AuthData { get { return __AuthData; } set { Set(() => AuthData, ref __AuthData, value); } }


        private int __AuthDataIndex = -1;
        public int AuthDataIndex { get { return __AuthDataIndex; } set { Set(() => AuthDataIndex, ref __AuthDataIndex, value); } }


        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "UCAGENTAUTH";
        }

        #endregion public functions

        #region private functions
        private void TextChanged(string pText) {
            pText = pText ?? "";
            if (AuthDataFullLst != null) {
                AuthDataLst = new List<GetAgentAuth_UserControlResult>(AuthDataFullLst.Where(q => q.wAuthCName.ToLower().Contains(pText.ToLower())).ToList());
                if (AuthDataLst.Count > 0 && !__isLockPopup) {
                    RaisePropertyChanged("IsPopupList");
                } else {
                    RaisePropertyChanged("IsPopupList");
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

        private void KeyPress(string pKey) {
            if (AuthDataFullLst != null) {
                switch (pKey) {
                    case "Down":
                        if (!IsPopupList) {
                            wAuthCName = "";
                            TextChanged("");
                            AuthDataIndex = -1;
                        }
                        if (AuthDataIndex >= AuthDataLst.Count) {
                            AuthDataIndex = AuthDataLst.Count;
                        } else {
                            AuthDataIndex = AuthDataIndex + 1;
                        }
                        break;
                    case "Up":
                        if (AuthDataIndex > 0) {
                            AuthDataIndex = AuthDataIndex - 1;
                        }
                        break;
                    case "Enter":
                        if (AuthData != null) {
                            wAuthCName = AuthData.wAuthCName;
                        }
                        IsFocusText = false;
                        IsFocusBtn = false;
                        IsFocusLst = false;
                        break;
                    case "ShowList":
                        if (IsPopupList) {
                            TextChanged("");
                        } else {
                            wAuthCName = "";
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

        private async void GetAuthLst() {
            GetByAgentCodeIn_Base _rt = new GetByAgentCodeIn_Base() {
                pAgentCodeIn = __wAgentCodeIn
            };
            GetAgentAuth_UserControlRp _rtn = await __repository.GetAgentAuth_UserControlAsync(_rt);
            if (_rtn.wLst != null) {
                AuthDataFullLst = _rtn.wLst.ToList();

                if (__wAuthAgentCodeIn != null) {
                    if (AuthDataFullLst.Where(q => q.wAgentCodeIn == __wAuthAgentCodeIn).Any()) {
                        __isLockPopup = true;
                        wAuthCName = AuthDataFullLst.Where(q => q.wAgentCodeIn == __wAuthAgentCodeIn).FirstOrDefault().wAuthCName;
                        __isLockPopup = false;
                    }
                }
            } else {
                AuthDataFullLst = null;
            }
        }


        #endregion private functions

        public ShortSearchPanelItemModel ToShortItem() {
            return new ShortSearchPanelItemModel() { ItemTitle = "", ItemValue = wAuthCName };
        }
    }


}