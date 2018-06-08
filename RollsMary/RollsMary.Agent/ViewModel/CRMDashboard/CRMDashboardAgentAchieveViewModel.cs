using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.ViewModel.UserControls;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Base.ViewModel.UserControls.Chart;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst.Marketing;
using RollsMary.Share.Models;
using RollsMary.Share.Models.Chart;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel.CRMDashboard {
    public class CRMDashboardAgentAchieveViewModel : RollsMary.Agent.ViewModel.UserControls.UcPopUpControlViewModel {

        public override void Cleanup() {
            if (_UcCompAllStatusVM != null) {
                _UcCompAllStatusVM.Cleanup();
            }
            if (_UcDataSummaryByPeriodVM_Rolling != null) {
                _UcDataSummaryByPeriodVM_Rolling.Cleanup();
            }
            if (__UcCompanyVM != null) {
                __UcCompanyVM.Cleanup();
                // __UcCompanyVM.PropertyChanged -= __UcCompanyVM_PropertyChanged;
            }
            if (__UcTopDateVM != null) {
                __UcTopDateVM.PropertyChanged -= __UcTopDateVM_PropertyChanged;
            }

            if (__UcAgentLabelMDViewModel != null) {
                __UcAgentLabelMDViewModel.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CRMDashboardAgentAchieveViewModel>(TypeKey);
        }

        #region private properties
        private AuthorizedModel __Authorized = null;

        private Service.IAgentRepository __repository;
        private ModelBase __checkActionCodeParam;

        private bool __firstload = true;

        private bool __IsShowAgentGamblingFilter = false;
        public bool IsShowAgentGamblingFilter { get { return __IsShowAgentGamblingFilter; } set { Set(() => IsShowAgentGamblingFilter, ref __IsShowAgentGamblingFilter, value); } }

        public RelayCommand<object> ShowAgentAchievePanel_Command { get; private set; }

        public RelayCommand ShowGamblingFilterCommand { get; private set; }

        public RelayCommand SearchAgentGamblingCommand { get; private set; }

        private ICommand _ShowDetailCommand;
        public ICommand ShowDetailCommand {
            get { return _ShowDetailCommand ?? (_ShowDetailCommand = new RelayCommand<AgentGamblingByYearMthResult>(OnShowDetailData)); }
        }

        //Popup
        private ObservableCollection<GetAgentSummaryCredit_UpLvlResult> __PopCredit_Summary = new ObservableCollection<GetAgentSummaryCredit_UpLvlResult>();

        private ObservableCollection<GetAgentSummaryCredit_UpLvl_DtlResult> __PopCredit_Summary_Dtl = new ObservableCollection<GetAgentSummaryCredit_UpLvl_DtlResult>();
        private ObservableCollection<GetAgentSummaryCredit_UpLvl_AgentLevelResult> __PopCredit_Summary_AgLv = new ObservableCollection<GetAgentSummaryCredit_UpLvl_AgentLevelResult>();
        private ObservableCollection<GetAgentSummaryCredit_UpLvlResult> __PopCredit_Summary_UpLv = new ObservableCollection<GetAgentSummaryCredit_UpLvlResult>();
        private ObservableCollection<GetAgentSummaryCredit_UpLvl_DtlResult> __PopCredit_Summary_UpLv_Dtl = new ObservableCollection<GetAgentSummaryCredit_UpLvl_DtlResult>();
        private ObservableCollection<GetAgentSummaryCredit_UpLvl_AgentLevelResult> __PopCredit_Summary_UpLv_AgLv = new ObservableCollection<GetAgentSummaryCredit_UpLvl_AgentLevelResult>();
        private ObservableCollection<GetMonthlyInterestResult> __PopMonthlyInterest = new ObservableCollection<GetMonthlyInterestResult>();

        private ObservableCollection<GetAgentSummaryCredit_UpLvlResult> __CreditControlSummaryCredit_Summary = new ObservableCollection<GetAgentSummaryCredit_UpLvlResult>();

        public ObservableCollection<GetAgentSummaryCredit_UpLvlResult> CreditControlSummaryCredit_Summary {
            get { return __CreditControlSummaryCredit_Summary; }
            set { Set(() => CreditControlSummaryCredit_Summary, ref __CreditControlSummaryCredit_Summary, value); }
        }

        //Popup AgentSummary_CompAll 集團概況  For Popup
        private ObservableCollection<GetChipTranResult> __PopCompAll_Summary_ChipTran;

        private ObservableCollection<GetExpTranByAgentCageResult> __PopCompAll_Summary_ExpTran;
        private ObservableCollection<GetCapitalTran_StoreResult> __PopCompAll_Summary_CapitalTran;
        private ObservableCollection<GetAgentSummary_IOUStatusDtl2Result> __PopCompAll_Summary_IOUStatusDtl;

        //private ObservableCollection<GetRollChkSum_ByCurrCodeResult> __PopCompAll_Summary_RollChkSum;
        private ObservableCollection<GetIOUPenalty_Grp_AgentResult> __PopCompAll_Summary_IOUPenalty;

        private GetAgentSummary_AmountByCurrCodeRp _compAllRp = new GetAgentSummary_AmountByCurrCodeRp();
        #endregion


        //Constructor
        public CRMDashboardAgentAchieveViewModel(Service.IAgentRepository pRepository) {
            __repository = pRepository;


            ShowAgentAchievePanel_Command = new RelayCommand<object>((param) => Check_Detail(param as string));
            ShowGamblingFilterCommand = new RelayCommand(ShowGamblingFilter);
            SearchAgentGamblingCommand = new RelayCommand(Load_Agent_Gambling);
            //PopPageCommand = new RelayCommand<object>((param) => Pop_Page(param));

        }

        #region Command
        private ICommand __SearchAgentSummaryRollingAmt;

        public ICommand SearchAgentSummaryRollingAmt {
            get {
                if (__SearchAgentSummaryRollingAmt == null)
                    __SearchAgentSummaryRollingAmt = new RelayCommand(Load_AgentRollingAmt);
                return __SearchAgentSummaryRollingAmt;
            }
        }


        private ICommand _searchCompCommand;

        public ICommand SearchCompCommand {
            get {
                if (_searchCompCommand == null) {
                    _searchCompCommand = new RelayCommand(() => Load_AgentSummary_CompAll());
                }
                return _searchCompCommand;
            }
        }


        private ICommand _ShowCompFilterCommand;

        public ICommand ShowCompFilterCommand {
            get {
                if (_ShowCompFilterCommand == null) {
                    _ShowCompFilterCommand = new RelayCommand(() => OnShowCompFilterCommand());
                }
                return _ShowCompFilterCommand;
            }
        }





        private ICommand _Change10KCommand;

        public ICommand Change10KCommand {
            get {
                if (_Change10KCommand == null) {
                    _Change10KCommand = new RelayCommand(() => OnChange10KCommand());
                }
                return _Change10KCommand;
            }
        }


        #endregion


        #region getters and setters
        //private SearchPanelV2ViewModel __spvmV2;
        //public SearchPanelV2ViewModel SearchPanelV2VM {
        //    get {
        //        if (__spvmV2 == null) {
        //            __spvmV2 = new SearchPanelV2ViewModel("Test");
        //        }
        //        return __spvmV2;
        //    }
        //}


        //Pass from CRMDashboardViewModel
        private GetAgentSummaryRt __getAgentSummaryRt = new GetAgentSummaryRt();

        public GetAgentSummaryRt GetAgentSummaryRt {
            get { return __getAgentSummaryRt; }
            private set {
                Set(() => GetAgentSummaryRt, ref __getAgentSummaryRt, value);
            }
        }

        private string __AgentType = "";

        public string AgentType {
            get { return __AgentType; }
            private set {
                Set(() => AgentType, ref __AgentType, value);
            }
        }

        //private bool __VisAgentPerformance = false;
        //public bool VisAgentPerformance {
        //    get { return __VisAgentPerformance; }
        //    private set {
        //        Set(() => VisAgentPerformance, ref __VisAgentPerformance, value);
        //    }
        //}

        //private bool __VisPlayerPerformance = false;
        //public bool VisPlayerPerformance {
        //    get { return __VisPlayerPerformance; }
        //    private set {
        //        Set(() => VisPlayerPerformance, ref __VisPlayerPerformance, value);
        //    }
        //}


        //Visablilty 
        private bool __IsShowAgentCompAllStatus = false;
        public bool IsShowAgentCompAllStatus { get { return __IsShowAgentCompAllStatus; } set { Set(() => IsShowAgentCompAllStatus, ref __IsShowAgentCompAllStatus, value); } }

        private bool __IsShowCompFilter = false;
        public bool IsShowCompFilter { get { return __IsShowCompFilter; } set { Set(() => IsShowCompFilter, ref __IsShowCompFilter, value); } }

        private bool __IsShowAgentAchieve = false;
        public bool IsShowAgentAchieve { get { return __IsShowAgentAchieve; } set { Set(() => IsShowAgentAchieve, ref __IsShowAgentAchieve, value); } }

        private bool __IsShowRollingAmtDtl = false;
        public bool IsShowRollingAmtDtl { get { return __IsShowRollingAmtDtl; } set { Set(() => IsShowRollingAmtDtl, ref __IsShowRollingAmtDtl, value); } }

        private bool __IsAchieveBusy;
        public bool IsAchieveBusy {
            get {
                return __IsAchieveBusy;
            }
            set {
                Set(() => IsAchieveBusy, ref __IsAchieveBusy, value);
                Variable.TypeKeyIsBusyDict[this.TypeKey] = value;
                TypeKey = TypeKey;
                Variable.OnGlobalPropertyChanged(Variable.Type.TypeKeyIsBusy.ToString());
            }
        }

        private bool __IsAgentPerformanceBusy;
        public bool IsAgentPerformanceBusy {
            get {
                return __IsAgentPerformanceBusy;
            }
            set {
                Set(() => IsAgentPerformanceBusy, ref __IsAgentPerformanceBusy, value);
                Variable.TypeKeyIsBusyDict[this.TypeKey] = value;
                TypeKey = TypeKey;
                Variable.OnGlobalPropertyChanged(Variable.Type.TypeKeyIsBusy.ToString());
            }
        }

        private bool __IsAgentRollingAmtDataBusy;
        public bool IsAgentRollingAmtDataBusy {
            get {
                return __IsAgentRollingAmtDataBusy;
            }
            set {
                Set(() => IsAgentRollingAmtDataBusy, ref __IsAgentRollingAmtDataBusy, value);
                Variable.TypeKeyIsBusyDict[this.TypeKey] = value;
                TypeKey = TypeKey;
                Variable.OnGlobalPropertyChanged(Variable.Type.TypeKeyIsBusy.ToString());
            }
        }



        private bool __GamblingByYearMth10K = false;
        public bool GamblingByYearMth10K {
            get {
                return __GamblingByYearMth10K;
            }
        }
        public bool GamblingByYearMth100M {
            get {
                return !__GamblingByYearMth10K;
            }
        }

        public string Change10KBtnStr {
            get {
                return __GamblingByYearMth10K ? "億位" : "萬位";
            }
        }




        //UC Control
        private UcCompanyViewModel _UcCompAllStatusVM;

        public UcCompanyViewModel UcCompAllStatusVM {
            get {
                if (_UcCompAllStatusVM == null) {
                    _UcCompAllStatusVM = new UcCompanyViewModel();
                    _UcCompAllStatusVM.IsShowCurrCode = false;
                    _UcCompAllStatusVM.IsShowComp = false;
                    _UcCompAllStatusVM.wLocationText = Lang.txtArea;
                    _UcCompAllStatusVM.wCompNo = 0;
                    _UcCompAllStatusVM.wCageCodeIn = "";
                    _UcCompAllStatusVM.PropertyChanged += _UcCompAllStatusVM_PropertyChanged;
                }
                return _UcCompAllStatusVM;
            }
        }

        private void _UcCompAllStatusVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "SelectedCompany":
                case "SelectedLocation":
                    if (!__firstload) {
                        Load_AgentSummary_CompAll();
                    }
                    break;
            }
        }

        private SearchPanelV2ViewModel _GamblingSearchPanelV2VM;
        public SearchPanelV2ViewModel GamblingSearchPanelV2VM {
            get {
                if (_GamblingSearchPanelV2VM == null) {
                    _GamblingSearchPanelV2VM = new SearchPanelV2ViewModel("GetMDWinLossMthDtl_MDD");
                }
                return _GamblingSearchPanelV2VM;
            }
        }

        private UcDateViewModel __UcDateVM;

        public UcDateViewModel UcDateVM {
            get {
                if (__UcDateVM == null) {
                    __UcDateVM = new UcDateViewModel();
                    __UcDateVM.IsShowDate = false;
                    __UcDateVM.IsShowYear = false;
                    __UcDateVM.IsShowYearMth = true;
                    __UcDateVM.wDate = LoginInfo.wInputDate;
                    __UcDateVM.wYearMth = LoginInfo.wYearMth;
                }
                return __UcDateVM;
            }
        }

        private PerformanceItem __PerformanceItem;
        public PerformanceItem PerformanceItem {
            get { return __PerformanceItem; }
            private set {
                Set(() => PerformanceItem, ref __PerformanceItem, value);
            }
        }


        //集團概況
        private ObservableCollection<GetAgentSummary_AmountByCurrCodeResult> __agentSummaryCompAll_Summary;

        private ObservableCollection<GetAgentSummary_AmountByCurrCodeResult> __agentSummaryCompAll_Penalty;

        public ObservableCollection<GetAgentSummary_AmountByCurrCodeResult> AgentSummaryCompAll_Summary { get { return __agentSummaryCompAll_Summary; } set { Set(() => AgentSummaryCompAll_Summary, ref __agentSummaryCompAll_Summary, value); } }

        public ObservableCollection<GetAgentSummary_AmountByCurrCodeResult> AgentSummaryCompAll_Penalty { get { return __agentSummaryCompAll_Penalty; } set { Set(() => AgentSummaryCompAll_Penalty, ref __agentSummaryCompAll_Penalty, value); } }


        //轉碼概況
        private int __wCreditRollRatio;

        public int wCreditRollRatio {
            get { return __wCreditRollRatio; }
            set {
                Set(() => wCreditRollRatio, ref __wCreditRollRatio, value);
            }
        }

        private string __PlayMethod;

        public string PlayMethod {
            get {
                if (__PlayMethod == null) {
                    __PlayMethod = string.Empty;
                }
                return __PlayMethod;
            }
            set { Set(() => PlayMethod, ref __PlayMethod, value); }
        }

        private ObservableCollection<GetAgentSummary_RollingAmtResult> __agentSummary_RollingAmtDataList;

        public ObservableCollection<GetAgentSummary_RollingAmtResult> AgentSummary_RollingAmtDataList {
            get { return __agentSummary_RollingAmtDataList; }
            private set {
                Set(() => AgentSummary_RollingAmtDataList, ref __agentSummary_RollingAmtDataList, value);
            }
        }

        private ObservableCollection<SUNCRM_GetAgentPerformanceResult> __AgentPerformanceList;

        public ObservableCollection<SUNCRM_GetAgentPerformanceResult> AgentPerformanceList {
            get { return __AgentPerformanceList; }
            private set {
                Set(() => AgentPerformanceList, ref __AgentPerformanceList, value);
            }
        }

        private ObservableCollection<SUNCRM_GetAgentPerformance_RollingResult> __AgentPerformance_RollingList;

        public ObservableCollection<SUNCRM_GetAgentPerformance_RollingResult> AgentPerformance_RollingList {
            get { return __AgentPerformance_RollingList; }
            private set {
                Set(() => AgentPerformance_RollingList, ref __AgentPerformance_RollingList, value);
            }
        }


        #endregion

        #region public function
        public void LoadCRMDashboardAgentIdentity(GetAgentSummaryRt pGetAgentSummaryRt, string pAgentType) {
            this.GetAgentSummaryRt = pGetAgentSummaryRt;
            this.AgentType = pAgentType;
            //this.VisAgentPerformance = pAgentType == "GAMBLE" ? false : true;
            //this.VisPlayerPerformance = pAgentType == "GAMBLE" ? true : false;


        }

        public override void Pop_Page(object pValue) {
            base.Pop_Page(pValue);

            switch (UcPopUpControlObject.pPage) {
                #region 業績popup
                case "PopCS_CA_ChipTranB":

                    GetAgentSummary_BAmountByCurrCodeRp _PopBAmountByCurrCodeRp =
                        __repository.GetAgentSummary_BAmountByCurrCode(new GetAgentSummary_BAmountByCurrCodeRt() {
                            pAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn,
                            pYear = UcTopDateVM.wYear,
                            pMonth = UcTopDateVM.wMonth,
                            pCompNo = UcCompAllStatusVM.wCompNo,
                            pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)UcPopUpControlObject.pRecord).wCurrCode,
                            pCageCodeIn = UcCompAllStatusVM.wCageCodeIn,
                            pLocation = UcCompAllStatusVM.wLocation,
                            bIsOffline = LoginInfo.wIsOffline
                        });

                    if (_PopBAmountByCurrCodeRp.msg == "OK") {
                        if (_PopBAmountByCurrCodeRp.wRecordCount > 0) {
                            PopUp_page(new UcPopUpControlObject() {
                                pPage = UcPopUpControlObject.pPage,
                                pValue = UcPopUpControlObject.pValue,
                                pRecord = UcPopUpControlObject.pRecord,
                                pObject = new PopupAgentSummaryListModel() {
                                    pDataSet = new List<object>(_PopBAmountByCurrCodeRp.wLst),
                                    pTitle = Lang.txtDetailInfo,
                                    pAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn,
                                    pYear = UcTopDateVM.wYear,
                                    pMonth = UcTopDateVM.wMonth,
                                    pCompNo = UcCompAllStatusVM.wCompNo,
                                    pCageCodeIn = UcCompAllStatusVM.wCageCodeIn,
                                    pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)UcPopUpControlObject.pRecord).wCurrCode,
                                    pLocation = UcCompAllStatusVM.wLocation,
                                    pPage = UcPopUpControlObject.pPage
                                }
                            });
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopBAmountByCurrCodeRp.msg);
                    }
                    break;
                case "PopCS_CA_HoldChipAmt":

                    GetAgentSummary_HoldChipAmtByCurrCodeRp _PopHoldChipAmtByCurrCodeRp =
                         __repository.GetAgentSummary_HoldChipAmtByCurrCode(new GetAgentSummary_HoldChipAmtByCurrCodeRt() {
                             pAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn,
                             pYear = UcTopDateVM.wYear,
                             pMonth = UcTopDateVM.wMonth,
                             pCompNo = UcCompAllStatusVM.wCompNo,
                             pCageCodeIn = UcCompAllStatusVM.wCageCodeIn,
                             pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)UcPopUpControlObject.pRecord).wCurrCode,
                             pLocation = UcCompAllStatusVM.wLocation
                         });

                    if (_PopHoldChipAmtByCurrCodeRp.msg == "OK") {
                        if (_PopHoldChipAmtByCurrCodeRp.wRecordCount > 0) {
                            PopUp_page(new UcPopUpControlObject() {
                                pPage = UcPopUpControlObject.pPage,
                                pValue = UcPopUpControlObject.pValue,
                                pRecord = UcPopUpControlObject.pRecord,
                                pObject = new PopupAgentSummaryListModel() {
                                    pDataSet = new List<object>(_PopHoldChipAmtByCurrCodeRp.wLst),
                                    pTitle = Lang.txtDetailInfo,
                                    pAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn,
                                    pYear = UcTopDateVM.wYear,
                                    pMonth = UcTopDateVM.wMonth,
                                    pCompNo = UcCompAllStatusVM.wCompNo,
                                    pCageCodeIn = UcCompAllStatusVM.wCageCodeIn,
                                    pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)UcPopUpControlObject.pRecord).wCurrCode,
                                    pLocation = UcCompAllStatusVM.wLocation,
                                    pPage = UcPopUpControlObject.pPage
                                }
                            });
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopHoldChipAmtByCurrCodeRp.msg);
                    }
                    break;
                case "PopCS_CA_ChipTranI":
                    GetChipTranByCompRp _PopGetChipTranByCompRp =
                        __repository.GetChipTranByComp(new GetChipTranByCompRt() {
                            pAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn,
                            pYearMth = UcTopDateVM.wYearMth,
                            pCompNo = UcCompAllStatusVM.wCompNo,
                            pCageCodeIn = UcCompAllStatusVM.wCageCodeIn,
                            pLocationGrp = UcCompAllStatusVM.SelectedLocation.wLocationGrp,
                            pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)UcPopUpControlObject.pRecord).wCurrCode,
                            bIsOffline = LoginInfo.wIsOffline
                        });
                    if (_PopGetChipTranByCompRp.msg == "OK") {
                        if (_PopGetChipTranByCompRp.wRecordCount > 0) {
                            PopUp_page(new UcPopUpControlObject() {
                                pPage = UcPopUpControlObject.pPage,
                                pValue = UcPopUpControlObject.pValue,
                                pRecord = UcPopUpControlObject.pRecord,
                                pObject = new PopupAgentSummaryListModel() {
                                    pDataSet = new List<object>(_PopGetChipTranByCompRp.wLst),
                                    pTitle = Lang.txtDetailInfo,
                                    pAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn,
                                    pYear = UcTopDateVM.wYear,
                                    pMonth = UcTopDateVM.wMonth,
                                    pCompNo = UcCompAllStatusVM.wCompNo,
                                    pCageCodeIn = UcCompAllStatusVM.wCageCodeIn,
                                    pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)UcPopUpControlObject.pRecord).wCurrCode,
                                    pLocation = UcCompAllStatusVM.wLocation,
                                    pPage = UcPopUpControlObject.pPage
                                }
                            });
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopGetChipTranByCompRp.msg);
                    }
                    break;
                case "PopCS_CA_IOU":
                    string _seleCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)UcPopUpControlObject.pRecord).wCurrCode;
                    PopupListModel _popup_caiou = new PopupListModel();
                    if (_seleCurrCode == "") {
                        _popup_caiou.pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(this.GetAgentSummaryRt.pAgentCodeIn, 'Y', "ALL", "ALL").wLst);
                        _popup_caiou.pTitle = Lang.txtDetailInfo
        ;
                    } else {
                        UcPopUpControlObject.pRecord.ToString();
                        GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCodeRp _PopIOUStatusRp =
                            __repository.GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCode(new GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCodeRt() {
                                pAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn,
                                pIsUpAgent = "Y",
                                pCurrCode = _seleCurrCode
                            });
                        if (_PopIOUStatusRp.msg == "OK" && _PopIOUStatusRp != null) {
                            if (_PopIOUStatusRp.wRecordCount > 0) {
                                if (_PopIOUStatusRp.wLst.Count() > 0) {
                                    _popup_caiou.pDataSet = new List<object>(_PopIOUStatusRp.wLst.ToList());
                                    _popup_caiou.pTitle = Lang.txtDetailInfo;
                                } else {
                                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                                }
                            } else {
                                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                            }
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopIOUStatusRp.msg);
                        }
                    }

                    PopUp_page(new UcPopUpControlObject() {
                        pPage = UcPopUpControlObject.pPage,
                        pValue = UcPopUpControlObject.pValue,
                        pRecord = UcPopUpControlObject.pRecord,
                        pObject = _popup_caiou,
                    });
                    break;
                case "PopCS_CA_IOU_P":
                    PopupListModel _popup_caioup = new PopupListModel();
                    string _curr = ((GetAgentSummary_AmountByCurrCodeResult)UcPopUpControlObject.pRecord).wCurrCode;
                    if (_curr == "") {
                        _popup_caioup.pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(this.GetAgentSummaryRt.pAgentCodeIn, 'N', "ALL", "ALL").wLst);
                        _popup_caioup.pTitle = Lang.txtDetailInfo;
                    } else {
                        UcPopUpControlObject.pRecord.ToString();
                        GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCodeRp _PopIOUStatusRp =
                            __repository.GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCode(new GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCodeRt() {
                                pAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn,
                                pIsUpAgent = "N",
                                pCurrCode = _curr
                            });
                        if (_PopIOUStatusRp.msg == "OK" && _PopIOUStatusRp != null) {
                            if (_PopIOUStatusRp.wRecordCount > 0) {
                                if (_PopIOUStatusRp.wLst.Count() > 0) {
                                    _popup_caioup.pDataSet = new List<object>(_PopIOUStatusRp.wLst.ToList());
                                    _popup_caioup.pTitle = Lang.txtDetailInfo;
                                } else {
                                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                                }
                            } else {
                                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                            }
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopIOUStatusRp.msg);
                        }
                    }

                    PopUp_page(new UcPopUpControlObject() {
                        pPage = UcPopUpControlObject.pPage,
                        pValue = UcPopUpControlObject.pValue,
                        pRecord = UcPopUpControlObject.pRecord,
                        pObject = _popup_caioup,
                    });
                    break;
                case "PopCS_CA_IOUPenalty":
                    UcPopUpControlObject.pRecord.ToString();

                    GetIOUPenalty_Grp_AgentTypeRp _PopIOUPenalty_Grp_AgentTypeRp =
                        __repository.GetIOUPenalty_Grp_AgentType(new GetIOUPenalty_Grp_AgentTypeRt() {
                            pAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn,
                            pCompNo = UcCompAllStatusVM.wCompNo,
                            pCageCodeIn = UcCompAllStatusVM.wCageCodeIn,
                            pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)UcPopUpControlObject.pRecord).wCurrCode,
                            pLocation = UcCompAllStatusVM.wLocation,
                            pIOURid = 0,
                            pOutStandOnly = "Y",
                            pMtype = ""
                        });

                    if (_PopIOUPenalty_Grp_AgentTypeRp.msg == "OK") {
                        if (_PopIOUPenalty_Grp_AgentTypeRp.wLst.Count() > 0) {
                            PopUp_page(new UcPopUpControlObject() {
                                pPage = UcPopUpControlObject.pPage,
                                pValue = UcPopUpControlObject.pValue,
                                pRecord = UcPopUpControlObject.pRecord,
                                pObject = new PopupAgentSummaryListModel() {
                                    pDataSet = new List<object>(_PopIOUPenalty_Grp_AgentTypeRp.wLst),
                                    pTitle = Lang.txtDetailInfo,
                                    pAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn,
                                    pYear = UcTopDateVM.wYear,
                                    pMonth = UcTopDateVM.wMonth,
                                    pCompNo = UcCompAllStatusVM.wCompNo,
                                    pCageCodeIn = UcCompAllStatusVM.wCageCodeIn,
                                    pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)UcPopUpControlObject.pRecord).wCurrCode,
                                    pLocation = UcCompAllStatusVM.wLocation,
                                    pPage = UcPopUpControlObject.pPage,
                                }
                            });
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopIOUPenalty_Grp_AgentTypeRp.msg);
                    }
                    break;
                case "PopCS_CA_Exp":

                    UcPopUpControlObject.pRecord.ToString();
                    GetExpTranByAgentCageRp _PopCAExpRp =
                        __repository.GetExpTranByAgentCage(new GetExpTranByAgentCageRt() {
                            pAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn,
                            pCageCodeIn = string.IsNullOrEmpty(UcCompAllStatusVM.wCageCodeIn) ? "" : UcCompAllStatusVM.wCageCodeIn,
                            pExpGroup = "",
                            pExpType = "",
                            pCardCodeIn = "",
                            pYearMth = UcTopDateVM.wYearMth,
                            pLineGrp = LoginInfo.wLineGrp,
                            pExcludePrePayCard = "",
                            pLocationGrp = ""
                        });
                    if (_PopCAExpRp.msg == "OK") {
                        if (_PopCAExpRp.wRecordCount > 0) {
                            //過濾wCurrCode,再popup
                            string _currCode = ((GetAgentSummary_AmountByCurrCodeResult)UcPopUpControlObject.pRecord).wCurrCode;
                            string _strExtent = string.Format("pReport={0}&pLineGrp={1}&pCompNo={2}&pAgentCodeIn={3}&bCageCodeIn={4}&pYearMth={5}",
                                                "rRptVwExpTranByAgentCage",
                                                LoginInfo.wLineGrp,
                                                UcCompAllStatusVM.wCompNo,
                                                this.GetAgentSummaryRt.pAgentCodeIn,
                                                string.IsNullOrEmpty(UcCompAllStatusVM.wCageCodeIn) ? "" : UcCompAllStatusVM.wCageCodeIn,
                                                UcTopDateVM.wYearMth);

                            List<GetExpTranByAgentCageResult> _expTranList = _PopCAExpRp.wLst.Where(c => c.wCurCode == _currCode || string.IsNullOrEmpty(_currCode))
                                                                                            .OrderByDescending(o => o.wDate)
                                                                                            .ThenByDescending(d => d.wVoucherDt)
                                                                                            .ThenByDescending(d => d.wRoomBookDt)
                                                                                            .ThenByDescending(d => d.wRoomCheckInDt)
                                                                                            .ThenByDescending(d => d.wRoomDeptDt)
                                                                                            .ToList();
                            if (_expTranList.Count() > 0) {
                                PopUp_page(new UcPopUpControlObject() {
                                    pPage = UcPopUpControlObject.pPage,
                                    pValue = UcPopUpControlObject.pValue,
                                    pRecord = UcPopUpControlObject.pRecord,
                                    pObject = new PopupListModel() {
                                        pDataSet = new List<object>(_expTranList),
                                        pTitle = Lang.txtDetailInfo,
                                        pStrExtend = _strExtent
                                    }
                                });
                            } else {
                                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                            }
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopCAExpRp.msg);
                    }

                    break;

                case "PopCS_CA_Rolling":

                    #region "PopCS_CA_Rolling"

                    GetAgentSummary_RollingAmtByCompRp _PopRollingAmtByCompRp =
                        __repository.GetAgentSummary_RollingAmtByComp(new GetAgentSummary_RollingAmtByCompRt() {
                            pAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn,
                            pYearMth = UcTopDateVM.wYearMth,
                            pCompNo = UcCompAllStatusVM.wCompNo,
                            pCageCodeIn = UcCompAllStatusVM.wCageCodeIn,
                            pLocationGrp = UcCompAllStatusVM.SelectedLocation.wLocationGrp,
                            pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)UcPopUpControlObject.pRecord).wCurrCode,
                            bIsOffline = LoginInfo.wIsOffline
                        });
                    if (_PopRollingAmtByCompRp.msg == "OK") {
                        if (_PopRollingAmtByCompRp.wRecordCount > 0) {
                            PopUp_page(new UcPopUpControlObject() {
                                pPage = UcPopUpControlObject.pPage,
                                pValue = UcPopUpControlObject.pValue,
                                pRecord = UcPopUpControlObject.pRecord,
                                pObject = new PopupAgentSummaryListModel() {
                                    pDataSet = new List<object>(_PopRollingAmtByCompRp.wLst),
                                    pTitle = Lang.txtDetailInfo,
                                    pAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn,
                                    pYear = UcTopDateVM.wYear,
                                    pMonth = UcTopDateVM.wMonth,
                                    pCompNo = UcCompAllStatusVM.wCompNo,
                                    pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)UcPopUpControlObject.pRecord).wCurrCode,
                                    pLocation = UcCompAllStatusVM.wLocation,
                                    pPage = UcPopUpControlObject.pPage
                                }
                            });
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopRollingAmtByCompRp.msg);
                    }

                    #endregion "PopCS_CA_Rolling"

                    break;

                case "PopCS_CA_Rolling_Instant":

                    #region "PopCS_CA_Rolling_Instant"

                    GetAgentSummary_RollingAmtByComp_InstantRp _PopRollingAmtByComp_InstantRp =
                        __repository.GetAgentSummary_RollingAmtByComp_Instant(new GetAgentSummary_RollingAmtByComp_InstantRt() {
                            pAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn,
                            pYearMth = UcTopDateVM.wYearMth,
                            pCompNo = UcCompAllStatusVM.wCompNo,
                            pCageCodeIn = UcCompAllStatusVM.wCageCodeIn,
                            pLocationGrp = UcCompAllStatusVM.SelectedLocation.wLocationGrp,
                            pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)UcPopUpControlObject.pRecord).wCurrCode,
                            bIsOffline = LoginInfo.wIsOffline
                        });
                    if (_PopRollingAmtByComp_InstantRp.msg == "OK") {
                        if (_PopRollingAmtByComp_InstantRp.wRecordCount > 0) {
                            PopUp_page(new UcPopUpControlObject() {
                                pPage = UcPopUpControlObject.pPage,
                                pValue = UcPopUpControlObject.pValue,
                                pRecord = UcPopUpControlObject.pRecord,
                                pObject = new PopupAgentSummaryListModel() {
                                    pDataSet = new List<object>(_PopRollingAmtByComp_InstantRp.wLst),
                                    pTitle = Lang.txtDetailInfo,
                                    pAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn,
                                    pYear = UcTopDateVM.wYear,
                                    pMonth = UcTopDateVM.wMonth,
                                    pCompNo = UcCompAllStatusVM.wCompNo,
                                    pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)UcPopUpControlObject.pRecord).wCurrCode,
                                    pLocation = UcCompAllStatusVM.wLocation,
                                    pPage = UcPopUpControlObject.pPage
                                }
                            });
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopRollingAmtByComp_InstantRp.msg);
                    }

                    #endregion "PopCS_CA_Rolling_Instant"

                    break;

                case "PopGetAgentSummary_RollingAmtDtl":

                    #region PopGetAgentSummary_RollingAmtDtl

                    GetRollingByYearMthRt _rt = new GetRollingByYearMthRt() {
                        pAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn,
                        pYearMth = __UcDateVM.wYearMth,
                        pLocationGrp = __UcCompanyVM.SelectedLocation.wLocationGrp,
                        pCompNo = __UcCompanyVM.wCompNo,
                        pChipCode = ((GetAgentSummary_RollingAmtResult)UcPopUpControlObject.pRecord).wChipCode,
                        pCurrCode = ((GetAgentSummary_RollingAmtResult)UcPopUpControlObject.pRecord).wCurrCode,
                        pShowType = ((GetAgentSummary_RollingAmtResult)UcPopUpControlObject.pRecord).wCounterType,
                        bIsOffline = LoginInfo.wIsOffline
                    };
                    GetRollingByYearMthRp _u = __repository.GetRollingByYearMth(_rt);
                    if (_u.wLst != null) {
                        PopUp_page(new UcPopUpControlObject() {
                            pPage = UcPopUpControlObject.pPage,
                            pValue = UcPopUpControlObject.pValue,
                            pRecord = UcPopUpControlObject.pRecord,
                            pObject = _u
                        });
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }

                    #endregion PopGetAgentSummary_RollingAmtDtl

                    break;
                #endregion
                default:
                    break;
            }
        }
        #endregion

        #region private function

        private UcCRMDataSummaryByPeriodViewModel _UcDataSummaryByPeriodVM_Rolling;
        public UcCRMDataSummaryByPeriodViewModel UcDataSummaryByPeriodVM_Rolling {
            get {
                if (_UcDataSummaryByPeriodVM_Rolling == null) {
                    _UcDataSummaryByPeriodVM_Rolling = new UcCRMDataSummaryByPeriodViewModel();
                    _UcDataSummaryByPeriodVM_Rolling.Type = "ROLLING";
                }
                return _UcDataSummaryByPeriodVM_Rolling;
            }
        }

        private UcCompanyViewModel __UcCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get {
                if (__UcCompanyVM == null) {
                    __UcCompanyVM = new UcCompanyViewModel();
                    __UcCompanyVM.IsShowCurrCode = false;
                    __UcCompanyVM.IsShowLocation = true;
                    __UcCompanyVM.wLocationText = Lang.txtArea;
                    __UcCompanyVM.wCompNo = 0;
                    // __UcCompanyVM.PropertyChanged += __UcCompanyVM_PropertyChanged;
                }
                return __UcCompanyVM;
            }
        }

        //R#42157 (OP#15600) 戶口有轉碼月份FILTER錯誤
        //private void __UcCompanyVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
        //    switch (e.PropertyName) {
        //        case "wCompNo":
        //        case "SelectedLocation":
        //            UcDataSummaryByPeriodVM_Rolling.CompNo = __UcCompanyVM.wCompNo;
        //            UcDataSummaryByPeriodVM_Rolling.wCageCodeIn = __UcCompanyVM.wCageCodeIn;
        //            UcDataSummaryByPeriodVM_Rolling.LocationGrp = __UcCompanyVM.SelectedLocation.wLocationGrp;
        //            break;

        //        default:
        //            break;
        //    }
        //}


        private UcDateViewModel __UcTopDateVM;
        public UcDateViewModel UcTopDateVM {
            get {
                if (__UcTopDateVM == null) {
                    __UcTopDateVM = new UcDateViewModel();
                    __UcTopDateVM.IsShowDate = false;
                    __UcTopDateVM.IsShowYear = false;
                    __UcTopDateVM.IsShowYearMth = true;
                    if (!String.IsNullOrWhiteSpace(LoginInfo.wPeriodCodeIn)) {
                        var array = LoginInfo.wPeriodCodeIn.Split('_');
                        if (array.Length > 1) {
                            __UcTopDateVM.wYearMth = array[1];
                        }
                    } else {
                        __UcTopDateVM.wYearMth = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATE_YEARMTH);
                    }
                    __UcTopDateVM.PropertyChanged += __UcTopDateVM_PropertyChanged;
                }
                return __UcTopDateVM;
            }
        }

        private UcChartPieViewModel _UcChartPieAgentGamblingByTypeVM;
        public UcChartPieViewModel UcChartPieAgentGamblingByTypeVM {
            get {
                if (_UcChartPieAgentGamblingByTypeVM == null) {
                    _UcChartPieAgentGamblingByTypeVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.wItemName,
                        ColorOptList = MDChartAchieveColorOptLst.OptionsColor,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAgentGamblingByTypeVM;

            }
        }

        private UcChartPieViewModel _UcChartPieAgentGamblingByLocationVM;
        public UcChartPieViewModel UcChartPieAgentGamblingByLocationVM {
            get {
                if (_UcChartPieAgentGamblingByLocationVM == null) {
                    _UcChartPieAgentGamblingByLocationVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtArea,
                        ColorOptList = MDChartAchieveColorOptLst.OptionsColor,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAgentGamblingByLocationVM;

            }
        }

        private void __UcTopDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wYear":
                case "wMonth":
                    Preload();
                    break;

                default:
                    break;
            }
        }


        #region gamnling
        //Pass from CRMDashboardViewModel
        //private string __AgentCodeIn;
        //public string AgentCodeIn { get { return __AgentCodeIn; } set { Set(() => AgentCodeIn, ref __AgentCodeIn, value); } }

        //Visablilty 
        private bool __IsShowAgentGambling = true;
        public bool IsShowAgentGambling { get { return __IsShowAgentGambling; } set { Set(() => IsShowAgentGambling, ref __IsShowAgentGambling, value); } }

        //Busy
        private bool __IsAgentGamblingBusy;

        private string _PanelHeight = "250";
        public string PanelHeight { get { return _PanelHeight; } set { Set(() => PanelHeight, ref _PanelHeight, value); } }

        public bool IsAgentGamblingBusy {
            get { return __IsAgentGamblingBusy; }
            set { Set(() => IsAgentGamblingBusy, ref __IsAgentGamblingBusy, value); }
        }

        private ObservableCollection<AgentGamblingByYearMthResult> __agentGamblingByYearMthLst;
        public ObservableCollection<AgentGamblingByYearMthResult> AgentGamblingByYearMthDisplayLst {
            get { return __agentGamblingByYearMthLst; }
            private set {
                Set(() => AgentGamblingByYearMthDisplayLst, ref __agentGamblingByYearMthLst, value);
            }
        }

        private ObservableCollection<AgentGamblingByYearMthResult> AgentGamblingByYearMthLstResult = new ObservableCollection<AgentGamblingByYearMthResult>();

        private string __FilterAgentGamingProductsLocation = "macau";

        public string FilterAgentGamingProductsLocation {
            get { return __FilterAgentGamingProductsLocation; }
            set {
                Set(() => FilterAgentGamingProductsLocation, ref __FilterAgentGamingProductsLocation, value);
                Load_Agent_Gambling();
            }
        }
        #endregion


        private UcAgentLabelMDViewModel __UcAgentLabelMDViewModel;
        public UcAgentLabelMDViewModel UcAgentLabelMDViewModel {
            get {
                if (__UcAgentLabelMDViewModel == null) {
                    __UcAgentLabelMDViewModel = new UcAgentLabelMDViewModel();
                    __UcAgentLabelMDViewModel.wFunctionCd = ViewModelCode.CRMDASH_AGENTACHIEVE;
                }
                return __UcAgentLabelMDViewModel;
            }
        }

        //AgentSummary_CompAll 集團概況
        public async void Load_AgentSummary_CompAll() {
            try {
                IsAchieveBusy = true;

                Load_AgentRollingAmt();
                Load_UcDataSummaryByPeriodVM_Rolling();

                UcCompAllStatusVM.wLocation = "";
                GetAgentSummary_AmountByCurrCodeRt _compAllRt = new GetAgentSummary_AmountByCurrCodeRt() {
                    pAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn,
                    pYear = UcTopDateVM.wYear,
                    pMonth = UcTopDateVM.wMonth,
                    pCardCodeIn = "",
                    pShowCommDrink = "N",
                    pLocation = _UcCompAllStatusVM == null ? "" : UcCompAllStatusVM.SelectedLocation.wLocation,
                    pCompNo = _UcCompAllStatusVM == null ? 0 : UcCompAllStatusVM.SelectedCompany.wCompNo,
                    pCageCodeIn = _UcCompAllStatusVM == null ? "" : UcCompAllStatusVM.SelectedCompany.wCageCodeIn,
                    bIsOffline = LoginInfo.wIsOffline
                };
                _compAllRp = await __repository.GetAgentSummary_AmountByCurrCodeAsync(_compAllRt);

                if (_compAllRp.msg == "OK") {
                    AgentSummaryCompAll_Summary = new ObservableCollection<GetAgentSummary_AmountByCurrCodeResult>(_compAllRp.wLst);
                    AgentSummaryCompAll_Penalty = new ObservableCollection<GetAgentSummary_AmountByCurrCodeResult>(_compAllRp.wLst.Where(c => c.wIOUPenalty > 0 && !string.IsNullOrEmpty(c.wCurrCode)));
                    if (AgentSummaryCompAll_Penalty == null || AgentSummaryCompAll_Penalty.Count() == 0) {
                        AgentSummaryCompAll_Penalty = new ObservableCollection<GetAgentSummary_AmountByCurrCodeResult>(_compAllRp.wLst.Where(c => c.wCurrCode == "HKD"));
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _compAllRp.msg);
                }

                __firstload = false;

            } catch (Exception _ex) {
                IsAchieveBusy = false;
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _ex.Message);
            } finally {
                IsAchieveBusy = false;
            }
        }

        private Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V2Rp Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(string pAgentCodeIn, char pIsUpAgent, string pType, string pMode) {
            return GetAgentSummaryCredit_UpLvl_Dtl_V2(new Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V2Rt() {
                pAgentCodeIn = pAgentCodeIn,
                pIsUpAgent = pIsUpAgent,
                pType = pType,
                pMode = pMode
            });
        }

        //轉碼概況
        public async void Load_AgentRollingAmt() {
            //string _year = PeriodDateTime.ToString("yyyy");
            //string _month = PeriodDateTime.ToString("MM");
            try {
                IsAgentRollingAmtDataBusy = true;

                var _task_RollingAmt = __repository.GetAgentSummary_RollingAmt(new GetAgentSummary_RollingAmtRt() {
                    pAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn,
                    pCompNo = UcCompanyVM.wCompNo,
                    pLocationGrp = UcCompanyVM.SelectedLocation.wLocationGrp,
                    pYearMth = UcDateVM.wYearMth,
                    pPlayMethod = PlayMethod,
                    bIsOffline = LoginInfo.wIsOffline
                });

                var _task_CreditRollRatio = __repository.GetAgentSummary_CreditRollRatioAsync(new GetAgentSummary_CreditRollRatioRt() {
                    pAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn,
                    pYear = __UcDateVM.wYear,
                    pMonth = __UcDateVM.wMonth,
                    bIsOffline = LoginInfo.wIsOffline
                });

                await Task.WhenAll(_task_RollingAmt, _task_CreditRollRatio);

                GetAgentSummary_RollingAmtRp _agentRollingAmtListRp = await _task_RollingAmt;

                GetAgentSummary_CreditRollRatioRp _agentSummary_CreditRollRatioRp = await _task_CreditRollRatio;

                if (_agentRollingAmtListRp.wLst != null) {
                    AgentSummary_RollingAmtDataList = new ObservableCollection<GetAgentSummary_RollingAmtResult>(_agentRollingAmtListRp.wLst);
                }

                if (_agentSummary_CreditRollRatioRp.wLst != null) {
                    wCreditRollRatio = _agentSummary_CreditRollRatioRp.wLst.FirstOrDefault().wCreditRatio ?? 0;
                }

            } finally {
                IsAgentRollingAmtDataBusy = false;
            }
        }

        public async void Load_AgentPerformance() {

            try {
                IsAgentPerformanceBusy = true;

                var _task_GetAgentPerformance = __repository.SUNCRM_GetAgentPerformanceAsync(new GetAgentCRMDashboardByKeyRt() {
                    pAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn,
                    bIsOffline = LoginInfo.wIsOffline
                });

                var _task_GetAgentPerformance_Rolling = __repository.SUNCRM_GetAgentPerformance_RollingAsync(new GetAgentCRMDashboardByKeyRt() {
                    pAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn,
                    pAgentTypeAP = this.AgentType,
                    bIsOffline = LoginInfo.wIsOffline
                });

                await Task.WhenAll(_task_GetAgentPerformance, _task_GetAgentPerformance_Rolling);

                SUNCRM_GetAgentPerformanceRp _SUNCRM_GetAgentPerformanceRp = await _task_GetAgentPerformance;
                if (_SUNCRM_GetAgentPerformanceRp != null) {
                    AgentPerformanceList = new ObservableCollection<SUNCRM_GetAgentPerformanceResult>(_SUNCRM_GetAgentPerformanceRp.wLst);


                    SUNCRM_GetAgentPerformance_RollingRp _SUNCRM_GetAgentPerformance_RollingRp = await _task_GetAgentPerformance_Rolling;

                    string _ActiveMth = "";
                    string _wHeightestRollgHKD = "0" + " (" + Lang.tenk + ")";
                    if (_SUNCRM_GetAgentPerformance_RollingRp != null) {


                        _ActiveMth = _SUNCRM_GetAgentPerformance_RollingRp.wLst.Where(x => x.wRank.Equals(Convert.ToInt64(1))).FirstOrDefault().wYearMth;
                        _ActiveMth = _ActiveMth.Substring(0, 4) + _ActiveMth.Substring(4, 2);

                        _wHeightestRollgHKD = ((_SUNCRM_GetAgentPerformance_RollingRp.wLst.Where(x => x.wRank.Equals(Convert.ToInt64(1))).FirstOrDefault().wRollingHKD ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + " (" + Lang.tenk + ")";

                    }

                    this.PerformanceItem = new PerformanceItem() {
                        wActiveMth = _ActiveMth,
                        wActivePeriodInDays = (AgentPerformanceList.FirstOrDefault().wActivePeriodInDays ?? 0).ToString() + Lang.txtday,
                        wAvgRollingHKD = ((AgentPerformanceList.FirstOrDefault().wAvgRollingHKD ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + " (" + Lang.tenk + ")",
                        wCreditRollingRatio = (AgentPerformanceList.FirstOrDefault().wCreditRollingRatio ?? 0).ToString(ConstantString.STR_PERCENT_FORMAT_SHORT),
                        wHeightestRollgHKD = _wHeightestRollgHKD,
                        wIsHighDepositCredit = AgentPerformanceList.FirstOrDefault().wIsHighDepositCredit == 'Y' ? Lang.global_txtYes : Lang.txtStatusNo,
                        wIsSeniorAc = AgentPerformanceList.FirstOrDefault().wIsSeniorAc == 'Y' ? Lang.global_txtYes : Lang.txtStatusNo,
                        wIsSPappCredit = AgentPerformanceList.FirstOrDefault().wIsSPappCredit == 'Y' ? Lang.global_txtYes : Lang.txtStatusNo,
                        wWinloss = ((AgentPerformanceList.FirstOrDefault().wWinLossHKDYear ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.tenk + " | "
                                    + ((AgentPerformanceList.FirstOrDefault().wWinLossHKD ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.tenk,
                        wWinLossRatio = (AgentPerformanceList.FirstOrDefault().wWinLossRatioLastMth ?? 0).ToString(ConstantString.STR_PERCENT_FORMAT_SHORT) + " / "
                                    + (AgentPerformanceList.FirstOrDefault().wWinLossRatio ?? 0).ToString(ConstantString.STR_PERCENT_FORMAT_SHORT),

                    };



                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgNoRecord);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            } finally {
                IsAgentPerformanceBusy = false;
            }
        }


        public void Load_UcDataSummaryByPeriodVM_Rolling() {
            UcDataSummaryByPeriodVM_Rolling.UcDateVM.wYear = __UcDateVM.wYear;
            UcDataSummaryByPeriodVM_Rolling.AgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn;

            //R#42157 (OP#15600) 戶口有轉碼月份FILTER錯誤 20180125
            //UcDataSummaryByPeriodVM_Rolling.CompNo = __UcCompanyVM.wCompNo;
            //UcDataSummaryByPeriodVM_Rolling.wCageCodeIn = __UcCompanyVM.wCageCodeIn;
            //UcDataSummaryByPeriodVM_Rolling.LocationGrp = __UcCompanyVM.SelectedLocation.wLocationGrp;
            UcDataSummaryByPeriodVM_Rolling.Init();
        }

        public async void Load_Agent_Gambling() {
            try {
                IsAgentGamblingBusy = true;

                GetMDWinLossMthDtl_MDDRp _rp = await __repository.GetMDWinLossMthDtl_MDD(new GetMDWinLossMthDtl_MDDRt() {
                    pAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn,
                    pShowSubLevel = "Y",
                    pConditionXML = GamblingSearchPanelV2VM.GetSearchXML(),
                    bIsOffline = LoginInfo.wIsOffline
                });

                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        SetGamblingData(_rp.wLst.ToList());
                        SetGamblingLocationData(_rp.wLst.ToList());
                    } else {
                        AgentGamblingByYearMthDisplayLst = new ObservableCollection<AgentGamblingByYearMthResult>();
                        UcChartPieAgentGamblingByTypeVM.PieDataList = new List<Share.Models.Chart.ChartPieModel>();
                    }

                } else {
                    ShowMessage(Share.Global.Constants.DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _ex.Message);
            } finally {
                IsAgentGamblingBusy = false;
            }
        }

        private void Check_Detail(string DetailTitle) {


            switch (DetailTitle) {

                case "SHOWAGENTCOMPALLSTAUTS":
                    IsShowAgentCompAllStatus = true;
                    if (IsShowAgentCompAllStatus) {
                        Load_AgentSummary_CompAll();
                    }

                    break;

                case "SHOWAGENTACHIEVEMENTS":
                    IsShowAgentAchieve = true;
                    if (IsShowAgentAchieve) {
                        Load_AgentPerformance();
                    }

                    break;

                case "SHOWAGENTROLLINGAMT":
                    IsShowRollingAmtDtl = true;
                    if (IsShowRollingAmtDtl) {
                        Load_AgentRollingAmt();
                        Load_UcDataSummaryByPeriodVM_Rolling();
                    }
                    break;

            }

            ResetShowDetail(DetailTitle);
        }

        private void ResetShowDetail(string DetailTitle) {
            IsShowAgentCompAllStatus = DetailTitle == "SHOWAGENTCOMPALLSTAUTS" ? IsShowAgentCompAllStatus : false;
            IsShowAgentAchieve = DetailTitle == "SHOWAGENTACHIEVEMENTS" ? IsShowAgentAchieve : false;
            IsShowRollingAmtDtl = DetailTitle == "SHOWAGENTROLLINGAMT" ? IsShowRollingAmtDtl : false;
        }

        private void OnShowCompFilterCommand() {

            IsShowCompFilter = !IsShowCompFilter;
        }

        private void OnChange10KCommand() {

            __GamblingByYearMth10K = !__GamblingByYearMth10K;
            RaisePropertyChanged("GamblingByYearMth10K");
            RaisePropertyChanged("GamblingByYearMth100M");
            RaisePropertyChanged("Change10KBtnStr");

        }

        private void SetGamblingData(List<GetMDWinLossMthDtl_MDDResult> pData) {

            AgentGamblingByYearMthLstResult = new ObservableCollection<AgentGamblingByYearMthResult>();

            //Gridview
            foreach (GetMDWinLossMthDtl_MDDResult d in pData) {
                //Header Year
                if (AgentGamblingByYearMthLstResult.Any(r => r.wYear == d.wYear && r.wIsYear == "Y")) {
                    AgentGamblingByYearMthResult _tmp = AgentGamblingByYearMthLstResult.Where(r => r.wYear == d.wYear && r.wIsYear == "Y").FirstOrDefault();
                    switch (d.wShowType) {
                        case "A":
                            _tmp.wARollingSum += d.wAmountType == "Rolling" ? (decimal)d.wValue : 0;
                            _tmp.wAWinLossSum += d.wAmountType == "WinLoss" ? (decimal)d.wValue : 0;
                            break;
                        case "B":
                            _tmp.wBRollingSum += d.wAmountType == "Rolling" ? (decimal)d.wValue : 0;
                            _tmp.wBWinLossSum += d.wAmountType == "WinLoss" ? (decimal)d.wValue : 0;
                            break;
                        case "C":
                            _tmp.wCRollingSum += d.wAmountType == "Rolling" ? (decimal)d.wValue : 0;
                            _tmp.wCWinLossSum += d.wAmountType == "WinLoss" ? (decimal)d.wValue : 0;
                            break;
                        case "T":
                            _tmp.wTRollingSum += d.wAmountType == "Rolling" ? (decimal)d.wValue : 0;
                            _tmp.wTWinLossSum += d.wAmountType == "WinLoss" ? (decimal)d.wValue : 0;
                            break;
                        case "Y":
                            _tmp.wORollingSum += d.wAmountType == "Rolling" ? (decimal)d.wValue : 0;
                            _tmp.wOWinLossSum += d.wAmountType == "WinLoss" ? (decimal)d.wValue : 0;
                            break;
                    }
                } else {
                    switch (d.wShowType) {
                        case "A":
                            AgentGamblingByYearMthLstResult.Add(new AgentGamblingByYearMthResult {
                                wYear = d.wYear,
                                wYearMth = d.wYear + "99",
                                wYearMthDisplay = d.wYear + "年",
                                wIsYear = "Y",
                                wIsShow = "N",
                                wButtonStr = "+",
                                wARollingSum = d.wAmountType == "Rolling" ? (decimal)d.wValue : 0,
                                wAWinLossSum = d.wAmountType == "WinLoss" ? (decimal)d.wValue : 0
                            });
                            break;
                        case "B":
                            AgentGamblingByYearMthLstResult.Add(new AgentGamblingByYearMthResult {
                                wYear = d.wYear,
                                wYearMth = d.wYear + "99",
                                wYearMthDisplay = d.wYear + "年",
                                wIsYear = "Y",
                                wIsShow = "N",
                                wButtonStr = "+",
                                wBRollingSum = d.wAmountType == "Rolling" ? (decimal)d.wValue : 0,
                                wBWinLossSum = d.wAmountType == "WinLoss" ? (decimal)d.wValue : 0
                            });
                            break;
                        case "C":
                            AgentGamblingByYearMthLstResult.Add(new AgentGamblingByYearMthResult {
                                wYear = d.wYear,
                                wYearMth = d.wYear + "99",
                                wYearMthDisplay = d.wYear + "年",
                                wIsYear = "Y",
                                wIsShow = "N",
                                wButtonStr = "+",
                                wCRollingSum = d.wAmountType == "Rolling" ? (decimal)d.wValue : 0,
                                wCWinLossSum = d.wAmountType == "WinLoss" ? (decimal)d.wValue : 0
                            });
                            break;
                        case "T":
                            AgentGamblingByYearMthLstResult.Add(new AgentGamblingByYearMthResult {
                                wYear = d.wYear,
                                wYearMth = d.wYear + "99",
                                wYearMthDisplay = d.wYear + "年",
                                wIsYear = "Y",
                                wIsShow = "N",
                                wButtonStr = "+",
                                wTRollingSum = d.wAmountType == "Rolling" ? (decimal)d.wValue : 0,
                                wTWinLossSum = d.wAmountType == "WinLoss" ? (decimal)d.wValue : 0
                            });
                            break;
                        case "Y":
                            AgentGamblingByYearMthLstResult.Add(new AgentGamblingByYearMthResult {
                                wYear = d.wYear,
                                wYearMth = d.wYear + "99",
                                wYearMthDisplay = d.wYear + "年",
                                wIsYear = "Y",
                                wIsShow = "N",
                                wButtonStr = "+",
                                wORollingSum = d.wAmountType == "Rolling" ? (decimal)d.wValue : 0,
                                wOWinLossSum = d.wAmountType == "WinLoss" ? (decimal)d.wValue : 0
                            });
                            break;
                    }
                }

                //Detail YearMth
                if (AgentGamblingByYearMthLstResult.Any(r => r.wYearMth == d.wYearMth)) {
                    AgentGamblingByYearMthResult _tmp = AgentGamblingByYearMthLstResult.Where(r => r.wYearMth == d.wYearMth).FirstOrDefault();
                    switch (d.wShowType) {
                        case "A":
                            _tmp.wARollingSum += d.wAmountType == "Rolling" ? (decimal)d.wValue : 0;
                            _tmp.wAWinLossSum += d.wAmountType == "WinLoss" ? (decimal)d.wValue : 0;
                            break;
                        case "B":
                            _tmp.wBRollingSum += d.wAmountType == "Rolling" ? (decimal)d.wValue : 0;
                            _tmp.wBWinLossSum += d.wAmountType == "WinLoss" ? (decimal)d.wValue : 0;
                            break;
                        case "C":
                            _tmp.wCRollingSum += d.wAmountType == "Rolling" ? (decimal)d.wValue : 0;
                            _tmp.wCWinLossSum += d.wAmountType == "WinLoss" ? (decimal)d.wValue : 0;
                            break;
                        case "T":
                            _tmp.wTRollingSum += d.wAmountType == "Rolling" ? (decimal)d.wValue : 0;
                            _tmp.wTWinLossSum += d.wAmountType == "WinLoss" ? (decimal)d.wValue : 0;
                            break;
                        case "Y":
                            _tmp.wORollingSum += d.wAmountType == "Rolling" ? (decimal)d.wValue : 0;
                            _tmp.wOWinLossSum += d.wAmountType == "WinLoss" ? (decimal)d.wValue : 0;
                            break;
                    }
                } else {
                    switch (d.wShowType) {
                        case "A":
                            AgentGamblingByYearMthLstResult.Add(new AgentGamblingByYearMthResult {
                                wYear = d.wYear,
                                wYearMth = d.wYearMth,
                                wYearMthDisplay = d.wYearMth.Substring(4, 2) + "月",
                                wARollingSum = d.wAmountType == "Rolling" ? (decimal)d.wValue : 0,
                                wAWinLossSum = d.wAmountType == "WinLoss" ? (decimal)d.wValue : 0
                            });
                            break;
                        case "B":
                            AgentGamblingByYearMthLstResult.Add(new AgentGamblingByYearMthResult {
                                wYear = d.wYear,
                                wYearMth = d.wYearMth,
                                wYearMthDisplay = d.wYearMth.Substring(4, 2) + "月",
                                wBRollingSum = d.wAmountType == "Rolling" ? (decimal)d.wValue : 0,
                                wBWinLossSum = d.wAmountType == "WinLoss" ? (decimal)d.wValue : 0
                            });
                            break;
                        case "C":
                            AgentGamblingByYearMthLstResult.Add(new AgentGamblingByYearMthResult {
                                wYear = d.wYear,
                                wYearMth = d.wYearMth,
                                wYearMthDisplay = d.wYearMth.Substring(4, 2) + "月",
                                wCRollingSum = d.wAmountType == "Rolling" ? (decimal)d.wValue : 0,
                                wCWinLossSum = d.wAmountType == "WinLoss" ? (decimal)d.wValue : 0
                            });
                            break;
                        case "T":
                            AgentGamblingByYearMthLstResult.Add(new AgentGamblingByYearMthResult {
                                wYear = d.wYear,
                                wYearMth = d.wYearMth,
                                wYearMthDisplay = d.wYearMth.Substring(4, 2) + "月",
                                wTRollingSum = d.wAmountType == "Rolling" ? (decimal)d.wValue : 0,
                                wTWinLossSum = d.wAmountType == "WinLoss" ? (decimal)d.wValue : 0
                            });
                            break;
                        case "Y":
                            AgentGamblingByYearMthLstResult.Add(new AgentGamblingByYearMthResult {
                                wYear = d.wYear,
                                wYearMth = d.wYearMth,
                                wYearMthDisplay = d.wYearMth.Substring(4, 2) + "月",
                                wORollingSum = d.wAmountType == "Rolling" ? (decimal)d.wValue : 0,
                                wOWinLossSum = d.wAmountType == "WinLoss" ? (decimal)d.wValue : 0
                            });
                            break;
                    }
                }
            }

            foreach (AgentGamblingByYearMthResult r in AgentGamblingByYearMthLstResult) {
                if (r.wARollingSum != 0) {
                    r.wAWinLossRatio = (r.wAWinLossSum / r.wARollingSum) * -100;
                }
                if (r.wBRollingSum != 0) {
                    r.wBWinLossRatio = (r.wBWinLossSum / r.wBRollingSum) * -100;
                }
                if (r.wCRollingSum != 0) {
                    r.wCWinLossRatio = (r.wCWinLossSum / r.wCRollingSum) * -100;
                }
                if (r.wTRollingSum != 0) {
                    r.wTWinLossRatio = (r.wTWinLossSum / r.wTRollingSum) * -100;
                }
                if (r.wORollingSum != 0) {
                    r.wOWinLossRatio = (r.wOWinLossSum / r.wORollingSum) * -100;
                }
            }
            AgentGamblingByYearMthDisplayLst = new ObservableCollection<AgentGamblingByYearMthResult>(AgentGamblingByYearMthLstResult.Where(w => w.wIsYear == "Y" || w.wIsShow == "Y").OrderByDescending(o => o.wYearMth));



            //ShowType Chart
            List<ChartPieModel> _agentGamblingList = new List<ChartPieModel>();

            decimal _totalASum = AgentGamblingByYearMthLstResult.Where(s => s.wIsYear != "Y").Sum(r => r.wARollingSum);
            decimal _totalBSum = AgentGamblingByYearMthLstResult.Where(s => s.wIsYear != "Y").Sum(r => r.wBRollingSum);
            decimal _totalCSum = AgentGamblingByYearMthLstResult.Where(s => s.wIsYear != "Y").Sum(r => r.wCRollingSum);
            decimal _totalTSum = AgentGamblingByYearMthLstResult.Where(s => s.wIsYear != "Y").Sum(r => r.wTRollingSum);
            decimal _totalOSum = AgentGamblingByYearMthLstResult.Where(s => s.wIsYear != "Y").Sum(r => r.wORollingSum);
            decimal _totalSum = _totalASum + _totalBSum + _totalCSum + _totalTSum + _totalOSum;

            if (_totalSum > 0) {
                if (_totalASum != 0)
                    _agentGamblingList.Add(new ChartPieModel {
                        wPercent = _totalASum / _totalSum,
                        wPointName = Lang.txtChipTypeA,
                        wSubDesc = string.Format("{0:P0}", (_totalSum == 0) ? 0 : (_totalASum / _totalSum)),
                        wLastDesc = string.Format("{0:F0}{1}", (_totalASum / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT), Lang.global_txt10k)
                    });
                if (_totalBSum != 0)
                    _agentGamblingList.Add(new ChartPieModel {
                        wPercent = _totalBSum / _totalSum,
                        wPointName = Lang.txtChipTypeB,
                        wSubDesc = string.Format("{0:P0}", (_totalSum == 0) ? 0 : (_totalBSum / _totalSum)),
                        wLastDesc = string.Format("{0:F0}{1}", (_totalBSum / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT), Lang.global_txt10k)
                    });
                if (_totalCSum != 0)
                    _agentGamblingList.Add(new ChartPieModel {
                        wPercent = _totalCSum / _totalSum,
                        wPointName = Lang.txtCNY,
                        wSubDesc = string.Format("{0:P0}", (_totalSum == 0) ? 0 : (_totalCSum / _totalSum)),
                        wLastDesc = string.Format("{0:F0}{1}", (_totalCSum / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT), Lang.global_txt10k)
                    });
                if (_totalOSum != 0)
                    _agentGamblingList.Add(new ChartPieModel {
                        wPercent = _totalOSum / _totalSum,
                        wPointName = Lang.global_txtCustomerGroup_OP,
                        wSubDesc = string.Format("{0:P0}", (_totalSum == 0) ? 0 : (_totalOSum / _totalSum)),
                        wLastDesc = string.Format("{0:F0}{1}", (_totalOSum / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT), Lang.global_txt10k)
                    });
                if (_totalTSum != 0)
                    _agentGamblingList.Add(new ChartPieModel {
                        wPercent = _totalTSum / _totalSum,
                        wPointName = Lang.txtTelbDetail,
                        wSubDesc = string.Format("{0:P0}", (_totalSum == 0) ? 0 : (_totalTSum / _totalSum)),
                        wLastDesc = string.Format("{0:F0}{1}", (_totalTSum / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT), Lang.global_txt10k)
                    });
            }

            UcChartPieAgentGamblingByTypeVM.PieDataList = _agentGamblingList;
        }

        private void OnShowDetailData(AgentGamblingByYearMthResult pData) {
            foreach (AgentGamblingByYearMthResult r in AgentGamblingByYearMthLstResult) {
                if (pData.wYear == r.wYear) {
                    r.wIsShow = r.wIsShow == "Y" ? "N" : "Y";
                    r.wButtonStr = r.wIsShow == "Y" ? "-" : "+";
                }
            }
            AgentGamblingByYearMthDisplayLst = new ObservableCollection<AgentGamblingByYearMthResult>(AgentGamblingByYearMthLstResult.Where(w => w.wIsYear == "Y" || w.wIsShow == "Y").OrderByDescending(o => o.wYearMth));
        }

        private void SetGamblingLocationData(List<GetMDWinLossMthDtl_MDDResult> pData) {
            //Gridview
            ObservableCollection<AgentGamblingByYearMthResult> _result = new ObservableCollection<AgentGamblingByYearMthResult>();

            decimal _totalAustralia = (decimal)pData.Where(w => w.wLocation == "australia" && w.wAmountType == "Rolling").Sum(s => s.wValue);
            decimal _totalKorea = (decimal)pData.Where(w => w.wLocation == "korea" && w.wAmountType == "Rolling").Sum(s => s.wValue);
            decimal _totalMacau = (decimal)pData.Where(w => w.wLocation == "macau" && w.wAmountType == "Rolling").Sum(s => s.wValue);
            decimal _totalPhilippines = (decimal)pData.Where(w => (w.wLocation == "philippines" || w.wLocation == "manila") && w.wAmountType == "Rolling").Sum(s => s.wValue);
            decimal _totalVietnam = (decimal)pData.Where(w => w.wLocation == "vietnam" && w.wAmountType == "Rolling").Sum(s => s.wValue);

            //ShowType Chart
            List<ChartPieModel> _agentGamblingLocationList = new List<ChartPieModel>();

            decimal _totalSum = _totalAustralia + _totalKorea + _totalMacau + _totalPhilippines + _totalVietnam;

            if (_totalSum > 0) {
                if (_totalAustralia != 0) {
                    _agentGamblingLocationList.Add(new ChartPieModel {
                        wPercent = _totalAustralia / _totalSum,
                        wPointName = Lang.txtAustralia,
                        wSubDesc = string.Format("{0:P0}", (_totalSum == 0) ? 0 : (_totalAustralia / _totalSum)),
                        wLastDesc = string.Format("{0:F0}{1}", (_totalAustralia / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT), Lang.global_txt10k)
                    });
                }
                if (_totalKorea != 0) {
                    _agentGamblingLocationList.Add(new ChartPieModel {
                        wPercent = _totalKorea / _totalSum,
                        wPointName = Lang.txtKorea,
                        wSubDesc = string.Format("{0:P0}", (_totalSum == 0) ? 0 : (_totalKorea / _totalSum)),
                        wLastDesc = string.Format("{0:F0}{1}", (_totalKorea / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT), Lang.global_txt10k)
                    });
                }
                if (_totalMacau != 0) {
                    _agentGamblingLocationList.Add(new ChartPieModel {
                        wPercent = _totalMacau / _totalSum,
                        wPointName = Lang.txtMacau,
                        wSubDesc = string.Format("{0:P0}", (_totalSum == 0) ? 0 : (_totalMacau / _totalSum)),
                        wLastDesc = string.Format("{0:F0}{1}", (_totalMacau / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT), Lang.global_txt10k)
                    });
                }
                if (_totalPhilippines != 0) {
                    _agentGamblingLocationList.Add(new ChartPieModel {
                        wPercent = _totalPhilippines / _totalSum,
                        wPointName = Lang.txtPhilippines,
                        wSubDesc = string.Format("{0:P0}", (_totalSum == 0) ? 0 : (_totalPhilippines / _totalSum)),
                        wLastDesc = string.Format("{0:F0}{1}", (_totalPhilippines / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT), Lang.global_txt10k)
                    });
                }
                if (_totalVietnam != 0) {
                    _agentGamblingLocationList.Add(new ChartPieModel {
                        wPercent = _totalVietnam / _totalSum,
                        wPointName = Lang.txtVietnam,
                        wSubDesc = string.Format("{0:P0}", (_totalSum == 0) ? 0 : (_totalVietnam / _totalSum)),
                        wLastDesc = string.Format("{0:F0}{1}", (_totalVietnam / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT), Lang.global_txt10k)
                    });
                }
            }

            UcChartPieAgentGamblingByLocationVM.PieDataList = _agentGamblingLocationList;
        }

        private void ShowGamblingFilter() {
            IsShowAgentGamblingFilter = !IsShowAgentGamblingFilter;
        }

        #endregion

    }

    public class PerformanceItem {
        public string wActiveMth { get; set; }
        public string wHeightestRollgHKD { get; set; }
        public string wAvgRollingHKD { get; set; }
        public string wCreditRollingRatio { get; set; }
        public string wActivePeriodInDays { get; set; }
        public string wWinLossRatio { get; set; }
        public string wIsHighDepositCredit { get; set; }
        public string wWinloss { get; set; }
        public string wIsSPappCredit { get; set; }
        public string wIsSeniorAc { get; set; }


    }

    public class AgentGamblingByYearMthResult {
        public string wButtonStr { get; set; }
        public string wYear { get; set; }
        public string wYearMth { get; set; }
        public string wYearMthDisplay { get; set; }
        public decimal wARollingSum { get; set; }
        public decimal wAWinLossSum { get; set; }
        public decimal wAWinLossRatio { get; set; }
        public decimal wBRollingSum { get; set; }
        public decimal wBWinLossSum { get; set; }
        public decimal wBWinLossRatio { get; set; }
        public decimal wCRollingSum { get; set; }
        public decimal wCWinLossSum { get; set; }
        public decimal wCWinLossRatio { get; set; }
        public decimal wTRollingSum { get; set; }
        public decimal wTWinLossSum { get; set; }
        public decimal wTWinLossRatio { get; set; }
        public decimal wORollingSum { get; set; }
        public decimal wOWinLossSum { get; set; }
        public decimal wOWinLossRatio { get; set; }
        public string wIsYear { get; set; }
        public string wIsShow { get; set; }
    }

}
