using RollsMary.Base.ViewModel.UserControls;
using RollsMary.EMI.EMIService;
using RollsMary.EMI.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;

namespace RollsMary.EMI.ViewModel {
    public class UsrChipTranWithdrawViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UsrChipTranWithdrawViewModel>(TypeKey);
        }

        #region properties
        private IEMIRepository _repository;
        #endregion

        #region Constructor
        public UsrChipTranWithdrawViewModel(IEMIRepository repository) {
            _repository = repository;
        }
        #endregion

        #region getters and setters
        private UcAmountViewModel __UcAmountVM;
        public UcAmountViewModel UcAmountVM {
            get {
                if (__UcAmountVM == null) {
                    __UcAmountVM = new UcAmountViewModel() { VisCurrCode = Visibility.Collapsed };
                    __UcAmountVM.PropertyChanged += __ucAmountVM_PropertyChanged;
                }
                return __UcAmountVM;
            }
            set { Set(() => UcAmountVM, ref __UcAmountVM, value); }
        }

        void __ucAmountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            if (e.PropertyName == "wAmount") {
                UsrChipTranResult.wSysRemark = string.Concat("[", "員工存卡", Lang.global_btnWithdraw, " ", UsrChipTranResult.wAgentCode_Display, " ", Lang.global_txtAmount10k, " ", Convert_10K(UcAmountVM.wAmount), " ", UcAmountVM.wCurrCodeCName, "]");
            }
        }

        private UcUserViewModel __ucUserVM;

        public UcUserViewModel UcUserVM {
            get {
                if (__ucUserVM == null) {
                    __ucUserVM = new UcUserViewModel();
                    __ucUserVM.PropertyChanged += __ucUserVM_PropertyChanged;
                }
                return __ucUserVM;
            }
        }

        void __ucUserVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "UsrData") {
                wTTLChipAmt = UcUserVM.UsrData == null ? 0 : UcUserVM.UsrData.wTTLChipAmt;
            }
        }

        private decimal __wTTLChipAmt = 0;
        public decimal wTTLChipAmt {
            get { return __wTTLChipAmt; }
            set { Set(() => wTTLChipAmt, ref __wTTLChipAmt, value); }
        }

        private bool __IsEnableNewRefNo = true;
        public bool IsEnableNewRefNo {
            get { return __IsEnableNewRefNo; }
            set { Set(() => IsEnableNewRefNo, ref __IsEnableNewRefNo, value); }
        }
        private bool __IsEnableNNChip = true;
        public bool IsEnableNNChip {
            get { return __IsEnableNNChip; }
            set { Set(() => IsEnableNNChip, ref __IsEnableNNChip, value); }
        }
        private Visibility _IsVisSpRefNo;
        public Visibility IsVisSpRefNo {
            get { return _IsVisSpRefNo; }
            set { Set(() => IsVisSpRefNo, ref _IsVisSpRefNo, value); }
        }
        private GetUsrChipTranResult _UsrChipTranResult;
        public GetUsrChipTranResult UsrChipTranResult {
            get { return _UsrChipTranResult; }
            set { Set(() => UsrChipTranResult, ref _UsrChipTranResult, value); }
        }
        private bool __IsFocused = false;
        public bool IsFocused {
            get { return __IsFocused; }
            set { Set(() => IsFocused, ref __IsFocused, value); }
        }
        private bool __IsNewFocused = false;
        public bool IsNewFocused {
            get { return __IsNewFocused; }
            set { Set(() => IsNewFocused, ref __IsNewFocused, value); }
        }
        private decimal __MaxNNChip = 0;
        public decimal MaxNNChip {
            get { return __MaxNNChip; }
            set { Set(() => MaxNNChip, ref __MaxNNChip, value); }
        }
        private decimal UcAmountMax = 0;
        //private string _TxtNewRefNo;
        //public string TxtNewRefNo {
        //    get { return _TxtNewRefNo; }
        //    set { Set(() => TxtNewRefNo, ref _TxtNewRefNo, value); }
        //}
        private bool IsSameRefNoloading = false;//用来判断是否调用过SameRefNo判断是否正在加载的sp
        private long? _authByUserRID;
        private string tableName = "";
        private bool IsCheckSecuss = false;
        private string Convert_10K(decimal? pvalue) {
            return ((decimal)new Amount10kConvertor().Convert(pvalue ?? 0, null, null, null)).ToString(Share.Global.Constants.ConstantString.STR_AMT_FORMAT);
        }
        /// <summary>
        /// 是否新增
        /// </summary>
        public bool IsPageActionNew {
            get {
                if (ParamIn == null) return true;
                return ParamIn.bActionType == ActionType.INSERT;
            }
        }
        #endregion

        #region ICommand
        //private ICommand _RefNo_LostFocusCommmand;
        //public ICommand RefNo_LostFocusCommmand {
        //    get {
        //        if (_RefNo_LostFocusCommmand == null) {
        //            _RefNo_LostFocusCommmand = new RelayCommand<string>((value) => OnRefNo_LostFocusCommmand(value));
        //        }
        //        return _RefNo_LostFocusCommmand;
        //    }
        //}
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.USRCHIPTRANWITHDRAW;
            ModuleTitle = "UsrChipTranWithdraw";
            TitleName = Lang.global_btnWithdraw + Lang.ChipTranTypeB;
            //SetDtlTitleName(Lang.txtUsrChipTran);
            base.Set_ViewModel();
        }
        public override void Preload() {
            TransferGuid = GenGuid("EMI");
            LoadData();
            base.Preload();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pFunctionCd == "USRCAPITALDEPOWITH" && pRtnType == PopupResultType.Success) {
                base.Run_CloseCommand();
            }
        }
        public override bool Before_SavePrintCommand() {
            decimal _maxCachChip = (UcAmountMax > 0) ? UcAmountMax : 0;
            decimal _maxMMChip = (MaxNNChip > 0) ? MaxNNChip : 0;

            var result = DoValidation(new Dictionary<string, bool>() {
                { Lang.global_msgErrCannotBeZero, UcAmountVM.wAmount == 0},
                { Lang.global_msgInfoAgentRequired, UcUserVM.UsrData == null },
                { Lang.global_msgErrAmountSmallerThanZero, UsrChipTranResult.wType == 'I' && UcAmountVM.wAmount < 0},
                { Lang.global_msgErrNewRefNoRequired, UsrChipTranResult.wType == 'I' && UcAmountVM.wAmount != _maxCachChip && IsEnableNewRefNo == true},
                { Lang.global_msgInfoPlsWaitForChecking, UsrChipTranResult.wType == 'I' && UcAmountVM.wAmount != _maxCachChip && IsSameRefNoloading == true},
            });
            return result && base.Before_SavePrintCommand();
        }

        public override bool Before_SaveCommand() {
            decimal _maxCachChip = (UcAmountMax > 0) ? UcAmountMax : 0;
            decimal _maxMMChip = (MaxNNChip > 0) ? MaxNNChip : 0;

            var result = DoValidation(new Dictionary<string, bool>() {
                { Lang.global_msgErrCannotBeZero, UcAmountVM.wAmount == 0},
                { Lang.global_msgInfoAgentRequired, UcUserVM.UsrData == null },
                { Lang.global_msgErrAmountSmallerThanZero, UsrChipTranResult.wType == 'I' && UcAmountVM.wAmount < 0},
                { Lang.global_msgErrNewRefNoRequired, UsrChipTranResult.wType == 'I' && UcAmountVM.wAmount != _maxCachChip && IsEnableNewRefNo == true},
                { Lang.global_msgInfoPlsWaitForChecking, UsrChipTranResult.wType == 'I' && UcAmountVM.wAmount != _maxCachChip && IsSameRefNoloading == true},
            });

            //if (UcAmountVM.wAmount == 0 && UsrChipTranResult.wNNChip == 0) {
            //    ShowMessage(DialogType.Error, Lang.global_msgErrCannotBeZero);
            //    return false;
            //}
            //else if (UsrChipTranResult.wType == 'I' && (UcAmountVM.wAmount < 0 || UsrChipTranResult.wNNChip < 0)) {
            //    ShowMessage(DialogType.Error, Lang.global_msgErrAmountSmallerThanZero);
            //    return false;
            //}
            //else if (UsrChipTranResult.wType == 'I' && string.IsNullOrEmpty(UsrChipTranResult.wNewRefNo.Trim()) &&
            //    (UcAmountVM.wAmount != _maxCachChip || UsrChipTranResult.wNNChip != _maxMMChip) && IsEnableNewRefNo == true) {
            //    ShowMessage(DialogType.Error, Lang.global_msgErrNewRefNoRequired);
            //}
            //else if (UsrChipTranResult.wType == 'I' && string.IsNullOrEmpty(UsrChipTranResult.wNewRefNo.Trim()) &&
            //    (UcAmountVM.wAmount != _maxCachChip || UsrChipTranResult.wNNChip != _maxMMChip) && IsSameRefNoloading == true) {
            //    ShowMessage(DialogType.Information, Lang.global_msgInfoPlsWaitForChecking);

            //}
            //else if (_authByUserRID == null) {
            //Check_ActionCodeProcess("UPDATE", new ModelBase() { });
            //if (IsCheckSecuss == false) {
            //    return false;
            //}
            //}
            return result && base.Before_SaveCommand();
        }
        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }
        public override void Run_SavePrintCommand() {
            SaveData(true);
            base.Run_SavePrintCommand();
        }
        #endregion

        #region private function
        private void LoadData() {
            if (ParamIn != null) {
                var _agentCodeIn = SysInfo.mSysTable.Where(m => m.wItemCode == "AGENTFORUSR").FirstOrDefault().wValue;
                var _agent = new UcAgentViewModel();
                _agent.wAgentCodeIn = _agentCodeIn;

                UsrChipTranResult = new GetUsrChipTranResult() {
                    wCompNo = 0,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wDate = LoginInfo.wInputDate ?? DateTime.UtcNow.AddHours(8),
                    wShift = string.IsNullOrEmpty(LoginInfo.wInputShift) ? new char() : LoginInfo.wInputShift.First(),
                    wCounter = LoginInfo.wCounter,
                    wOrgDate = LoginInfo.wInputDate ?? DateTime.UtcNow.AddHours(8),
                    wDepositor = UcUserVM.wDisplayName,
                    wAgentCodeIn = _agentCodeIn,
                    wAgentCode_Display = _agent.wAgentCode_DisPlay,
                    wTranType = "CR",
                    wType = 'B',//這裡舊版是直接賦值的，可是_data.wType是string,這里就先轉換一下
                    wTotSetAmt_Cash = 0,
                    wStatus = 'O',
                    wLineGrp = LoginInfo.wLineGrp,
                    wCurrCode = UcAmountVM.wCurrCode
                };

                UcAmountVM.wAmountHKD = 0;
            }
        }

        private void SaveData(bool isPrint = false) {
            UsrChipTranResult.wShift = string.IsNullOrEmpty(LoginInfo.wInputShift) ? new char() : LoginInfo.wInputShift.First();
            UsrChipTranResult.wCounter = LoginInfo.wCounter;
            UsrChipTranResult.wUpdBy = base.UpdateUserRid ?? 0;
            UsrChipTranResult.wCurDateTime = DateTime.UtcNow.AddHours(8);
            UsrChipTranResult.wUpdDt = DateTime.UtcNow.AddHours(8);
            UsrChipTranResult.wFxRate = UcAmountVM.wFxRate;
            UsrChipTranResult.wPeriodCodeIn = LoginInfo.wPeriodCodeIn;
            UsrChipTranResult.wCashChip = Math.Round(UcAmountVM.wAmount);
            UsrChipTranResult.wTotalAmount = UsrChipTranResult.wCashChip;
            UsrChipTranResult.wUsrRid = UcUserVM.UsrData.RowID;
            UsrChipTranResult.wCompNo = LoginInfo.wCompNo;
            UsrChipTranResult.wCageCodeIn = LoginInfo.wCageCodeIn;
            UsrChipTranResult.wActualAmount = Math.Round(UcAmountVM.wAmount);

            var _Lst = new List<GetUsrChipTranResult>();
            _Lst.Add(UsrChipTranResult);

            SetUsrChipTranWithdrawRt _rt = new SetUsrChipTranWithdrawRt() {
                pData = _Lst.ToArray(),
                pTryRun = 'Y',
                pIsPrint = isPrint,
                pUpdBy = UpdateUserRid ?? 0,
                pAuthBy = UpdateAuthRid ?? 0,
                pUsrRid = UcUserVM.UsrData.RowID,
                bMainCompNo = LoginInfo.wCompMainNo,
                bMainCageCodeIn = LoginInfo.wCageMainCodeIn,
                bMainCounter = LoginInfo.wCounterMain
            };

            CreatePopup(typeof(View.Popup.UsrPreviewDepositWithdrawView), ViewModelCode.USRCHIPTRANWITHDRAW,
                    new ModelBase {
                        bData = _rt,
                        bActionType = ActionType.UPDATE,
                        bFunctionCd = ViewModelCode.USRCHIPTRANWITHDRAW
                    }, false, ActionType.UPDATE, true, false);


            //調用完成之後
            if (UsrChipTranResult.wType == 'B') {
                //未處理
                if (LoginInfo.wIsCounter) {
                    Func.SendMoniterMessage(new DualMonDataModel() {
                        wAgentCode = UsrChipTranResult.wAgentCode,
                        wAgentCName = UsrChipTranResult.wAgentCName,
                        wType = "CHIP_B",
                        wTranType = UsrChipTranResult.wTranType,
                        wAmount = (UsrChipTranResult.wTotalAmount),
                        wTotalAmount = null
                    });
                }
            }

            ////這裡差SMS
            //GetUsrChipTranResult _data = new GetUsrChipTranResult();
            //Int64 _RowID = 0;
            //if (Int64.TryParse(UsrChipTranResult.wNewRefNo, out _RowID) == true) {
            //    _data.RowID = !string.IsNullOrEmpty(UsrChipTranResult.wNewRefNo) ? _RowID : UsrChipTranResult.RowID;
            //    _data.wAgentCodeIn = UsrChipTranResult.wAgentCodeIn;
            //    _data.wType = UsrChipTranResult.wType;
            //}
            //if (SysInfo.GetLoginInfoCtrlParam("IS_ENABLE_SMS_MULTLANG") == "Y") {
            //    string _guid = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_CHIP_BATCHNO);
            //    //這裡差SMS
            //}
        }

        //private async void OnRefNo_LostFocusCommmand(string Name) {
        //    if (UsrChipTranResult != null) {
        //        if (UsrChipTranResult.wType == 'I' && !string.IsNullOrEmpty(UsrChipTranResult.wRefNo)) {
        //            System.Text.RegularExpressions.Regex r = new System.Text.RegularExpressions.Regex("^[a-zA-Z0-9]*$");
        //            if (r.IsMatch(UsrChipTranResult.wRefNo)) {
        //                GetUsrChipTranWithSameRefNoRt _rt = new GetUsrChipTranWithSameRefNoRt();
        //                _rt.pRefNo = UsrChipTranResult.wRefNo;
        //                _rt.pRowID = UsrChipTranResult.RowID;
        //                IsSameRefNoloading = true;
        //                GetUsrChipTranWithSameRefNoRp _rp = await _repository.GetUsrChipTranWithSameRefNo(_rt);
        //                if (_rp.wRecordCount > 0) {
        //                    ShowMessage(DialogType.Caution, Lang.txtMsgInfoSameRefNo);
        //                    UsrChipTranResult.wNewRefNo = "";
        //                    IsNewFocused = true;
        //                }
        //                IsSameRefNoloading = false;
        //            }
        //            else {
        //                if (Name == "tbRefNo") {
        //                    IsFocused = true;
        //                    UsrChipTranResult.wRefNo = string.Empty;
        //                }
        //                else if (Name == "tbNewRefNo") {
        //                    IsNewFocused = true;
        //                    UsrChipTranResult.wNewRefNo = string.Empty;
        //                }
        //                ShowMessage(DialogType.Information, Lang.txtMsgInfoRefNoOnlyAlphaNumeric);
        //            }
        //        }
        //    }
        //}

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "UPDATE") {
                if (base.UpdateAuthRid != null) {
                    _authByUserRID = UsrChipTranResult.wAuthBy = base.UpdateAuthRid ?? 0;
                    IsCheckSecuss = true;
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgErrWrongAuthBy);
                    IsCheckSecuss = false;
                }
            }
        }
        #endregion
    }
}
