using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Master.MasterService;
using RollsMary.Master.Service;
using RollsMary.Master.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;

namespace RollsMary.Master.ViewModel {
    public class ExcludeUserPopupViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            UcStaffVM.Cleanup();

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ExcludeUserPopupViewModel>(TypeKey);
        }


        private Service.MasterRepository __repository = new Service.MasterRepository();
        private bool _validated = false;

        /// <summary>
        /// Initializes a new instance of the PopupRollingConfirmViewMode class.
        /// </summary>
        public ExcludeUserPopupViewModel() {
            FunctionCd = ViewModelCode.EXCLUDEUSERPOPUP;
            TitleName = Lang.txtExcludeUser_Add;
        }



        public override void Preload() {

            //if (ParamIn is GetExcludeUserResult) {
            //    GetExcludeUserResult = (GetExcludeUserResult)ParamIn;
            //}


            GetExcludeUserResult = new GetExcludeUserResult();
            GetExcludeUserResult.RecordState = "I";

            UcStaffVM.wUsrRid = "";
            UcStaffVM.GetStaffInfo();

            base.Preload();
        }
        private string _actionType;



        private GetExcludeUserResult _GetExcludeUserResult;
        public GetExcludeUserResult GetExcludeUserResult {
            get {
                return _GetExcludeUserResult;
            }
            set {
                Set(() => GetExcludeUserResult, ref _GetExcludeUserResult, value);
            }
        }


        #region getters and setters
        public bool IsPopupList { get { return (IsFocusText || IsFocusBtn || IsFocusLst) && !__isLockPopup; } }

        private bool __isFocusText = false;
        public bool IsFocusText {
            get { return __isFocusText; }
            set {
                Set(() => IsFocusText, ref __isFocusText, value);
                //TextChanged(wDisplayTitle);
                RaisePropertyChanged("IsPopupList");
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


        private long? __wUsrRid = null;
        public long? wUsrRid {
            get { return __wUsrRid; }
            set {
                Set(() => wUsrRid, ref __wUsrRid, value);
            }
        }


        //private string _wUsrId = "";
        //public string wUsrId {
        //    get {
        //        return _wUsrId;
        //    }
        //    set {
        //        Set(() => wUsrId, ref _wUsrId, value);
        //        //TextChanged(value);
        //    }
        //}

        private string _wUsrCName = "";
        public string wUsrCName {
            get {
                return _wUsrCName;
            }
            set {
                Set(() => wUsrCName, ref _wUsrCName, value);
            }
        }

        private string _wDeptCd = "";
        public string wDeptCd {
            get {
                return _wDeptCd;
            }
            set {
                Set(() => wDeptCd, ref _wDeptCd, value);
            }
        }


        private string _wDeptDesc = "";
        public string wDeptDesc {
            get {
                return _wDeptDesc;
            }
            set {
                Set(() => wDeptDesc, ref _wDeptDesc, value);
            }
        }


        //private string _DeptFilter;
        //public string wDeptFilter {
        //    get { return _DeptFilter; }
        //    set {
        //        Set(() => wDeptFilter, ref _DeptFilter, value);

        //        RaisePropertyChanged("UsrDataLst");
        //        RaisePropertyChanged("UsrDataFullLst");
        //    }
        //}

        private List<GetUserDeptResult> __UsrDataFullLst;
        public List<GetUserDeptResult> UsrDataFullLst {
            get {
                return __UsrDataFullLst;
            }
            set {
                Set(() => UsrDataFullLst, ref __UsrDataFullLst, value);

                if (UsrDataFullLst == null) {
                    UsrDataLst = null;
                } else {
                    //UsrDataLst = new ObservableCollection<GetUserDeptResult>(UsrDataFullLst.Where(m => (m.wDept == wDeptFilter && m.wTeamRID == wTeamFilter) || string.IsNullOrEmpty(wDeptFilter)).ToList());
                    //UsrDataLst = new ObservableCollection<GetUserDeptResult>(UsrDataLst.GroupBy(i => i.wUsrId).Select(g => g.First()).ToList());

                }

                RaisePropertyChanged("UsrDataLst");
                //UsrData = null;
            }
        }

        private ObservableCollection<GetUserDeptResult> __UsrDataLst;
        public ObservableCollection<GetUserDeptResult> UsrDataLst {
            get { return __UsrDataLst; }
            set { Set(() => UsrDataLst, ref __UsrDataLst, value); }
        }

        private GetUserDeptResult __UsrData;
        public GetUserDeptResult UsrData {
            get { return __UsrData; }
            set {
                Set(() => UsrData, ref __UsrData, value);
            }
        }

        private UcStaffViewModel _UcStaffVM;
        public UcStaffViewModel UcStaffVM {
            get {
                if (_UcStaffVM == null) {
                    _UcStaffVM = new UcStaffViewModel();
                    _UcStaffVM.PropertyChanged += _UcStaffVM_PropertyChanged;
                }
                return _UcStaffVM;
            }
            set {
                Set(() => UcStaffVM, ref _UcStaffVM, value);
            }
        }


        #endregion getter and setter


        #region public functions

        #endregion



        #region private functions

        private void _UcStaffVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "UsrData":
                    OnUserChanged();
                    break;
            }
        }

        private void OnUserChanged() {
            SetUsrData();

            //Task.Run(() => {
            //    wDeptDesc = DepartmentLst.Options.Where(m => m.Key == UcStaffVM.UsrData.wDept).Select(s => s.wDescr).FirstOrDefault() ?? "";
            //    SetUsrData();
            //});
        }

        //private void TextChanged(string pText) {
        //    pText = pText ?? "";
        //    if (UsrDataFullLst != null) {
        //        UsrDataLst = new ObservableCollection<GetUserDeptResult>(UsrDataFullLst.Where(q => (q.wDisplayTitle + q.wUsrCName).ToLower().Contains(pText.ToLower()) && ((q.wDept == wDeptFilter && q.wTeamRID == wTeamFilter) || string.IsNullOrEmpty(wDeptFilter))).ToList());
        //        UsrDataLst = new ObservableCollection<GetUserDeptResult>(UsrDataLst.GroupBy(i => i.wUsrId).Select(g => g.First()).ToList());
        //        if (UsrDataLst.Count > 0 && !__isLockPopup && IsPopupList) {
        //            UsrDataIndex = 0;
        //            //IsFocusLst = true;
        //            RaisePropertyChanged("IsPopupList");
        //        } else {
        //            RaisePropertyChanged("IsPopupList");
        //        }

        //        if (string.IsNullOrEmpty(pText)) {
        //            ResetOnEmpty();
        //        }
        //    }
        //}

        #endregion

        #region ICommand

        private RelayCommand<object> __keyCommand;
        public RelayCommand<object> KeyCommand {
            get {
                if (__keyCommand == null) { __keyCommand = new RelayCommand<object>((param) => KeyPress(param as string)); }
                return __keyCommand;
            }
        }

        private RelayCommand<object> __SearchCommand;
        public RelayCommand<object> SearchCommand {
            get {
                if (__SearchCommand == null) { __SearchCommand = new RelayCommand<object>((param) => OnSearch()); }
                return __SearchCommand;
            }
        }

        private ICommand _CancelCommand;
        public ICommand CancelCommand {
            get {
                if (_CancelCommand == null) {

                    _CancelCommand = new RelayCommand<object>((param) => Cancel());
                }
                return _CancelCommand;
            }
        }


        private void KeyPress(string pKey) {
            //if (string.IsNullOrEmpty(UsrId)) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgMissData);

            //} else {

            switch (pKey) {
                //case "Down":
                //    if (!IsPopupList) {
                //        wDisplayTitle = "";
                //        TextChanged("");
                //        UsrDataIndex = -1;
                //        IsFocusLst = true;
                //    }
                //    if (UsrDataIndex >= UsrDataLst.Count) {
                //        UsrDataIndex = UsrDataLst.Count;
                //    } else {
                //        if (IsPopupList)
                //            UsrDataIndex++;
                //    }
                //    break;
                //case "Up":
                //    if (UsrDataIndex > 0) {
                //        UsrDataIndex--;
                //    }
                //    break;
                case "Enter":
                    SetUsrData();

                    //if (UsrData != null && IsPopupList) {
                    //    SetUsrData();

                    //    if (UsrData != null) {
                    //        IsFocusText = false;
                    //        IsFocusBtn = false;
                    //        IsFocusLst = false;
                    //    }
                    //} else {
                    //    wUsrId = "";
                    //    IsFocusText = true;
                    //}

                    break;
                //case "ShowList":
                //    if (IsPopupList) {
                //        TextChanged("");
                //    } else {
                //        wDisplayTitle = "";
                //        TextChanged("");
                //    }
                //    break;
                //case "Btn_GotFocus":
                //    IsFocusBtn = true;
                //    break;
                //case "Btn_LostFocus":
                //    IsFocusBtn = false;
                //    break;
                //case "Lst_GotFocus":
                //    IsFocusLst = true;
                //    break;
                //case "Lst_LostFocus":
                //    IsFocusLst = false;
                //    break;

                default:
                    break;
            }
            //}

        }


        private void OnSearch() {
            SetUsrData();
        }

        public async void SetUsrData() {
            if (UcStaffVM.UsrData == null) {
                wDeptDesc = "";
                return;
            }

            GetUserDeptRt _rt = new GetUserDeptRt() {
                pUserRID = UcStaffVM.UsrData.RowID,
                pUsrId = ""
                //pUserRID = 0,
                //pUsrId = UcStaffVM.UsrData.wUsrId,
            };
            GetUserDeptRp _rtn = await __repository.GetUserDept(_rt);

            if (_rtn.msg == "OK") {
                UsrData = _rtn.wLst.ToList().FirstOrDefault();
                if (UsrData != null) {
                    wUsrCName = UsrData.wUsrCName;
                    wDeptCd = UsrData.wDept;
                    wDeptDesc = UsrData.wDeptDesc;
                    wUsrRid = UsrData.RowID;
                } else {
                    wUsrCName = "";
                    wDeptDesc = "";
                    wUsrRid = 0;
                    wDeptCd = string.Empty;
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);

                }
            }

            //if (UsrDataFullLst == null) {
            //    GetUserDeptRt _rt = new GetUserDeptRt() {
            //        pUserRID = 0
            //    };
            //    GetUserDeptRp _rtn = await __repository.GetUserDept(_rt);

            //    if (_rtn.msg == "OK") {
            //        UsrDataFullLst = _rtn.wLst.ToList();
            //        UsrData = UsrDataFullLst.Where(u => u.RowID == UsrRid).FirstOrDefault();
            //        if (UsrData != null) {
            //            wUsrCName = UsrData.wUsrCName;
            //            wDeptCd = UsrData.wDept;
            //            wDeptDesc = UsrData.wDeptDesc;
            //            wUsrRid = UsrData.RowID;
            //        } else {
            //            wUsrCName = "";
            //            wDeptDesc = "";
            //            wUsrRid = 0;
            //            wDeptCd = string.Empty;
            //        }
            //    }
            //} else {
            //    UsrData = UsrDataFullLst.Where(u => u.RowID == UsrRid).FirstOrDefault();
            //    wUsrCName = UsrData == null ? "" : UsrData.wUsrCName;
            //    wDeptDesc = UsrData == null ? "" : UsrData.wDeptDesc;
            //    wUsrRid = UsrData == null ? 0 : UsrData.RowID;
            //    wDeptCd = UsrData == null ? string.Empty : UsrData.wDept;
            //}
        }


        public void Cancel() {

            base.Run_CloseCommand(PopupResultType.Success);
        }


        private ICommand _SubmitCommand;
        public ICommand SubmitCommand {
            get {
                if (_SubmitCommand == null) {

                    _SubmitCommand = new RelayCommand<object>((param) => Submit());
                }
                return _SubmitCommand;
            }
        }
        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            //if (pFunctionCd == ViewModelCode.EXCLUDEUSERPOPUP && pRtnType == PopupResultType.Success) {
            //    GetExcludeUserResult.OrgBankAccNum = GetExcludeUserResult.BankAccNum;
            //    ParamOut = new ModelBase() { bData = GetExcludeUserResult, bFunctionCd = ViewModelCode.EXCLUDEUSERPOPUPCONFIRM, bActionType = ParamIn.bActionType };
            //    base.Run_CloseCommand(PopupResultType.Success);

            //}
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }


        public void Submit() {
            if (UcStaffVM.UsrData == null) {
                //if (string.IsNullOrEmpty(UcStaffVM.wUsrRid)) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);

            } else {

                // Validation Check
                if (!CheckDuplication()) {
                    return;
                }

                //
                SetUsrData();

                if (string.IsNullOrEmpty(wDeptDesc)) {
                    ShowMessage(DialogType.Caution, Lang.global_msgErrRecordNotFound);
                    return;
                }

                GetExcludeUserResult.UserRID = UcStaffVM.UsrData.RowID;
                GetExcludeUserResult.wUsrId = UcStaffVM.UsrData.wUsrId;
                //GetExcludeUserResult.UserRID = wUsrRid ?? 0;
                //GetExcludeUserResult.wUsrId = wUsrId;
                GetExcludeUserResult.wCName = UcStaffVM.UsrData.wCName;
                GetExcludeUserResult.wDeptCd = UcStaffVM.UsrData.wDept;
                GetExcludeUserResult.wDeptDesc = wDeptDesc;
                GetExcludeUserResult.RecType = "AgentSummaryUserExculde";
                GetExcludeUserResult.RecStatus = "A";
                GetExcludeUserResult.RecordState = "I";
                GetExcludeUserResult.EffectiveDate = DateTime.Now;
                GetExcludeUserResult.UpdBy = base.UpdateUserRid ?? 0;
                GetExcludeUserResult.UpdDT = DateTime.Now;
                GetExcludeUserResult.CrtBy = base.UpdateUserRid ?? 0;
                GetExcludeUserResult.CrtTimestamp = DateTime.Now;


                if (!ShowDialogMessage("新增轄免名單用戶\n\n用戶登入名稱:" + GetExcludeUserResult.wUsrId + "\n用戶名稱:" + GetExcludeUserResult.wCName + " \n部門: " + GetExcludeUserResult.wDeptDesc, DialogType.Confirm)) {
                    return;
                }

                ParamOut = new ModelBase() { bData = GetExcludeUserResult, bFunctionCd = ViewModelCode.EXCLUDEUSERPOPUP };
                base.Run_CloseCommand(PopupResultType.Success);
            }
        }
        #endregion RelayCommand


        private bool CheckDuplication() {

            try {
                GetExcludeUserRt _rt = new GetExcludeUserRt() { pExcludeUserRID = 0, pUsrId = UcStaffVM.UsrData.wUsrId, bPageNum = 1, bPageSize = 999 };
                GetExcludeUserRp _u = __repository.GetExcludeUser(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        ShowMessage(DialogType.Information, Lang.txtMsgInfoRecordExisted);
                        return false;
                    } else
                        return true;

                } else
                    return false;
            } finally {

            }
        }

    }
}

