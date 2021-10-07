using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.Store.Service;
using RollsMary.Store.StoreService;
using RollsMary.Store.View;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Store.ViewModel {
    public class CapitalTranDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucAgentVM != null) {
                __ucAgentVM.PropertyChanged -= _UcAgentVM_PropertyChanged;
                __ucAgentVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CapitalTranDtlViewModel>(TypeKey);
        }

        private StoreRepository __repository = new StoreRepository();
        private ObservableCollection<GetIOU_OSListResult> __IOU_OSListResult;
        private ObservableCollection<GetCapitalTran_StoreResult> __CapitalTranLstResult = new ObservableCollection<GetCapitalTran_StoreResult>();
        private bool __SaveImage = false;
        private string __CustomerRID = "";
        private long __custExternalRollDtlRowID = 0;

        private long __wTelebetTranDtlRowID = 0;
        public long wTelebetTranDtlRowID { get { return __wTelebetTranDtlRowID; } set { Set(() => wTelebetTranDtlRowID, ref __wTelebetTranDtlRowID, value); } }

        private GetCapitalTran_Store_RefNoRp _printData;
        public ObservableCollection<GetCapitalTran_StoreResult> CapitalTranLstResult {
            get { return __CapitalTranLstResult; }
            set { Set(() => CapitalTranLstResult, ref __CapitalTranLstResult, value); }
        }
        public ObservableCollection<GetIOU_OSListResult> IOU_OSListResult { get { return __IOU_OSListResult; } set { Set(() => IOU_OSListResult, ref __IOU_OSListResult, value); } }

        private bool __iswMIType = false;
        public bool IswMIType { get { return __iswMIType; } set { Set(() => IswMIType, ref __iswMIType, value); } }

        private struct CapitalAction {
            public const string WITHDRAWAL = "WITHDRAWAL";
            public const string DEPOSIT = "DEPOSIT";
            public const string EDIT = "EDIT";
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "ALLPASS_INCODE";
            ModuleTitle = Lang.txtCapitalTranM;

            base.Set_ViewModel();
        }
        public override void Preload() {
            IsEastBetNewFlow = SysInfo.GetLoginInfoSysParam("IS_EASYBET_V2", "");

            GenTransferGuid();

            if (ParamIn != null) {
                CapitalTranResult = new GetCapitalTran_Store_RefNoResult();
                if (ParamIn.bActionType == ActionType.INSERT) {
                    IsInsertMode = true;
                    CapitalTranResult.wDate = DateTime.Today;
                    CapitalTranResult.wOrgDate = DateTime.Today;
                    CapitalTranResult.wRate = 1;
                    CapitalTranResult.wDayIssueInterest = (short)DateTime.Today.Day;
                    CapitalActionType = CapitalAction.DEPOSIT;
                    if (ParamIn is ModelBase) {
                        __ucAgentVM.wAgentCodeIn = (ParamIn as ModelBase).bAgentCodeIn;
                    }

                } else {
                    CapitalActionType = CapitalAction.EDIT;
                    IsInsertMode = false;
                    IsEditMode = true;
                }
                VisCapitalF = Visibility.Collapsed;
                VisCapitalHBooking = Visibility.Collapsed;
                if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_M_DTL) {
                    // TitleName = Lang.txtCapitalTranM;
                    this.SetDtlTitleName(Lang.txtCapitalTranM);
                    base.FunctionCd = ViewModelCode.CAPITALTRAN_M_DTL;
                    ModuleTitle = Lang.txtCapitalTranM;
                    this.capitalType = 'M';
                    VisCapitalM = Visibility.Visible;
                    VisCapitalH = Visibility.Collapsed;
                } else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_H_DTL) {
                    // TitleName = Lang.txtCapitalTranH;
                    this.SetDtlTitleName(Lang.txtCapitalTranH);
                    base.FunctionCd = ViewModelCode.CAPITALTRAN_H_DTL;
                    ModuleTitle = Lang.txtCapitalTranH;
                    this.capitalType = 'H';
                    VisCapitalH = Visibility.Visible;
                    VisCapitalM = Visibility.Collapsed;
                   
                }
                else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_H_LST_BOOKING)
                {
                    // TitleName = Lang.txtCapitalTranH;
                    this.SetDtlTitleName(Lang.txtCapitalTranH);
                    base.FunctionCd = ViewModelCode.CAPITALTRAN_H_DTL;
                    ModuleTitle = Lang.txtCapitalTranH;
                    this.capitalType = 'H';
                    VisCapitalH = Visibility.Visible;
                    VisCapitalM = Visibility.Collapsed;
                    VisCapitalHBooking = Visibility.Visible;
                }
                else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_M_DTL_WD) {
                    //TitleName = Lang.txtCapitalTranM;
                    this.SetDtlTitleName(Lang.txtCapitalTranM);
                    base.FunctionCd = ViewModelCode.CAPITALTRAN_M_DTL;
                    ModuleTitle = Lang.txtCapitalTranM;
                    this.capitalType = 'M';
                    CapitalActionType = CapitalAction.WITHDRAWAL;
                } else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_H_DTL_WD) {
                    //TitleName = Lang.txtCapitalTranH;
                    this.SetDtlTitleName(Lang.txtCapitalTranH);
                    base.FunctionCd = ViewModelCode.CAPITALTRAN_H_DTL;
                    ModuleTitle = Lang.txtCapitalTranH;
                    this.capitalType = 'H';
                    CapitalActionType = CapitalAction.WITHDRAWAL;
                } else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_F_DTL_WD) {
                    //TitleName = Lang.txtCapitalTranFDtl;
                    this.SetDtlTitleName(Lang.txtCapitalTranFDtl);
                    base.FunctionCd = ViewModelCode.CAPITALTRAN_F_DTL;
                    ModuleTitle = Lang.txtCapitalTranFDtl;
                    this.capitalType = 'F';
                    CapitalActionType = CapitalAction.WITHDRAWAL;
                } else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_FF_DTL_WD) {
                    //TitleName = Lang.txtCapitalTranFFDtl;
                    this.SetDtlTitleName(Lang.txtCapitalTranFFDtl);
                    base.FunctionCd = ViewModelCode.CAPITALTRAN_FF_DTL;
                    ModuleTitle = Lang.txtCapitalTranFFDtl;
                    this.capitalType = 'F';
                    CapitalActionType = CapitalAction.WITHDRAWAL;
                } else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_FY_DTL_WD) {
                    // TitleName = Lang.txtCapitalTranFYDtl;
                    this.SetDtlTitleName(Lang.txtCapitalTranFYDtl);
                    base.FunctionCd = ViewModelCode.CAPITALTRAN_FY_DTL;
                    ModuleTitle = Lang.txtCapitalTranFYDtl;
                    this.capitalType = 'F';
                    CapitalActionType = CapitalAction.WITHDRAWAL;
                } else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_F_DTL) {
                    // TitleName = Lang.txtCapitalTranFDtl;
                    this.SetDtlTitleName(Lang.txtCapitalTranFDtl);
                    base.FunctionCd = ViewModelCode.CAPITALTRAN_F_DTL;
                    ModuleTitle = Lang.txtCapitalTranFDtl;
                    this.capitalType = 'F';
                    this.wMType = "IOU";
                    VisCapitalF = Visibility.Visible;
                } else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_FF_DTL) {
                    //TitleName = Lang.txtCapitalTranFDtl;
                    this.SetDtlTitleName(Lang.txtCapitalTranFDtl);
                    base.FunctionCd = ViewModelCode.CAPITALTRAN_FF_DTL;
                    ModuleTitle = Lang.txtCapitalTranFDtl;
                    this.capitalType = 'F';
                    this.wMType = "F";
                    VisCapitalF = Visibility.Visible;
                } else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_FY_DTL) {
                    //TitleName = Lang.txtCapitalTranFDtl;
                    this.SetDtlTitleName(Lang.txtCapitalTranFDtl);
                    base.FunctionCd = ViewModelCode.CAPITALTRAN_FY_DTL;
                    ModuleTitle = Lang.txtCapitalTranFDtl;
                    this.capitalType = 'F';
                    this.wMType = "Y";
                    VisCapitalF = Visibility.Visible;
                } else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_C_DTL) {
                    //TitleName = Lang.txtCapitalTranCDtl;
                    this.SetDtlTitleName(Lang.txtCapitalTranCDtl);
                    base.FunctionCd = ViewModelCode.CAPITALTRAN_C_DTL;
                    ModuleTitle = Lang.txtCapitalTranCDtl;
                    this.capitalType = 'C';
                } else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_O_DTL) {
                    // TitleName = Lang.txtCapitalTranODtl;
                    this.SetDtlTitleName(Lang.txtCapitalTranODtl);
                    base.FunctionCd = ViewModelCode.CAPITALTRAN_O_DTL;
                    ModuleTitle = Lang.txtCapitalTranODtl;
                    this.capitalType = 'O';
                } else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_S_DTL) {
                    // TitleName = Lang.txtCapitalTranSDtl;
                    this.SetDtlTitleName(Lang.txtCapitalTranSDtl);
                    base.FunctionCd = ViewModelCode.CAPITALTRAN_S_DTL;
                    ModuleTitle = Lang.txtCapitalTranSDtl;
                    this.capitalType = 'S';
                } else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_Y_DTL) {
                    //TitleName = Lang.txtCapitalTranYDtl;
                    this.SetDtlTitleName(Lang.txtCapitalTranYDtl);
                    base.FunctionCd = ViewModelCode.CAPITALTRAN_Y_DTL;
                    ModuleTitle = Lang.txtCapitalTranYDtl;
                    this.capitalType = 'Y';
                } else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_G_DTL) {
                    // TitleName = Lang.txtCapitalTranSDtl;
                    this.SetDtlTitleName(Lang.txtCapitalTranGDtl);
                    base.FunctionCd = ViewModelCode.CAPITALTRAN_G_DTL;
                    ModuleTitle = Lang.txtCapitalTranGDtl;
                    this.capitalType = 'G';
                } else {
                    base.FunctionCd = ViewModelCode.CAPITALTRAN_M_DTL;
                }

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
            base.Preload();
        }

        private GetCapitalTran_Store_RefNoResult __CapitalTranResult;
        public GetCapitalTran_Store_RefNoResult CapitalTranResult { get { return __CapitalTranResult; } set { Set(() => CapitalTranResult, ref __CapitalTranResult, value); } }

        private UcCompanyViewModel __UcCompanyVM;

        public UcCompanyViewModel UcCompanyVM {
            get {
                if (__UcCompanyVM == null) {
                    __UcCompanyVM = new UcCompanyViewModel();
                    __UcCompanyVM.IsShowCurrCode = false;
                    __UcCompanyVM.IsShowLocation = false;
                    //_UcCompanyVM.IsShowAllCompany = true;
                    __UcCompanyVM.wCompNo = LoginInfo.wCompNo;
                }
                return __UcCompanyVM;
            }
        }

        private UcAgentViewModel __ucAgentVM;

        public UcAgentViewModel UcAgentVM {
            get {
                if (__ucAgentVM == null) {
                    __ucAgentVM = new UcAgentViewModel(this.FunctionCd);
                    __ucAgentVM.PropertyChanged += _UcAgentVM_PropertyChanged;
                }
                return __ucAgentVM;
            }
        }

        void _UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            if (e.PropertyName == "wAgentCodeIn") {
                UcCustomerVM.wAgentCodeIn = __ucAgentVM.wAgentCodeIn;
            }
        }

        private UcCustomerViewModel __ucCustomerVM;
        public UcCustomerViewModel UcCustomerVM {
            get {
                if (__ucCustomerVM == null) {
                    __ucCustomerVM = new UcCustomerViewModel();
                }
                return __ucCustomerVM;
            }
        }

        private UcAmountViewModel __ucAmountVM;

        public UcAmountViewModel UcAmountVM {
            get {
                if (__ucAmountVM == null) {
                    __ucAmountVM = new UcAmountViewModel();
                }
                return __ucAmountVM;
            }
        }

        private ICommand __SearchIOURefNo;

        public ICommand SearchIOURefNo {
            get {
                if (__SearchIOURefNo == null) {
                    __SearchIOURefNo = new RelayCommand(OnSearchIOURefNo);
                }
                return __SearchIOURefNo;
            }
        }

        private ICommand __RefNo_LostFocusCommand;

        public ICommand RefNo_LostFocusCommand {
            get {
                if (__RefNo_LostFocusCommand == null) {
                    __RefNo_LostFocusCommand = new RelayCommand<string>(OnRefNo_LostFocus);
                }
                return __RefNo_LostFocusCommand;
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

        private void OnSearchIOURefNo() {
            string pRtnToken = "IOURefNo";
            Messenger.Default.Register<Base.Model.PopupReturnMessage>(this, pRtnToken, m => {
                Messenger.Default.Unregister<Base.Model.PopupReturnMessage>(this, pRtnToken);

                if (m.pResult == PopupResultType.Success) {
                    CapitalTranResult.wIOURefNo = ((RollsMary.Store.Model.IOURefModel)m.pResultModel).IOURefData.wRefNo;
                    CapitalTranResult.wIOUType = ((RollsMary.Store.Model.IOURefModel)m.pResultModel).IOURefData.wIOUType;
                    CapitalTranResult.wIOURid = ((RollsMary.Store.Model.IOURefModel)m.pResultModel).IOURefData.wIOURid;
                    if (String.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                        UcAgentVM.wAgentCode = ((RollsMary.Store.Model.IOURefModel)m.pResultModel).IOURefData.wAgentCode;
                        UcAgentVM.GetAgentCommand.Execute(null);
                    }
                    LoadIOURefInfo();
                }
            });
            //CapitalTranResult.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
            CreatePopup(typeof(CapitalTranIOURefLstView), pRtnToken, new ModelBase() { bFunctionCd = FunctionCd, bData = CapitalTranResult }, true, ActionType.SEARCH);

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

        private Visibility __VisCapitalM;
        public Visibility VisCapitalM {
            get { return __VisCapitalM; }
            set { Set(() => VisCapitalM, ref __VisCapitalM, value); }
        }

        private Visibility __VisCapitalH;
        public Visibility VisCapitalH {
            get { return __VisCapitalH; }
            set { Set(() => VisCapitalH, ref __VisCapitalH, value); }
        }

        private Visibility __VisCapitalHBooking;
        public Visibility VisCapitalHBooking
        {
            get { return __VisCapitalHBooking; }
            set { Set(() => VisCapitalHBooking, ref __VisCapitalHBooking, value); }
        }

        private Visibility __VisCapitalF;

        public Visibility VisCapitalF {
            get { return __VisCapitalF; }
            set { Set(() => VisCapitalF, ref __VisCapitalF, value); }
        }


        private bool __IsEditMode;
        public bool IsEditMode
        {
            get { return __IsEditMode; }
            set { Set(() => IsEditMode, ref __IsEditMode, value); }
        }

        private bool __IsInsertMode;
        public bool IsInsertMode {
            get { return __IsInsertMode; }
            set { Set(() => IsInsertMode, ref __IsInsertMode, value); RaisePropertyChanged("IsVisBtnWithdraw"); }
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

        private string __isEasyBetNewFlow;
        public string IsEastBetNewFlow { get { return __isEasyBetNewFlow; } set { Set(() => IsEastBetNewFlow, ref __isEasyBetNewFlow, value); } }


        //Command Function
        //Just override the command which you use.
        public override void Run_ResetCommand() {
            base.Run_ResetCommand();
        }
        public override void Run_AddCommand() {
            CreatePopup(typeof(FinancialCentreView), "FINANCIALCENTRE_RTN", null, true);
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
                { Lang.global_msgInfoCannotEditOtherCompanyData, UcCompanyVM.wCageCodeIn != LoginInfo.wCageCodeIn },
                { Lang.global_msgInfoAgentRequired, UcAgentVM.AgentData == null },
                //Old:PopupNewCapitalDtl
                { Lang.global_msgErrHasNoRefNo, (this.capitalType=='M' || this.capitalType=='H') && !IsRefNoReadOnly && (!__isRefNoAutoGen) && string.IsNullOrEmpty(_data.wRefNo) },
                //Old:PopupNewCapitalBDtl
                { Lang.msgInfoPlsInput + Lang.txtIOURefNo + ", " + Lang.wDate, capitalType == 'F' && PageActionType == ActionType.INSERT && (String.IsNullOrEmpty(_data.wIOURefNo) || _data.wDate == null)},
                { Lang.global_msgErrCannotBeZero, UcAmountVM.wAmount == 0 },
                { Lang.global_msgErrDayIssueMissing, this.capitalType=='M' && (_data.wDayIssueInterest == null || _data.wDayIssueInterest.ToString() == "" || _data.wDayIssueInterest == 0 || _data.wDayIssueInterest == null) }
            });

            //if (UcAgentVM.AgentData == null) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgInfoAgentRequired);
            //    return false;
            //    //_flag = false;
            //    //_msg.AppendLine(Lang.global_msgInfoAgentRequired);
            //} else if ((!__isRefNoAutoGen) && string.IsNullOrEmpty(_data.wRefNo)) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgErrHasNoRefNo);
            //    return false;
            //    //_flag = false;
            //    //_msg.AppendLine(Lang.global_msgErrHasNoRefNo);
            //    //MVVM不存在這個問題
            //    //} else if (ddsSameRefNo.IsLoadingData) {
            //    //    ShowMessage(DialogType.Caution, Lang.msgInfoPlsWaitForChecking, this);
            //    //} else if (PageActionType == ActionType.INSERT && ddsSameRefNo.DataView.Count > 0) {
            //    //    AcsUtils.SetHelpMsg(MessageType.Information, Lang.msgInfoSameRefNo, this);
            //} else if (_data.wAmount == 0) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgErrCannotBeZero);
            //    return false;
            //} else if (_data.wDayIssueInterest == null || _data.wDayIssueInterest.ToString() == "" || _data.wDayIssueInterest == 0 || _data.wDayIssueInterest == null) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgErrDayIssueMissing);
            //    return false;
            //    //} else if (string.IsNullOrEmpty(LoginInfo.wLineGrp) && __authByUserRID == null) {
            //    //PopupAuthBy _popupAuth = new PopupAuthBy(_data, ucAgent.SelectedAgent);
            //    //switch (_data.wType) {
            //    //    case 'H':
            //    //        _popupAuth.AuthEntry = AgentLockType.INS_CAPITAL_H; //凍結存款
            //    //        break;
            //    //    case 'F':
            //    //        _popupAuth.AuthEntry = AgentLockType.INS_CAPITAL_F; //凍M存款
            //    //        break;
            //    //    case 'M':
            //    //        _popupAuth.AuthEntry = AgentLockType.INS_CAPITAL_M; //月息單
            //    //        break;
            //    //    case 'S':
            //    //        _popupAuth.AuthEntry = AgentLockType.INS_CAPITAL_S; //股本存款
            //    //        break;
            //    //    case 'C':
            //    //        _popupAuth.AuthEntry = AgentLockType.INS_CAPITAL_C; //海外股本存款
            //    //        break;
            //    //    case 'Y':
            //    //        _popupAuth.AuthEntry = AgentLockType.INS_CAPITAL_Y; //食貨存款
            //    //        break;
            //    //    case 'O':
            //    //        _popupAuth.AuthEntry = AgentLockType.INS_CAPITAL_O; //營運存款
            //    //        break;
            //    //    default:
            //    //        _popupAuth.AuthEntry = AgentLockType.INS_CAPITAL; //IN Case not in all type
            //    //        break;
            //    //}
            //    //_data.wAgentCodeIn = ucAgent.SelectedAgent.wAgentCodeIn;
            //    //_popupAuth.FromButton = sender;
            //    //_popupAuth.Closed += _popupAuth_Closed;
            //    //_popupAuth.Show();
            //    //} else {

            //}
            //}
            //return base.Before_SaveCommand();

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
            CallFlow();
        }


        private async void Save(bool isPrint = false) {
            if (!__SaveImage) {
                TransferCentreModel pTCM = new Base.Model.TransferCentreModel();
                pTCM.pGUID = TransferGuid;

                TransferModel pTM = new TransferModel();
                //pTM.wFuncCd = FunctionCd;
                pTM.TransferDtl = new List<TransferModelDtl>();
                pTM.wCustomerRid = UcCustomerVM.wCustomerRID;
                pTM.wDepositor = UcCustomerVM.wCustCName;
                pTM.wMainCageCodeIn = LoginInfo.wCageMainCodeIn;
                pTM.wMainCounter = LoginInfo.wCounterMain;
                pTM.wCageCodeIn = LoginInfo.wCageCodeIn;
                pTM.wCounter = LoginInfo.wCounter;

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
                            wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                            wType = capitalType.ToString(),
                            wCompNo = CapitalTranResult.wCompNo,
                            wCageCodeIn = CapitalTranResult.wCageCodeIn,
                            wCounter = "1",
                            wAmount = UcAmountVM.wAmount,
                            wCurrCode = UcAmountVM.wCurrCode,
                            wFxRate = UcAmountVM.wFxRate,
                            wRefNo = CapitalTranResult.wRefNo,
                            wRemark = CapitalTranResult.wRemark,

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
                                wMIType = IswMIType ? "PHP_XIGANG" : "",
                                wTelbSessionID = CapitalTranResult.wTelbSessionID,
                                wTelebetRid = CapitalTranResult.wTelebetRid,
                                wTelebetSessionID = CapitalTranResult.wTelebetSessionID,
                                wCustExternalRollDtlRowID = __custExternalRollDtlRowID
                            }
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
                            wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                            wType = capitalType.ToString(),
                            wCompNo = UcCompanyVM.wCompNo,
                            wCageCodeIn = UcCompanyVM.wCageCodeIn,
                            wCounter = "1",
                            wAmount = UcAmountVM.wAmount,
                            wCurrCode = UcAmountVM.wCurrCode,
                            wFxRate = UcAmountVM.wFxRate,
                            wRefNo = "",
                            wRemark = CapitalTranResult.wRemark,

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
                    case CapitalAction.EDIT:
                        pTM.TransferDtl.Add(new TransferModelDtl() {
                            TranID = 1,
                            DtlID = _tmpDtlCount,
                            wTranSeq = _tmpDtlCount,
                            wTransferTranType = TransferTranType.UPDATE,
                            wTransferType = TransferType.CAPITAL,
                            RowID = CapitalTranResult.RowID,
                            wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                            wType = capitalType.ToString(),
                            wCompNo = UcCompanyVM.wCompNo,
                            wCageCodeIn = UcCompanyVM.wCageCodeIn,
                            wCounter = "1",
                            wAmount = UcAmountVM.wAmount,
                            wCurrCode = UcAmountVM.wCurrCode,
                            wFxRate = UcAmountVM.wFxRate,
                            wRefNo = "",
                            wRemark = CapitalTranResult.wRemark,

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
                                wCustExternalRollDtlRowID = __custExternalRollDtlRowID,
                                wEstUnHoldDate = CapitalTranResult.wEstUnHoldDate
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
                            wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                            wType = capitalType.ToString(),
                            wCompNo = UcCompanyVM.wCompNo,
                            wCageCodeIn = UcCompanyVM.wCageCodeIn,
                            wCounter = "1",
                            wAmount = UcAmountVM.wAmount,
                            wCurrCode = UcAmountVM.wCurrCode,
                            wFxRate = UcAmountVM.wFxRate,
                            wRefNo = "",
                            wRemark = CapitalTranResult.wRemark,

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
                                wDayIssueInterest = (short)DateTime.UtcNow.AddHours(8).Day,
                                wMIType = IswMIType ? "PHP_XIGANG" : "",
                                wTelbSessionID = CapitalTranResult.wTelbSessionID,
                                wTelebetRid = CapitalTranResult.wTelebetRid,
                                wTelebetSessionID = CapitalTranResult.wTelebetSessionID,
                                wCustExternalRollDtlRowID = __custExternalRollDtlRowID
                            }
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
                            wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                            wType = capitalType.ToString(),
                            wCompNo = UcCompanyVM.wCompNo,
                            wCageCodeIn = UcCompanyVM.wCageCodeIn,
                            wCounter = "1",
                            wAmount = UcAmountVM.wAmount,
                            wCurrCode = UcAmountVM.wCurrCode,
                            wFxRate = UcAmountVM.wFxRate,
                            wRefNo = "",
                            wRemark = CapitalTranResult.wRemark,

                            CapitalDtl = new CapitalTranDtl() {
                                DtlID = _tmpDtlCount,
                                wBPlayRefNo = CapitalTranResult.wBPlayRefNo,
                                wForeignRefNo = CapitalTranResult.wForeignRefNo,
                                wOperateRefNo = CapitalTranResult.wOperateRefNo,
                                wDayIssueInterest = (short)CapitalTranResult.wDayIssueInterest,
                                wMIType = IswMIType ? "PHP_XIGANG" : "",
                                wRate = (decimal)CapitalTranResult.wRate,
                                wMType = wMType,
                                wIOURefNo = CapitalTranResult.wIOURefNo,
                                wIOUType = CapitalTranResult.wIOUType,
                                wIOURid = (long)(CapitalTranResult.wIOURid ?? 0),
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
                pTCM.pTM = pTM;

                bool _RtnResult = Set_Transfer(ref pTCM, true);
                //__CustomerRID = pTCM.TransferCentreResult.Where(x => x.wTranType == CapitalTranResult.wTranType).FirstOrDefault().wCustomerRID.ToString();
                if (_RtnResult && this.capitalType == 'S') {
                    BecomeShareHolderSMS();
                }

                if (_RtnResult) {
                    __CustomerRID = pTCM.TransferCentreResult.FirstOrDefault().wCustomerRID.ToString();
                }

                if (_RtnResult && UcCustomerVM.UcPhotoVM.NewPhoto) {
                    //Save Image
                    __SaveImage = true;
                    Save_Image();
                }

                if (IsPopup && _RtnResult && !__SaveImage) {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                }

                if (IsFlow && _RtnResult) {
                    // SCM V2 Update RefNo to TranDtl record
                    if ((((Model.CapitalModel)ParamIn).bFlowCd) == "Telebet_V2" || (((Model.CapitalModel)ParamIn).bFlowCd) == "TelebetB_V2" || (((Model.CapitalModel)ParamIn).bFlowCd) == "EasyBet") {
                        string _HoldRefNo = pTCM.TransferCentreResult.Select(s => s.wRefNo).FirstOrDefault() ?? "";
                        await UpdateTelebetTranDtl(_HoldRefNo);
                    }
                }

                if (isPrint) {
                    //方法裏有close
                    BasePrint(pTCM.TransferCentreResult);
                    //LoadPrintData(pTCM.TransferCentreResult.FirstOrDefault().RowID ?? -1);
                } else {
                    Run_CloseCommand(_RtnResult);
                }
            } else {
                // If First time save image error.....
                Save_Image();
                Run_CloseCommand(true);
            }
        }

        private async void BecomeShareHolderSMS() {
            if (SysInfo.GetLoginInfoSysParam("IS_SEND_SMS_BECOMESHAREHOLDER", "") == "Y") {//2019-10-15 R#63634,OP#34381停止发送股東新入股SMS,因為SUNERP會籍已升級SMS中尊皇已經有SMS,所以需要取代它了
                GetCreditTranCapitalAmtRt pCreditTranCapitalAmtRt = new GetCreditTranCapitalAmtRt() {
                    pAgentCodeIn = UcAgentVM.wAgentCodeIn,
                    pCurrCode = UcAmountVM.wCurrCode,
                    pStatus = 'O'
                };
                GetCreditTranCapitalAmtRp _u = await __repository.GetCreditTranCapitalAmtAsync(pCreditTranCapitalAmtRt);
                GetCreditTranCapitalAmtResult capitalAmtResult = _u.wLst.FirstOrDefault();

                if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_SMS_BECOMESHAREHOLDER_V2", "") == "Y") {//2018-03-13 R#45461，OP#16177,新開戶及新會籍SMS,新入股股東部分
                    if ((capitalAmtResult.wCapitalAmt - capitalAmtResult.wCapitalAmtDiff) == 0 && (capitalAmtResult.wForeignCapitalAmt - capitalAmtResult.wForeignCapitalAmtDiff) == 0 &&
                         (capitalAmtResult.wCapitalAmtDiff + capitalAmtResult.wForeignCapitalAmtDiff) >= 5000000) {// 當股本由0增加至500萬或以上時，系統自動發出這則訊息，股本包括海外股本
                        List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                        Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                        _smsModel.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                        _smsModel.SMSType = SMSTemplateType.SMS_BECOMESHAREHOLDER;
                        _smsModel.wCurrCode = UcAmountVM.wCurrCode;
                        _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                        _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                        smsModelList.Add(_smsModel);
                        BaseSetSMS(smsModelList);
                    }
                } else {
                    if ((capitalAmtResult.wCapitalAmt - capitalAmtResult.wCapitalAmtDiff) == 0 && capitalAmtResult.wCapitalAmtDiff > 0) {
                        List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                        Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                        _smsModel.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                        _smsModel.SMSType = SMSTemplateType.SMS_BECOMESHAREHOLDER;
                        _smsModel.wCurrCode = UcAmountVM.wCurrCode;
                        _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                        _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                        smsModelList.Add(_smsModel);
                        BaseSetSMS(smsModelList);
                    }
                }
            }
        }

        private void Save_Image() {
            if (UcCustomerVM.UcPhotoVM.SaveFile(__CustomerRID, base.UpdateUserRid ?? 0)) {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
            }
        }

        private async Task UpdateTelebetTranDtl(string pRefNo) {
            GetTelebetTranDtlRp _u = await __repository.GetTelebetTranDtl(new GetTelebetTranDtlRt() { pRowID = wTelebetTranDtlRowID });

            if (_u.wRecordCount > 0) {
                GetTelebetTranDtlResult _tranDtldata = _u.wLst.FirstOrDefault();
                _tranDtldata.wHoldRefNo = pRefNo;

                SetTelebetTranDtlRp _setTranDtlRp = await __repository.SetTelebetTranDtl(_tranDtldata, base.FunctionCd, IsEastBetNewFlow, 'U');

                SendSMS();
            }
        }

        private void SendSMS() {
            List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

            Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
            _smsModel.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
            _smsModel.SMSType = SMSTemplateType.SMS_EASYBET_FUNDIN;
            _smsModel.MainCompNo = LoginInfo.wCompMainNo;
            _smsModel.ActionType = 'I';
            _smsModel.RowID = wTelebetTranDtlRowID;
            _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
            smsModelList.Add(_smsModel);
            BaseSetSMS(smsModelList);
        }

        #region Function

        private async void OnRefNo_LostFocus(string refno) {
            if (__isRefNoAutoGen || CapitalTranResult == null) return;
            if (this.capitalType == 'M' && !string.IsNullOrEmpty(refno)) {
                System.Text.RegularExpressions.Regex r = new System.Text.RegularExpressions.Regex("^[a-zA-Z0-9]*$");
                if (r.IsMatch(refno)) {
                    IsBusy = true;
                    GetCapitalTranWithSameRefNoRp _a = await __repository.GetCapitalTranWithSameRefNo(refno, CapitalTranResult.RowID);
                    if (_a.msg == "OK" && _a.wRecordCount > 0) {
                        ShowMessage(DialogType.Caution, Lang.txtMsgInfoSameRefNo);
                        CapitalTranResult.wRefNo = "";
                    }
                    IsBusy = false;
                } else {
                    ShowMessage(DialogType.Caution, Lang.global_msgInfoRefNoOnlyAlphaNumeric);
                    CapitalTranResult.wRefNo = "";
                }
            }

        }

        private void WithdrawData(object pRecord) {
            GetCapitalTran_StoreResult selectItem = (GetCapitalTran_StoreResult)pRecord;
            //CreatePopup(typeof(CapitalTranDtlWithdrawView), typeof(CapitalTranDtlWithdrawView).Name, new ModelBase() {
            //    bRowID = selectItem.RowID,
            //    bFunctionCd = FunctionCd == ViewModelCode.CAPITALTRAN_F_LST ? ViewModelCode.CAPITALTRAN_F_DTL_WD :
            //    FunctionCd == ViewModelCode.CAPITALTRAN_FF_LST ? ViewModelCode.CAPITALTRAN_FF_DTL_WD : ViewModelCode.CAPITALTRAN_FY_DTL_WD,
            //    bActionType = ActionType.INSERT
            //}, true, ActionType.INSERT);
            CreatePopup(typeof(FinancialCentreView), "FINANCIALCENTRE_RTN", new FinancialCentreModel {
                pDisplayType = capitalType == 'M' ? FinancialDisplayType.MTHINTEREST_WITHDRAWAL : FinancialDisplayType.HOLD_WITHDRAWAL,
                bRowID = ParamIn.bRowID,
                bRefNo = CapitalTranResult.wRefNo,
                bAgentCodeIn = __ucAgentVM.wAgentCodeIn,
                wCurrCode = UcAmountVM.wCurrCode
            }, true, ActionType.UPDATE, false);
        }

        private void SetCompControlVisibility() {
            //UcAgentVM.CanReadSCard = AcsUtils.GetLoginInfoCtrlParam("IS_SHOW_AGENT_CARD") == "Y";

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
                GetCapitalTran_Store_RefNoRp _u = new GetCapitalTran_Store_RefNoRp();
                if (ParamIn.bRowID != null && ParamIn.bRowID != 0)
                    _u = await __repository.GetCapitalTran_Store_RefNoAsync(new GetCapitalTran_Store_RefNoRt() { pRowID = ParamIn.bRowID, pRefNo = "", pTranType = "" });
                else if (!string.IsNullOrEmpty(ParamIn.bRefNo))
                    _u = await __repository.GetCapitalTran_Store_RefNoAsync(new GetCapitalTran_Store_RefNoRt() { pRefNo = ParamIn.bRefNo, pTranType = "CS" });
                if (this.capitalType == 'H') {
                    UcAmountVM.IsShowAllCurrAva = true;
                }

                if (_u.msg == "OK" && _u.wLst != null) {
                    CapitalTranResult = _u.wLst;
                    __ucAgentVM.wAgentCodeIn = _u.wLst.wAgentCodeIn;
                    //UcCustomerVM.wCustomerRID = _u.wLst.wCustomerRid;
                    __ucAmountVM.wAmount = _u.wLst.wAmount;
                    __ucAmountVM.wCurrCode = _u.wLst.wCurrCode;

                    __ucAmountVM.wFxRate = (decimal)_u.wLst.wFxRate;
                    __ucAmountVM.wAmountHKD = (decimal)_u.wLst.wAmountHKD;
                    //UcCustomerVM.wCustCName = _u.wLst.wDepositor;

                    __ucCustomerVM.wCustomerRID = _u.wLst.wCustomerRid;

                    UcCompanyVM.wCompNo = _u.wLst.wCompNo;
                    UcCompanyVM.wCageCodeIn = _u.wLst.wCageCodeIn;

                    IswMIType = (_u.wLst.wMIType == "PHP_XIGANG") ? true : false;
                    if (capitalType == 'H' && !string.IsNullOrEmpty(_u.wLst.wIOURefNo)) {
                        IsEnableBtnWithdraw = false;
                    }

                    if (capitalType == 'M' || capitalType == 'H')
                        LoadCapitalTranLstData();
                    _printData = _u;
                } else if (!IsInsertMode) {//edit show error
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                } else if (ParamIn is Model.CapitalModel) {
                    UcAmountVM.wAmount = ((Model.CapitalModel)ParamIn).wHoldAmt;
                    UcAmountVM.wCurrCode = ((Model.CapitalModel)ParamIn).wCurrCode;

                    UcCustomerVM.wCustomerRID = ((Model.CapitalModel)ParamIn).wCustomerRID;

                    //Input from Flow, Set default value
                    switch (((Model.CapitalModel)ParamIn).bFlowCd) {
                        case "BPlay":
                        case "SCMv3_BPlay":
                            CapitalTranResult.wBPlayRefNo = ((Model.CapitalModel)ParamIn).wBPlayRefNo;
                            //Sql return 出怪獸...改住先..
                            CapitalTranResult.wRemark = ((Model.CapitalModel)ParamIn).wRemark.Replace("<Ratio>", Lang.txtBPlayRatio);
                            if (((Model.CapitalModel)ParamIn).bFlowCd == "SCMv3_BPlay") {
                                wTelebetTranDtlRowID = ((Model.CapitalModel)ParamIn).wTelebetTranDtlRowID;
                            }
                            break;
                        case "Telebet":
                            CapitalTranResult.wTelbSessionID = ((Model.CapitalModel)ParamIn).wSessionIDStr + "_" + ((Model.CapitalModel)ParamIn).wTelebetRowID;
                            CapitalTranResult.wTelebetRid = ((Model.CapitalModel)ParamIn).wTelebetRowID;
                            CapitalTranResult.wTelebetSessionID = ((Model.CapitalModel)ParamIn).wSessionID;
                            break;
                        case "TelebetB":
                            CapitalTranResult.wTelbSessionID = ((Model.CapitalModel)ParamIn).wSessionIDStr + "_" + ((Model.CapitalModel)ParamIn).wTelebetRowID;
                            CapitalTranResult.wTelebetRid = ((Model.CapitalModel)ParamIn).wTelebetRowID;
                            CapitalTranResult.wTelebetSessionID = ((Model.CapitalModel)ParamIn).wSessionID;
                            CapitalTranResult.wBPlayRefNo = ((Model.CapitalModel)ParamIn).wBPlayRefNo;
                            //Sql return 出怪獸...改住先..
                            CapitalTranResult.wRemark = ((Model.CapitalModel)ParamIn).wRemark.Replace("<Ratio>", Lang.txtBPlayRatio);
                            break;
                        case "Telebet_V2":
                        case "EasyBet":
                            wTelebetTranDtlRowID = ((Model.CapitalModel)ParamIn).wTelebetTranDtlRowID;
                            UcCustomerVM.wCustCName = ((Model.CapitalModel)ParamIn).wTelbCustomerID;
                            break;
                        case "TelebetB_V2":
                            wTelebetTranDtlRowID = ((Model.CapitalModel)ParamIn).wTelebetTranDtlRowID;
                            CapitalTranResult.wBPlayRefNo = ((Model.CapitalModel)ParamIn).wBPlayRefNo;
                            UcCustomerVM.wCustCName = ((Model.CapitalModel)ParamIn).wTelbCustomerID;
                            //Sql return 出怪獸...改住先..
                            CapitalTranResult.wRemark = ((Model.CapitalModel)ParamIn).wRemark.Replace("<Ratio>", Lang.txtBPlayRatio);
                            break;
                        case "CustExtRoll":
                            __custExternalRollDtlRowID = ((Model.CapitalModel)ParamIn).wCustExternalRollDtlRowID ?? 0;
                            break;
                    }
                }
                if (!String.IsNullOrWhiteSpace(CapitalTranResult.wBPlayRefNo)) {
                    VisCapitalH = Visibility.Visible;
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadCapitalTranLstData() {
            try {
                IsBusy = true;
                GetCapitalTran_StoreRp _u = await __repository.GetCapitalTran_StoreAsync(new GetCapitalTran_StoreRt() {
                    pLineGrp = LoginInfo.wLineGrp,
                    pType = capitalType,
                    pTranType = "CR",
                    pRefNo = CapitalTranResult.wRefNo,
                    pShowStoreOutstanding = 'N'
                });
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        CapitalTranLstResult = new ObservableCollection<GetCapitalTran_StoreResult>(_u.wLst);
                    } else {
                        if (CapitalTranLstResult != null)
                            CapitalTranLstResult.Clear();

                        //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadIOURefInfo() {
            try {
                IsBusy = true;
                GetIOU_OSListRp _u = await __repository.GetIOU_OSListAsync(new GetIOU_OSListRt() {
                    pCompNo = 0,
                    pCageCodeIn = "",
                    pAgentCodeIn = "",
                    pDnAgentCodeIn = "",
                    pIncludeSpecial = this.wMType == "IOU" ? "N" : "Y",
                    pMType = this.wMType,
                    pLocationGrp = LoginInfo.wCompLocationGrp,
                    pIsExpire = "Y",
                    pWithRefNo = CapitalTranResult.wIOURefNo
                });
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        IOU_OSListResult = new ObservableCollection<GetIOU_OSListResult>(_u.wLst);
                        GetIOU_OSListResult _iouRec = IOU_OSListResult.Where(q => q.wRecType == "").FirstOrDefault();

                        string _iouTypeRemark = string.Empty;
                        if (_iouRec.wTranType == "SO")
                            _iouTypeRemark = "M";
                        else if (_iouRec.wTranType == "IO")
                            _iouTypeRemark = "U";
                        else if (_iouRec.wTranType == "CIO")
                            _iouTypeRemark = Lang.txtRollTypeCodeCIOU;
                        _iouTypeRemark = _iouTypeRemark + "#" + _iouRec.wRefNo;

                        CapitalTranResult.wRemark = _iouTypeRemark;

                        List<GetIOU_OSListResult> _freezeRec = IOU_OSListResult.Where(q => q.wRecType == "FD").ToList();

                        txtIOUInfo = Lang.txtOutstandAmt10K + ":" + Func.GetValueByBase(_iouRec.wOustandingAmount).ToString(ConstantString.STR_AMT_FORMAT) + ", " +
                                              Lang.txtFreezeAmt10K + ":" + Func.GetValueByBase(_iouRec.wFreezeAmount).ToString(ConstantString.STR_AMT_FORMAT) + ", " +
                                              Lang.txtIOUAgent + ":" + " " + _iouRec.wAgentCode + ", " +
                                              Lang.txtCapitalMType + ":" + " " + RollsMary.Share.Global.OptionLst.CapitalTranMTypeLst.Options.Where(x => x.Key == _iouRec.wIOUType).Select(x => x.Title).FirstOrDefault();
                        foreach (GetIOU_OSListResult _rec in _freezeRec) {
                            txtIOUInfo = txtIOUInfo + Environment.NewLine +
                                              Lang.txtFreezeAgent + ":" + " " + _rec.wAgentCode + ", " + Lang.txtFreezeAmt10K + ":" + Func.GetValueByBase(_rec.wFreezeAmount).ToString(ConstantString.STR_AMT_FORMAT);
                        }
                    } else {
                        if (IOU_OSListResult != null)
                            IOU_OSListResult.Clear();

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void CallFlow() {
            //if (!string.IsNullOrEmpty(CapitalTranResult.wBPlayRefNo) && PageActionType == ActionType.INSERT && IsFlow) {
            //    Set_FlowPage(new FlowModel() {
            //        bFunctionCd = FunctionCd,
            //        bFlowCd = FlowCd,
            //        bActionType = ActionType.EDIT,
            //        pBPlayRefNo = CapitalTranResult.wBPlayRefNo
            //    });
            //} else 

            if (IsFlow) {
                Set_FlowPage(new FlowModel() {
                    bFunctionCd = FunctionCd,
                    bFlowCd = FlowCd,
                    bActionType = ActionType.EDIT,
                    pBPlayRefNo = CapitalTranResult.wBPlayRefNo
                }, !(PageActionType == ActionType.INSERT));
            }
        }

        #endregion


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
        //    GetCapitalTran_Store_RowIDRp _u = await __repository.GetCapitalTran_Store_RowIDAsync(wRowID);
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