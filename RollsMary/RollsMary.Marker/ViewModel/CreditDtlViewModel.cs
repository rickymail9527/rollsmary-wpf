using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marker.MarkerService;
using RollsMary.Marker.Service;
using RollsMary.Marker.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;
using System.Windows.Interactivity;
using static RollsMary.Share.Global.Constants.AgentApplication;
using static RollsMary.Share.Global.Constants.Department;

namespace RollsMary.Marker.ViewModel {
    public class CreditDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CreditDtlViewModel>(TypeKey);
        }

        #region private properties
        private IMarkerRepository __repository;
        private bool __IsAgentSummary = false;
        private long __ApplicationRefRID;
        private bool __IsOpenPresetPopUp = false;
        #endregion private properties

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CREDITDTL;
            //ModuleTitle = "Currency Rate";IsNotCentralCredit
            SetDtlTitleName(Lang.typeCREDITDTL_Core);
            base.Set_ViewModel();
        }

        //Constructor
        public CreditDtlViewModel(IMarkerRepository pRepository) {
            __repository = pRepository;
        }

        public override void Preload() {
            ApprovalFilterModel _filter = new ApprovalFilterModel();
            CreditTranURemarkOptList = new ObservableCollection<Option>(CreditTranURemarkOpt.Options);
            IsNew = PageActionType.HasFlag(ActionType.INSERT);
            LoadSysTable();
            IsNotCentralCredit = !Check_RoleFunction("CENTRALCENTRE", FunctionCd);
            if (ParamIn != null) {
                if (ParamIn.bFunctionCd == ViewModelCode.AGENT_SUMMARY) {
                    __IsAgentSummary = true;
                    __prevCurrCode = "HKD";
                    LoadCreditTran(ParamIn.bAgentCodeIn, "HKD");
                    //LoadCreditTran
                } else if (ParamIn.bFunctionCd == ViewModelCode.CREDITDTL || ParamIn.bFunctionCd == ViewModelCode.SUNERP_APPROVAL) {
                    __IsAgentSummary = true;
                    __ApplicationRefRID = long.Parse(ParamIn.bRefNo);
                    __prevCurrCode = wCurrCode = ParamIn.bCurrCode;
                    LoadCreditTran(ParamIn.bAgentCodeIn, __prevCurrCode);
                    if (ParamIn.bFunctionCd == ViewModelCode.SUNERP_APPROVAL) {
                        __IsOpenPresetPopUp = true;
                    }
                    if (ParamIn.bType == "NOTIFICATION") {
                        List<SubRecType> selectedSubRecTypes;
                        if (LoginInfo.wDept.Equals(DeptCode.CAGE.ToString()) && (SysInfo.mSysTable?.Any(r => CAGE_COMP_NO_SYS_ITEM_CODE.Equals(r.wItemCode) && LoginInfo.wCompNo == r.wCompNo && r.wValue.Equals("Y")) ?? false)) {
                            selectedSubRecTypes = VALID_CAGE_SUB_REC_TYPE_LIST;
                        } else if (LoginInfo.wDept.Equals(DeptCode.MEMBER.ToString())) {
                            selectedSubRecTypes = VALID_MEMBER_SUB_REC_TYPE_LIST;
                        } else if (LoginInfo.wDept.Equals(DeptCode.CENTRALCREDIT.ToString())) {
                            selectedSubRecTypes = VALID_CENTRALCREDIT_SUB_REC_TYPE_LIST;
                        } else if (LoginInfo.wDept.Equals(DeptCode.ACCOUNT.ToString())) {
                            selectedSubRecTypes = VALID_ACCOUNT_SUB_REC_TYPE_LIST;
                        } else {
                            selectedSubRecTypes = new List<SubRecType>();
                        }
                        _filter = new ApprovalFilterModel {
                            recStatusKeys = new List<string> { AgentApplicationStatus.APPROVED.ToString(), AgentApplicationStatus.DEPTFELLOW.ToString() },
                            actionCode = "NOTIFICATION",
                            subRecTypes = selectedSubRecTypes.Select(r => r.ToString()).ToList()

                        };
                    } else if (ParamIn.bType == "NONE") {
                        _filter = new ApprovalFilterModel {
                            actionCode = "NONE"
                        };
                    }
                }
            }
            UcAgentCodeVM.wIsEnabled = IsNew;//wIsEnabled must be set before UcAgentCodeVM.wAgentCodeIn Set to avoid show agent remark in edit
            if (!__IsAgentSummary) {
                InitCreditTran(ParamIn.bData as GetAgentCreditResult);
            }
            UcCompanyVM.IsCurrCodeEnabled = __IsAgentSummary ? __IsAgentSummary : IsNew;
            Set_CommandEnable(CommandLst.AddCommand, false, true);

            ParamOut = new ModelBase() { bData = _filter };
            base.Preload();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetCapitalTranResult>(pListView);
        //}


        #region Data Binding
        string _currCodeAvailable = "HKD,CNY,PHP,AUD,KRW,TWD,USD,UDC";
        private List<Option> __currCodeResult;
        public List<Option> CurrCodeResult {
            get { return Share.Global.OptionLst.CurrCodeLst.Options.Where(q => _currCodeAvailable.Contains(q.Key)).ToList(); }
            set { __currCodeResult = value; }
        }

        private string __wCurrCode = "HKD";
        public string wCurrCode {
            get { return __wCurrCode; }
            set {
                if (value != __wCurrCode) {
                    Set(() => wCurrCode, ref __wCurrCode, value);

                    if (UcAgentCodeVM.AgentData != null)
                        CreditCheckExists(UcAgentCodeVM.AgentData.wAgentCodeIn, value);
                }
            }
        }

        private int _directCreditExpiryDay = 0;
        public int DirectCreditExpiryDay { get { return _directCreditExpiryDay; } set { Set(() => DirectCreditExpiryDay, ref _directCreditExpiryDay, value); } }

        private UcCompanyViewModel __ucCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get {
                //Load when using control
                if (__ucCompanyVM == null) {
                    __ucCompanyVM = new RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel();
                    __ucCompanyVM.IsShowDropDownComp = true;
                    __ucCompanyVM.IsShowAllCompany = true;
                    __ucCompanyVM.IsShowLocation = false;
                    __ucCompanyVM.IsShowComp = false;
                    __ucCompanyVM.IsShowCurrCode = true;
                    __ucCompanyVM.wIsEnabled = false;
                    // Error  comment first__isAppDeptRemarkShow
                    __ucCompanyVM.CanSetCurrCodeResult = true;
                    __ucCompanyVM.CurrCodeResult = Share.Global.OptionLst.CurrCodeLst.Options.Where(q => _currCodeAvailable.Contains(q.Key)).ToList();
                    __ucCompanyVM.wCurrCode = "HKD";
                    __ucCompanyVM.PropertyChanged += __ucCompanyVM_PropertyChanged;
                }
                return __ucCompanyVM;
            }
        }

        private bool _CanSetCurrCodeResult = false;
        public bool CanSetCurrCodeResult {
            get { return _CanSetCurrCodeResult; }
            set { Set(() => CanSetCurrCodeResult, ref _CanSetCurrCodeResult, value); }
        }

        private UcAgentViewModel __ucAgentCodeVM;
        public UcAgentViewModel UcAgentCodeVM {
            get {
                //Load when using control
                if (__ucAgentCodeVM == null) {
                    __ucAgentCodeVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    __ucAgentCodeVM.PropertyChanged += __ucAgentCodeVM_PropertyChanged;
                }
                return __ucAgentCodeVM;
            }
        }

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel();
                    __ucPagerVM.PageSize = 5;
                    __ucPagerVM.PropertyChanged += __ucPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }

        private GetAgentCreditResult _creditTranData;
        public GetAgentCreditResult CreditTranData { get { return _creditTranData; } set { Set(() => CreditTranData, ref _creditTranData, value); } }

        private ObservableCollection<GetCapitalTranResult> __CapitalTranList;
        public ObservableCollection<GetCapitalTranResult> CapitalTranList {
            get { return __CapitalTranList; }
            set { Set(() => CapitalTranList, ref __CapitalTranList, value); }
        }

        private ObservableCollection<GetCreditTranPresetByAgentCodeInResult> __CreditTranPresetList;
        public ObservableCollection<GetCreditTranPresetByAgentCodeInResult> CreditTranPresetList {
            get { return __CreditTranPresetList; }
            set { Set(() => CreditTranPresetList, ref __CreditTranPresetList, value); }
        }

        private bool __IsCreditTranTmpGridBusy;

        public bool IsCreditTranTmpGridBusy {
            get { return __IsCreditTranTmpGridBusy; }
            set { Set(() => IsCreditTranTmpGridBusy, ref __IsCreditTranTmpGridBusy, value); }
        }

        private ObservableCollection<GetCreditApplicationListResult> __CreditApplicationList;
        public ObservableCollection<GetCreditApplicationListResult> CreditApplicationList {
            get { return __CreditApplicationList; }
            set { Set(() => CreditApplicationList, ref __CreditApplicationList, value); }
        }

        private bool __IsCreditApplicationGridBusy;

        public bool IsCreditApplicationGridBusy {
            get { return __IsCreditApplicationGridBusy; }
            set { Set(() => IsCreditApplicationGridBusy, ref __IsCreditApplicationGridBusy, value); }
        }

        private bool isCreditApplicationSelected;

        private GetCreditApplicationListResult selectedCreditApplication;

        private ObservableCollection<Option> __CreditTranURemarkOptList;
        public ObservableCollection<Option> CreditTranURemarkOptList {
            get { return __CreditTranURemarkOptList; }
            set { Set(() => CreditTranURemarkOptList, ref __CreditTranURemarkOptList, value); }
        }

        private bool __isNew;
        public bool IsNew {
            get { return __isNew; }
            set {
                Set(() => IsNew, ref __isNew, value);
                UcAgentCodeVM.wIsEnabled = value;
            }
        }

        private Visibility _isPresetVisibility = (SysInfo.GetLoginInfoSysParam("IS_ENABLE_CREDITPRESET", "") ?? "N") == "Y" ? Visibility.Visible : Visibility.Collapsed;
        public Visibility IsPresetVisibility {
            get { return _isPresetVisibility; }
            set {
                Set(() => IsPresetVisibility, ref _isPresetVisibility, value);
            }
        }

        private bool __isNotCentralCredit;
        public bool IsNotCentralCredit {
            get { return __isNotCentralCredit; }
            set {
                Set(() => IsNotCentralCredit, ref __isNotCentralCredit, value);
                if (!IsNotCentralCredit)
                    IsCreditCapitalAmtEnabled = false;
            }
        }

        private bool __isCreditCapitalAmtEnabled = true;
        public bool IsCreditCapitalAmtEnabled {
            get { return __isCreditCapitalAmtEnabled; }
            set {
                Set(() => IsCreditCapitalAmtEnabled, ref __isCreditCapitalAmtEnabled, value);
            }
        }

        private bool __isCreditApplicationListEnabled;
        public bool IsCreditApplicationListEnabled {
            get { return __isCreditApplicationListEnabled; }
            set {
                Set(() => IsCreditApplicationListEnabled, ref __isCreditApplicationListEnabled, value);
            }
        }
        private bool isPreload = true;

        private bool __isAppDeptRemarkShow;
        public bool IsAppDeptRemarkShow {
            get { return __isAppDeptRemarkShow; }
            set {
                Set(() => IsAppDeptRemarkShow, ref __isAppDeptRemarkShow, value);
            }
        }

        private string __appDeptRemark;
        public string AppDeptRemark {
            get { return __appDeptRemark; }
            set {
                Set(() => AppDeptRemark, ref __appDeptRemark, value);
            }
        }
        #endregion

        #region ICommand
        private RelayCommand __AddCapitalTranCommand;
        public RelayCommand AddCapitalTranCommand {
            get {
                if (__AddCapitalTranCommand == null) {
                    __AddCapitalTranCommand = new RelayCommand(() => AddCapitalTran());
                }
                return __AddCapitalTranCommand;
            }
        }

        private RelayCommand __AddTmpCapitalTranCommand;
        public RelayCommand AddTmpCapitalTranCommand {
            get {
                if (__AddTmpCapitalTranCommand == null) {
                    __AddTmpCapitalTranCommand = new RelayCommand(() => AddCreditTranTmp());
                }
                return __AddTmpCapitalTranCommand;
            }
        }

        private RelayCommand<GetCapitalTranResult> __EditGrid;
        public RelayCommand<GetCapitalTranResult> EditGrid {
            get {
                if (__EditGrid == null) {
                    __EditGrid = new RelayCommand<GetCapitalTranResult>((pRecord) => EditData(pRecord));
                }
                return __EditGrid;
            }
        }

        private RelayCommand<GetCapitalTranResult> __WithDrawCommand;
        public RelayCommand<GetCapitalTranResult> WithDrawCommand {
            get {
                if (__WithDrawCommand == null) {
                    __WithDrawCommand = new RelayCommand<GetCapitalTranResult>((pRecord) => WithDraw(pRecord));
                }
                return __WithDrawCommand;
            }
        }

        private RelayCommand<GetCreditTranPresetByAgentCodeInResult> __EditCreditTranPresetCommand;
        public RelayCommand<GetCreditTranPresetByAgentCodeInResult> EditCreditTranPresetCommand {
            get {
                if (__EditCreditTranPresetCommand == null) {
                    __EditCreditTranPresetCommand = new RelayCommand<GetCreditTranPresetByAgentCodeInResult>((pRecord) => EditCreditTranTmp(pRecord));
                }
                return __EditCreditTranPresetCommand;
            }
        }

        private RelayCommand<GetCreditApplicationListResult> __SelectCreditApplicationCommand;
        public RelayCommand<GetCreditApplicationListResult> SelectCreditApplicationCommand {
            get {
                if (__SelectCreditApplicationCommand == null) {
                    __SelectCreditApplicationCommand = new RelayCommand<GetCreditApplicationListResult>((pRecord) => SelectCreditApplication(pRecord));
                }
                return __SelectCreditApplicationCommand;
            }
        }

        private ICommand __RefreshCreditTranCommand;
        public ICommand RefreshCreditTranCommand {
            get {
                if (__RefreshCreditTranCommand == null) {
                    __RefreshCreditTranCommand = new RelayCommand(() => LoadCreditTranTmp(UcAgentCodeVM.wAgentCodeIn, wCurrCode));
                }
                return __RefreshCreditTranCommand;
            }
        }
        #endregion

        #region Function
        private void LoadSysTable() {
            try {
                DirectCreditExpiryDay = int.Parse(SysInfo.mSysTable.Where(x => x.wItemCode == "DIRECTCREDITEXPIRYDAY" && x.wType == "SYS").FirstOrDefault().wValue);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError);
            }
        }

        private void InitCreditTran(GetAgentCreditResult obj) {
            CreditTranData = new GetAgentCreditResult() {
                wCompNo = LoginInfo.wCompNo,
                wCageCodeIn = LoginInfo.wCageCodeIn,
                wCreateDate = DateTime.UtcNow.AddHours(8),
                wCurDateTime = DateTime.UtcNow.AddHours(8),
                wURemark = "",
                wType = "LONGTERM",
                wCreditDay = 15,
                wPercent = 0,
                wIOUContractNo = "",
                wLocationGrp = "mac01",
                wCurrCode = wCurrCode,
                wStatus = 'O',
                wCreditExpiryDate = null
            };

            foreach (var item in CreditTranURemarkOptList) {
                item.IsSelected = false;
            }

            //UcCompanyVM.wCompNo = LoginInfo.wCompNo;
            if (obj != null) {
                //vwAgentCredit obj = (vwAgentCredit)ddsCredit.DataView.CurrentItem;
                CreditTranData.wAgentCodeIn = obj.wAgentCodeIn;
                CreditTranData.wCapitalAmtOrg = CreditTranData.wCapitalAmt = obj.wCapitalAmt;
                CreditTranData.wForeignCapitalAmtOrg = CreditTranData.wForeignCapitalAmt = obj.wForeignCapitalAmt;
                CreditTranData.wCreditAmtOrg = CreditTranData.wCreditAmt = obj.wCreditAmt;
                CreditTranData.wCreditCapitalAmtOrg = obj.wCreditCapitalAmt - obj.wCreditCapitalPresetAmt;
                CreditTranData.wCreditCapitalAmt = obj.wCreditCapitalAmt;
                CreditTranData.wCreditCapitalPresetAmt = obj.wCreditCapitalPresetAmt;
                CreditTranData.wCashLoanAmtOrg = CreditTranData.wCashLoanAmt = obj.wCashLoanAmt;
                CreditTranData.wCreditDay = obj.wCreditDay;
                CreditTranData.wMthInterestAmtOrg = CreditTranData.wMthInterestAmt = obj.wMthInterestAmt;
                CreditTranData.wMasterCasinoCreditAmtOrg = CreditTranData.wMasterCasinoCreditAmt = obj.wMasterCasinoCreditAmt;
                CreditTranData.wCreditAmtYellow = obj.wCreditAmtYellow == null ? 0 : obj.wCreditAmtYellow;
                CreditTranData.wCreditAmtForeign = obj.wCreditAmtForeign == null ? 0 : obj.wCreditAmtForeign;
                CreditTranData.wCreditAmtYellowOrg = obj.wCreditAmtYellow ?? 0;
                CreditTranData.wCreditAmtForeignOrg = obj.wCreditAmtForeign ?? 0;
                CreditTranData.wPercent = obj.wPercent;
                CreditTranData.wRemark = obj.wRemark;
                CreditTranData.wURemark = obj.wURemark ?? "";
                CreditTranData.wCreditForeign_Type = obj.wCreditForeign_Type;
                CreditTranData.wCreditYellow_Type = obj.wCreditYellow_Type;
                CreditTranData.wIOUContractNo = obj.wIOUContractNo;
                CreditTranData.wCurrCode = obj.wCurrCode;
                CreditTranData.wCompNo = obj.wCompNo;
                CreditTranData.wCageCodeIn = obj.wCageCodeIn;
                CreditTranData.wShareDate = obj.wShareDate;
                CreditTranData.wCreditExpiryDate = obj.wCreditExpiryDate;
                CreditTranData.wIsDirectCreditAcc = obj.wIsDirectCreditAcc;
                CreditTranData.wExtGrpCreditAmtOrg = CreditTranData.wExtGrpCreditAmt = obj.wExtGrpCreditAmt;
                CreditTranData.wPokerCreditAmtOrg = CreditTranData.wPokerCreditAmt = obj.wPokerCreditAmt;
                CreditTranData.wPokerPropsCreditAmtOrg = CreditTranData.wPokerPropsCreditAmt = obj.wPokerPropsCreditAmt;
                CreditTranData.wIsPokerPropsUnlimit = obj.wIsPokerPropsUnlimit;
                CreditTranData.wPokerPropsUnlimit = obj.wIsPokerPropsUnlimit ? 'Y' : 'N';
                CreditTranData.wCreditPresetAmt = obj.wCreditPresetAmt;
                if (!IsNotCentralCredit) {
                    CreditTranData.wUpdBy = obj.wUpdBy;
                    CreditTranData.wUpdDt = obj.wUpdDt;
                }

                //CreditTranData.wCreditAmtDiff = 0;
                //CreditTranData.wCreditCapitalAmtDiff = 0;
                //CreditTranData.wCreditAmtYellowDiff = 0;
                //CreditTranData.wCreditAmtForeignDiff = 0;
                //CreditTranData.wMasterCasinoCreditAmtDiff = 0;
                if (!String.IsNullOrWhiteSpace(CreditTranData.wURemark)) {
                    foreach (var item in CreditTranURemarkOptList) {
                        if (!String.IsNullOrWhiteSpace(item.Key)) {
                            item.IsSelected = CreditTranData.wURemark.Contains(item.Key);
                        }
                    }
                }

                wCurrCode = CreditTranData.wCurrCode;
            } else {
                __prevCurrCode = UcCompanyVM.wCurrCode = CreditTranData.wCurrCode;

                //from AgentDtl
                if (!String.IsNullOrEmpty(ParamIn.bAgentCodeIn)) {
                    CreditTranData.wAgentCodeIn = ParamIn.bAgentCodeIn;
                }
            }

            if (UcCompanyVM.wCompNo != CreditTranData.wCompNo) {
                UcCompanyVM.wCompNo = CreditTranData.wCompNo;
            }

            if (!String.IsNullOrEmpty(CreditTranData.wAgentCodeIn)) {
                UcAgentCodeVM.wAgentCodeIn = CreditTranData.wAgentCodeIn;
                UcAgentCodeVM.GetAgentCommand.Execute(null);
            }

            if (CreditTranData.wCreditForeign_Type == "0") {
                CreditTranData.wCreditForeign_Type = null;
            } else {
                CreditTranData.wCreditForeign_Type = CreditTranData.wCreditForeign_Type == null ? "1" : CreditTranData.wCreditForeign_Type;
            }

            if (CreditTranData.wCreditYellow_Type == "0") {
                //CreditTranData.wCreditYellow_Type = null;
                CreditTranData.wCreditYellow_Type = "1";
            } else {
                CreditTranData.wCreditYellow_Type = string.IsNullOrEmpty(CreditTranData.wCreditYellow_Type) ? "1" : CreditTranData.wCreditYellow_Type;
            }

            if (UcAgentCodeVM.AgentData != null) {
                if ((UcAgentCodeVM.AgentData.wIsDirectCreditAcc ?? 'N') == 'Y') {
                    if (obj != null) {
                        CreditTranData.wCreditExpiryDate = obj.wCreditExpiryDate == null ? CreditTranData.wCurDateTime.AddDays(DirectCreditExpiryDay) : obj.wCreditExpiryDate;
                    } else {
                        CreditTranData.wCreditExpiryDate = CreditTranData.wCurDateTime.AddDays(DirectCreditExpiryDay);
                    }
                } else {
                    CreditTranData.wCreditExpiryDate = null;
                }
            }
            if (!string.IsNullOrEmpty(CreditTranData.wAgentCodeIn)) {
                this.LoadCreditTranTmp(CreditTranData.wAgentCodeIn, CreditTranData.wCurrCode);
                LoadApprovedCreditApplications(CreditTranData.wAgentCodeIn, CreditTranData.wCurrCode);
            }
        }

        private string __prevCurrCode = "";
        void __ucCompanyVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if ((IsNew || __IsAgentSummary) && UcAgentCodeVM.AgentData != null) {
                switch (e.PropertyName) {
                    case "wCurrCode":
                        if (__prevCurrCode != UcCompanyVM.wCurrCode) {
                            CreditCheckExists(UcAgentCodeVM.AgentData.wAgentCodeIn, UcCompanyVM.wCurrCode);
                            __ucPagerVM.PageNum = 1;
                            //LoadCapitalTran(UcAgentCodeVM.AgentData.wAgentCodeIn);
                            __prevCurrCode = UcCompanyVM.wCurrCode;
                        }
                        break;
                    default:
                        break;
                }
            }
        }

        private string __prevAgentCodeIn = "";
        void __ucAgentCodeVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (UcAgentCodeVM.AgentData != null) {
                switch (e.PropertyName) {
                    case "AgentData":
                        //LoadCapitalTran(UcAgentCodeVM.AgentData.wAgentCodeIn);
                        __ucPagerVM.PageNum = 1;
                        if (IsNew && __prevAgentCodeIn != UcAgentCodeVM.AgentData.wAgentCodeIn) {
                            CreditCheckExists(UcAgentCodeVM.AgentData.wAgentCodeIn, UcCompanyVM.wCurrCode);
                            __prevAgentCodeIn = UcAgentCodeVM.AgentData.wAgentCodeIn;
                        }

                        //if (isPreload && ParamIn.bMsg != null && ParamIn.bMsg.Equals(AgentApplication.CreditSubRecType.CREDIT_TEMP_APP)) {
                        //    var creditMainType = ParamIn.bCreditMainType;
                        //    if (creditMainType.Contains("NEW")) {
                        //        Task.Run(() => PopupCreditTranTmp(0, ActionType.INSERT, ParamIn.bRefNo));
                        //        isPreload = false;
                        //    }
                        //}

                        //}
                        //else {
                        //    __prevAgentCodeIn = "";
                        //}
                        break;
                    default:
                        break;
                }
            } else {
                __prevAgentCodeIn = "";
            }
        }

        //public override void Run_AddCommand() {
        //    //base.Run_AddCommand();
        //    //Check_ActionCodeProcess(ActionType.INSERT.ToString(), new ModelBase() { Data = new GetCapitalTranResult(), ActionType = ActionType.INSERT });

        //    Messenger.Default.Send<FunctionMessage>(new FunctionMessage() {
        //        pLibraryName = typeof(CapitalDtlView).Module.Name,
        //        pNamespace = typeof(CapitalDtlView).FullName,
        //        pMenuFunctionCd = ViewModelCode.CAPITALDTL,
        //        pParentTypeKey = TypeKey,
        //        pViewModelInitObject = new GetCapitalTranResult(),
        //        pActionType = ActionType.INSERT,
        //        pPassBackObject = CreditTranData
        //    });
        //}

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
            if (pRtnType == PopupResultType.Success) {
                if (!String.IsNullOrWhiteSpace(UcAgentCodeVM.wAgentCodeIn)) {
                    LoadCapitalTran(UcAgentCodeVM.wAgentCodeIn);
                    LoadCreditTranTmp(UcAgentCodeVM.wAgentCodeIn, wCurrCode);
                }
                if (!String.IsNullOrWhiteSpace(UcAgentCodeVM.wAgentCodeIn)) {//update 月息
                                                                             //var agentcode = CreditTranData.wAgentCodeIn;
                                                                             //UcAgentCodeVM.Reset();
                    LoadCreditTran(UcAgentCodeVM.wAgentCodeIn, wCurrCode);
                }
            }
            //LoadCreditTran(CreditTranData.RowID);
        }

        public override bool Before_SaveCommand() {
            if (UcAgentCodeVM.AgentData == null) {
                ShowMessage(DialogType.Information, Lang.txtMsgInfoPlsInput + Lang.wAgentCode);
                return false;
            }

            // 不能在澳門中央以外地區修改團M額
            if (CreditTranData.wExtGrpCreditAmtOrg != CreditTranData.wExtGrpCreditAmt && LoginInfo.wCompMainNo != 95) {
                ShowMessage(DialogType.Information, Lang.txt_msgCannotEditGrpM);
                return false;
            }

            CreditTranData.wCompNo = UcCompanyVM.wCompNo;
            CreditTranData.wAgentCodeIn = UcAgentCodeVM.wAgentCodeIn;
            CreditTranData.wGuarantorCodeIn = UcAgentCodeVM.AgentData.wUpLvlAgentCodeIn;
            CreditTranData.wAgentCode = "X";
            CreditTranData.wCName = "X";
            CreditTranData.wEName = "X";
            CreditTranData.wLineGrp = "X";
            CreditTranData.wAllLevelAgentCodeIn = "X";
            if (IsNotCentralCredit) {
                CreditTranData.wUpdBy = base.UpdateUserRid ?? 0;
                CreditTranData.wUpdDt = DateTime.UtcNow.AddHours(8);
            }
            CreditTranData.wAuthBy = base.UpdateAuthRid ?? 0;
            CreditTranData.wCurrCode = wCurrCode;
            if (CreditTranURemarkOptList.Any(x => x.IsSelected)) {
                CreditTranData.wURemark = String.Join(",", CreditTranURemarkOptList.Where(x => x.IsSelected).Select(x => x.Key));
            } else {
                CreditTranData.wURemark = "";
            }
            //return false;
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            //base.Run_SaveCommand();

            SaveData();
        }
        private void AddCapitalTran() {
            //Check_ActionCodeProcess(ActionType.INSERT.ToString(), new ModelBase() { Data = null, ActionType = ActionType.INSERT });
            CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.CapitalTranDtlView", "CAPITALTRANDTL_RTN",
                    new ModelBase {
                        bAgentCodeIn = UcAgentCodeVM.wAgentCodeIn,
                        bFunctionCd = ViewModelCode.CAPITALTRAN_M_DTL,
                        bActionType = ActionType.INSERT
                    },
                    true, ActionType.INSERT);
        }

        private void AddCreditTranTmp() {
            this.PopupCreditTranTmp(0, ActionType.INSERT);
        }

        private void EditCreditTranTmp(GetCreditTranPresetByAgentCodeInResult pRecord, string pCreditApplicationRID = null) {
            this.PopupCreditTranTmp(pRecord.RowID, ActionType.EDIT, pCreditApplicationRID);
        }

        //private void SelectCreditApplication(GetCreditApplicationListResult pRecord) {
        //    if (selectedCreditApplication != null)
        //        selectedCreditApplication.IsSelected = false;
        //    if (selectedCreditApplication != null && selectedCreditApplication.RowID == pRecord.RowID) {
        //        selectedCreditApplication = null;
        //        if (IsNotCentralCredit) {
        //            IsCreditCapitalAmtEnabled = true;
        //        }
        //    } else {
        //        pRecord.IsSelected = true;
        //        __ApplicationRefRID = pRecord.RowID;
        //        selectedCreditApplication = pRecord;
        //        CreditTranData.wCreditCapitalAmtDiff = pRecord.AppliedAmt.Value;
        //        IsCreditCapitalAmtEnabled = false;
        //        if (!isCreditApplicationSelected) {
        //            var ciouOpt = CreditTranURemarkOptList.Where(r => r.Key.Equals("CIOU")).FirstOrDefault();
        //            ciouOpt.IsSelected = true;
        //            isCreditApplicationSelected = true;
        //        }
        //    }
        //    CreditTranData.wCreditCapitalAmt = CreditTranData.wCreditCapitalAmtOrg + CreditTranData.wCreditCapitalAmtDiff + CreditTranData.wCreditCapitalPresetAmt;
        //}

        #region OP#38332
        private void SelectCreditApplication(GetCreditApplicationListResult pRecord) {
            var ciouOpt = CreditTranURemarkOptList.Where(r => r.Key.Equals("CIOU")).FirstOrDefault();
            var pauseOpt = CreditTranURemarkOptList.Where(r => r.Key.Equals("PAUSE")).FirstOrDefault();
            ciouOpt.IsSelected = false;
            pauseOpt.IsSelected = false;
            isCreditApplicationSelected = false;

            CreditTranData.wCreditCapitalAmtDiff = 0;
            CreditTranData.wCreditAmtDiff = 0;
            CreditTranData.wPokerCreditAmtDiff = 0;
            CreditTranData.wCreditAmtForeignDiff = 0;
            CreditTranData.wCreditAmtYellowDiff = 0;
            CreditTranData.wCashLoanAmtDiff = 0;
            CreditTranData.wMasterCasinoCreditAmtDiff = 0;
            CreditTranData.wExtGrpCreditAmtDiff = 0;

            if (selectedCreditApplication != null)
                selectedCreditApplication.IsSelected = false;
            if (selectedCreditApplication != null && selectedCreditApplication.RowID == pRecord.RowID) {
                selectedCreditApplication = null;
                if (IsNotCentralCredit) {
                    IsCreditCapitalAmtEnabled = true;
                }
                IsAppDeptRemarkShow = false;
            } else {
                pRecord.IsSelected = true;
                __ApplicationRefRID = pRecord.RowID;
                selectedCreditApplication = pRecord;
                var mainType = pRecord.MainType;

                switch (pRecord.SubType) {
                    case "CIOU":
                    case "IOU":
                        CreditTranData.wCreditCapitalAmtDiff = mainType == "REDUCE" ? pRecord.AppliedAmt.Value * -1 : pRecord.AppliedAmt.Value;
                        isCreditApplicationSelected = pRecord.SubType == "CIOU" ? false : true;
                        break;
                    case "CREDIT":
                        CreditTranData.wCreditAmtDiff = mainType == "REDUCE" ? pRecord.AppliedAmt.Value * -1 : pRecord.AppliedAmt.Value;
                        break;
                    case "POKER":
                        CreditTranData.wPokerCreditAmtDiff = mainType == "REDUCE" ? pRecord.AppliedAmt.Value * -1 : pRecord.AppliedAmt.Value;
                        break;
                    case "FOREIGN":
                        CreditTranData.wCreditAmtForeignDiff = mainType == "REDUCE" ? pRecord.AppliedAmt.Value * -1 : pRecord.AppliedAmt.Value;
                        break;
                    case "OPERATE":
                        CreditTranData.wCreditAmtYellowDiff = mainType == "REDUCE" ? pRecord.AppliedAmt.Value * -1 : pRecord.AppliedAmt.Value;
                        break;
                }
                IsCreditCapitalAmtEnabled = false;

                if (!isCreditApplicationSelected) {
                    ciouOpt.IsSelected = true;
                    isCreditApplicationSelected = true;
                }

                IsAppDeptRemarkShow = true;
            }
            CreditTranData.wCreditCapitalAmt = CreditTranData.wCreditCapitalAmtOrg + CreditTranData.wCreditCapitalAmtDiff + CreditTranData.wCreditCapitalPresetAmt;
            CreditTranData.wCreditAmt = CreditTranData.wCreditAmtOrg + CreditTranData.wCreditAmtDiff;
            CreditTranData.wPokerCreditAmt = CreditTranData.wPokerCreditAmtOrg + CreditTranData.wPokerCreditAmtDiff;
            CreditTranData.wCreditAmtForeign = CreditTranData.wCreditAmtForeignOrg + CreditTranData.wCreditAmtForeignDiff;
            CreditTranData.wCreditAmtYellow = CreditTranData.wCreditAmtYellowOrg + CreditTranData.wCreditAmtYellowDiff;
        }
        #endregion

        private void PopupCreditTranTmp(long pRowID, ActionType pActionType, string pCreditApplicationRID = null) {
            CreatePopup(typeof(CreditDtlPresetView), "CreditDtlPresetView",
                    new ModelBase {
                        bAgentCodeIn = UcAgentCodeVM?.wAgentCodeIn,
                        bRowID = pRowID,
                        bRefNo = pCreditApplicationRID,
                        bActionType = pActionType,
                        bCurrCode = CreditTranData?.wCurrCode
                    },
                    true, pActionType);
        }

        private void EditData(GetCapitalTranResult pRecord) {
            //Check_ActionCodeProcess(ActionType.EDIT.ToString(), new ModelBase() { Data = pRecord, ActionType = ActionType.EDIT });
            CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.CapitalTranDtlView", "CAPITALTRANDTL_RTN",
                    new ModelBase {
                        bRowID = pRecord.RowID,
                        bFunctionCd = ViewModelCode.CAPITALTRAN_M_DTL,
                        bActionType = ActionType.EDIT
                    },
                    true, ActionType.EDIT);
        }
        private void WithDraw(GetCapitalTranResult pRecord) {
            //Check_ActionCodeProcess(ActionType.INSERT.ToString(), new ModelBase() { Data = pRecord, ActionType = ActionType.INSERT });
            CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.CapitalTranDtlWithdrawView", "CAPITALTRANDTL_RTN",
                    new ModelBase {
                        bRowID = pRecord.RowID,
                        bFunctionCd = ViewModelCode.CAPITALTRAN_M_DTL_WD,
                        bActionType = ActionType.INSERT
                    },
                    true, ActionType.INSERT);
        }
        void __ucPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (!String.IsNullOrWhiteSpace(CreditTranData.wAgentCodeIn)) {
                        LoadCapitalTran(CreditTranData.wAgentCodeIn);
                    }
                    break;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            /*
            if (((GetCapitalTranResult)pParam.bData).RowID > 0 && pParam.bActionType == ActionType.INSERT) {

                CreatePopup(typeof(CapitalTranWithdrawView), ViewModelCode.CAPITALTRANWITHDRAW, pParam, true, pParam.bActionType);

            }
            else {
                CreatePage(typeof(CapitalDtlView).Module.Name, typeof(CapitalDtlView).FullName, ViewModelCode.CAPITALDTL, pParam, pParam.bActionType);

            }
            */
        }

        private async void CreditCheckExists(string pAgentCodeIn, string pCurrCode) {
            IsBusy = true;
            try {
                var _rtn = await __repository.CreditCheckExists(pAgentCodeIn, pCurrCode);
                if (_rtn.msg == "OK") {
                    if (_rtn.Result.Value) {
                        if (MessageBox.Show(Lang.global_msgInfoAgentCreditExists, Lang.global_btnEnter, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                            LoadCreditTran(pAgentCodeIn, pCurrCode);
                        } else {
                            UcAgentCodeVM.Reset();
                            InitCreditTran(null);
                        }
                    } else {
                        //UcAgentCodeVM.Reset();
                        InitCreditTran(null);
                    }
                } else {
                    ShowMessage(DialogType.Error, _rtn.msg);
                }
            } finally {
                IsBusy = false;
            }
            //else {

            //}
        }

        private async void LoadCreditTran(string agentCodeIn, string currCode) {
            GetAgentCreditRt _rt = new GetAgentCreditRt();
            _rt.pCompNo = 0;
            _rt.pAgentCodeIn = agentCodeIn;
            _rt.pCurrCode = currCode;
            _rt.pIsShowOne = true;
            _rt.pIsShowHistory = false;
            _rt.pIsDirectCreditAcc = false;

            _rt.pIsShowAllCredit = true;

            _rt.pLineGrp = LoginInfo.wLineGrp;
            _rt.bPageNum = 1;
            _rt.bPageSize = 999;
            IsBusy = true;
            try {
                GetAgentCreditRp _a = await __repository.GetAgentCredit(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {
                    var obj = _a.wLst.FirstOrDefault();
                    InitCreditTran(obj);
                } else {
                    InitCreditTran(null);
                }
            } finally {
                IsBusy = false;
            }
        }
        //private async void LoadCreditTran(long? rowid) {
        //    IsBusy = true;
        //    var _a = await __repository.GetAgentCredit_ByFilter(rowid, null , null);
        //    if (_a.msg == "OK" && _a.wRecordCount > 0) {
        //        var obj = _a.wLst.FirstOrDefault();
        //        InitCreditTran(obj.CastWithPropertyNames<GetAgentCreditResult>());
        //    }
        //    else {
        //        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
        //    }
        //    IsBusy = false;
        //}
        private async void LoadCapitalTran(string agentcodein) {
            IsBusy = true;
            try {
                GetCapitalTranRt _rt = new GetCapitalTranRt();
                //AcsShared.ddsFilter(ddsCapitalTran, "wType", FilterOperator.IsEqualTo, null, "M");
                //AcsShared.ddsFilter(ddsCapitalTran, "wStatus", FilterOperator.IsEqualTo, null, "O");
                //AcsShared.ddsFilter(ddsCapitalTran, "wTranType", FilterOperator.IsEqualTo, null, "CS");
                _rt.pAgentCodeIn = agentcodein;
                _rt.pType = 'M';
                _rt.pStatus = 'O';
                _rt.pTranType = "CS";
                _rt.pCurrCode = wCurrCode;
                _rt.bSort = "DEFAULT";
                _rt.bPageSize = __ucPagerVM.PageSize;
                _rt.bPageNum = __ucPagerVM.PageNum;
                if (CapitalTranList != null) {
                    CapitalTranList.Clear();
                }
                GetCapitalTranRp _a = await __repository.GetCapitalTran(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {
                    CapitalTranList = new ObservableCollection<GetCapitalTranResult>(_a.wLst);
                    UcPagerVM.RecordCount = CapitalTranList.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                } else {
                    if (CapitalTranList != null) {
                        CapitalTranList.Clear();
                    }
                    UcPagerVM.RecordCount = 0;
                    //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadCreditTranTmp(string pAgentCodeIn, string pCurrCode) {
            IsCreditTranTmpGridBusy = true;
            var creditMainType = ParamIn.bCreditMainType;
            try {
                GetCreditTranPresetByAgentCodeInRt _rt = new GetCreditTranPresetByAgentCodeInRt();
                _rt.pAgentCodeIn = pAgentCodeIn;
                _rt.pCurrCode = pCurrCode;

                if (CreditTranPresetList != null) {
                    CreditTranPresetList.Clear();
                }

                GetCreditTranPresetByAgentCodeInRp _rp = await __repository.GetCreditTranPresetByAgentCodeIn(_rt);
                if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                    CreditTranPresetList = new ObservableCollection<GetCreditTranPresetByAgentCodeInResult>(_rp.wLst);
                } else {
                    if (CreditTranPresetList != null) {
                        CreditTranPresetList.Clear();
                    }
                }
                #region OP#38332
                if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                    CreditTranPresetList = new ObservableCollection<GetCreditTranPresetByAgentCodeInResult>(_rp.wLst);
                    if (ParamIn.bFunctionCd == ViewModelCode.SUNERP_APPROVAL && ParamIn.bMsg.Equals(CreditApplicationConstants.CREDIT_TEMP_APP) && __IsOpenPresetPopUp) {
                        if (!creditMainType.Contains("NEW")) {
                            var pRecord = CreditTranPresetList.Where(s => s.wStatus == 'A').FirstOrDefault();
                            if (pRecord != null) {
                                if (creditMainType.Count == 1 && creditMainType.Contains("EXTEND")) {
                                    this.EditCreditTranTmp(pRecord, ParamIn.bRefNo);
                                    __IsOpenPresetPopUp = false;
                                } else if (creditMainType.Contains("INCREASE") || creditMainType.Contains("REDUCE")) {
                                    PopupCreditTranTmp(pRecord.RowID, ActionType.INSERT, ParamIn.bRefNo);
                                    __IsOpenPresetPopUp = false;
                                }
                            } else {
                                ShowMessage(DialogType.Error, Lang.txtCA_NoCreditTempData);
                            }
                        } else {
                            PopupCreditTranTmp(0, ActionType.INSERT, ParamIn.bRefNo);
                            __IsOpenPresetPopUp = false;
                        }

                    }
                } else {
                    if (CreditTranPresetList != null) {
                        CreditTranPresetList.Clear();
                    }
                    if (ParamIn.bFunctionCd == ViewModelCode.SUNERP_APPROVAL && ParamIn.bMsg.Equals(CreditApplicationConstants.CREDIT_TEMP_APP) && __IsOpenPresetPopUp) {
                        if (creditMainType.Contains("NEW")) {
                            PopupCreditTranTmp(0, ActionType.INSERT, ParamIn.bRefNo);
                            __IsOpenPresetPopUp = false;
                        } else {
                            ShowMessage(DialogType.Error, Lang.txtCA_NoCreditTempData);
                        }
                    }
                }
                #endregion OP#38332
            } finally {
                IsCreditTranTmpGridBusy = false;
            }
        }

        private async void LoadApprovedCreditApplications(string pAgentCodeIn, string pCurrCode) {
            IsCreditApplicationGridBusy = true;
            try {
                GetCreditApplicationListRt _rt = new GetCreditApplicationListRt();
                _rt.pAgentCodeIn = pAgentCodeIn;
                _rt.pCurrCode = pCurrCode;
                _rt.pSubRecType = CreditApplicationConstants.CREDIT_LONG_APP;
                _rt.pRecStatusKeys = new AgentApplicationStatus[] { AgentApplicationStatus.DEPTFELLOW };
                _rt.pIsCompleted = false;

                CreditApplicationList = null;

                GetCreditApplicationListRp _rp = await __repository.GetCreditApplicationListAsync(_rt);
                if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                    CreditApplicationList = new ObservableCollection<GetCreditApplicationListResult>(_rp.wLst);
                    if (__ApplicationRefRID > 0) {
                        var selectedCA = CreditApplicationList.Where(r => r.RowID == __ApplicationRefRID).FirstOrDefault();
                        if (selectedCA != null) {
                            SelectCreditApplication(selectedCA);
                        } else {
                            IsCreditApplicationListEnabled = true;
                        }
                    } else {
                        IsCreditApplicationListEnabled = true;
                    }
                }
            } finally {
                IsCreditApplicationGridBusy = false;
            }
        }

        private async void SaveData() {
            //var s = CreditTranData;

            if (IsNotCentralCredit) {
                CreditTranData.wUpdBy = UpdateUserRid;
                CreditTranData.wAuthBy = UpdateAuthRid;
            }

            CreditTranData.wCreditAppRid = __ApplicationRefRID;
            CreditTranData.wCreditAppDeptRemark = __ApplicationRefRID > 0 ? AppDeptRemark : null;
            CreditTranData.wPokerPropsUnlimit = CreditTranData.wIsPokerPropsUnlimit ? 'Y' : 'N';
            CreditTranData.wCentralCreditUpdBy = (IsNotCentralCredit) ? null : UpdateUserRid;
            CreditTranData.wCentralCreditUpdDt = (IsNotCentralCredit) ? (DateTime?)null : DateTime.UtcNow.AddHours(8);

            IsBusy = true;
            try {
                Set_CommandEnable(CommandLst.SaveCommand, false, true);
                if ((CreditTranData.wCreditAmtDiff < 0 || CreditTranData.wCreditCapitalAmt < 0) && SysInfo.mSysTable.Where(x => x.wItemCode == "IS_ENABLE_SPECIALCREATEACCT" && x.wValue == "Y").Any()) {
                    //2018-07-27 OP#20576,會籍開戶條件，需要有條件1的轉碼數才可以取消批額
                    //澳門: 開戶24小時內 >= HKD 10萬轉碼 
                    //菲律賓: 開戶24小時內 >= PHP 50萬轉碼 
                    //柬埔寨: 開戶24小時內 >= USD 1萬 
                    CheckAgentIsCanCancelCreditRp _checkRp = await __repository.CheckAgentIsCanCancelCredit(new CheckAgentIsCanCancelCreditRt() { pAgentCodeIn = CreditTranData.wAgentCodeIn });
                    if (_checkRp.msg == "OK") {
                        if (_checkRp.wRecordCount > 0) {
                            CheckAgentIsCanCancelCreditResult _checkResult = _checkRp.wLst.FirstOrDefault();
                            if (_checkResult != null && _checkResult.wIsCanCancel == "N") {
                                ShowMessage(DialogType.Information, Lang.global_msgCannotCancelCredit);
                                return;
                            }
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _checkRp.msg);
                        return;
                    }
                }

                string _rp = await __repository.SetCreditTran(CreditTranData, ActionType.INSERT);
                if (_rp == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    #region SMS
                    if (!CreditTranData.wURemark.Contains("PAUSE") &&
                        (CreditTranData.wCashLoanAmtDiff != 0 || CreditTranData.wCreditAmtForeignDiff != 0 || CreditTranData.wCreditAmtYellowDiff != 0 ||
                        CreditTranData.wCreditCapitalAmtDiff != 0 || CreditTranData.wCreditAmtDiff != 0 || CreditTranData.wMasterCasinoCreditAmtDiff != 0)) {
                        List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                        Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                        _smsModel.wAgentCodeIn = CreditTranData.wAgentCodeIn;
                        _smsModel.SMSType = SMSTemplateType.SMS_CREDIT;
                        _smsModel.wCurrCode = CreditTranData.wCurrCode;
                        _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                        _smsModel.ActionType = 'I';
                        _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                        smsModelList.Add(_smsModel);
                        BaseSetSMS(smsModelList);
                    }
                    #endregion

                    Run_CloseCommand(true);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp);
                }
                Set_CommandEnable(CommandLst.SaveCommand, true, true);
            } finally {
                IsBusy = false;
            }
            //if (NavigationItemList.Count() > 0) {
            //    NavigationItemModel _nim = NavigationItemList.Last();
            //    Messenger.Default.Send(new Base.Model.FunctionMessage {
            //        pNamespace = _nim.TargetNamespace,
            //        pLibraryName = _nim.TargetLibraryName,
            //        pMenuFunctionCd = _nim.MenuFunctionCd,
            //        pViewModelInitObject = _nim.TargetRequestModel
            //    });
            //}
        }

        #endregion
    }

    public class AddValueToPropertyAction : TriggerAction<DependencyObject> {
        public static readonly DependencyProperty Value1Property =
        DependencyProperty.Register("Value1",
            typeof(string), typeof(AddValueToPropertyAction),
                new PropertyMetadata(null, ApplyChanged));

        public static readonly DependencyProperty Value2Property =
        DependencyProperty.Register("Value2",
            typeof(string), typeof(AddValueToPropertyAction),
                new PropertyMetadata(null, ApplyChanged));

        public static readonly DependencyProperty Value3Property =
        DependencyProperty.Register("Value3",
            typeof(string), typeof(AddValueToPropertyAction),
                new PropertyMetadata(null, ApplyChanged));

        public static readonly DependencyProperty TargetValueProperty =
        DependencyProperty.Register("TargetValue",
            typeof(string), typeof(AddValueToPropertyAction),
                new PropertyMetadata(null, null));

        public string Value1 {
            get { return (string)GetValue(Value1Property); }
            set { SetValue(Value1Property, value); }
        }

        public string Value2 {
            get { return (string)GetValue(Value2Property); }
            set { SetValue(Value2Property, value); }
        }

        public string Value3 {
            get { return (string)GetValue(Value3Property); }
            set { SetValue(Value3Property, value); }
        }

        public string TargetValue {
            get { return (string)GetValue(TargetValueProperty); }
            set { SetValue(TargetValueProperty, value); }
        }

        //protected override void OnAttached() {
        //    this.AssociatedObject.TextChanged += TextChanged;
        //}

        //protected override void OnDetaching() {
        //    this.AssociatedObject.TextChanged -= TextChanged;
        //}

        //private void TextChanged(object sender, TextChangedEventArgs e) {
        //    TargetValue = String.Format("{0:###,0.####}", Convert.ToDouble(String.IsNullOrWhiteSpace(Value1) ? "0" : Value1) + Convert.ToDouble(String.IsNullOrWhiteSpace(Value1) ? "0" : Value2));
        //}

        protected override void Invoke(object parameter) {
            double value;
            if (!double.TryParse(Value1, out value) || !double.TryParse(Value2, out value)) {
                return;
            }
            TargetValue = String.Format(ConstantString.STR_AMT_FORMAT_SEP_ZEROFOUR, Convert.ToDouble(String.IsNullOrWhiteSpace(Value1) ? "0" : Value1)
                                                                                  + Convert.ToDouble(String.IsNullOrWhiteSpace(Value2) ? "0" : Value2)
                                                                                  + Convert.ToDouble(String.IsNullOrWhiteSpace(Value3) ? "0" : Value3));
        }

        private static void ApplyChanged(DependencyObject d, DependencyPropertyChangedEventArgs e) {

        }
    }
}
