using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.View.UserControls;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Model;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Settlement.View;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.OptionItem;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Settlement.ViewModel {

    public class SettleTranComplexLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SettleTranComplexLstViewModel>(TypeKey);
        }

        #region private properties

        private ISettlementRepository _repository;
        private List<GetSettleTranDtlSumResult> __dataDtlSumLst;
        private GetSettleTranComplexLstResult __workingRecord;
        private bool __isCentralLogin = false;
        private DateTime __LastMthEndPeriod = DateTime.MinValue;
        private decimal __IOUExpireAmount;
        private decimal __Commission;
        private string __printType = "";
        //private ActionType __Action = ActionType.NONE;

        private long __UpdateUserRid;
        private string __remark;
        private string __cancelRemark;
        private string __recByCName;
        private string __updByActionCode;

        private long? __authByUserRID;
        private long? __centralUpdByUserRID;
        private long? __skipIVRAuthByUserRID;
        private long __customerRid = 0;
        private DateTime __centralUpdDt = DateTime.MinValue;

        private string __yearMth = "";
        private string __status = "";
        private string __showType = "";
        private string __agentCodeIn = "";
        private string __agentCName = "";
        private string __lineGrp = "";
        private string __isTryRun = "";
        private int __paidCompNo = 0;
        private string __paidCommString = "";
        private string __reportName = "rSalaryComplex2";

        #endregion private properties

        #region Constructor

        //public SettleTranLstViewModel() {
        //    //if (GalaSoft.MvvmLight.ViewModelBase.IsInDesignModeStatic) {
        //    //    AllCommission_Local = "123,321.00";
        //    //    SettledCommission_Local = "123,321.00";
        //    //    OutstandingCommission_Local = "123,321.00";

        //    //    AllCommission_Macau = "123,321.00";
        //    //    SettledCommission_Macau = "123,321.00";
        //    //    OutstandingCommission_Macau = "123,321.00";
        //    //}
        //}
        public SettleTranComplexLstViewModel(ISettlementRepository repository) {
            _repository = repository;
        }

        #endregion Constructor

        #region getters and setters

        //Search Panel Binding
        private SearchPanelViewModel _spvm;

        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);

                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //戶口， 狀態，顯示，戶口，中文姓名，日期，出糧地點，顯示預視資料
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 1, pText_Text = Lang.wYearMth, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.SettleTranStatusOptLst.OptionsAll, pUcList_ItemListName = Lang.wStatus });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.SettleTranShowOptLst.OptionsAll, pUcList_ItemListName = Lang.txtDisplay });

                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pCompIsShowAllLocation = false });
                    //_spvm.UcCompanyVM.wLocationText = Lang.txtArea;
                    //_spvm.UcCompanyVM.IsShowLocationCurrCodeOnly = true;
                    //_spvm.UcCompanyVM.IsShowAllLocation = false;
                    //_spvm.UcCompanyVM.IsShowCage = false;
                    //_spvm.UcCompanyVM.VisComp = Visibility.Collapsed;
                    //_spvm.UcCompanyVM.IsCurrCodeEnabled = false;
                    //_spvm.UcCompanyVM.wLocation = LoginInfo.wLocation;
                    //_spvm.UcCompanyVM.wCompNo = LoginInfo.wCompNo;

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 6, pText_Text = Lang.global_txtCName, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod, pSeq = 7, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company2, pSeq = 8, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pIsCompanyAll = true });
                    _spvm.UcCompanyVM2.wCompanyText = Lang.wPaidCompCName;
                    _spvm.UcCompanyVM2.IsShowAllLocation = _spvm.UcCompanyVM2.IsShowComp = _spvm.UcCompanyVM2.IsShowCurrCode = _spvm.UcCompanyVM2.IsShowLocation = false;
                    _spvm.UcCompanyVM2.IsShowDropDownComp = true;
                    //_spvm.UcCompanyVM2.wCompNo = 0;
                    //_spvm.UcCompanyVM2.IsCompanyAll = true;

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.CheckBox1, pSeq = 9, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pCheckBox_Content = Lang.txtDisplayTryRun });

                    _spvm.UcAgentCodeVM.wAgentCodeText = Lang.global_txtAgent;
                    _spvm.UcDateTimePeriodVM.Reset();
                    _spvm.PropertyChanged += _spvm_PropertyChanged;
                    //SetInitSearchPanel();
                }
                return _spvm;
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

        private ObservableCollection<GetSettleLocationPeriodResult> __PeriodLst;
        public ObservableCollection<GetSettleLocationPeriodResult> PeriodLst { get { return __PeriodLst; } set { Set(() => PeriodLst, ref __PeriodLst, value); } }

        private ObservableCollection<GetSettleTranComplexLstResult> __SettleTranLst;
        public ObservableCollection<GetSettleTranComplexLstResult> SettleTranLst { get { return __SettleTranLst; } set { Set(() => SettleTranLst, ref __SettleTranLst, value); } }

        //private ObservableCollection<GetSettleTranDtlSumResult> __SettleTranDtlSumLst;
        //public ObservableCollection<GetSettleTranDtlSumResult> SettleTranDtlSumLst { get { return __SettleTranDtlSumLst; } set { Set(() => SettleTranDtlSumLst, ref __SettleTranDtlSumLst, value); } }

        //private ObservableCollection<GetCommissionSummaryResult> __CommissionSummaryLst;
        //public ObservableCollection<GetCommissionSummaryResult> CommissionSummaryLst { get { return __CommissionSummaryLst; } set { Set(() => CommissionSummaryLst, ref __CommissionSummaryLst, value); } }

        //public bool IsCentralLogin { get { return __isCentralLogin;} set {Set(() => IsCentralLogin, ref __isCentralLogin, value);} }
        private string __AllCommission = "";

        public string AllCommission { get { return __AllCommission; } set { Set(() => AllCommission, ref __AllCommission, value); } }

        private string __AllSettledCommission = "";
        public string AllSettledCommission { get { return __AllSettledCommission; } set { Set(() => AllSettledCommission, ref __AllSettledCommission, value); } }

        private string __AllOutstandingCommission = "";
        public string AllOutstandingCommission { get { return __AllOutstandingCommission; } set { Set(() => AllOutstandingCommission, ref __AllOutstandingCommission, value); } }

        private string __AllCommission_Positive = "";
        public string AllCommission_Positive { get { return __AllCommission_Positive; } set { Set(() => AllCommission_Positive, ref __AllCommission_Positive, value); } }

        private string __AllSettledCommission_Positive = "";
        public string AllSettledCommission_Positive { get { return __AllSettledCommission_Positive; } set { Set(() => AllSettledCommission_Positive, ref __AllSettledCommission, value); } }

        private string __AllOutstandingCommission_Positive = "";
        public string AllOutstandingCommission_Positive { get { return __AllOutstandingCommission_Positive; } set { Set(() => AllOutstandingCommission_Positive, ref __AllOutstandingCommission_Positive, value); } }

        private string __AllCommission_Negative = "";
        public string AllCommission_Negative { get { return __AllCommission_Negative; } set { Set(() => AllCommission_Negative, ref __AllCommission_Negative, value); } }

        private string __AllSettledCommission_Negative = "";
        public string AllSettledCommission_Negative { get { return __AllSettledCommission_Positive; } set { Set(() => AllSettledCommission_Negative, ref __AllSettledCommission_Negative, value); } }

        private string __AllOutstandingCommission_Negative = "";
        public string AllOutstandingCommission_Negative { get { return __AllOutstandingCommission_Negative; } set { Set(() => AllOutstandingCommission_Negative, ref __AllOutstandingCommission_Negative, value); } }

        //OP#23106, 綜合出糧管理加入特批佣金差資料 begin
        private string __AllHoldSpecCommission = "";

        public string AllHoldSpecCommission { get { return __AllHoldSpecCommission; } set { Set(() => AllHoldSpecCommission, ref __AllHoldSpecCommission, value); } }

        private string __AllExpireSpecCommission = "";

        public string AllExpireSpecCommission { get { return __AllExpireSpecCommission; } set { Set(() => AllExpireSpecCommission, ref __AllExpireSpecCommission, value); } }

        private string __AllHoldSpecCommission_Positive = "";

        public string AllHoldSpecCommission_Positive { get { return __AllHoldSpecCommission_Positive; } set { Set(() => AllHoldSpecCommission_Positive, ref __AllHoldSpecCommission_Positive, value); } }

        private string __AllExpireSpecCommission_Positive = "";

        public string AllExpireSpecCommission_Positive { get { return __AllExpireSpecCommission_Positive; } set { Set(() => AllExpireSpecCommission_Positive, ref __AllExpireSpecCommission_Positive, value); } }

        private string __AllHoldSpecCommission_Negative = "";

        public string AllHoldSpecCommission_Negative { get { return __AllHoldSpecCommission_Negative; } set { Set(() => AllHoldSpecCommission_Negative, ref __AllHoldSpecCommission_Negative, value); } }

        private string __AllExpireSpecCommission_Negative = "";

        public string AllExpireSpecCommission_Negative { get { return __AllExpireSpecCommission_Negative; } set { Set(() => AllExpireSpecCommission_Negative, ref __AllExpireSpecCommission_Negative, value); } }

        private bool __IsPeriodBusy;
        public bool IsPeriodBusy { get { return __IsPeriodBusy; } set { Set(() => IsPeriodBusy, ref __IsPeriodBusy, value); } }

        private string __UseNewSalaryStatement = "N";
        public string UseNewSalaryStatement {
            get {
                return __UseNewSalaryStatement;
            }
            set {
                Set(() => UseNewSalaryStatement, ref __UseNewSalaryStatement, value);
            }
        }

        //private string __IsCentralUpdByVisable = "N";
        //public string IsCentralUpdByVisable { get { return __IsCentralUpdByVisable; } set { __IsCentralUpdByVisable = value; RaisePropertyChanged("IsCentralUpdByVisable"); } }

        //private string __IsCentralAuthVisable = "N";
        //public string IsCentralAuthVisable { get { return __IsCentralAuthVisable; } set { __IsCentralAuthVisable = value; RaisePropertyChanged("IsCentralAuthVisable"); } }

        private string __HideColumns = "";

        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        //chkIsIncludeSummaryDownDtl
        private bool __IsIncludeSummaryDownDtl = true;

        public bool IsIncludeSummaryDownDtl { get { return __IsIncludeSummaryDownDtl; } set { Set(() => IsIncludeSummaryDownDtl, ref __IsIncludeSummaryDownDtl, value); } }

        //chkIsIncludeFoodDrinkBF
        private bool __IsIncludeFoodDrinkBF = true;

        public bool IsIncludeFoodDrinkBF { get { return __IsIncludeFoodDrinkBF; } set { Set(() => IsIncludeFoodDrinkBF, ref __IsIncludeFoodDrinkBF, value); } }

        //chkIsIncludeMarkerRpt
        private bool __IsIncludeMarkerRpt = true;

        public bool IsIncludeMarkerRpt { get { return __IsIncludeMarkerRpt; } set { Set(() => IsIncludeMarkerRpt, ref __IsIncludeMarkerRpt, value); } }

        //chkIsIncludeExpenseBF
        private bool __IsIncludeExpenseBF = true;

        public bool IsIncludeExpenseBF { get { return __IsIncludeExpenseBF; } set { Set(() => IsIncludeExpenseBF, ref __IsIncludeExpenseBF, value); } }

        //chkIsIncludeMthEndExpense
        private bool __IsIncludeMthEndExpense = true;

        public bool IsIncludeMthEndExpense { get { return __IsIncludeMthEndExpense; } set { Set(() => IsIncludeMthEndExpense, ref __IsIncludeMthEndExpense, value); } }

        private bool __IsIncludeRewards = false;

        public bool IsIncludeRewards { get { return __IsIncludeRewards; } set { Set(() => IsIncludeRewards, ref __IsIncludeRewards, value); } }

        private bool _IsSummaryBusy;
        public bool IsSummaryBusy { get { return _IsSummaryBusy; } set { Set(() => IsSummaryBusy, ref _IsSummaryBusy, value); } }

        #endregion getters and setters

        #region ICommand
        private ICommand __ManageCommand;
        public ICommand ManageCommand {
            get {
                if (__ManageCommand == null) {
                    __ManageCommand = new RelayCommand(() => Manage());
                }
                return __ManageCommand;
            }
        }
        private ICommand __EditPeriodCommand;

        public ICommand EditPeriodCommand {
            get {
                if (__EditPeriodCommand == null) {
                    __EditPeriodCommand = new RelayCommand(() => EditPeriod());
                }
                return __EditPeriodCommand;
            }
        }

        private ICommand __PrintCommand;

        public ICommand PrintCommand {
            get {
                if (__PrintCommand == null) {
                    __PrintCommand = new RelayCommand<GetSettleTranComplexLstResult>((obj) => Print(obj));
                }
                return __PrintCommand;
            }
        }

        private ICommand __ReprintCommand;

        public ICommand ReprintCommand {
            get {
                if (__ReprintCommand == null) {
                    __ReprintCommand = new RelayCommand<GetSettleTranComplexLstResult>((obj) => Reprint(obj));
                }
                return __ReprintCommand;
            }
        }

        private ICommand __PreviewCommand;

        public ICommand PreviewCommand {
            get {
                if (__PreviewCommand == null) {
                    __PreviewCommand = new RelayCommand<GetSettleTranComplexLstResult>((obj) => Preview(obj));
                }
                return __PreviewCommand;
            }
        }

        private ICommand __PreviewNewStatementCommand;

        public ICommand PreviewNewStatementCommand {
            get {
                if (__PreviewNewStatementCommand == null) {
                    __PreviewNewStatementCommand = new RelayCommand<GetSettleTranComplexLstResult>((obj) => PreviewNewStatement(obj));
                }
                return __PreviewNewStatementCommand;
            }
        }

        private ICommand __CancelCommand;

        public ICommand CancelCommand {
            get {
                if (__CancelCommand == null) {
                    __CancelCommand = new RelayCommand<GetSettleTranComplexLstResult>((obj) => Cancel(obj));
                }
                return __CancelCommand;
            }
        }

        private ICommand __RecByCNameCommand;

        public ICommand RecByCNameCommand {
            get {
                if (__RecByCNameCommand == null) {
                    __RecByCNameCommand = new RelayCommand<GetSettleTranComplexLstResult>((obj) => GetCustomerForST(obj));
                }
                return __RecByCNameCommand;
            }
        }

        private ICommand __CentralCageAuthCommand;

        public ICommand CentralCageAuthCommand {
            get {
                if (__CentralCageAuthCommand == null) {
                    __CentralCageAuthCommand = new RelayCommand<GetSettleTranComplexLstResult>((obj) => CentralCageAuth(obj));
                }
                return __CentralCageAuthCommand;
            }
        }

        #endregion ICommand

        #region public function

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SETTLETRANCOMPLEXLST;
            //@@ModuleTitle = Lang.typeSETTLETRANLST_Core;
            TitleName = Lang.typeSETTLETRANCOMPLEXLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            base.Preload();
            Set_CommandEnable(CommandLst.DelCommand, false);
            SetInitSearchPanel();
            //this.Run_ResetCommand();
            //var s = SysInfo.GetLoginInfoCtrlParam("CENTRALCAGE_ID");
            __isCentralLogin = (LoginInfo.wCompNo.ToString() == SysInfo.GetLoginInfoCtrlParam("CENTRALCAGE_ID")) ? true : false;

            UseNewSalaryStatement = SysInfo.GetLoginInfoSysParam("Use_New_Statement", "");

            if (ParamIn.bData is SUNAppQRCodeDtlModel) {
                _spvm.UcAgentCodeVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
            } else if (!String.IsNullOrWhiteSpace(ParamIn.bAgentCodeIn)) {
                _spvm.UcAgentCodeVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
                _spvm.wText1 = ParamIn.bData as string;
            }

            //LoadData();
            LoadPeriod();
        }

        public override void Run_ResetCommand() {

            if (_spvm != null) {
                _spvm.Reset();
                SetInitSearchPanel();
            }

            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            //必需要有一行記錄作檢查
            //if no agent, need 2次授權
            Set_FunctionEvent("wIsInputAgent", (string.IsNullOrEmpty(SearchPanelVM.UcAgentCodeVM.wAgentCodeIn) ? "N" : "Y"), typeof(string));

            SearchStr = _spvm.GetSearchStr();
            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            // Set UcPagerVM.PageNum in LoadCheckLastMthEndPeriod_BeforeFilter()
            SearchStr_Org = _spvm.GetSearchStr();
            //_UcPagerVM.PageNum = 1;
            __isCentralLogin = (LoginInfo.wCompNo.ToString() == SysInfo.GetLoginInfoCtrlParam("CENTRALCAGE_ID")) ? true : false;

            LoadData();
            base.Run_SearchCommand();
            //Check_ActionCodeProcess(ActionType.SEARCH.ToString(), new ModelBase(), this.FunctionCd);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            base.px_ProcessAction(pFunctionCd, pActionType, pParam);

            if (pParam.bFunctionCd == AcsAuthFunction.SETTLE_AUTH_DEPT_ROLE.ToString()) {
                //update 中央信貸部CHECKBOX
                __workingRecord = pParam.bData as GetSettleTranComplexLstResult;
                __workingRecord.wCentralUpdBy = __centralUpdByUserRID = base.UpdateUserRid ?? 0;
                __centralUpdDt = DateTime.Now;
                //__sender = null;
                //InvokeOperation ioUpdateVwSettleTranCentralUpdByOnly = __wcf.ioUpdateVwSettleTranCentralUpdByOnly(__workingRecord);
                //ioUpdateVwSettleTranCentralUpdByOnly.Completed += ioUpdateVwSettleTranCentralUpdByOnly_Completed;
                //    UpdateSettleTran(__workingRecord);
                //} else if (pParam.bFunctionCd == AgentLockType.COMMISSION_PAID_CENTRAL.ToString()) {
                __skipIVRAuthByUserRID = base.UpdateAuthRid;
                __workingRecord.wIVRAuthBy = (__skipIVRAuthByUserRID == null) ? LoginInfo.wIVRAgentCodeIn : __workingRecord.wAgentCodeIn;
                __workingRecord.wIVRAuthDt = (__skipIVRAuthByUserRID == null) ? LoginInfo.wIVRUpdDt : DateTime.UtcNow.AddHours(8);
                UpdateSettleTran(__workingRecord);
            } else if (pParam.bFunctionCd.Equals(ViewModelCode.SETTLETRANADMINMODE)) {
                CreatePopup(typeof(SettleTranAdminModeView), "SettleTranAdminMode", pParam, true, pParam.bActionType);
            } else {
                //if (__authByUserRID == pUpdateUserRid || __skipIVRAuthByUserRID == pUpdateUserRid) {
                //    AcsUtils.SetHelpMsg(MessageType.Error, Lang.msgErrUpdByEqualAuthBy);
                //    AcsUtils.Busy();
                //    __authByUserRID = null;
                //    __skipIVRAuthByUserRID = null;
                //}

                if (pActionType == ActionType.SEARCH.ToString()) {
                    //LoadSettle();
                    _UcPagerVM.PageNum = 1;
                }
                if (pActionType == ActionType.EDIT.ToString() || pActionType == ActionType.DELETE.ToString()) {
                    if (pActionType == ActionType.EDIT.ToString()) {
                        __workingRecord.wPaidDate = LoginInfo.wInputDate;
                        __workingRecord.wPaidShift = LoginInfo.wInputShift;
                        __workingRecord.wPaidCompNo = LoginInfo.wCompNo;
                        __workingRecord.wPaidCompCName = LoginInfo.wCompCName;
                        __workingRecord.wUpdBy = __workingRecord.wPaidBy = base.UpdateUserRid ?? 0;
                        __workingRecord.wUpdDt = __workingRecord.wPaidDt = DateTime.UtcNow.AddHours(8);
                        __workingRecord.wAuthBy = __authByUserRID;

                        if (__customerRid != 0) {
                            __workingRecord.wCustomerRid = __customerRid;
                        }
                        __workingRecord.wStatus = 'C';

                        if (!String.IsNullOrEmpty(__recByCName)) __workingRecord.wRecByCName = __recByCName;
                        if (!String.IsNullOrEmpty(__remark)) __workingRecord.wRemark = __remark;
                    } else if (pActionType == ActionType.DELETE.ToString()) {
                        __workingRecord.wUpdBy = base.UpdateUserRid ?? 0;
                        __workingRecord.wAuthBy = __authByUserRID;
                        __workingRecord.wUpdDt = DateTime.UtcNow.AddHours(8);
                        __workingRecord.wStatus = 'X';
                        if (!String.IsNullOrEmpty(__cancelRemark)) __workingRecord.wRemarkCancel = __cancelRemark;
                    }
                    //__Action = pActionType;
                    SaveData(__workingRecord, pActionType);
                }
            }
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
            if (pRtnType == PopupResultType.Success) {
                if (pRtn is SettleRemarkComplexModel) {
                    var _obj = pRtn as SettleRemarkComplexModel;
                    var _data = _obj.bData as GetSettleTranComplexLstResult;
                    _data.wStatus = 'C';
                    _data.wUpdBy = _obj.UpdByUserRid;
                    //if (_obj.AuthByUserRID != null) __authByUserRID = _obj.AuthByUserRID;
                    //if (_obj.SkipIVRAuthByUserRID != null) __skipIVRAuthByUserRID = _obj.SkipIVRAuthByUserRID;
                    //if (!String.IsNullOrEmpty(_obj.Remark)) __remark = _obj.Remark;
                    //if (!String.IsNullOrEmpty(_obj.CancelRemark)) __cancelRemark = _obj.CancelRemark;
                    //if (!String.IsNullOrEmpty(_obj.RecByCName)) __recByCName = _obj.RecByCName;
                    //if (_obj.CustomerRid != null) __customerRid = _obj.CustomerRid ?? 0;
                    //return;
                    ////__isUpdateFxRateHKD = true;
                    //if (String.IsNullOrEmpty(_obj.UpdByActionCode)) {
                    //    AcsUtils.SetHelpMsg(MessageType.Information, Lang.msgInfoActionCodeRequired);
                    //    __authByUserRID = null;

                    //    // try to reopen the window
                    //    _obj.Closed += _popupSettleRemark_Closed;
                    //    _obj.Show();
                    //}
                    if (LoginInfo.wLineGrp == "") {
                        this.SendSMS(_obj);
                    }

                    //OP#4806
                    //IVR and print must within 15 minutes
                    //if (_data.wIVRAuthBy != null && (DateTime.UtcNow.AddHours(8).Subtract(Convert.ToDateTime(_data.wIVRAuthDt)) >= TimeSpan.FromMinutes(15)) && _obj.bActionType == ActionType.EDIT) {
                    //    ShowMessage(DialogType.Error, Lang.global_msgErrIVRAuthExpired);
                    //}
                    //else {
                    //__updByActionCode = _obj.UpdByActionCode;
                    if (_obj.bActionType == ActionType.EDIT) {
                        PrintAndSave(_obj.bActionType.ToString(), _data);

                        if (_data.wIOUAmt > 0 || _data.wIOUPenaltyAmt > 0) {
                            CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.FinancialCentreView", "FINANCIALCENTRE_RTN", new FinancialCentreModel {
                                bAgentCodeIn = _data.wAgentCodeIn,
                                pDisplayType = FinancialDisplayType.ALL,
                                bType = "SETTLEPAID"
                            }, true, ActionType.NONE, false);
                        }
                    }
                    //}
                } else {
                    LoadPeriod();
                }
            }
        }

        private void SendSMS(SettleRemarkComplexModel pResult) {
            string _smsType = "";
            switch (pResult.bActionType) {
                case ActionType.EDIT:
                    _smsType = SMSTemplateType.SMS_MONTH_END_SETTLE_COMPLEX;
                    break;

                default:
                    _smsType = SMSTemplateType.SMS_MONTH_END_SETTLE_CANCEL_COMPLEX;
                    break;
            }

            var _data = pResult.bData as GetSettleTranComplexLstResult;
            List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

            Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
            _smsModel.wAgentCodeIn = pResult.AgentCodeIn;
            _smsModel.SMSType = _smsType;
            _smsModel.MainCompNo = LoginInfo.wCompNo;
            _smsModel.ActionType = 'I';
            //_smsModel.RowID = _data.RowID ?? 0;
            _smsModel.pGuid = pResult.Guid;
            _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
            smsModelList.Add(_smsModel);

            BaseSetSMS(smsModelList);
            LoadSettle();
            LoadSettleCommSummary();
        }


        //public override void Run_ListViewExportCommand(object pListView) {
        //    string _tag = Func.GetListViewTag(pListView);
        //    switch (_tag) {
        //        case "GetSettleLocationPeriodResult":
        //            base.Base_ListViewExport<GetSettleLocationPeriodResult>(pListView);
        //            break;

        //        default:
        //            base.Base_ListViewExport<GetSettleTranComplexLstResult>(pListView);
        //            break;
        //    }
        //}

        #endregion public function

        #region private function

        private async void UpdateSettleTran(GetSettleTranComplexLstResult _data) {
            var _Rt = new GetSettleTranByGuidRt() { pGuid = _data.wGuid, pIsTryRun = __isTryRun };
            var _updateLst = await _repository.GetSettleTranByGuid(_Rt);
            if (_updateLst.msg == "OK" && _updateLst.wRecordCount > 0) {
                List<GetSettleTranByGuid_ForUpdateResult> _SettleTranLst = _updateLst.wLst.ToList();
                List<GetSettleTranResult> _tmpDataLst = new List<GetSettleTranResult>();
                GetSettleTranResult _tmpData = new GetSettleTranResult();

                foreach (GetSettleTranByGuid_ForUpdateResult _SettleTranData in _SettleTranLst) {
                    _SettleTranData.wCentralUpdBy = _data.wCentralUpdBy;
                    _SettleTranData.wIVRAuthBy = _data.wIVRAuthBy;
                    _SettleTranData.wIVRAuthDt = _data.wIVRAuthDt;

                    _tmpData = new GetSettleTranResult();
                    Share.Utils.CopyClassProperties(_SettleTranData, ref _tmpData);
                    _tmpDataLst.Add(_tmpData);
                }

                var _rtn = await _repository.SetSettleTran(_tmpDataLst, 'U');
                if (_rtn == "OK") {
                    LoadSettle();
                    //Check_ActionCodeProcess(ActionType.EDIT.ToString(), new ModelBase() { bFunctionCd = AgentLockType.COMMISSION_PAID_CENTRAL.ToString() }, this.FunctionCd);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + Environment.NewLine + _rtn);
                }
            }
        }

        private async void SaveData(GetSettleTranComplexLstResult _data, string __Action) {
            //var _rtn = await _repository.SetProcessSettleTran(_data);
            //if (_rtn == "OK") {
            //    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
            //    //SMS (Suncity only)
            //    if (LoginInfo.wLineGrp == "") {
            //        if (__Action == ActionType.EDIT.ToString() || __Action == ActionType.INSERT.ToString() || __Action == ActionType.DELETE.ToString()) {
            //            //vwSettleTran _data = (vwSettleTran)(__btnprintingRecord as Button).DataContext;
            //            if (__Commission > 0) {
            //                //    PopupSMSPreview_MLang _popupSMS = new PopupSMSPreview_MLang();
            //                //    _popupSMS.DataContext = __workingRecord;
            //                //    //_popupSMS.tbUpdByActionCode.Password = __updByActionCode;
            //                //    _popupSMS.setTemplateMode(AcsSMSTemplateType.SMS_MONTH_END_SETTLE, _data.wUpdBy ?? 1);
            //                //    _popupSMS.Show();
            //                //List<object> _smsResultList = new List<object>();
            //                //List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

            //                //Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
            //                //_smsModel.wAgentCodeIn = _data.wAgentCodeIn;
            //                //_smsModel.SMSType = __Action == ActionType.DELETE.ToString() ? SMSTemplateType.SMS_MONTH_END_SETTLE_CANCEL : SMSTemplateType.SMS_MONTH_END_SETTLE;
            //                //_smsModel.MainCompNo = LoginInfo.wCompMainNo;
            //                //_smsModel.ActionType = 'I';
            //                //_smsModel.pUpdBy = base.UpdateUserRid ?? 0;
            //                //_smsModel.pSMSSettleTranModel = _data.CastWithPropertyNames<Share.Models.SMS.SMSSettleTranModel>();
            //                //_smsModel.pSMSSettleTranModel.wCageCName = LoginInfo.wLineGrpCompCName;
            //                //_smsModel.pSMSSettleTranModel.wCageEName = LoginInfo.wLineGrpCompEName;
            //                ////.Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSIOUModel>()).ToList();
            //                //smsModelList.Add(_smsModel);
            //                //_smsResultList = BaseSetSMS(smsModelList);
            //            }
            //        }
            //    }

            //    if (__Action == ActionType.EDIT.ToString()) {
            //        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
            //        _symCrpt.Salt = Lang.wSalt;
            //        string strExtend = string.Format("pReport={0}&pAgentCodeIns={1}&pYearMth={2}&pCompNo={3}&pLineGrp={4}&pUpdBy={5}&pUseOldFormat={6}&pLocationGrp={7}&" +
            //                                         "pIsIncludeSummaryDownDtl={8}&pIsIncludeFoodDrinkBF={9}&pIsIncludeMarkerRpt={10}&pIsIncludeExpenseBF={11}&pIsIncludeMthEndExpense={12}",
            //                            "rSalarySummary", __workingRecord.wAgentCodeIn,
            //                            __workingRecord.wYearMth,
            //                            __workingRecord.wPaidCompNo,
            //                            __workingRecord.wLineGrp,
            //                            __workingRecord.wPaidBy,
            //                            "N",
            //                            __workingRecord.wLocationGrp,
            //                            IsIncludeSummaryDownDtl ? "Y" : "N",
            //                            IsIncludeFoodDrinkBF ? "Y" : "N",
            //                            IsIncludeMarkerRpt ? "Y" : "N",
            //                            IsIncludeExpenseBF ? "Y" : "N",
            //                            IsIncludeMthEndExpense ? "Y" : "N"
            //                            );
            //        // --------------------------------------------------------------------------------------------
            //        Call_ActiveReport(strExtend, base.FunctionCd);
            //    }

            //    LoadSettle();
            //} else {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + Environment.NewLine + _rtn);
            //}
        }

        private void CentralCageAuth(GetSettleTranComplexLstResult _data) {
            __PageAgentCodeIn = _data.wAgentCodeIn;
            Check_ActionCodeProcess(ActionType.EDIT.ToString(), new ModelBase() { bFunctionCd = AcsAuthFunction.SETTLE_AUTH_DEPT_ROLE.ToString(), bData = _data }, this.FunctionCd);
        }

        private async void GetCustomerForST(GetSettleTranComplexLstResult _data) {
            GetCustomerForSTRt _rt = new GetCustomerForSTRt() { pCustomerRid = _data.wCustomerRid ?? 0 };
            GetCustomerForSTRp _u = await _repository.GetCustomerForST(_rt);
            if (_u.wRecordCount > 0) {
                var _customer = _u.wLst.FirstOrDefault();

                if (_customer != null) {
                    CreatePopup(typeof(UcPhotoEnlargeView), "", new UploadFileModel() {
                        wRefRID = _customer.RowID.ToString(),
                        //wDesc = __docResult.wDesc,
                        //wFile = docResult.wDocName + docResult.wDocExt,
                        RowID = _customer.RowID,
                        wStatus = _customer.wStatus,
                        //wCategory = _customer.wCategory,
                        wByteFile = _u.wByteFileLst != null ? _u.wByteFileLst[0] : null,
                        //wFileExt = __docResult.wDocExt,
                        //wFileName = __docResult.wDocName
                    }, true, ActionType.EDIT);
                }
            } else {
                CreatePopup(typeof(UcPhotoEnlargeView), "", new UploadFileModel() {
                    wRefRID = "0",
                    //wDesc = __docResult.wDesc,
                    //wFile = docResult.wDocName + docResult.wDocExt,
                    RowID = 0,
                    wStatus = ' ',
                    //wCategory = _customer.wCategory,
                    wByteFile = null,
                    //wFileExt = __docResult.wDocExt,
                    //wFileName = __docResult.wDocName
                }, true, ActionType.EDIT);
            }
        }

        private void Reprint(GetSettleTranComplexLstResult _data) {
            __printType = "Reprint";
            CheckIOUb4Print(_data); // check marker and pass IOUExpireAmount to popupSettleReamrk
        }

        private void Preview(GetSettleTranComplexLstResult _data) {
            SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
            _symCrpt.Salt = Lang.wSalt;
            string strExtend = "";
            __reportName = string.Compare(_data.wYearMth, "201512") >= 0 ? "rSalaryComplex2" : "rSalaryComplex";

            if (SearchPanelVM.wCheckBox1 == "Y") {
                strExtend = string.Format("pReport={0}&pAgentCodeIns={1}&pYearMth={2}&pCompNo={3}&pLineGrp={4}&pUpdBy={5}&pUseOldFormat={6}&pReprint=1&pPreview=1&pWatermark=PREVIEW&" +
                                          "pLocationGrp={7}&pTryRunMode={8}&" +
                                          "pIsIncludeSummaryDownDtl={9}&pIsIncludeFoodDrinkBF={10}&pIsIncludeMarkerRpt={11}&pIsIncludeExpenseBF={12}&pIsIncludeMthEndExpense={13}&pLangCode={14}&pLocationGrpDtl={15}",
                                  __reportName, _data.wAgentCodeIn,
                                  _data.wYearMth,
                                  LoginInfo.wCompNo,
                                  LoginInfo.wLineGrp,
                                  base.UpdateUserRid,
                                  "N",
                                  "",
                                  "Y",
                                   IsIncludeSummaryDownDtl ? "Y" : "N",
                                   IsIncludeFoodDrinkBF ? "Y" : "N",
                                   IsIncludeMarkerRpt ? "Y" : "N",
                                   IsIncludeExpenseBF ? "Y" : "N",
                                   IsIncludeMthEndExpense ? "Y" : "N",
                                   LoginInfo.wPrintoutLang,
                                   ""
                                  );
            } else {
                strExtend = string.Format("pReport={0}&pAgentCodeIns={1}&pYearMth={2}&pCompNo={3}&pLineGrp={4}&pUpdBy={5}&pUseOldFormat={6}&pReprint=1&pPreview=1&pWatermark=PREVIEW&pLocationGrp={7}&" +
                                          "pIsIncludeSummaryDownDtl={8}&pIsIncludeFoodDrinkBF={9}&pIsIncludeMarkerRpt={10}&pIsIncludeExpenseBF={11}&pIsIncludeMthEndExpense={12}&pLangCode={13}&pLocationGrpDtl={14}&" +
                                          "pTryRunMode={15}",
                                   __reportName, _data.wAgentCodeIn,
                                   _data.wYearMth,
                                   LoginInfo.wCompNo,
                                   LoginInfo.wLineGrp,
                                   base.UpdateUserRid,
                                   "N",
                                   "",
                                   IsIncludeSummaryDownDtl ? "Y" : "N",
                                   IsIncludeFoodDrinkBF ? "Y" : "N",
                                   IsIncludeMarkerRpt ? "Y" : "N",
                                   IsIncludeExpenseBF ? "Y" : "N",
                                   IsIncludeMthEndExpense ? "Y" : "N",
                                   LoginInfo.wPrintoutLang,
                                   "",
                                   "N"
                               );
            }
            // --------------------------------------------------------------------------------------------
            Call_ActiveReport(strExtend, base.FunctionCd);
        }

        private void PreviewNewStatement(GetSettleTranComplexLstResult _data) {
            SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
            _symCrpt.Salt = Lang.wSalt;
            string strExtend = "";
            __reportName = "rSalaryStatement";

            strExtend = string.Format("pReport={0}&pAgentCodeIns={1}&pYearMth={2}&pCompNo={3}&pLineGrp={4}&pUpdBy={5}&pUseOldFormat={6}&pReprint=1&pPreview=1&pWatermark=PREVIEW&pLocationGrp={7}&" +
                                      "pIsIncludeSummaryDownDtl={8}&pIsIncludeFoodDrinkBF={9}&pIsIncludeMarkerRpt={10}&pIsIncludeExpenseBF={11}&pIsIncludeMthEndExpense={12}&pLangCode={13}&pLocationGrpDtl={14}&" +
                                      "pTryRunMode={15}&pIsIncludeRewards={16}&pIsExtraComm={17}",
                               __reportName, _data.wAgentCodeIn,
                               _data.wYearMth,
                               LoginInfo.wCompNo,
                               LoginInfo.wLineGrp,
                               base.UpdateUserRid,
                               "N",
                               "",
                               IsIncludeSummaryDownDtl ? "Y" : "N",
                               IsIncludeFoodDrinkBF ? "Y" : "N",
                               IsIncludeMarkerRpt ? "Y" : "N",
                               IsIncludeExpenseBF ? "Y" : "N",
                               IsIncludeMthEndExpense ? "Y" : "N",
                               LoginInfo.wPrintoutLang,
                               "",
                                (SearchPanelVM.wCheckBox1 == "Y") ? "Y" : "N",
                               IsIncludeRewards ? "Y" : "N",
                               (_data.wIsExtraComm == 'Y') ? "Y": "N"
                           );
            // --------------------------------------------------------------------------------------------
            Call_ActiveReport(strExtend, base.FunctionCd);
        }

        private void PrintAndSave(string actionType, GetSettleTranComplexLstResult _data) {
            //Only Print report
            if (_data.wStatus == 'C') {
                string strExtend = "";
                
                if (string.Compare(_data.wYearMth, "201604") >= 0 && UseNewSalaryStatement == "Y") {
                    __reportName = "rSalaryStatement";

                    strExtend = string.Format("pReport={0}&pAgentCodeIns={1}&pYearMth={2}&pCompNo={3}&pLineGrp={4}&pUpdBy={5}&pUseOldFormat={6}&pReprint=1&pPreview=1&pWatermark=&" +
                                              "pLocationGrp={7}&pTryRunMode={8}&" +
                                              "pIsIncludeSummaryDownDtl={9}&pIsIncludeFoodDrinkBF={10}&pIsIncludeMarkerRpt={11}&pIsIncludeExpenseBF={12}&pIsIncludeMthEndExpense={13}&pLangCode={14}&pLocationGrpDtl={15}&pIsIncludeRewards={16}&pIsExtraComm={17}",
                                      __reportName,
                                      _data.wAgentCodeIn,
                                      _data.wYearMth,
                                      LoginInfo.wCompNo,
                                      LoginInfo.wLineGrp,
                                      _data.wUpdBy,
                                      "N",
                                      "ALL",
                                      SearchPanelVM.wCheckBox1 == "Y" ? "Y" : "N",
                                      IsIncludeSummaryDownDtl ? "Y" : "N",
                                      IsIncludeFoodDrinkBF ? "Y" : "N",
                                      IsIncludeMarkerRpt ? "Y" : "N",
                                      IsIncludeExpenseBF ? "Y" : "N",
                                      IsIncludeMthEndExpense ? "Y" : "N",
                                      LoginInfo.wPrintoutLang,
                                      "",
                                      IsIncludeRewards ? "Y" : "N",
                                      (_data.wIsExtraComm == 'Y') ? "Y" : "N"
                                      );
                } else {
                    __reportName = string.Compare(_data.wYearMth, "201512") >= 0 ? "rSalaryComplex2" : "rSalaryComplex";
                    strExtend = string.Format("pReport={0}&pAgentCodeIns={1}&pYearMth={2}&pCompNo={3}&pLineGrp={4}&pUpdBy={5}&pUseOldFormat={6}&pReprint=1&pPreview=1&pWatermark=&" +
                                              "pLocationGrp={7}&pTryRunMode={8}&" +
                                              "pIsIncludeSummaryDownDtl={9}&pIsIncludeFoodDrinkBF={10}&pIsIncludeMarkerRpt={11}&pIsIncludeExpenseBF={12}&pIsIncludeMthEndExpense={13}&pLangCode={14}&pLocationGrpDtl={15}",
                                      __reportName,
                                      _data.wAgentCodeIn,
                                      _data.wYearMth,
                                      LoginInfo.wCompNo,
                                      LoginInfo.wLineGrp,
                                      _data.wUpdBy,
                                      "N",
                                      "ALL",
                                      SearchPanelVM.wCheckBox1 == "Y" ? "Y" : "N",
                                      IsIncludeSummaryDownDtl ? "Y" : "N",
                                      IsIncludeFoodDrinkBF ? "Y" : "N",
                                      IsIncludeMarkerRpt ? "Y" : "N",
                                      IsIncludeExpenseBF ? "Y" : "N",
                                      IsIncludeMthEndExpense ? "Y" : "N",
                                      LoginInfo.wPrintoutLang,
                                      ""
                                      );
                }

                Call_ActiveReport(strExtend, base.FunctionCd);
            }
        }

        private async void Print(GetSettleTranComplexLstResult _data) {
            __printType = "Print";
            __isCentralLogin = (LoginInfo.wCompNo.ToString() == SysInfo.GetLoginInfoCtrlParam("CENTRALCAGE_ID")) ? true : false;
            // if central but 1~3 months use normal cage flow
            __LastMthEndPeriod = getLastMthEndPeriod("ALL", _data.wSettleLineGrp);
            if (__isCentralLogin && (__LastMthEndPeriod <= Convert.ToDateTime(_data.wYearMth.Insert(4, "-") + "-01").AddMonths(2)))
                __isCentralLogin = false;
            //
            if (__isCentralLogin && _data.wCentralUpdBy == null && (decimal)_data.wRealCommissionCutoffHKD > 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgDoCentralAuthorizeFirst);
            }
            // 中央信貸部 no need auth same agent twice within 30 minutes, need update wAuthBy and wAuthUpdDt
            else if (__isCentralLogin && LoginInfo.wIVRAgentCodeIn == _data.wAgentCodeIn && _data.wAuthBy == null
                && (LoginInfo.wIVRUpdDt ?? DateTime.MinValue).AddMinutes(30) >= DateTime.UtcNow.AddHours(8)) {
                _data.wIVRAuthBy = LoginInfo.wIVRAgentCodeIn;
                _data.wIVRAuthDt = DateTime.UtcNow.AddHours(8);

                //var _rtn = await _repository.SetSettleTran(new List<GetSettleTranComplexLstResult>() { _data }, 'U');
                //if (_rtn == "OK") {
                //    CheckIOUb4Print(_data);
                //} else {
                //    ShowMessage(DialogType.Error, String.Format(Lang.global_msgErrorAuthFailed, Lang.wIVRAuthByCName) + Environment.NewLine + _rtn);
                //}
            } else {
                CheckIOUb4Print(_data); // check marker and pass IOUExpireAmount to popupSettleReamrk
            }
        }

        private void Cancel(GetSettleTranComplexLstResult _data) {
            CreatePopup(typeof(SettleRemarkComplexDtlView), "SettleTranComplexLst",
                            new SettleRemarkComplexModel {
                                bActionType = ActionType.DELETE,
                                bData = _data,
                                bFunctionCd = this.FunctionCd,

                                CancelRemark = (!String.IsNullOrEmpty(__cancelRemark)) ? __cancelRemark : (!String.IsNullOrEmpty(_data.wRemarkCancel)) ? _data.wRemarkCancel : String.Empty,
                                LocationGrp = "",
                                AgentCodeIn = _data.wAgentCodeIn,
                                YearMth = _data.wYearMth,
                                Guid = _data.wGuid,
                            }, true, ActionType.DELETE);
        }

        private async void CheckIOUb4Print(GetSettleTranComplexLstResult _data) {
            var _rtn = await _repository.GetAgentSummary_IOUStatus(_data.wAgentCodeIn, "N");
            if (_rtn.msg == "OK") {
                __IOUExpireAmount = (decimal)(_rtn.wLst.Where(q => q.wTranType == "").FirstOrDefault().wIOUExpireAmount ?? 0);
                //外線不用IVR 及 2次授權
                if (LoginInfo.wLineGrp != "") {
                    PrintOrRePrint(_data);
                } else {
                    if (SearchPanelVM.wCheckBox1 == "Y") {
                        PrintOrRePrint(_data);
                    } else {
                        LoadCheckLastMthEndPeriod(_data);
                    }
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgNoRecord);
            }
        }

        private void PrintOrRePrint(GetSettleTranComplexLstResult _data) {
            if (_data.wRealCommissionCutoffHKD == null) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissingFxRate);
            } else {
                __Commission = (decimal)_data.wRealCommissionCutoffHKD;
                SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                _symCrpt.Salt = Lang.wSalt;
                if (__printType == "Reprint") {
                    string strExtend = "";
                    if (string.Compare(_data.wYearMth, "201604") >= 0 && UseNewSalaryStatement == "Y") {
                        __reportName = "rSalaryStatement";
                        strExtend = string.Format("pReport={0}&pAgentCodeIns={1}&pYearMth={2}&pCompNo={3}&pLineGrp={4}&pUpdBy={5}&pUseOldFormat={6}&pWatermark=COPY&pLocationGrp={7}&" +
                                                         "pIsIncludeSummaryDownDtl={8}&pIsIncludeFoodDrinkBF={9}&pIsIncludeMarkerRpt={10}&pIsIncludeExpenseBF={11}&pIsIncludeMthEndExpense={12}&" +
                                                         "pTryRun={13}&pIsIncludeRewards={14}&pLangCode={15}&pIsExtraComm={16}",
                                            __reportName, _data.wAgentCodeIn,
                                            _data.wYearMth,
                                            LoginInfo.wCompNo,   //_data.wPaidCompNo,
                                            LoginInfo.wLineGrp,
                                            _data.wUpdBy,
                                            "N",
                                            "",
                                            IsIncludeSummaryDownDtl ? "Y" : "N",
                                            IsIncludeFoodDrinkBF ? "Y" : "N",
                                            IsIncludeMarkerRpt ? "Y" : "N",
                                            IsIncludeExpenseBF ? "Y" : "N",
                                            IsIncludeMthEndExpense ? "Y" : "N",
                                            "N",
                                            IsIncludeRewards ? "Y" : "N",
                                            LoginInfo.wPrintoutLang,
                                            (_data.wIsExtraComm == 'Y') ? "Y" : "N"

                                            );

                    } else {
                        __reportName = string.Compare(_data.wYearMth, "201512") >= 0 ? "rSalaryComplex2" : "rSalaryComplex";
                        strExtend = string.Format("pReport={0}&pAgentCodeIns={1}&pYearMth={2}&pCompNo={3}&pLineGrp={4}&pUpdBy={5}&pUseOldFormat={6}&pWatermark=COPY&pLocationGrp={7}&" +
                                                         "pIsIncludeSummaryDownDtl={8}&pIsIncludeFoodDrinkBF={9}&pIsIncludeMarkerRpt={10}&pIsIncludeExpenseBF={11}&pIsIncludeMthEndExpense={12}&" +
                                                         "pTryRun={13}",
                                            __reportName, _data.wAgentCodeIn,
                                            _data.wYearMth,
                                            LoginInfo.wCompNo,   //_data.wPaidCompNo,
                                            LoginInfo.wLineGrp,
                                            _data.wUpdBy,
                                            "N",
                                            "",
                                            IsIncludeSummaryDownDtl ? "Y" : "N",
                                            IsIncludeFoodDrinkBF ? "Y" : "N",
                                            IsIncludeMarkerRpt ? "Y" : "N",
                                            IsIncludeExpenseBF ? "Y" : "N",
                                            IsIncludeMthEndExpense ? "Y" : "N",
                                            "N"
                                            );
                    }
                    Call_ActiveReport(strExtend, base.FunctionCd);
                } else {
                    //IVR and print must within 15 minutes
                    if (_data.wIVRAuthBy != null && (DateTime.UtcNow.AddHours(8).Subtract(Convert.ToDateTime(_data.wIVRAuthDt)) >= TimeSpan.FromMinutes(15))) {
                        ShowMessage(DialogType.Error, Lang.global_msgErrIVRAuthExpired);
                    } else {
                        CreatePopup(typeof(SettleRemarkComplexDtlView), "SettleTranComplexLst",
                        new SettleRemarkComplexModel {
                            bActionType = ActionType.EDIT,
                            bData = _data,
                            bFunctionCd = this.FunctionCd,

                            AgentName = _data.wAgentCName,
                            AgentCodeIn = _data.wAgentCodeIn,
                            RecByCName = (!String.IsNullOrEmpty(__recByCName)) ? __recByCName : (!String.IsNullOrEmpty(_data.wRecByCName)) ? _data.wRecByCName : String.Empty,
                            Remark = (!String.IsNullOrEmpty(__remark)) ? __remark : (!String.IsNullOrEmpty(_data.wRemark)) ? _data.wRemark : String.Empty,
                            LocationGrp = "",
                            UpdByUserRid = LoginInfo.wUserRid.Value,
                            Commission = __Commission,
                            IOUExpireAmount = __IOUExpireAmount,
                            IsCentralLogin = __isCentralLogin,
                            YearMth = _data.wYearMth,
                            Guid = _data.wGuid,
                        }, true, ActionType.EDIT);
                    }
                }
            }
        }

        private async void Call_ActiveReport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            GetActiveRptRp _grp = new GetActiveRptRp();
            string _taskKey = Variable.Get_IncrementTaskKey("Report");
            bool _isNoData = false;
            IsBusy = true;

            try {
                GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    SetTaskInProgress(true, "Pdf", _taskKey, Lang.typeSETTLETRANCOMPLEXLST_Core + Lang.global_Salary, true, null, "", "", null);
                    _grp = await _repository.GetActiveReport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0) {
                            _isNoData = true;
                            throw new CustomException(Lang.global_msgNoRecord);
                        }
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.PDF, 0);
                    } else {
                        _isNoData = true;
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg + _grp.msgInfo);
                    }
                } else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            } catch (CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
                bool _isShowMsg = (_isNoData) ? false : true;
                bool _isRemoveProgress = (_isNoData) ? true : false;
                SetTaskInProgress(false, "Pdf", _taskKey, Lang.typeSETTLETRANCOMPLEXLST_Core + Lang.global_Salary, true, new ModelBase() { bData = _grp.pData, bFunctionCd = pFunctionCd, bActionType = ActionType.PRINT }, "RollsMary.Report.dll", "RollsMary.Report.View.ReportOperationView", null, _isRemoveProgress, _isShowMsg);
            }
        }

        ////private void Open_Files(byte[] pReportArr, string pFunctionCd, ExportFileType pFilesType = ExportFileType.PDF, int filterRowNumber = 0) {
        ////    try {
        ////        // Get temp file name (%TEMP% path)
        ////        string _pathTemp = Path.GetTempPath();
        ////        // Get random file name without extension
        ////        string _extention = ".pdf";
        ////        string _file = "Pdf";
        ////        if (pFilesType.Equals(ExportFileType.EXCEL)) {
        ////            _extention = ".xlsx";
        ////            _file = "Xls";
        ////        }
        ////        if (!string.IsNullOrWhiteSpace(pFunctionCd))
        ////            _file = pFunctionCd + _file;
        ////        else
        ////            _file += "Report";
        ////        _file += "_" + DateTime.Now.ToString(ConstantString.STR_RPT_DATETIME);
        ////        // Get file path
        ////        string _path = Path.Combine(_pathTemp, _file + _extention);

        ////        File.WriteAllBytes(_path, pReportArr);

        ////        Process _process = new Process();
        ////        _process.StartInfo.FileName = _path;
        ////        _process.Start();

        ////    }
        ////    catch (Exception) {
        ////        throw;
        ////    }
        ////}

        private async void LoadCheckLastMthEndPeriod(GetSettleTranComplexLstResult _data) {
            var _rtn = await _repository.GetMthEndPeriod(LoginInfo.wLineGrp);

            if (_rtn != null) {
                if (Convert.ToInt32(_data.wYearMth) > _rtn && _rtn.Value != 0) {
                    ShowMessage(DialogType.Error, Lang.global_msgMthEndPrepare);
                } else {
                    PrintOrRePrint(_data);
                }
            }
        }

        private void Manage() {
            ModelBase _param = new ModelBase() { bData = SettleTranLst, bActionType = ActionType.EDIT, bFunctionCd = ViewModelCode.SETTLETRANADMINMODE };
            Check_ActionCodeProcess("SEARCH", _param, "SETTLETRANADMINMODE");
        }


        private void EditPeriod() {
            CreatePopup(typeof(SettleLocationPeriodDtlView), "SettleTranComplexLst", new ModelBase { bFunctionCd = this.FunctionCd }, true, ActionType.EDIT);
        }

        private void _spvm_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wCheckBox1":
                    SettleTranLst = null;
                    break;
            }
        }

        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadSettle();
                        LoadSettleCommSummary();
                    }
                    break;

                case "SortParam":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadSettle();
                    }
                    break;
            }
        }

        private async void LoadData() {
            int _num = 0;
            if (String.IsNullOrEmpty(SearchPanelVM.wText1) && SearchPanelVM.UcAgentCodeVM.AgentData == null) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoYearMthOrAgentRequired);
                return;
            } else if ((SearchPanelVM.wText1.Length != 6 || !int.TryParse(SearchPanelVM.wText1, out _num)) && SearchPanelVM.UcAgentCodeVM.AgentData == null) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoYearMthWrong);
                return;
            }

            if (!String.IsNullOrEmpty(SearchPanelVM.wText1) && (SearchPanelVM.wText1.Length != 6 || !int.TryParse(SearchPanelVM.wText1, out _num))) {
                var _rtn = await _repository.GetCommissionCard(SearchPanelVM.wText1);
                if (_rtn.msg == "OK") {
                    if (LoginInfo.wCompGroupID != "SUNCITY" || _rtn.wHasCard) {
                        LoadCheckLastMthEndPeriod_BeforeFilter();
                    } else {
                        ShowMessage(DialogType.Caution, Lang.global_msgInfoCommissionCardNotExists);
                    }
                }
            } else {
                LoadCheckLastMthEndPeriod_BeforeFilter();
            }
        }

        private async void LoadCheckLastMthEndPeriod_BeforeFilter() {
            var _rtn = await _repository.GetMthEndPeriod(LoginInfo.wLineGrp);
            if (_rtn != null) {
                bool _passCheck = true;
                bool _needAuth = false;
                if (LoginInfo.wLineGrp == "") {
                    DateTime _dt = Convert.ToDateTime(String.IsNullOrEmpty(SearchPanelVM.wText1) ? "1900-01-01" : SearchPanelVM.wText1.Insert(4, "-") + "-01");

                    if (SearchPanelVM.wCheckBox1 == "Y" && (_dt <= Convert.ToDateTime(_rtn.ToString().Insert(4, "-") + "-01")))
                    {
                        ShowMessage(DialogType.Caution, String.Format(Lang.global_msgInfoPreviewPeriodOnly,
                            Convert.ToDateTime(_rtn.Value.ToString().Insert(4, "-") + "-01").AddMonths(1).ToString(ConstantString.STR_DATE_YEARMTH)));
                        _passCheck = false;
                    }

                    //if no agent, need 2次授權
                    else if (SearchPanelVM.UcAgentCodeVM.AgentData == null)
                    {
                        _passCheck = true;
                        _needAuth = true;
                    }
                    //period less than LastMthEndPeriod must input agent
                    else if (!(SearchPanelVM.wCheckBox1 == "Y") && _dt <= Convert.ToDateTime(_rtn.Value.ToString().Insert(4, "-") + "-01") && SearchPanelVM.UcAgentCodeVM.AgentData == null)
                    {
                        ShowMessage(DialogType.Caution, Lang.global_msgInfoAgentRequired);

                        //AcsUtils.Busy();
                        _passCheck = false;
                    }

                    //取消出佣必須二次授權 // maybe not in use
                    if (PageActionType == ActionType.DELETE) {
                        _needAuth = true;
                    }

                    if (_passCheck) {
                        //#if DEBUG
                        _needAuth = false;
                        //#endif
                        if (_needAuth == true) {
                            Check_ActionCodeProcess(ActionType.SEARCH.ToString(), new ModelBase(), this.FunctionCd);
                            ////vwSettleTran _rec = new vwSettleTran();
                            ////PopupAuthBy _popupAuth = new PopupAuthBy(_rec, null);
                            ////_popupAuth.AuthEntry = (AcsShared.PageParam.Action == AcsPageAction.Delete) ? AgentLockType.COMMISSION_CANCEL : AgentLockType.COMMISSION_SRC;
                            ////_popupAuth.FromButton = sender;
                            ////_popupAuth.Closed += _popupAuth_Closed;
                            ////_popupAuth.Show();
                            ////_popupAuth.ucActionCode.Focus();
                        } else {
                            //LoadSettle();
                            _UcPagerVM.PageNum = 1;
                        };
                    }
                } else {
                    //LoadSettle();
                    _UcPagerVM.PageNum = 1;
                }
            } else {
                _UcPagerVM.PageNum = 1;
            }
        }

        private async void LoadSettle() {
            try {
                IsBusy = true;

                __isTryRun = SearchPanelVM.wCheckBox1;

                var _lstRt = new GetSettleTranComplexRt() {
                    pYearMth = SearchPanelVM.wText1,
                    pUserLineGrp = LoginInfo.wLineGrp,
                    pAgentCodeIn = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn != null ? SearchPanelVM.UcAgentCodeVM.wAgentCodeIn : "",
                    pPaidCompNo = SearchPanelVM.UcCompanyVM2.SelectedCompany != null ? SearchPanelVM.UcCompanyVM2.SelectedCompany.wCompNo : 0,
                    pPaidCageCodeIn = SearchPanelVM.UcCompanyVM2.SelectedCompany != null ? SearchPanelVM.UcCompanyVM2.SelectedCompany.wCageCodeIn : "",
                    pAgentCName = SearchPanelVM.wText2,
                    pPaidDtFrom = SearchPanelVM.UcDateTimePeriodVM.wFmDate,
                    pPaidDtTo = SearchPanelVM.UcDateTimePeriodVM.wToDate,
                    pStatus = SearchPanelVM.UcList1VM.SelectedItem.Key,
                    pShowType = SearchPanelVM.UcList2VM.SelectedItem.Key,
                    pIsTryRun = __isTryRun,
                    bSort = _UcPagerVM.SortParam,
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize
                };
                var _lstRtn = await _repository.GetSettleTranComplexLst(_lstRt);
                if (_lstRtn.msg == "OK" && _lstRtn.wRecordCount > 0) {
                    SettleTranLst = new ObservableCollection<GetSettleTranComplexLstResult>(_lstRtn.wLst);
                    _UcPagerVM.RecordCount = SettleTranLst.FirstOrDefault().wCnt ?? 0;

                    foreach (var _data in SettleTranLst) {
                        _data.wCancelEnabled = _data.wPaidCompNo == LoginInfo.wCompNo;

                        // Setting base on Status
                        _data.wPrintVisibility = (_data.wStatus == 'O') ? Visibility.Visible : Visibility.Collapsed;
                        _data.wReprintVisibility = (_data.wStatus == 'C') ? Visibility.Visible : Visibility.Collapsed;
                        _data.wCancelVisibility = (_data.wStatus == 'C') ? Visibility.Visible : Visibility.Collapsed;
                        _data.wCentralCageAuthVisibility = (__isCentralLogin == true) ? Visibility.Visible : Visibility.Collapsed;
                        _data.wPrintEnabled = true;
                        _data.wCancelEnabled = true;

                        // Setting base on Location (not same locationgrp and not foreign Commission 取 from macau)
                        //if (LoginInfo.wCompLocationGrp != _data.wLocationGrp &&
                        //    LoginInfo.wCompLocationGrp != "mac01" && LoginInfo.wCompLocationGrp == _data.wLocationGrp && _data.wRealCommissionCutoffHKD > 0) {
                        //    _data.wPrintVisibility = Visibility.Collapsed;
                        //    _data.wReprintVisibility = Visibility.Collapsed;
                        //    _data.wCancelVisibility = Visibility.Collapsed;
                        //    _data.wCentralCageAuthVisibility = Visibility.Collapsed;
                        //}
                        //if (LoginInfo.wCompLocationGrp != "mac01" && LoginInfo.wCompLocationGrp == _data.wLocationGrp && _data.wRealCommissionCutoffHKD > 0) {
                        //    _data.wPrintVisibility = Visibility.Collapsed;
                        //    _data.wReprintVisibility = Visibility.Collapsed;
                        //    _data.wCancelVisibility = Visibility.Collapsed;
                        //    _data.wCentralCageAuthVisibility = Visibility.Collapsed;
                        //}

                        // if Central Cage Login and the Central Auth and IVR Auth is null
                        if (__isCentralLogin && (_data.wCentralUpdBy == null || _data.wIVRAuthBy == null)) {
                            _data.wPrintEnabled = false;
                            _data.wCancelEnabled = false;
                        }
                        // if Central Cage Login and same IVRAgentCodeIn can skip IVR (within 30 minutes)
                        if (__isCentralLogin && _data.wIVRAuthBy == null && _data.wAgentCodeIn == LoginInfo.wIVRAgentCodeIn
                            && (LoginInfo.wIVRUpdDt ?? DateTime.MinValue).AddMinutes(30) >= DateTime.UtcNow.AddHours(8)) {
                            _data.wPrintEnabled = true;
                            _data.wCancelEnabled = true;
                        }
                        //------------------------------------------------------------------------
                        __LastMthEndPeriod = getLastMthEndPeriod("ALL", _data.wSettleLineGrp);

                       
                        if (__isCentralLogin && (__LastMthEndPeriod <= Convert.ToDateTime(_data.wYearMth.Insert(4, "-") + "-01").AddMonths(2)))
                        {
                            // if Central Cage Login and Settle (1-3個月)
                            _data.wPrintEnabled = true;
                            _data.wCentralCageAuthVisibility = Visibility.Collapsed;
                        }
                        else if (__isCentralLogin && (__LastMthEndPeriod > Convert.ToDateTime(_data.wYearMth.Insert(4, "-") + "-01").AddMonths(5))
                                      && Convert.ToDateTime(_data.wYearMth.Insert(4, "-") + "-01") < Convert.ToDateTime("2014-01-01"))
                        {
                            // if Central Cage Login and Settle < 6個月 and eailer than 2014-01
                            _data.wPrintVisibility = Visibility.Collapsed;
                            _data.wCancelVisibility = Visibility.Collapsed;
                            _data.wCentralCageAuthVisibility = Visibility.Collapsed;
                        }
                        //else if (!__isCentralLogin && (__LastMthEndPeriod > Convert.ToDateTime(_data.wYearMth.Insert(4, "-") + "-01").AddMonths(2)))  // vip-49 移除超過3個月/半年沒出佣, 不能出佣限制
                        //{
                        //    // or not Central Cage Login and Settle < 3個月 
                        //    _data.wPrintVisibility = Visibility.Collapsed;
                        //    _data.wCancelVisibility = Visibility.Collapsed;
                        //}


                        //------------------------------------------------------------------------
                        // Commission <=0 and not 外線
                        //if ((_data.wRealCommissionCutoffHKD ?? 0) <= 0 && (_data.wRewardsHKD ?? 0) <= 0 && LoginInfo.wLineGrp == "") {
                        //    _data.wPrintVisibility = Visibility.Collapsed;
                        //    _data.wCancelVisibility = Visibility.Collapsed;
                        //}
                    }
                } else {
                    if (SettleTranLst != null) SettleTranLst.Clear();
                    ShowMessage(DialogType.Caution, Lang.global_msgNoRecord);

                    _UcPagerVM.RecordCount = 0;
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadSettleCommSummary() {
            try {
                IsSummaryBusy = true;

                var _rt = new GetComplexCommSummaryRt() {
                    pYearMth = SearchPanelVM.wText1,
                    pUserLineGrp = LoginInfo.wLineGrp,
                    pAgentCodeIn = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn != null ? SearchPanelVM.UcAgentCodeVM.wAgentCodeIn : "",
                    pPaidCompNo = SearchPanelVM.UcCompanyVM2.SelectedCompany != null ? SearchPanelVM.UcCompanyVM2.SelectedCompany.wCompNo : 0,
                    pAgentCName = SearchPanelVM.wText2,
                    pPaidDtFrom = SearchPanelVM.UcDateTimePeriodVM.wFmDate,
                    pPaidDtTo = SearchPanelVM.UcDateTimePeriodVM.wToDate,
                    pStatus = SearchPanelVM.UcList1VM.SelectedItem.Key,
                    pShowType = SearchPanelVM.UcList2VM.SelectedItem.Key,
                    pIsTryRun = SearchPanelVM.wCheckBox1,
                };
                var _rtn = await _repository.GetComplexCommSummary(_rt);
                ResetCommStr();
                if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {
                    List<CommissionSummary> _dataLstGrpSum = new List<CommissionSummary>();
                    List<GetComplexCommSummaryResult> _lst = new List<GetComplexCommSummaryResult>();
                    _lst = new List<GetComplexCommSummaryResult>(_rtn.wLst);

                    foreach (var item in _lst.Where(w => w.wType == "ALL").OrderBy(o => o.wLocation).ThenBy(o => o.wCurrCode)) {
                        // Local
                        if (item.wStatus == 'C') {
                            AllSettledCommission = AllSettledCommission + ((AllSettledCommission != "") ? Environment.NewLine : "") +
                                                       item.wLocationName + ": " + item.wCurrCodeCName + " " + ((item.wPaidComm ?? 0) / Utils.AmtBase()).ToString("#,##0.####");
                        }
                        if (item.wStatus == 'O') {
                            AllOutstandingCommission = AllOutstandingCommission + ((AllOutstandingCommission != "") ? Environment.NewLine : "") +
                                                       item.wLocationName + ": " + item.wCurrCodeCName + " " + ((item.wPaidComm ?? 0) / Utils.AmtBase()).ToString("#,##0.####");
                        }
                    }

                    _dataLstGrpSum = _lst.Where(w => w.wType == "ALL").GroupBy(x => new { wLocation = x.wLocation, wCurrCode = x.wCurrCode })
                                                .Select(g => new CommissionSummary() {
                                                    wCurrCode = g.First().wCurrCode,
                                                    wCurrCodeCName = g.First().wCurrCodeCName,
                                                    wLocation = g.First().wLocation,
                                                    wLocationName = g.First().wLocationName,
                                                    wCommission_All = g.Sum(a => a.wPaidComm ?? 0)
                                                }).ToList();

                    foreach (var item in _dataLstGrpSum.OrderBy(o => o.wLocation).ThenBy(o => o.wCurrCode)) {
                        AllCommission = AllCommission + ((AllCommission != "") ? Environment.NewLine : "") +
                                               item.wLocationName + ": " + item.wCurrCodeCName + " " + (item.wCommission_All / Utils.AmtBase()).ToString("#,##0.####");
                    }


                    foreach (var item in _lst.Where(w => w.wType == "HOLD_SPECCOMM_ALL").OrderBy(o => o.wLocation).ThenBy(o => o.wCurrCode)) {
                        AllHoldSpecCommission = AllHoldSpecCommission + ((AllHoldSpecCommission != "") ? Environment.NewLine : "") +
                                                   item.wLocationName + ": " + item.wCurrCodeCName + " " + ((item.wPaidComm ?? 0) / Utils.AmtBase()).ToString("#,##0.####");
                    }

                    foreach (var item in _lst.Where(w => w.wType == "EXPIRE_SPECCOMM_ALL").OrderBy(o => o.wLocation).ThenBy(o => o.wCurrCode)) {
                        AllExpireSpecCommission = AllExpireSpecCommission + ((AllExpireSpecCommission != "") ? Environment.NewLine : "") +
                                                   item.wLocationName + ": " + item.wCurrCodeCName + " " + ((item.wPaidComm ?? 0) / Utils.AmtBase()).ToString("#,##0.####");
                    }


                    // Positive Commission
                    foreach (var item in _lst.Where(w => w.wType == "POSITIVE").OrderBy(o => o.wLocation).ThenBy(o => o.wCurrCode)) {
                        // Local
                        if (item.wStatus == 'C') {
                            AllSettledCommission_Positive = AllSettledCommission_Positive + ((AllSettledCommission_Positive != "") ? Environment.NewLine : "") +
                                                       item.wLocationName + ": " + item.wCurrCodeCName + " " + ((item.wPaidComm ?? 0) / Utils.AmtBase()).ToString("#,##0.####");
                        }
                        if (item.wStatus == 'O') {
                            AllOutstandingCommission_Positive = AllOutstandingCommission_Positive + ((AllOutstandingCommission_Positive != "") ? Environment.NewLine : "") +
                                                       item.wLocationName + ": " + item.wCurrCodeCName + " " + ((item.wPaidComm ?? 0) / Utils.AmtBase()).ToString("#,##0.####");
                        }
                    }

                    _dataLstGrpSum = _lst.Where(w => w.wType == "POSITIVE").GroupBy(x => new { wLocation = x.wLocation, wCurrCode = x.wCurrCode })
                                                .Select(g => new CommissionSummary() {
                                                    wCurrCode = g.First().wCurrCode,
                                                    wCurrCodeCName = g.First().wCurrCodeCName,
                                                    wLocation = g.First().wLocation,
                                                    wLocationName = g.First().wLocationName,
                                                    wCommission_All = g.Sum(a => a.wPaidComm ?? 0)
                                                }).ToList();

                    foreach (var item in _dataLstGrpSum.OrderBy(o => o.wLocation).ThenBy(o => o.wCurrCode)) {
                        AllCommission_Positive = AllCommission_Positive + ((AllCommission_Positive != "") ? Environment.NewLine : "") +
                                               item.wLocationName + ": " + item.wCurrCodeCName + " " + (item.wCommission_All / Utils.AmtBase()).ToString("#,##0.####");
                    }

                    foreach (var item in _lst.Where(w => w.wType == "HOLD_SPECCOMM_POSITIVE").OrderBy(o => o.wLocation).ThenBy(o => o.wCurrCode)) {
                        AllHoldSpecCommission_Positive = AllHoldSpecCommission_Positive + ((AllHoldSpecCommission_Positive != "") ? Environment.NewLine : "") +
                                                   item.wLocationName + ": " + item.wCurrCodeCName + " " + ((item.wPaidComm ?? 0) / Utils.AmtBase()).ToString("#,##0.####");
                    }

                    foreach (var item in _lst.Where(w => w.wType == "EXPIRE_SPECCOMM_POSITIVE").OrderBy(o => o.wLocation).ThenBy(o => o.wCurrCode)) {
                        AllExpireSpecCommission_Positive = AllExpireSpecCommission_Positive + ((AllExpireSpecCommission_Positive != "") ? Environment.NewLine : "") +
                                                   item.wLocationName + ": " + item.wCurrCodeCName + " " + ((item.wPaidComm ?? 0) / Utils.AmtBase()).ToString("#,##0.####");
                    }

                    // Negative Commission
                    foreach (var item in _lst.Where(w => w.wType == "NEGATIVE").OrderBy(o => o.wLocation).ThenBy(o => o.wCurrCode)) {
                        // Local
                        if (item.wStatus == 'C') {
                            AllSettledCommission_Negative = AllSettledCommission_Negative + ((AllSettledCommission_Negative != "") ? Environment.NewLine : "") +
                                                       item.wLocationName + ": " + item.wCurrCodeCName + " " + ((item.wPaidComm ?? 0) / Utils.AmtBase()).ToString("#,##0.####");
                        }
                        if (item.wStatus == 'O') {
                            AllOutstandingCommission_Negative = AllOutstandingCommission_Negative + ((AllOutstandingCommission_Negative != "") ? Environment.NewLine : "") +
                                                       item.wLocationName + ": " + item.wCurrCodeCName + " " + ((item.wPaidComm ?? 0) / Utils.AmtBase()).ToString("#,##0.####");
                        }
                    }

                    _dataLstGrpSum = _lst.Where(w => w.wType == "NEGATIVE").GroupBy(x => new { wLocation = x.wLocation, wCurrCode = x.wCurrCode })
                                                .Select(g => new CommissionSummary() {
                                                    wCurrCode = g.First().wCurrCode,
                                                    wCurrCodeCName = g.First().wCurrCodeCName,
                                                    wLocation = g.First().wLocation,
                                                    wLocationName = g.First().wLocationName,
                                                    wCommission_All = g.Sum(a => a.wPaidComm ?? 0)
                                                }).ToList();

                    foreach (var item in _dataLstGrpSum.OrderBy(o => o.wLocation).ThenBy(o => o.wCurrCode)) {
                        AllCommission_Negative = AllCommission_Negative + ((AllCommission_Negative != "") ? Environment.NewLine : "") +
                                               item.wLocationName + ": " + item.wCurrCodeCName + " " + (item.wCommission_All / Utils.AmtBase()).ToString("#,##0.####");
                    }

                    foreach (var item in _lst.Where(w => w.wType == "HOLD_SPECCOMM_NEGATIVE").OrderBy(o => o.wLocation).ThenBy(o => o.wCurrCode)) {
                        AllHoldSpecCommission_Negative = AllHoldSpecCommission_Negative + ((AllHoldSpecCommission_Negative != "") ? Environment.NewLine : "") +
                                                   item.wLocationName + ": " + item.wCurrCodeCName + " " + ((item.wPaidComm ?? 0) / Utils.AmtBase()).ToString("#,##0.####");
                    }

                    foreach (var item in _lst.Where(w => w.wType == "EXPIRE_SPECCOMM_NEGATIVE").OrderBy(o => o.wLocation).ThenBy(o => o.wCurrCode)) {
                        AllExpireSpecCommission_Negative = AllExpireSpecCommission_Negative + ((AllExpireSpecCommission_Negative != "") ? Environment.NewLine : "") +
                                                   item.wLocationName + ": " + item.wCurrCodeCName + " " + ((item.wPaidComm ?? 0) / Utils.AmtBase()).ToString("#,##0.####");
                    }

                    //if (SearchPanelVM.wCheckBox1 == "Y") {
                    //    IsCentralUpdByVisable = "N";
                    //    IsCentralAuthVisable = "N";

                    //} else {
                    //    IsCentralUpdByVisable = __isCentralLogin ? "Y" : "N";
                    //    IsCentralAuthVisable = __isCentralLogin ? "Y" : "N";
                    //}

                    HideColumns = SearchPanelVM.wCheckBox1 == "Y" ? "1" : __isCentralLogin ? "" : "1";

                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                }
            } finally {
                IsSummaryBusy = false;
            }
        }

        private async void LoadPeriod() {
            IsPeriodBusy = true;
            var _rtn = await _repository.GetSettleLocationPeriod(LoginInfo.wLineGrp, "ALL");
            if (_rtn.msg == "OK") {
                PeriodLst = new ObservableCollection<GetSettleLocationPeriodResult>(_rtn.wLst);
            }
            IsPeriodBusy = false;
        }

        private DateTime getLastMthEndPeriod(string pLocationGrp, string pSettleLineGrp) {
            string _itemCode = LoginInfo.wLineGrp == "" ? "MTHEND_READYPERIOD" : "MTHEND_READYPERIOD" + "_" + pSettleLineGrp;
            var _item = PeriodLst.Where(q => q.wLocationGrp == pLocationGrp && q.wItemCode == _itemCode).FirstOrDefault();
            if (_item == null) {
                return DateTime.MinValue;
            } else {
                return Convert.ToDateTime(_item.wYearMth.Insert(4, "-") + "-01");
            }
        }

        #endregion private function

        private void SetInitSearchPanel() {
            string sltVla = _spvm.UcList2VM.SelectedValue;
            var cname = _spvm.wText2;
            var check = _spvm.wCheckBox1;
            // 重置
            _spvm = null;
            SearchPanelVM.UcList2VM.SelectedValue = sltVla;
            SearchPanelVM.wText2 = cname;
            SearchPanelVM.wCheckBox1 = check;
            SearchPanelVM.wText1 = LoginInfo.wInputDate.Value.AddMonths(-1).ToString(ConstantString.STR_DATE_YEARMTH);
            //SearchPanelVM.UcCompanyVM2.wCompNo = 0;
            SearchPanelVM.UcCompanyVM2.wCageCodeIn = ""; // 分cage, 轉用wCageCodeIn
            SearchPanelVM.UcDateTimePeriodVM.Reset();
            RaisePropertyChanged("SearchPanelVM");
        }

        private void ResetCommStr() {
            AllCommission = "";
            AllOutstandingCommission = "";
            AllSettledCommission = "";
            AllHoldSpecCommission = "";
            AllExpireSpecCommission = "";
            AllCommission_Positive = "";
            AllOutstandingCommission_Positive = "";
            AllSettledCommission_Positive = "";
            AllHoldSpecCommission_Positive = "";
            AllExpireSpecCommission_Positive = "";
            AllCommission_Negative = "";
            AllOutstandingCommission_Negative = "";
            AllSettledCommission_Negative = "";
            AllHoldSpecCommission_Negative = "";
            AllExpireSpecCommission_Negative = "";
        }

        private class CommissionSummary {
            public string wLocation { get; set; }
            public string wLocationName { get; set; }
            public string wCurrCode { get; set; }
            public string wCurrCodeCName { get; set; }
            public decimal wCommission_All { get; set; }
        }
    }
}