using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.ViewModel.UserControls;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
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
                __UcCompanyVM.PropertyChanged -= __UcCompanyVM_PropertyChanged;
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

        public RelayCommand<object> ShowAgentAchievePanel_Command { get; private set; }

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


        #endregion


        #region getters and setters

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
                    Load_AgentSummary_CompAll();
                    break;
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
                            pLocation = UcCompAllStatusVM.wLocation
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
                            pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)UcPopUpControlObject.pRecord).wCurrCode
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
                            pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)UcPopUpControlObject.pRecord).wCurrCode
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
                            pCurrCode = ((GetAgentSummary_AmountByCurrCodeResult)UcPopUpControlObject.pRecord).wCurrCode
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
                        pShowType = ((GetAgentSummary_RollingAmtResult)UcPopUpControlObject.pRecord).wCounterType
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

        private UcDataSummaryByPeriodViewModel _UcDataSummaryByPeriodVM_Rolling;

        public UcDataSummaryByPeriodViewModel UcDataSummaryByPeriodVM_Rolling {
            get {
                if (_UcDataSummaryByPeriodVM_Rolling == null) {
                    _UcDataSummaryByPeriodVM_Rolling = new UcDataSummaryByPeriodViewModel();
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
                    __UcCompanyVM.wCompNo = 0;
                    __UcCompanyVM.PropertyChanged += __UcCompanyVM_PropertyChanged;
                }
                return __UcCompanyVM;
            }
        }

        private void __UcCompanyVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wCompNo":
                case "SelectedLocation":
                    UcDataSummaryByPeriodVM_Rolling.CompNo = __UcCompanyVM.wCompNo;
                    UcDataSummaryByPeriodVM_Rolling.wCageCodeIn = __UcCompanyVM.wCageCodeIn;
                    UcDataSummaryByPeriodVM_Rolling.LocationGrp = __UcCompanyVM.SelectedLocation.wLocationGrp;
                    break;

                default:
                    break;
            }
        }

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
                UcCompAllStatusVM.wLocation = "";
                GetAgentSummary_AmountByCurrCodeRt _compAllRt = new GetAgentSummary_AmountByCurrCodeRt() {
                    pAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn,
                    pYear = UcTopDateVM.wYear,
                    pMonth = UcTopDateVM.wMonth,
                    pCardCodeIn = "",
                    pShowCommDrink = "N",
                    pLocation = UcCompAllStatusVM.SelectedLocation == null ? "" : UcCompAllStatusVM.SelectedLocation.wLocation,
                    pCompNo = UcCompAllStatusVM.SelectedCompany == null ? 0 : UcCompAllStatusVM.SelectedCompany.wCompNo,
                    pCageCodeIn = UcCompAllStatusVM.SelectedCompany == null ? "" : UcCompAllStatusVM.SelectedCompany.wCageCodeIn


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
        private async void Load_AgentRollingAmt() {
            //string _year = PeriodDateTime.ToString("yyyy");
            //string _month = PeriodDateTime.ToString("MM");
            try {
                IsBusy = true;
                GetAgentSummary_RollingAmtRp _agentRollingAmtListRp = await __repository.GetAgentSummary_RollingAmt(new GetAgentSummary_RollingAmtRt() {
                    pAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn,
                    pCompNo = __UcCompanyVM.wCompNo,
                    pLocationGrp = __UcCompanyVM.SelectedLocation.wLocationGrp,
                    pYearMth = __UcDateVM.wYearMth,
                    pPlayMethod = PlayMethod
                });

                AgentSummary_RollingAmtDataList = new ObservableCollection<GetAgentSummary_RollingAmtResult>(_agentRollingAmtListRp.wLst);

                GetAgentSummary_CreditRollRatioRp _agentSummary_CreditRollRatioRp = await __repository.GetAgentSummary_CreditRollRatioAsync(new GetAgentSummary_CreditRollRatioRt() {
                    pAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn,
                    pYear = __UcDateVM.wYear,
                    pMonth = __UcDateVM.wMonth
                });

                if (_agentSummary_CreditRollRatioRp.wLst != null)
                    wCreditRollRatio = _agentSummary_CreditRollRatioRp.wLst.FirstOrDefault().wCreditRatio ?? 0;
            } finally {
                IsBusy = false;
            }
        }

        private async void Load_AgentPerformance() {

            try {
                IsAchieveBusy = true;

                SUNCRM_GetAgentPerformanceRp _SUNCRM_GetAgentPerformanceRp = await __repository.SUNCRM_GetAgentPerformanceAsync(new GetAgentCRMDashboardByKeyRt() {
                    pAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn

                });
                if (_SUNCRM_GetAgentPerformanceRp != null) {
                    AgentPerformanceList = new ObservableCollection<SUNCRM_GetAgentPerformanceResult>(_SUNCRM_GetAgentPerformanceRp.wLst);


                    SUNCRM_GetAgentPerformance_RollingRp _SUNCRM_GetAgentPerformance_RollingRp = await __repository.SUNCRM_GetAgentPerformance_RollingAsync(new GetAgentCRMDashboardByKeyRt() {
                        pAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn,
                        pAgentTypeAP = this.AgentType
                    });

                    string _ActiveMth = "";
                    if (_SUNCRM_GetAgentPerformance_RollingRp != null) {

                        if (this.AgentType == "GAMBLE") {
                            AgentPerformance_RollingList = new ObservableCollection<SUNCRM_GetAgentPerformance_RollingResult>(_SUNCRM_GetAgentPerformance_RollingRp.wLst);

                            var RollingList = (from list in AgentPerformance_RollingList
                                               select list
                                              ).OrderBy(x => x.wRank).Take(3);



                            foreach (var item in RollingList) {
                                _ActiveMth = _ActiveMth + item.wYearMth.Substring(0, 4) + "/" +
                                    item.wYearMth.Substring(4, 2) + " (" +
                                    (item.wRollingHKD / 10000 ?? 0).ToString(ConstantString.STR_AMT_FORMAT_NoZero_TWO) +
                                    Lang.txt10kHKD + ")";

                                if (item.wRank < 3) _ActiveMth = _ActiveMth + ", ";
                            }
                        }


                        string _month = this.AgentType == "GAMBLE" ? "12" : "6";
                        string _avgrollmthtext = this.AgentType == "GAMBLE" ? Lang.txtActiveMonth : Lang.txtMonthly;
                        string _agentTypetext = this.AgentType == "GAMBLE" ? Lang.txtPlayer : Lang.wAgent;
                        this.PerformanceItem = new PerformanceItem() {
                            VisActiveMonth = this.AgentType == "GAMBLE" ? true : false,
                            wTypeTitle = Lang.txtAchievements + " (" + _agentTypetext + ")",
                            wActiveMonthTitle = Lang.txtNear + " 12 " + Lang.txtActiveMth,
                            wActiveMonth = _ActiveMth,
                            wHeightestRollgHKDTitle = Lang.txtNear + " " + _month + " " + Lang.txtMthHighestRolling,
                            wHeightestRollgHKD = AgentPerformanceList.FirstOrDefault().wHighestRollgHKD ?? 0,
                            wAvgRollingHKDTitle = Lang.txtwAvgExpAmt + " (" + _avgrollmthtext + ")",
                            wAvgRollingHKD = AgentPerformanceList.FirstOrDefault().wAvgRollingHKD ?? 0,
                            wCreditRollingRatio = AgentPerformanceList.FirstOrDefault().wCreditRollingRatio ?? 0,
                            wActivePeriodInDays = AgentPerformanceList.FirstOrDefault().wActivePeriodInDays ?? 0,
                            wWinLossRatio = AgentPerformanceList.FirstOrDefault().wWinLossRatio ?? 0,
                            wWinLossRatioLastMth = AgentPerformanceList.FirstOrDefault().wWinLossRatioLastMth ?? 0,
                            wIsHighDepositCredit = AgentPerformanceList.FirstOrDefault().wIsHighDepositCredit == 'Y' ? Lang.global_txtYes : Lang.txtStatusNo,
                            wIsSeniorAc = AgentPerformanceList.FirstOrDefault().wIsSeniorAc == 'Y' ? Lang.global_txtYes : Lang.txtStatusNo,
                            wIsSPappCredit = AgentPerformanceList.FirstOrDefault().wIsSPappCredit == 'Y' ? Lang.global_txtYes : Lang.txtStatusNo
                        };

                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgNoRecord);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            } finally {
                IsAchieveBusy = false;
            }
        }


        private void Load_UcDataSummaryByPeriodVM_Rolling() {
            UcDataSummaryByPeriodVM_Rolling.UcDateVM.wYear = __UcDateVM.wYear;
            UcDataSummaryByPeriodVM_Rolling.AgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn;
            UcDataSummaryByPeriodVM_Rolling.CompNo = __UcCompanyVM.wCompNo;
            UcDataSummaryByPeriodVM_Rolling.wCageCodeIn = __UcCompanyVM.wCageCodeIn;
            UcDataSummaryByPeriodVM_Rolling.LocationGrp = __UcCompanyVM.SelectedLocation.wLocationGrp;
            UcDataSummaryByPeriodVM_Rolling.IsShow = true;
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


        #endregion

    }

    public class PerformanceItem {


        public string wTypeTitle { get; set; }
        public bool VisActiveMonth { get; set; }
        public string wActiveMonthTitle { get; set; }
        public string wActiveMonth { get; set; }
        public string wHeightestRollgHKDTitle { get; set; }
        public decimal wHeightestRollgHKD { get; set; }
        public string wAvgRollingHKDTitle { get; set; }
        public decimal wAvgRollingHKD { get; set; }
        public decimal wCreditRollingRatio { get; set; }
        public decimal wActivePeriodInDays { get; set; }
        public decimal wWinLossRatio { get; set; }
        public decimal wWinLossRatioLastMth { get; set; }
        public string wIsHighDepositCredit { get; set; }
        public string wIsSeniorAc { get; set; }
        public string wIsSPappCredit { get; set; }




    }
}
