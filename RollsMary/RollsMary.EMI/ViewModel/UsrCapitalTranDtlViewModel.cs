using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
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
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.EMI.ViewModel {
    public class UsrCapitalTranDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUserVM != null) {
                __ucUserVM.PropertyChanged -= __ucUserVM_PropertyChanged;
                __ucUserVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UsrCapitalTranDtlViewModel>(TypeKey);
        }

        private EMIRepository __repository = new EMIRepository();
        private ObservableCollection<GetUsrCapitalTranResult> __CapitalTranLstResult = new ObservableCollection<GetUsrCapitalTranResult>();
        private long __custExternalRollDtlRowID = 0;

        private struct CapitalAction {
            public const string WITHDRAWAL = "WITHDRAWAL";
            public const string DEPOSIT = "DEPOSIT";
            public const string EDIT = "EDIT";
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.USRCAPITALTRANDTL;
            ModuleTitle = Lang.txtUsrCapitalTran;
            TitleName = Lang.txtUsrCapitalTran;
            base.Set_ViewModel();
        }
        public override void Preload() {

            if (ParamIn != null) {
                CapitalTranResult = new GetUsrCapitalTran_Store_RefNoResult();
                __InitCapitalTranModel();

                if (ParamIn.bActionType == ActionType.INSERT) {
                    IsInsertMode = true;
                    IsWithdrawMode = false;
                    EnableSysRemark = true;
                    CapitalTranResult.wDate = LoginInfo.wInputDate ?? DateTime.Today;
                    CapitalTranResult.wOrgDate = DateTime.Today;
                    CapitalTranResult.wRate = 1;
                    CapitalTranResult.wDayIssueInterest = (short)DateTime.Today.Day;
                    CapitalActionType = CapitalAction.DEPOSIT;
                    //if (ParamIn is ModelBase) {
                    //    __ucUserVM.wAgentCodeIn = (ParamIn as ModelBase).bAgentCodeIn;
                    //}
                } else if (ParamIn.bActionType == ActionType.UPDATE) {
                    CapitalActionType = CapitalAction.WITHDRAWAL;
                    IsInsertMode = false;
                    IsWithdrawMode = true;
                    EnableSysRemark = true;
                } else if (ParamIn.bActionType == ActionType.EDIT) {
                    CapitalActionType = CapitalAction.EDIT;
                    IsInsertMode = false;
                    IsWithdrawMode = false;
                    EnableSysRemark = false;
                }
                //VisCapitalF = Visibility.Collapsed;
                #region Comment
                //if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_M_DTL) {
                //    // TitleName = Lang.txtCapitalTranM;
                //    this.SetDtlTitleName(Lang.txtCapitalTranM);
                //    base.FunctionCd = ViewModelCode.CAPITALTRAN_M_DTL;
                //    ModuleTitle = Lang.txtCapitalTranM;
                //    this.capitalType = 'M';
                //    VisCapitalM = Visibility.Visible;
                //    VisCapitalH = Visibility.Collapsed;
                //} else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_H_DTL) {
                //    // TitleName = Lang.txtCapitalTranH;
                //    this.SetDtlTitleName(Lang.txtCapitalTranH);
                //    base.FunctionCd = ViewModelCode.CAPITALTRAN_H_DTL;
                //    ModuleTitle = Lang.txtCapitalTranH;
                //    this.capitalType = 'H';
                //    VisCapitalH = Visibility.Visible;
                //    VisCapitalM = Visibility.Collapsed;
                //} else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_M_DTL_WD) {
                //    //TitleName = Lang.txtCapitalTranM;
                //    this.SetDtlTitleName(Lang.txtCapitalTranM);
                //    base.FunctionCd = ViewModelCode.CAPITALTRAN_M_DTL;
                //    ModuleTitle = Lang.txtCapitalTranM;
                //    this.capitalType = 'M';
                //    CapitalActionType = CapitalAction.WITHDRAWAL;
                //} else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_H_DTL_WD) {
                //    //TitleName = Lang.txtCapitalTranH;
                //    this.SetDtlTitleName(Lang.txtCapitalTranH);
                //    base.FunctionCd = ViewModelCode.CAPITALTRAN_H_DTL;
                //    ModuleTitle = Lang.txtCapitalTranH;
                //    this.capitalType = 'H';
                //    CapitalActionType = CapitalAction.WITHDRAWAL;
                //} else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_F_DTL_WD) {
                //    //TitleName = Lang.txtCapitalTranFDtl;
                //    this.SetDtlTitleName(Lang.txtCapitalTranFDtl);
                //    base.FunctionCd = ViewModelCode.CAPITALTRAN_F_DTL;
                //    ModuleTitle = Lang.txtCapitalTranFDtl;
                //    this.capitalType = 'F';
                //    CapitalActionType = CapitalAction.WITHDRAWAL;
                //} else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_FF_DTL_WD) {
                //    //TitleName = Lang.txtCapitalTranFFDtl;
                //    this.SetDtlTitleName(Lang.txtCapitalTranFFDtl);
                //    base.FunctionCd = ViewModelCode.CAPITALTRAN_FF_DTL;
                //    ModuleTitle = Lang.txtCapitalTranFFDtl;
                //    this.capitalType = 'F';
                //    CapitalActionType = CapitalAction.WITHDRAWAL;
                //} else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_FY_DTL_WD) {
                //    // TitleName = Lang.txtCapitalTranFYDtl;
                //    this.SetDtlTitleName(Lang.txtCapitalTranFYDtl);
                //    base.FunctionCd = ViewModelCode.CAPITALTRAN_FY_DTL;
                //    ModuleTitle = Lang.txtCapitalTranFYDtl;
                //    this.capitalType = 'F';
                //    CapitalActionType = CapitalAction.WITHDRAWAL;
                //} else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_F_DTL) {
                //    // TitleName = Lang.txtCapitalTranFDtl;
                //    this.SetDtlTitleName(Lang.txtCapitalTranFDtl);
                //    base.FunctionCd = ViewModelCode.CAPITALTRAN_F_DTL;
                //    ModuleTitle = Lang.txtCapitalTranFDtl;
                //    this.capitalType = 'F';
                //    this.wMType = "IOU";
                //    VisCapitalF = Visibility.Visible;
                //} else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_FF_DTL) {
                //    //TitleName = Lang.txtCapitalTranFDtl;
                //    this.SetDtlTitleName(Lang.txtCapitalTranFDtl);
                //    base.FunctionCd = ViewModelCode.CAPITALTRAN_FF_DTL;
                //    ModuleTitle = Lang.txtCapitalTranFDtl;
                //    this.capitalType = 'F';
                //    this.wMType = "F";
                //    VisCapitalF = Visibility.Visible;
                //} else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_FY_DTL) {
                //    //TitleName = Lang.txtCapitalTranFDtl;
                //    this.SetDtlTitleName(Lang.txtCapitalTranFDtl);
                //    base.FunctionCd = ViewModelCode.CAPITALTRAN_FY_DTL;
                //    ModuleTitle = Lang.txtCapitalTranFDtl;
                //    this.capitalType = 'F';
                //    this.wMType = "Y";
                //    VisCapitalF = Visibility.Visible;
                //} else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_C_DTL) {
                //    //TitleName = Lang.txtCapitalTranCDtl;
                //    this.SetDtlTitleName(Lang.txtCapitalTranCDtl);
                //    base.FunctionCd = ViewModelCode.CAPITALTRAN_C_DTL;
                //    ModuleTitle = Lang.txtCapitalTranCDtl;
                //    this.capitalType = 'C';
                //} else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_O_DTL) {
                //    // TitleName = Lang.txtCapitalTranODtl;
                //    this.SetDtlTitleName(Lang.txtCapitalTranODtl);
                //    base.FunctionCd = ViewModelCode.CAPITALTRAN_O_DTL;
                //    ModuleTitle = Lang.txtCapitalTranODtl;
                //    this.capitalType = 'O';
                //} else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_S_DTL) {
                //    // TitleName = Lang.txtCapitalTranSDtl;
                //    this.SetDtlTitleName(Lang.txtCapitalTranSDtl);
                //    base.FunctionCd = ViewModelCode.CAPITALTRAN_S_DTL;
                //    ModuleTitle = Lang.txtCapitalTranSDtl;
                //    this.capitalType = 'S';
                //} else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_Y_DTL) {
                //    //TitleName = Lang.txtCapitalTranYDtl;
                //    this.SetDtlTitleName(Lang.txtCapitalTranYDtl);
                //    base.FunctionCd = ViewModelCode.CAPITALTRAN_Y_DTL;
                //    ModuleTitle = Lang.txtCapitalTranYDtl;
                //    this.capitalType = 'Y';
                //}
                #endregion
            }

            foreach (CommandLst command in Enum.GetValues(typeof(CommandLst))) {
                Set_CommandEnable(command, true, false);
            }
            if (ParamIn != null && ParamIn.bActionType == ActionType.INSERT) {
                Set_CommandEnable(CommandLst.PrintCommand, false);
            }

            SetCompControlVisibility();
            if (LoginInfo.wLineGrp == "")
                wRateEnable = false;
            LoadData();
            LoadUsrRequestLstData();
            base.Preload();
        }

        private ObservableCollection<GetUsrDepositWithdrawRequestResult> _DepositWithdrawRequestResult;
        public ObservableCollection<GetUsrDepositWithdrawRequestResult> DepositWithdrawRequestResult {
            get { return _DepositWithdrawRequestResult; }
            set {
                Set(() => DepositWithdrawRequestResult, ref _DepositWithdrawRequestResult, value);
            }
        }

        private GetUsrCapitalTran_Store_RefNoResult __CapitalTranResult;
        public GetUsrCapitalTran_Store_RefNoResult CapitalTranResult { get { return __CapitalTranResult; } set { Set(() => CapitalTranResult, ref __CapitalTranResult, value); } }

        //private UcCompanyViewModel __UcCompanyVM;

        //public UcCompanyViewModel UcCompanyVM {
        //    get {
        //        if (__UcCompanyVM == null) {
        //            __UcCompanyVM = new UcCompanyViewModel();
        //            __UcCompanyVM.IsShowCurrCode = false;
        //            __UcCompanyVM.IsShowLocation = false;
        //            //_UcCompanyVM.IsShowAllCompany = true;
        //            __UcCompanyVM.wCompNo = LoginInfo.wCompNo;
        //        }
        //        return __UcCompanyVM;
        //    }
        //}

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

            //if (e.PropertyName == "wAgentCodeIn") {
            //    UcCustomerVM.wAgentCodeIn = __ucUserVM.wAgentCodeIn;
            //}

            if (e.PropertyName == "wUsrRid") {
                LoadUsrRequestLstData();
            }
        }

        void __ucAmountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            if (e.PropertyName == "wAmount" && CapitalActionType == CapitalAction.DEPOSIT) {
                wSysRemark = string.Concat("[", Lang.global_btnAdd, Lang.typeChipTran_MTHINTEREST, " ", Lang.global_txtAmount10k, " ", Convert_10K(UcAmountVM.wAmount), " ", UcAmountVM.wCurrCodeCName, "]");
            }
        }

        //private UcCustomerViewModel __ucCustomerVM;
        //public UcCustomerViewModel UcCustomerVM {
        //    get {
        //        if (__ucCustomerVM == null) {
        //            __ucCustomerVM = new UcCustomerViewModel();
        //        }
        //        return __ucCustomerVM;
        //    }
        //}

        private UcAmountViewModel __ucAmountVM;

        public UcAmountViewModel UcAmountVM {
            get {
                if (__ucAmountVM == null) {
                    __ucAmountVM = new UcAmountViewModel();
                    __ucAmountVM.PropertyChanged += __ucAmountVM_PropertyChanged;
                }
                return __ucAmountVM;
            }
        }

        //private ICommand __SearchIOURefNo;

        //public ICommand SearchIOURefNo {
        //    get {
        //        if (__SearchIOURefNo == null) {
        //            __SearchIOURefNo = new RelayCommand(OnSearchIOURefNo);
        //        }
        //        return __SearchIOURefNo;
        //    }
        //}

        //private ICommand __RefNo_LostFocusCommand;

        //public ICommand RefNo_LostFocusCommand {
        //    get {
        //        if (__RefNo_LostFocusCommand == null) {
        //            __RefNo_LostFocusCommand = new RelayCommand<string>(OnRefNo_LostFocus);
        //        }
        //        return __RefNo_LostFocusCommand;
        //    }
        //}

        private ICommand __selectionChangedCommand;
        public ICommand SelectionChangedCommand {
            get {
                if (__selectionChangedCommand == null) {
                    __selectionChangedCommand = new RelayCommand<object>((param) => SelectionChanged(param));
                }
                return __selectionChangedCommand;
            }
        }

        private ICommand __withdrawCommand;
        public ICommand WithdrawCommand {
            get {
                if (__withdrawCommand == null) {
                    __withdrawCommand = new RelayCommand<object>((param) => WithdrawData(param));
                }
                return __withdrawCommand;
            }
        }

        private char __capitalType;
        public char capitalType {
            get { return __capitalType; }
            set {
                Set(() => capitalType, ref __capitalType, value);
            }
        }

        private string __wMType = "";
        public string wMType {
            get { return __wMType; }
            set {
                Set(() => wMType, ref __wMType, value);
            }
        }

        private string __CapitalActionType;
        public string CapitalActionType {
            get { return __CapitalActionType; }
            set { Set(() => CapitalActionType, ref __CapitalActionType, value); }
        }

        //private Visibility __VisCapitalM;
        //public Visibility VisCapitalM {
        //    get { return __VisCapitalM; }
        //    set { Set(() => VisCapitalM, ref __VisCapitalM, value); }
        //}

        //private Visibility __VisCapitalH;
        //public Visibility VisCapitalH {
        //    get { return __VisCapitalH; }
        //    set { Set(() => VisCapitalH, ref __VisCapitalH, value); }
        //}

        //private Visibility __VisCapitalF;

        //public Visibility VisCapitalF {
        //    get { return __VisCapitalF; }
        //    set { Set(() => VisCapitalF, ref __VisCapitalF, value); }
        //}

        private bool __IsInsertMode;
        public bool IsInsertMode {
            get { return __IsInsertMode; }
            set { Set(() => IsInsertMode, ref __IsInsertMode, value); RaisePropertyChanged("IsVisBtnWithdraw"); }
        }

        private bool __IsWithdrawMode;
        public bool IsWithdrawMode {
            get { return __IsWithdrawMode; }
            set { Set(() => IsWithdrawMode, ref __IsWithdrawMode, value); }
        }

        private bool __EnableSysRemark;
        public bool EnableSysRemark {
            get { return __EnableSysRemark; }
            set { Set(() => EnableSysRemark, ref __EnableSysRemark, value); }
        }

        private bool __wRateEnable;
        public bool wRateEnable {
            get { return __wRateEnable; }
            set { Set(() => wRateEnable, ref __wRateEnable, value); }
        }

        private string __txtCustCName;
        public string txtCustCName {
            get { return __txtCustCName; }
            set { Set(() => txtCustCName, ref __txtCustCName, value); }
        }

        private string __txtIOUInfo;
        public string txtIOUInfo {
            get { return __txtIOUInfo; }
            set { Set(() => txtIOUInfo, ref __txtIOUInfo, value); }
        }

        private bool __isRefNoAutoGen;
        private bool __IsRefNoReadOnly = false;
        public bool IsRefNoReadOnly {
            get { return __IsRefNoReadOnly; }
            set { Set(() => IsRefNoReadOnly, ref __IsRefNoReadOnly, value); }
        }

        private bool __IsEnableBtnWithdraw = true;
        public bool IsEnableBtnWithdraw {
            get { return __IsEnableBtnWithdraw; }
            set { Set(() => IsEnableBtnWithdraw, ref __IsEnableBtnWithdraw, value); }
        }

        public bool IsVisBtnWithdraw {
            get { return !IsInsertMode; }
        }

        private decimal __wWithdrawAmt;
        public decimal wWithdrawAmt {
            get { return __wWithdrawAmt; }
            set {
                Set(() => wWithdrawAmt, ref __wWithdrawAmt, value);
                wSysRemark = String.Concat("[", Lang.global_btnWithdraw, Lang.wMonthlyRefNo, " #", CapitalTranResult.wRefNo, " ", Lang.global_txtAmount10k, " ", Convert_10K(wWithdrawAmt), " ", UcAmountVM.wCurrCodeCName, "]");
            }
        }

        private string __wSysRemark;
        public string wSysRemark {
            get { return __wSysRemark; }
            set {
                Set(() => wSysRemark, ref __wSysRemark, value);
            }
        }

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "PageNum"
                || e.PropertyName == "PageSize"
                || e.PropertyName == "SortParam") {
                LoadUsrRequestLstData();
            }
        }


        //Command Function
        //Just override the command which you use.
        public override void Run_ResetCommand() {
            base.Run_ResetCommand();
        }
        public override void Run_AddCommand() {
            //CreatePopup(typeof(FinancialCentreView), "FINANCIALCENTRE_RTN", null, true);
            base.Run_AddCommand();
        }

        public override bool Before_SaveCommand() {
            //MVVM不存在這個問題
            //if (PageActionType == ActionType.INSERT && __prevCustomerName != (tbDepositor.Text.Trim() ?? "")) {
            //    tbDepositor_LostFocus(null, null);
            //    ShowMessage(DialogType.Caution, Lang.global_msgDepositorChanged);
            //    return false;
            //}
            //if (ddsCapitalTran.HasChanges || ddsCustomerPhoto.HasChanges) {
            var _data = CapitalTranResult;

            return DoValidation(new Dictionary<string, bool> {
                { Lang.global_msgInfoAgentRequired, UcUserVM.UsrData == null },
                { Lang.statusPlsSelect + Lang.USRDEPOWITHREQLST, __selectedRequestRowID == 0 },
                //Old:PopupNewCapitalDtl
                //{ Lang.global_msgErrHasNoRefNo, (this.capitalType=='M' || this.capitalType=='H') && !IsRefNoReadOnly && (!__isRefNoAutoGen) && string.IsNullOrEmpty(_data.wRefNo) },
                //Old:PopupNewCapitalBDtl
                //{ Lang.msgInfoPlsInput + Lang.txtIOURefNo + ", " + Lang.wDate, capitalType == 'F' && PageActionType == ActionType.INSERT && (String.IsNullOrEmpty(_data.wIOURefNo) || _data.wDate == null)},
                { Lang.global_msgErrCannotBeNegativeOrZero, UcAmountVM.wAmount <= 0 },
                { Lang.global_msgErrDayIssueMissing, this.capitalType=='M' && (_data.wDayIssueInterest == null || _data.wDayIssueInterest.ToString() == "" || _data.wDayIssueInterest == 0 || _data.wDayIssueInterest == null) }
            });

        }
        public override bool Before_SavePrintCommand() {
            return Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            Save();
        }

        public override void Run_SavePrintCommand() {
            base.Run_SavePrintCommand();
            Save(true);
        }

        public override void Run_SMSCommand() {
            base.Run_SMSCommand();
            if (CapitalTranResult.RowID > 0) {
                List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                _smsModel.wAgentCodeIn = CapitalTranResult.wAgentCodeIn;
                _smsModel.SMSType = SMSTemplateType.SMS_CAPITAL;
                _smsModel.wCurrCode = CapitalTranResult.wCurrCode;
                _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                _smsModel.ActionType = 'I';
                _smsModel.RowID = CapitalTranResult.RowID;
                _smsModel.pRowIDList = new List<long>();
                _smsModel.pRowIDList.Add(CapitalTranResult.RowID);
                _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                smsModelList.Add(_smsModel);
                BaseSetSMS(smsModelList);
            }
        }

        public override void Run_CloseCommand(PopupResultType pResult) {
            base.Run_CloseCommand(pResult);
        }


        private void Save(bool isPrint = false) {
            var _agentCodeIn = SysInfo.mSysTable.Where(m => m.wItemCode == "AGENTFORUSR").Select(m => m.wValue).FirstOrDefault() ?? "";

            TransferCentreModel pTCM = new Base.Model.TransferCentreModel();
            //pTCM.pGUID = GenGuid("EMI");

            TransferModel pTM = new TransferModel();
            //pTM.wFuncCd = FunctionCd;
            pTM.TransferDtl = new List<TransferModelDtl>();
            pTM.wCustomerRid = 0; // UcCustomerVM.wCustomerRID;
                                  //pTM.wDepositor = ""; //UcCustomerVM.wCustCName;

            int _tmpDtlCount = 1;
            #region Gen FROM Record
            switch (CapitalActionType) {
                case CapitalAction.WITHDRAWAL:
                    pTM.TransferDtl.Add(new TransferModelDtl() {
                        TranID = 1,
                        DtlID = _tmpDtlCount,
                        wTranSeq = _tmpDtlCount,
                        wTransferTranType = TransferTranType.FROM,
                        wTransferType = TransferType.CAPITAL,
                        RowID = 0,
                        wAgentCodeIn = _agentCodeIn,
                        wType = "M",
                        wCompNo = CapitalTranResult.wCompNo,
                        wAmount = wWithdrawAmt, //UcAmountVM.wAmount,
                        wCurrCode = UcAmountVM.wCurrCode,
                        wFxRate = UcAmountVM.wFxRate,
                        wRefNo = CapitalTranResult.wRefNo,
                        wRemark = CapitalTranResult.wRemark,
                        wSysRemark = wSysRemark,
                        wCageCodeIn = "",
                        wCounter = "",

                        CapitalDtl = new CapitalTranDtl() {
                            DtlID = _tmpDtlCount,
                            wBPlayRefNo = CapitalTranResult.wBPlayRefNo,
                            wForeignRefNo = CapitalTranResult.wForeignRefNo,
                            wOperateRefNo = CapitalTranResult.wOperateRefNo,
                            wIOURefNo = CapitalTranResult.wIOURefNo,
                            wIOUType = CapitalTranResult.wIOUType,
                            wIOURid = (long)(CapitalTranResult.wIOURid ?? 0),
                            wTtlAmt = CapitalTranResult.wAmount,
                            wMType = wMType,
                            wRate = (decimal)CapitalTranResult.wRate,
                            wDayIssueInterest = (short)CapitalTranResult.wDayIssueInterest,
                            wTelbSessionID = CapitalTranResult.wTelbSessionID,
                            wTelebetRid = CapitalTranResult.wTelebetRid,
                            wTelebetSessionID = CapitalTranResult.wTelebetSessionID,
                            wCustExternalRollDtlRowID = __custExternalRollDtlRowID
                        },
                        wIsOffline = LoginInfo.wIsOffline ? 'Y' : 'N'
                    });
                    _tmpDtlCount++;
                    break;
                case CapitalAction.DEPOSIT:
                    pTM.TransferDtl.Add(new TransferModelDtl() {
                        TranID = 1,
                        DtlID = _tmpDtlCount,
                        wTranSeq = _tmpDtlCount,
                        wTransferTranType = TransferTranType.FROM,
                        wTransferType = TransferType.CASH,
                        RowID = 0,
                        wAgentCodeIn = _agentCodeIn,
                        wType = "M",
                        wCompNo = LoginInfo.wCompNo,
                        wAmount = UcAmountVM.wAmount,
                        wCurrCode = UcAmountVM.wCurrCode,
                        wFxRate = UcAmountVM.wFxRate,
                        wRefNo = "",
                        wRemark = CapitalTranResult.wRemark,
                        wSysRemark = wSysRemark,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wCounter = LoginInfo.wCounter,
                        wIsOffline = LoginInfo.wIsOffline ? 'Y' : 'N'

                    });
                    _tmpDtlCount++;
                    break;
                case CapitalAction.EDIT:
                    pTM.TransferDtl.Add(new TransferModelDtl() {
                        TranID = 1,
                        DtlID = _tmpDtlCount,
                        wTranSeq = _tmpDtlCount,
                        wTransferTranType = TransferTranType.UPDATE,
                        wTransferType = TransferType.CAPITAL,
                        RowID = CapitalTranResult.RowID,
                        wAgentCodeIn = _agentCodeIn,
                        wType = "M",
                        wCompNo = CapitalTranResult.wCompNo,
                        wAmount = UcAmountVM.wAmount,
                        wCurrCode = UcAmountVM.wCurrCode,
                        wFxRate = UcAmountVM.wFxRate,
                        wRefNo = "",
                        wRemark = CapitalTranResult.wRemark,
                        wCageCodeIn = CapitalTranResult.wCageCodeIn,
                        wCounter = "1",

                        CapitalDtl = new CapitalTranDtl() {
                            DtlID = _tmpDtlCount,
                            wBPlayRefNo = CapitalTranResult.wBPlayRefNo,
                            wForeignRefNo = CapitalTranResult.wForeignRefNo,
                            wOperateRefNo = CapitalTranResult.wOperateRefNo,
                            wIOURefNo = CapitalTranResult.wIOURefNo,
                            wIOUType = CapitalTranResult.wIOUType,
                            wIOURid = (long)(CapitalTranResult.wIOURid ?? 0),
                            wMType = wMType,
                            wTelbSessionID = CapitalTranResult.wTelbSessionID,
                            wTelebetRid = CapitalTranResult.wTelebetRid,
                            wTelebetSessionID = CapitalTranResult.wTelebetSessionID,
                            wCustExternalRollDtlRowID = __custExternalRollDtlRowID
                        }
                    });
                    _tmpDtlCount++;
                    break;
            }
            #endregion

            #region Gen To Record
            switch (CapitalActionType) {
                case CapitalAction.WITHDRAWAL:
                    pTM.TransferDtl.Add(new TransferModelDtl() {
                        TranID = 1,
                        DtlID = _tmpDtlCount,
                        wTransferTranType = TransferTranType.TO,
                        wTransferType = TransferType.CASH,
                        RowID = 0,
                        wAgentCodeIn = _agentCodeIn,
                        wType = "M",
                        wCompNo = CapitalTranResult.wCompNo,
                        wAmount = wWithdrawAmt, //UcAmountVM.wAmount,
                        wCurrCode = UcAmountVM.wCurrCode,
                        wFxRate = UcAmountVM.wFxRate,
                        wRefNo = "",
                        wRemark = CapitalTranResult.wRemark,
                        wSysRemark = wSysRemark,
                        wCageCodeIn = CapitalTranResult.wCageCodeIn,
                        wCounter = LoginInfo.wCounter,
                        wIsOffline = LoginInfo.wIsOffline ? 'Y' : 'N'

                    });
                    _tmpDtlCount++;
                    break;
                case CapitalAction.DEPOSIT:
                    pTM.TransferDtl.Add(new TransferModelDtl() {
                        TranID = 1,
                        DtlID = _tmpDtlCount,
                        wTranSeq = _tmpDtlCount,
                        wTransferTranType = TransferTranType.TO,
                        wTransferType = TransferType.CAPITAL,
                        RowID = 0,
                        wAgentCodeIn = _agentCodeIn,
                        wType = "M",
                        wCompNo = LoginInfo.wCompNo,
                        wAmount = UcAmountVM.wAmount,
                        wCurrCode = UcAmountVM.wCurrCode,
                        wFxRate = UcAmountVM.wFxRate,
                        wRefNo = "",
                        wRemark = CapitalTranResult.wRemark,
                        wSysRemark = wSysRemark,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wCounter = LoginInfo.wCounter,

                        CapitalDtl = new CapitalTranDtl() {
                            DtlID = _tmpDtlCount,
                            wBPlayRefNo = CapitalTranResult.wBPlayRefNo,
                            wForeignRefNo = CapitalTranResult.wForeignRefNo,
                            wOperateRefNo = CapitalTranResult.wOperateRefNo,
                            wInsertDate = CapitalTranResult.wOrgDate,
                            wDayIssueInterest = (short)CapitalTranResult.wDayIssueInterest,
                            wRate = (decimal)CapitalTranResult.wRate,
                            wMType = wMType,
                            wIOURefNo = CapitalTranResult.wIOURefNo,
                            wIOUType = CapitalTranResult.wIOUType,
                            wIOURid = (long)(CapitalTranResult.wIOURid ?? 0),
                            wTelbSessionID = CapitalTranResult.wTelbSessionID,
                            wTelebetRid = CapitalTranResult.wTelebetRid,
                            wTelebetSessionID = CapitalTranResult.wTelebetSessionID,
                            wCustExternalRollDtlRowID = __custExternalRollDtlRowID
                        },
                        wIsOffline = LoginInfo.wIsOffline ? 'Y' : 'N'
                    });
                    _tmpDtlCount++;
                    break;
            }
            #endregion
            pTCM.pTM = pTM;

            pTCM.pTM.wMainCompNo = LoginInfo.wCompMainNo;
            pTCM.pTM.wCompNo = pTCM.pTM.wCompNo == 0 ? LoginInfo.wCompNo : pTCM.pTM.wCompNo;
            pTCM.pTM.wMainCageCodeIn = LoginInfo.wCageMainCodeIn;
            pTCM.pTM.wCageCodeIn = LoginInfo.wCageCodeIn;
            pTCM.pTM.wMainCounter = LoginInfo.wCounterMain;
            pTCM.pTM.wCounter = LoginInfo.wCounter;
            pTCM.pTM.wUpdBy = UpdateUserRid;
            pTCM.pTM.wAuthBy = UpdateAuthRid;
            pTCM.pTM.wAgentCodeIn = _agentCodeIn;
            pTCM.pTM.wCheckGuid = 'Y';
            pTCM.pTM.wDepositor = UcUserVM.UsrData.wUsrCName;

            //SetTransferCentreRt _rt = new SetTransferCentreRt();
            //_rt.pTransferModel = pTCM.pTM;
            //_rt.pTryRun = TryRun ? 'Y' : 'N'; // Try Run Need to PopUp and Confirm Again
            //_rt.pGUID = pTCM.pGUID;

            SetUsrCapitalRt _rt = new SetUsrCapitalRt() {
                pTransferModel = pTCM.pTM,
                bMainCompNo = LoginInfo.wCompMainNo,
                bMainCageCodeIn = LoginInfo.wCageMainCodeIn,
                bMainCounter = LoginInfo.wCounterMain,
                pUsrRid = UcUserVM.UsrData.RowID,
                pRequestRid = __selectedRequestRowID,
                pRemark = CapitalTranResult.wRemark,
                pSysRemark = wSysRemark,
                pTranType = CapitalActionType == CapitalAction.WITHDRAWAL ? "CR" : "CS",
                pUpdBy = UpdateUserRid ?? 0,
                pAuthBy = UpdateAuthRid ?? 0,
                pIsPrint = isPrint
            };

            CreatePopup(typeof(View.Popup.UsrPreviewDepositWithdrawView), ViewModelCode.USRCAPITALDEPOWITH,
                new ModelBase {
                    bData = _rt,
                    bActionType = ActionType.UPDATE,
                    bFunctionCd = ViewModelCode.USRCAPITALTRANDTL
                }, false, ActionType.UPDATE, true, false);

        }

        #region Function

        private long __selectedRequestRowID = 0;

        private void SelectionChanged(object pRecord) {
            if (pRecord == null) return;

            var _r = pRecord as GetUsrDepositWithdrawRequestResult;
            __selectedRequestRowID = _r.RowID;

            if (_r.wTranType == "CS") {
                CapitalActionType = CapitalAction.DEPOSIT;
                IsWithdrawMode = false;
            } else {
                CapitalActionType = CapitalAction.WITHDRAWAL;
                IsWithdrawMode = true;
                wWithdrawAmt = _r.wAmount;
            }

            UcUserVM.SetUsrDataAsync(_r.wUsrRid);

            __ucAmountVM.wAmount = _r.wAmount;
            __ucAmountVM.wCurrCode = _r.wCurrCode;
            __ucAmountVM.wFxRate = (decimal)_r.wFxRate;
            __ucAmountVM.wAmountHKD = (decimal)_r.wAmount * (decimal)_r.wFxRate;

            CapitalTranResult.wTranType = _r.wTranType;
            CapitalTranResult.wOrgDate = _r.wOrgDate;

            CapitalTranResult.wCompNo = _r.wCompNo;
            CapitalTranResult.wCageCodeIn = _r.wCageCodeIn;
        }

        private void __InitCapitalTranModel() {
            // for user deposit/withdraw request
            IsInsertMode = false;
            IsWithdrawMode = false;
            EnableSysRemark = true;
            CapitalTranResult.wDate = LoginInfo.wInputDate ?? DateTime.Today;
            CapitalTranResult.wOrgDate = DateTime.Today;
            CapitalTranResult.wRate = 1;
            CapitalTranResult.wDayIssueInterest = 18;
            CapitalTranResult.wRemark = "";
            wSysRemark = "";

            //UcUserVM.SetUsrData(0);

            __ucAmountVM.wAmount = 0;
            __ucAmountVM.wCurrCode = "HKD";
            __ucAmountVM.wFxRate = 1;
            __ucAmountVM.wAmountHKD = 0;

        }

        private void WithdrawData(object pRecord) {
            //GetCapitalTran_EMIResult selectItem = (GetCapitalTran_EMIResult)pRecord;
            ////CreatePopup(typeof(CapitalTranDtlWithdrawView), typeof(CapitalTranDtlWithdrawView).Name, new ModelBase() {
            ////    bRowID = selectItem.RowID,
            ////    bFunctionCd = FunctionCd == ViewModelCode.CAPITALTRAN_F_LST ? ViewModelCode.CAPITALTRAN_F_DTL_WD :
            ////    FunctionCd == ViewModelCode.CAPITALTRAN_FF_LST ? ViewModelCode.CAPITALTRAN_FF_DTL_WD : ViewModelCode.CAPITALTRAN_FY_DTL_WD,
            ////    bActionType = ActionType.INSERT
            ////}, true, ActionType.INSERT);
            //CreatePopup(typeof(FinancialCentreView), "FINANCIALCENTRE_RTN", new FinancialCentreModel {
            //    pDisplayType = capitalType == 'M' ? FinancialDisplayType.MTHINTEREST_WITHDRAWAL : FinancialDisplayType.HOLD_WITHDRAWAL,
            //    bRowID = ParamIn.bRowID,
            //    bRefNo = CapitalTranResult.wRefNo,
            //    bAgentCodeIn = __UcUserVM.wAgentCodeIn
            //}, true, ActionType.UPDATE, false);
        }

        private void SetCompControlVisibility() {
            //UcUserVM.CanReadSCard = AcsUtils.GetLoginInfoCtrlParam("IS_SHOW_AGENT_CARD") == "Y";

            if (this.capitalType == 'M')
                __isRefNoAutoGen = SysInfo.GetLoginInfoCtrlParam("IS_AUTOGEN_CAPITALM_REFNO") == "Y";
            else if (this.capitalType == 'H')
                __isRefNoAutoGen = SysInfo.GetLoginInfoCtrlParam("IS_AUTOGEN_CAPITALH_REFNO") == "Y";

            if (PageActionType == ActionType.INSERT) {
                IsRefNoReadOnly = __isRefNoAutoGen;
                //tbRefNo.IsReadOnly = __isRefNoAutoGen;
            }
        }

        private async void LoadData() {
            try {
                IsBusy = true;
                GetUsrCapitalTran_Store_RefNoRp _u = new GetUsrCapitalTran_Store_RefNoRp();
                if (ParamIn.bRowID != 0) {
                    _u = await __repository.GetUsrCapitalTran_Store_RefNoAsync(new GetUsrCapitalTran_Store_RefNoRt() { pRowID = ParamIn.bRowID, pRefNo = "", pTranType = "" });
                    //__ucUserVM.UsrData = UcUserVM.UsrDataFullLst.Where(u => u.RowID == _u.wLst.wUsrRid).First();
                    //__ucUserVM.wDisplayTitle = __ucUserVM.UsrData.wDisplayTitle;
                    //__ucUserVM.wDisplayName = _u.wLst.wDepositor;
                    UcUserVM.SetUsrDataAsync(_u.wLst.wUsrRid ?? 0);
                } else if (!string.IsNullOrEmpty(ParamIn.bRefNo))
                    _u = await __repository.GetUsrCapitalTran_Store_RefNoAsync(new GetUsrCapitalTran_Store_RefNoRt() { pRefNo = ParamIn.bRefNo, pTranType = "CS" });
                if (this.capitalType == 'H') {
                    UcAmountVM.IsShowAllCurrAva = true;
                }

                if (_u.msg == "OK" && _u.wLst != null) {
                    CapitalTranResult = _u.wLst;

                    wWithdrawAmt = CapitalTranResult.wAmount;

                    __ucAmountVM.wAmount = _u.wLst.wAmount;
                    __ucAmountVM.wCurrCode = _u.wLst.wCurrCode;
                    __ucAmountVM.wFxRate = (decimal)_u.wLst.wFxRate;
                    __ucAmountVM.wAmountHKD = (decimal)_u.wLst.wAmountHKD;

                    if (capitalType == 'H' && !string.IsNullOrEmpty(_u.wLst.wIOURefNo)) {
                        IsEnableBtnWithdraw = false;
                    }

                    //if (capitalType == 'M' || capitalType == 'H')
                    //    LoadCapitalTranLstData();

                } else if (!IsInsertMode) {//edit show error
                    //ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }

                //if (!String.IsNullOrWhiteSpace(CapitalTranResult.wBPlayRefNo)) {
                //    VisCapitalH = Visibility.Visible;
                //}
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadUsrRequestLstData() {
            try {
                IsBusy = true;
                GetUsrDepositWithdrawRequestRp _u = await __repository.GetUsrDepositWithdrawRequestAsync(new GetUsrDepositWithdrawRequestRt() {
                    pUsrCName = "",
                    pUsrRid = UcUserVM.UsrData == null ? 0 : UcUserVM.UsrData.RowID,
                    bCageCodeIn = "",
                    pCompNo = 0,
                    pLocation = "",
                    pLocationGrp = "",
                    pCurrCode = "",
                    pFmDate = null,
                    pToDate = null,
                    pIsVoid = 'N',
                    pTranType = "",
                    pStatus = 'O',
                    pRefNo = "",
                    pSelectionMode = 'Y',
                    pLineGrp = LoginInfo.wLineGrp,
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize,
                    bSort = _UcPagerVM.SortParam
                });
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        DepositWithdrawRequestResult = new ObservableCollection<GetUsrDepositWithdrawRequestResult>(_u.wLst);
                        _UcPagerVM.RecordCount = DepositWithdrawRequestResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;

                    } else {
                        if (DepositWithdrawRequestResult != null)
                            DepositWithdrawRequestResult.Clear();

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        //private async void LoadCapitalTranLstData() {
        //    try {
        //        IsBusy = true;
        //        //GetCapitalTran_EMIRp _u = await __repository.GetCapitalTran_EMIAsync(new GetCapitalTran_EMIRt() {
        //        //    pLineGrp = LoginInfo.wLineGrp,
        //        //    pType = capitalType,
        //        //    pTranType = "CR",
        //        //    pRefNo = CapitalTranResult.wRefNo,
        //        //    pShowEMIOutstanding = 'N'
        //        //});
        //        //if (_u.msg == "OK") {
        //        //    if (_u.wRecordCount > 0) {
        //        //        CapitalTranLstResult = new ObservableCollection<GetCapitalTran_EMIResult>(_u.wLst);
        //        //    } else {
        //        //        if (CapitalTranLstResult != null)
        //        //            CapitalTranLstResult.Clear();

        //        //        //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
        //        //    }
        //        //} else {
        //        //    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
        //        //}
        //    } finally {
        //        IsBusy = false;
        //    }
        //}

        private string Convert_10K(decimal? pvalue) {
            return ((decimal)new Amount10kConvertor().Convert(pvalue ?? 0, null, null, null)).ToString(Share.Global.Constants.ConstantString.STR_AMT_FORMAT);
        }

        #endregion

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pFunctionCd == "USRCAPITALDEPOWITH") {
                //base.Run_CloseCommand();
                CapitalTranResult = new GetUsrCapitalTran_Store_RefNoResult();
                __InitCapitalTranModel();
                __selectedRequestRowID = 0;
                LoadUsrRequestLstData();

                if (pRtnType == PopupResultType.Success) {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                }
            }
        }



        public override void Run_PrintCommand() {

            ////base.Run_PrintCommand();
            if (CapitalTranResult == null) {
                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                return;
            }
            BaseSinglePrint(CapitalTranResult.RowID, TransferType.CAPITAL.ToString());
            ////if (LoginInfo.wCompGroupID != "SUNCITY") {
            ////    return;
            ////}
            //var tableName = "";

            //if (this.capitalType == 'S' || capitalType == 'C' || capitalType == 'Y' || capitalType == 'O') {
            //    tableName = "CapitalTranReceipt"; 
            //}
            //else {

            //    if (_printData.wLst.wCompNo == 60) {
            //        tableName = "CapitalTran_Wynn";
            //    }
            //    else {
            //        tableName = "CapitalTran";
            //    }

            //}
            //var printObj = new RollsMary.Base.Model.Messages.PrintMessageBase() {
            //    RowID = -1,
            //    wCompGroupID = LoginInfo.wCompGroupID,
            //    wCompNo = LoginInfo.wCompNo,
            //    wLineGrp = LoginInfo.wLineGrp,
            //    wTableName = tableName,
            //    wSource = _printData.wLst,
            //    wPrinterName = LoginInfo.wPrinterIOU
            //};
            //CreatePopup("RollsMary.Base.dll", "RollsMary.Base.View.Popup.PrintLayoutView", "PrintLayout",
            //            new ModelBase() { bData = printObj });
        }

        //private async void LoadPrintData(long wRowID) {
        //    GetCapitalTran_EMI_RowIDRp _u = await __repository.GetCapitalTran_EMI_RowIDAsync(wRowID);
        //    if (_u.msg == "OK" && _u.wLst != null) {
        //        _printData = _u;
        //        Run_PrintCommand();
        //    }
        //    else {
        //        ShowMessage(DialogType.Information, Lang.global_msgErrHasNoDataToPrint);
        //    }
        //}
    }
}