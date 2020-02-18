using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;
using GalaSoft.MvvmLight.CommandWpf;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.ViewModel.UserControls;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Agent.ViewModel.CRMDashboard {
    public class CRMDashboardAgentExpenseViewModel : RollsMary.Agent.ViewModel.UserControls.UcPopUpControlViewModel {

        public override void Cleanup() {
            if (_UcCreditDescVM != null) {
                _UcCreditDescVM.Cleanup();
            }
            if (_UcDateVM != null) {
                _UcDateVM.Cleanup();
            }
            if (_UcPagerVM != null) {
                _UcPagerVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CRMDashboardAgentExpenseViewModel>(TypeKey);
        }

        #region private properties

        private Service.IAgentRepository __repository;


        #endregion private properties


        public CRMDashboardAgentExpenseViewModel(Service.IAgentRepository pRepository) {
            __repository = pRepository;


            //PopPageCommand = new RelayCommand<object>((param) => Pop_Page(param));
            ShowAgentExpensePanel_Command = new RelayCommand<object>((param) => Check_Detail(param as string));
            SearchExpenseCommand = new RelayCommand(() => OnSearchExpenseCommand());
            ShowMemberIDTelNoCommand = new RelayCommand<object>((param) => OnShowMemberIDTelNoCommand(param));
        }

        #region commands
        public RelayCommand<object> ShowAgentExpensePanel_Command { get; private set; }
        public RelayCommand SearchExpenseCommand { get; set; }
        public RelayCommand<object> ShowMemberIDTelNoCommand { get; private set; }

        private ICommand _ShowAgentCardFilterCommand;

        public ICommand ShowAgentCardFilterCommand {
            get {
                if (_ShowAgentCardFilterCommand == null) {
                    _ShowAgentCardFilterCommand = new RelayCommand(() => OnShowAgentCardFilterCommand());
                }
                return _ShowAgentCardFilterCommand;
            }
        }

        private ICommand _ShowAgentExpenseFilterCommand;

        public ICommand ShowAgentExpenseFilterCommand {
            get {
                if (_ShowAgentExpenseFilterCommand == null) {
                    _ShowAgentExpenseFilterCommand = new RelayCommand(() => OnShowAgentExpenseFilterCommand());
                }
                return _ShowAgentExpenseFilterCommand;
            }
        }

        private ICommand _searchAgentCardCommand;

        public ICommand SearchAgentCardCommand {
            get {
                if (_searchAgentCardCommand == null) {
                    _searchAgentCardCommand = new RelayCommand(() => OnSearchAgentCardCommand());
                }
                return _searchAgentCardCommand;
            }
        }

        private ICommand _ShowAgentExpDtlCommand;

        public ICommand ShowAgentExpDtlCommand {
            get {
                if (_ShowAgentExpDtlCommand == null) {
                    _ShowAgentExpDtlCommand = new RelayCommand<string>((param) => OnShowAgentExpDtlCommand(param));
                }
                return _ShowAgentExpDtlCommand;
            }
        }
        #endregion commands

        #region getters and setters
        private SearchPanelV2ViewModel __spvmV2;
        public SearchPanelV2ViewModel SearchPanelV2VM {
            get {
                if (__spvmV2 == null) {
                    __spvmV2 = new SearchPanelV2ViewModel("GetAgentCardInfo_MDD");
                }
                return __spvmV2;
            }
        }

        private decimal _wEatAmt = 0;
        public decimal wEatAmt { get { return _wEatAmt; } set { Set(() => wEatAmt, ref _wEatAmt, value); } }

        private decimal _wLiveAmt = 0;
        public decimal wLiveAmt { get { return _wLiveAmt; } set { Set(() => wLiveAmt, ref _wLiveAmt, value); } }

        private decimal _wWalkAmt = 0;
        public decimal wWalkAmt { get { return _wWalkAmt; } set { Set(() => wWalkAmt, ref _wWalkAmt, value); } }

        private decimal _wShoppingAmt = 0;
        public decimal wShoppingAmt { get { return _wShoppingAmt; } set { Set(() => wShoppingAmt, ref _wShoppingAmt, value); } }

        private decimal _wFunAmt = 0;
        public decimal wFunAmt { get { return _wFunAmt; } set { Set(() => wFunAmt, ref _wFunAmt, value); } }


        private bool __IsShowAgentCardFilter = false;
        public bool IsShowAgentCardFilter { get { return __IsShowAgentCardFilter; } set { Set(() => IsShowAgentCardFilter, ref __IsShowAgentCardFilter, value); } }

        private bool __IsShowPointsStatus = false;
        public bool IsShowPointsStatus { get { return __IsShowPointsStatus; } set { Set(() => IsShowPointsStatus, ref __IsShowPointsStatus, value); } }

        private bool __IsShowAgentExpenseRecord = false;
        public bool IsShowAgentExpenseRecord { get { return __IsShowAgentExpenseRecord; } set { Set(() => IsShowAgentExpenseRecord, ref __IsShowAgentExpenseRecord, value); } }

        private bool __IsShowUpLvlExpCreditAmt = false;
        public bool IsShowUpLvlExpCreditAmt { get { return __IsShowUpLvlExpCreditAmt; } set { Set(() => IsShowUpLvlExpCreditAmt, ref __IsShowUpLvlExpCreditAmt, value); } }

        private string _btnDLAgentExpCredit = Lang.wDLAgentExpCredit;

        private bool __IsShowAgentExpenseFilter = false;
        public bool IsShowAgentExpenseFilter { get { return __IsShowAgentExpenseFilter; } set { Set(() => IsShowAgentExpenseFilter, ref __IsShowAgentExpenseFilter, value); } }


        private bool __IsAgentExpenseBusy;
        public bool IsAgentExpenseBusy {
            get { return __IsAgentExpenseBusy; }
            set { Set(() => IsAgentExpenseBusy, ref __IsAgentExpenseBusy, value); }
        }


        public string btnDLAgentExpCredit {
            get {
                return _btnDLAgentExpCredit;
            }
            set {
                if (value != _btnDLAgentExpCredit) {
                    _btnDLAgentExpCredit = value;
                    RaisePropertyChanged("btnDLAgentExpCredit");
                }
            }
        }

        private string __AgentCodeIn;
        public string AgentCodeIn { get { return __AgentCodeIn; } set { Set(() => AgentCodeIn, ref __AgentCodeIn, value); } }


        private GetAgentExpCreditResult __agentgentExpCreditData = new GetAgentExpCreditResult();
        public GetAgentExpCreditResult AgentgentExpCreditData {
            get {
                if (__agentgentExpCreditData == null)
                    __agentgentExpCreditData = new GetAgentExpCreditResult();

                return __agentgentExpCreditData;
            }
            set {
                Set(() => AgentgentExpCreditData, ref __agentgentExpCreditData, value);
            }
        }




        private bool __IsShowExpUnlimitedCredit = false;

        public bool IsShowExpUnlimitedCredit { get { return __IsShowExpUnlimitedCredit; } set { Set(() => IsShowExpUnlimitedCredit, ref __IsShowExpUnlimitedCredit, value); } }

        //積分概況
        private UcCRMCreditDescViewModel _UcCreditDescVM;

        public UcCRMCreditDescViewModel UcCreditDescVM {
            get {
                if (_UcCreditDescVM == null) {
                    _UcCreditDescVM = new UcCRMCreditDescViewModel();
                    _UcCreditDescVM.PopPageCommand = new RelayCommand<object>((param) => Pop_Page(param));
                }
                return _UcCreditDescVM;
            }
        }


        private bool __IsPointsStatusBusy;

        public bool IsPointsStatusBusy {
            get { return __IsPointsStatusBusy; }
            set { Set(() => IsPointsStatusBusy, ref __IsPointsStatusBusy, value); }
        }

        private string __FilterExpCategory = "";

        public string FilterExpCategory {
            get { return __FilterExpCategory; }
            set {
                Set(() => FilterExpCategory, ref __FilterExpCategory, value);
                RaisePropertyChanged("AgentExpenseList");
            }
        }

        private string __FilterExpTypeCode;

        public string FilterExpTypeCode {
            get { return __FilterExpTypeCode; }
            set {
                Set(() => FilterExpTypeCode, ref __FilterExpTypeCode, value);
                RaisePropertyChanged("AgentExpenseList");
            }
        }

        private ObservableCollection<GetAgentSummary_ExpTranResult> __AgentExpenseList = new ObservableCollection<GetAgentSummary_ExpTranResult>();
        public ObservableCollection<GetAgentSummary_ExpTranResult> AgentExpenseList {
            get {
                ObservableCollection<GetAgentSummary_ExpTranResult> _lst;
                _lst = new ObservableCollection<GetAgentSummary_ExpTranResult>(__AgentExpenseList.Where(e => (String.IsNullOrEmpty(FilterExpCategory) || e.wExpCategory.Equals(FilterExpCategory)) && (String.IsNullOrEmpty(FilterExpTypeCode)) || e.wExpTypeCode.Equals(FilterExpTypeCode)));
                return _lst;
            }
            private set {
                Set(() => AgentExpenseList, ref __AgentExpenseList, value);
            }
        }

        private ObservableCollection<GetAgentCardInfo_MDDResult> __agentCardInfoDataList = new ObservableCollection<GetAgentCardInfo_MDDResult>();
        public ObservableCollection<GetAgentCardInfo_MDDResult> AgentCardInfoDataList {
            get { return __agentCardInfoDataList; }
            private set {
                Set(() => AgentCardInfoDataList, ref __agentCardInfoDataList, value);
            }
        }

        private List<GetAgentSummary_ExpTran_ByExpCategoryResult> _ExpList;
        public List<GetAgentSummary_ExpTran_ByExpCategoryResult> ExpList { get { return _ExpList; } set { Set(() => ExpList, ref _ExpList, value); } }

        private List<GetAgentSummary_ExpTran_ByExpCategoryResult> _DINE_ExpList;
        public List<GetAgentSummary_ExpTran_ByExpCategoryResult> DINE_ExpList { get { return _DINE_ExpList; } set { Set(() => DINE_ExpList, ref _DINE_ExpList, value); } }

        private List<GetAgentSummary_ExpTran_ByExpCategoryResult> _STAY_ExpList;
        public List<GetAgentSummary_ExpTran_ByExpCategoryResult> STAY_ExpList { get { return _STAY_ExpList; } set { Set(() => STAY_ExpList, ref _STAY_ExpList, value); } }

        private List<GetAgentSummary_ExpTran_ByExpCategoryResult> _TRAVEL_ExpList;
        public List<GetAgentSummary_ExpTran_ByExpCategoryResult> TRAVEL_ExpList { get { return _TRAVEL_ExpList; } set { Set(() => TRAVEL_ExpList, ref _TRAVEL_ExpList, value); } }

        private List<GetAgentSummary_ExpTran_ByExpCategoryResult> _SHOPPING_ExpList;
        public List<GetAgentSummary_ExpTran_ByExpCategoryResult> SHOPPING_ExpList { get { return _SHOPPING_ExpList; } set { Set(() => SHOPPING_ExpList, ref _SHOPPING_ExpList, value); } }

        private List<GetAgentSummary_ExpTran_ByExpCategoryResult> _ENTERTAINMENT_ExpList;
        public List<GetAgentSummary_ExpTran_ByExpCategoryResult> ENTERTAINMENT_ExpList { get { return _ENTERTAINMENT_ExpList; } set { Set(() => ENTERTAINMENT_ExpList, ref _ENTERTAINMENT_ExpList, value); } }


        private UcDateViewModel _UcDateVM;
        public UcDateViewModel UcDateVM {
            get {
                if (_UcDateVM == null) {
                    _UcDateVM = new UcDateViewModel();
                    _UcDateVM.IsShowYearMth = true;
                    _UcDateVM.wYearMthText = Lang.wYearMth;
                }
                return _UcDateVM;
            }
        }

        private RollsMary.Base.ViewModel.UserControls.UcDateViewModel _UcMCardDateVM;

        public RollsMary.Base.ViewModel.UserControls.UcDateViewModel UcMCardDateVM {
            get {
                if (_UcMCardDateVM == null) {
                    _UcMCardDateVM = new UcDateViewModel();
                    _UcMCardDateVM.IsShowDate = false;
                    _UcMCardDateVM.IsShowYear = false;
                    _UcMCardDateVM.IsShowYearMth = true;
                    if (!String.IsNullOrWhiteSpace(LoginInfo.wPeriodCodeIn)) {
                        var array = LoginInfo.wPeriodCodeIn.Split('_');
                        if (array.Length > 1) {
                            _UcMCardDateVM.wYearMth = array[1];
                        }
                    } else {
                        _UcMCardDateVM.wYearMth = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATE_YEARMTH);
                    }
                }
                return _UcMCardDateVM;
            }
        }


        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PageSize = 10;
                    _UcPagerVM.UseNewStyle = true;
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    //LoadData();
                    LoadAgentExpenseData();
                    break;
            }
        }

        private UcPagerViewModel _AgentCard_UcPagerVM;

        public UcPagerViewModel AgentCard_UcPagerVM {
            get {
                if (_AgentCard_UcPagerVM == null) {
                    _AgentCard_UcPagerVM = new UcPagerViewModel();
                    _AgentCard_UcPagerVM.PageSize = 10;
                    _AgentCard_UcPagerVM.UseNewStyle = true;
                    _AgentCard_UcPagerVM.PropertyChanged += _AgentCard_UcPagerVM_PropertyChanged;
                }
                return _AgentCard_UcPagerVM;
            }
        }

        private bool __IsMemberCardBusy;

        public bool IsMemberCardBusy {
            get { return __IsMemberCardBusy; }
            set { Set(() => IsMemberCardBusy, ref __IsMemberCardBusy, value); }
        }





        private decimal __TotalAmount = 0;
        public decimal TotalAmount { get { return __TotalAmount; } set { Set(() => TotalAmount, ref __TotalAmount, value); } }
        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "UCAGENTAUTH";

        }



        //public void LoadCRMDashboardAgentIdentity(GetAgentSummaryRt pGetAgentSummaryRt) {

        //    GetAgentSummaryRt = pGetAgentSummaryRt;





        //}

        public void LoadCRMDashboardAgentExpense(string pAgentCodeIn, string pType) {
            this.AgentCodeIn = pAgentCodeIn;
            UcCreditDescVM.TypeKey = pType;
            LoadDLAgentExpCredit();
            LoadAgentExpCredit();
            LoadPointsStatus();
            LoadExpenseTotal();
            //OnSearchExpenseCommand();
            //Load_AgentCard();
            //_AgentCard_UcPagerVM.PageNum = 1;
            LoadAgentExpenseData();
            IsShowPointsStatus = true;
            LoadAgentSummary_ExpTranData(string.Empty, 5);
        }

        private async void Load_AgentCard() {

            try {
                IsMemberCardBusy = true;
                //GetAgentCardInfoListRp _agentCardInfoListRp = await __repository.GetAgentCardInfoList(new GetAgentCardInfoListRt() {
                //    pAgentCodeIn = this.AgentCodeIn,
                //    pCardCodeIn = "",
                //    //pYear = UcTopDateVM.wYear,//__ucDateVM.wYear,
                //    //pMonth = UcTopDateVM.wMonth,//__ucDateVM.wMonth
                //    pYear = UcMCardDateVM.wYear,
                //    pMonth = UcMCardDateVM.wMonth,
                //    bSort = _AgentCard_UcPagerVM.SortParam,
                //    bPageNum = _AgentCard_UcPagerVM.PageNum,
                //    bPageSize = _AgentCard_UcPagerVM.PageSize
                //});

                GetAgentCardInfo_MDDListRp _agentCardInfoListRp = await __repository.GetAgentCardInfo_MDDList(new GetAgentCardInfo_MDDRt() {
                    pAgentCodeIn = this.AgentCodeIn,
                    pXML = SearchPanelV2VM.GetSearchXML(),
                    bSort = _AgentCard_UcPagerVM.SortParam,
                    bPageNum = _AgentCard_UcPagerVM.PageNum,
                    bPageSize = _AgentCard_UcPagerVM.PageSize
                });


                //AgentCardInfoDataList = new ObservableCollection<GetAgentCardInfoResult>(_agentCardInfoListRp.wLst.Where(p => p.wStatus == 'A'));
                AgentCardInfoDataList = new ObservableCollection<GetAgentCardInfo_MDDResult>(_agentCardInfoListRp.wLst);//wStatus == 'A'已經放到sp裡面
                foreach (var info in AgentCardInfoDataList) {
                    info.IsIDNoEnabled = true;
                    info.IsTelNoEnabled = true;
                }
                _AgentCard_UcPagerVM.RecordCount = AgentCardInfoDataList.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
            } finally {
                IsMemberCardBusy = false;
            }
        }

        //會員卡翻頁
        private void _AgentCard_UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    Load_AgentCard();
                    break;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            //switch (pFunctionCd) {
            //    case ViewModelCode.CRMDASH_POPUPAGENTEXPENSE:
            //        CreatePopup(typeof(View.Popup.PopupAgentExpensesListView).Module.Name, typeof(View.Popup.PopupAgentExpensesListView).FullName, "CRMDASH_POPUPAGENTEXPENSE", pParam, true, pParam.bActionType, false);
            //        break;
            //}

            //switch (pFunctionCd) {
            //    case ViewModelCode.AGENTLST:
            //        CreatePage(typeof(AgentDtlView).Module.Name, typeof(AgentDtlView).FullName, "AGENTDTL", pParam, pParam.bActionType);
            //        break;

            //    case ViewModelCode.AGENTREMARKHISLST:
            //        CreatePage(typeof(AgentRemarkHisDtlView).Module.Name, typeof(AgentRemarkHisDtlView).FullName, "AGENTREMARKHISDTL", pParam, pParam.bActionType);
            //        break;
            //    case ViewModelCode.UCPHOTOENLARGE:
            //        if (pActionType == "DELETE") {
            //            DeleteAgentDoc(pParam.bData);
            //        } else if (pActionType == "EXPORT")
            //            DownLoadAgentDoc(pParam.bData);
            //        break;

            //    case ViewModelCode.POPUPUPLOADFILE:
            //        if (pActionType == "DELETE") {
            //            DeleteAgentDoc(pParam.bData);
            //        } else if (pActionType == "EXPORT") {
            //            DownLoadAgentDoc(pParam.bData);
            //        } else {
            //            CreatePopup("RollsMary.Base.dll", "RollsMary.Base.View.Popup.PopupUploadFileView", ViewModelCode.POPUPUPLOADFILE, pParam, true, pParam.bActionType, true, false);
            //        }
            //        break;
            //}

            switch (pFunctionCd) {

                case "MEMBERCARD":
                    if (pActionType == "SHOWMEMBERIDNO") {
                        var selectedRecord = (GetAgentCardInfo_MDDResult)pParam.bData;
                        selectedRecord.wShowIDNo = selectedRecord.wIdNo;
                        selectedRecord.IsIDNoEnabled = false;
                    } else if (pActionType == "SHOWMEMBERTELNO") {
                        var selectedRecord = (GetAgentCardInfo_MDDResult)pParam.bData;
                        selectedRecord.wShowTelNo = selectedRecord.wTelNo;
                        selectedRecord.IsTelNoEnabled = false;
                    }
                    break;
            }
        }


        public override void Pop_Page(object pValue) {
            base.Pop_Page(pValue);

            switch (UcPopUpControlObject.pPage) {
                case "PopupDLAgentExpCredit":
                    LoadDLAgentExpCreditPopup();
                    break;
                case "PopBFDrink":
                    #region "PopBFDrink"
                    string[] ValueStr = UcPopUpControlObject.pValue.Split('_');

                    // 0 = @pPointType, 1 = @pItemGrp, 2 = @pExpGroup, 3 = @pDrinkGrp, 4 = @pCurrCode, 5 = @pLocationGrp
                    string _PointType = ValueStr[0];
                    if (_PointType == "TELEBET") { _PointType = "TELEBET_POINT"; } else if (_PointType == "MTHINT") { _PointType = "MTHINT_POINT"; }
                    string _ItemGrp = ValueStr[1];
                    string _ExpGroup = ValueStr[2];
                    int _DrinkGrp = Convert.ToInt32(ValueStr[3]);
                    string _CurrCode = ValueStr[4];
                    string _LocationGrp = ValueStr[5]; //菲律賓特殊處理 傳過去philip 獲取的是philip01和philip02

                    GetExpenseDtl_BFRp _GetExpenseDtl_BFRp = __repository.GetExpenseDtl_BF(
                            new GetExpenseDtl_BFRt() {
                                pYearMth = UcCreditDescVM.UcDateVM.wYearMth,
                                pAgentCodeIn = AgentCodeIn,
                                pPointType = _PointType,
                                pItemGrp = _ItemGrp,
                                pExpGroup = _ExpGroup,
                                pDrinkGrp = _DrinkGrp,
                                pCurrCode = _CurrCode,
                                pLocationGrp = _LocationGrp
                            }
                        );
                    //Check is 前累積分
                    bool _isBFDrink = _PointType == "NORMAL" && _ItemGrp == "DRINK" && _ExpGroup == "" ? true : false;

                    if (_GetExpenseDtl_BFRp.msg == "OK") {

                        if (_GetExpenseDtl_BFRp.wLst.Count() > 0 || _isBFDrink) {

                            this.UcPopUpControlObject.pObject = _GetExpenseDtl_BFRp;
                            PopUp_page(UcPopUpControlObject);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _GetExpenseDtl_BFRp.msg);
                    }

                    #endregion "PopBFDrink"
                    break;
                case "PopEXPDrink":
                    #region "PopEXPDrink"
                    string[] EXPValueStr = UcPopUpControlObject.pValue.Split('_');

                    // 0 = @pExpGroup, 1 = @pDrinkGrp, 2 = @pCurrCode, 3 = @pLocationGrp

                    string _ExpGroup_EXP = EXPValueStr[0];
                    int _DrinkGrp_EXP = Convert.ToInt32(EXPValueStr[1]);
                    string _CurrCode_EXP = EXPValueStr[2];
                    string _LocationGrp_EXP = EXPValueStr[3]; //菲律賓特殊處理 傳過去philip 獲取的是philip01和philip02

                    GetExpenseDtl_EXPRp _GetExpenseDtl_EXPRp = __repository.GetExpenseDtl_EXP(
                            new GetExpenseDtl_EXPRt() {
                                pYearMth = UcCreditDescVM.UcDateVM.wYearMth,
                                pAgentCodeIn = AgentCodeIn,
                                pExpGroup = _ExpGroup_EXP,
                                pDrinkGrp = _DrinkGrp_EXP,
                                pCurrCode = _CurrCode_EXP,
                                pLocationGrp = _LocationGrp_EXP
                            }
                        );

                    if (_GetExpenseDtl_EXPRp.msg == "OK") {
                        if (_GetExpenseDtl_EXPRp.wLst.Count() > 0) {

                            this.UcPopUpControlObject.pObject = _GetExpenseDtl_EXPRp;
                            PopUp_page(UcPopUpControlObject);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _GetExpenseDtl_EXPRp.msg);
                    }

                    #endregion "PopEXPDrink"
                    break;
                case "PopCurrMTHDrink":
                    #region "PopCurrMTHDrink"
                    string[] CurrMTHValueStr = UcPopUpControlObject.pValue.Split('_');

                    // 0 = @pIsTelbRolling, 1 = @pDrinkGrp, 2 = @pCurrCode, 3 = @pLocationGrp

                    string _IsTelbRolling_CurrMTH = CurrMTHValueStr[0];
                    int _DrinkGrp_CurrMTH = Convert.ToInt32(CurrMTHValueStr[1]);
                    string _CurrCode_CurrMTH = CurrMTHValueStr[2];
                    string _LocationGrp_CurrMTH = CurrMTHValueStr[3]; //菲律賓特殊處理 傳過去philip 獲取的是philip01和philip02

                    GetExpenseDtl_CurrMTHRp GetExpenseDtl_CurrMTHRp = __repository.GetExpenseDtl_CurrMTH(
                            new GetExpenseDtl_CurrMTHRt() {
                                pYearMth = UcCreditDescVM.UcDateVM.wYearMth,
                                pAgentCodeIn = AgentCodeIn,
                                pIsTelbRolling = _IsTelbRolling_CurrMTH,
                                pDrinkGrp = _DrinkGrp_CurrMTH,
                                pCurrCode = _CurrCode_CurrMTH,
                                pLocationGrp = _LocationGrp_CurrMTH
                            }
                        );

                    if (GetExpenseDtl_CurrMTHRp.msg == "OK") {
                        if (GetExpenseDtl_CurrMTHRp.wLst.Count() > 0) {
                            string _title = Lang.txtDetailInfo;
                            this.UcPopUpControlObject.pObject = GetExpenseDtl_CurrMTHRp;
                            PopUp_page(UcPopUpControlObject);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + GetExpenseDtl_CurrMTHRp.msg);
                    }
                    #endregion "PopCurrMTHDrink"
                    break;
                case "PopGetExpTranByAgentCage_Int":

                    //this.UcPopUpControlObject.pObject = SearchPanelV2VM.FilterControl.Where(i => i.wFieldName == "wYearMth").Select(i => i.SPV2CtlVM.UcDateVM.wYearMth).FirstOrDefault() ?? "";
                    //PopUp_page(UcPopUpControlObject);

                    string yearMonth = SearchPanelV2VM.FilterControl.Where(i => i.wFieldName == "wYearMth").Select(i => i.SPV2CtlVM.UcDateVM.wYearMth).FirstOrDefault() ?? "";
                    GetExpTranSummaryByAgentCageRp _rp1 =
                        __repository.GetExpTranSummaryByAgentCage(new GetExpTranSummaryByAgentCageRt() {
                            pAgentCodeIn = ((GetAgentCardInfo_MDDResult)UcPopUpControlObject.pRecord).wAgentCodeIn,
                            pCardCodeIn = ((GetAgentCardInfo_MDDResult)UcPopUpControlObject.pRecord).wCardCodeIn,
                            pExpGroup = "UO",
                            pExpType = "I",
                            pLineGrp = LoginInfo.wLineGrp,
                            pYearMth = yearMonth,
                            pLocationGrp = "",
                            pExcludePrePayCard = "",
                            pCageCodeIn = ""
                        });

                    if (_rp1.msg == "OK") {
                        if (_rp1.wRecordCount > 0) {
                            PopUp_page(new UcPopUpControlObject() {
                                pPage = UcPopUpControlObject.pPage,
                                pValue = UcPopUpControlObject.pValue,
                                pRecord = UcPopUpControlObject.pRecord,
                                pObject = new PopupAgentSummaryListModel() {
                                    pDataSet = new List<object>(_rp1.wLst),
                                    pTitle = Lang.txtDetailInfo,
                                    pAgentCodeIn = ((GetAgentCardInfo_MDDResult)UcPopUpControlObject.pRecord).wAgentCodeIn,
                                    pCardCodeIn = ((GetAgentCardInfo_MDDResult)UcPopUpControlObject.pRecord).wCardCodeIn,
                                    pExpGroup = "UO",
                                    pExpType = "I",
                                    pYearMth = yearMonth,
                                    pPage = UcPopUpControlObject.pPage
                                }
                            });
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp1.msg);
                    }

                    break;
                case "PopGetExpTranByAgentCage_Ext":

                    //this.UcPopUpControlObject.pObject = SearchPanelV2VM.FilterControl.Where(i => i.wFieldName == "wYearMth").Select(i => i.SPV2CtlVM.UcDateVM.wYearMth).FirstOrDefault() ?? "";
                    //PopUp_page(UcPopUpControlObject);

                    string yearMonth2 = SearchPanelV2VM.FilterControl.Where(i => i.wFieldName == "wYearMth").Select(i => i.SPV2CtlVM.UcDateVM.wYearMth).FirstOrDefault() ?? "";
                    GetExpTranSummaryByAgentCageRp _rp2 =
                        __repository.GetExpTranSummaryByAgentCage(new GetExpTranSummaryByAgentCageRt() {
                            pAgentCodeIn = ((GetAgentCardInfo_MDDResult)UcPopUpControlObject.pRecord).wAgentCodeIn,
                            pCardCodeIn = ((GetAgentCardInfo_MDDResult)UcPopUpControlObject.pRecord).wCardCodeIn,
                            pExpGroup = "UO",
                            pExpType = "E",
                            pLineGrp = LoginInfo.wLineGrp,
                            pYearMth = yearMonth2,
                            pLocationGrp = "",
                            pExcludePrePayCard = "",
                            pCageCodeIn = ""
                        });

                    if (_rp2.msg == "OK") {
                        if (_rp2.wRecordCount > 0) {
                            PopUp_page(new UcPopUpControlObject() {
                                pPage = UcPopUpControlObject.pPage,
                                pValue = UcPopUpControlObject.pValue,
                                pRecord = UcPopUpControlObject.pRecord,
                                pObject = new PopupAgentSummaryListModel() {
                                    pDataSet = new List<object>(_rp2.wLst),
                                    pTitle = Lang.txtDetailInfo,
                                    pAgentCodeIn = ((GetAgentCardInfo_MDDResult)UcPopUpControlObject.pRecord).wAgentCodeIn,
                                    pCardCodeIn = ((GetAgentCardInfo_MDDResult)UcPopUpControlObject.pRecord).wCardCodeIn,
                                    pExpGroup = "UO",
                                    pExpType = "E",
                                    pYearMth = yearMonth2,
                                    pPage = UcPopUpControlObject.pPage
                                }
                            });
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp2.msg);
                    }

                    break;
            }

            //PopUp_page(UcPopUpControlObject);
        }

        public async void LoadDLAgentExpCreditPopup() {
            GetDLAgentExpCreditRp _dlAgentExpCreditRp = await __repository.GetDLAgentExpCredit(new GetDLAgentExpCreditRt() { pAgentCodeIn = __AgentCodeIn });
            if (_dlAgentExpCreditRp.msg == "OK") {
                if (_dlAgentExpCreditRp.wLst.Count() > 0) {
                    this.UcPopUpControlObject.pObject = _dlAgentExpCreditRp;
                    PopUp_page(UcPopUpControlObject);
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _dlAgentExpCreditRp.msg);
            }
        }

        #endregion public functions

        #region private functions


        private void Check_Detail(string DetailTitle) {


            switch (DetailTitle) {



                case "SHOWAGENTPOINTSTATUS":
                    IsShowPointsStatus = true;
                    if (IsShowPointsStatus) {
                        //Load_AgentRemark();

                    }

                    break;

                case "SHOWAGENTEXPENSERECORD":
                    IsShowAgentExpenseRecord = true;
                    if (IsShowAgentExpenseRecord) {
                        LoadAgentExpenseData();
                        _UcPagerVM.PageNum = 1;
                    }
                    break;



            }

            ResetShowDetail(DetailTitle);
        }

        private void ResetShowDetail(string DetailTitle) {
            IsShowPointsStatus = DetailTitle == "SHOWAGENTPOINTSTATUS" ? IsShowPointsStatus : false;
            IsShowAgentExpenseRecord = DetailTitle == "SHOWAGENTEXPENSERECORD" ? IsShowAgentExpenseRecord : false;



        }

        private async void LoadDLAgentExpCredit() {
            GetDLAgentExpCreditRt _rt = new AgentService.GetDLAgentExpCreditRt() {
                pAgentCodeIn = AgentCodeIn
            };
            GetDLAgentExpCreditRp _u = await __repository.GetDLAgentExpCredit(_rt);
            if (_u.msg == "OK") {
                btnDLAgentExpCredit = Lang.wDLAgentExpCredit + "(" + _u.wLst.Count() + ")";
            }
        }

        private async void LoadAgentExpCredit() {
            GetAgentExpCreditRt _rt = new GetAgentExpCreditRt() {
                pUpLvlAgentCodeIn = "",
                pAgentCodeIn = AgentCodeIn
            };
            GetAgentExpCreditRp _u = await __repository.GetAgentExpCredit(_rt);
            if (_u.msg == "OK") {
                if (_u.wRecordCount == 1) {
                    AgentgentExpCreditData = _u.wLst.FirstOrDefault();
                    if (AgentgentExpCreditData.wExpCreditAmt == -999) {
                        IsShowExpUnlimitedCredit = true;
                        IsShowUpLvlExpCreditAmt = false;
                    } else {
                        IsShowExpUnlimitedCredit = false;
                        IsShowUpLvlExpCreditAmt = true;
                    }
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }

        }

        private void OnShowAgentCardFilterCommand() {

            IsShowAgentCardFilter = !IsShowAgentCardFilter;
        }
        private void OnShowAgentExpenseFilterCommand() {

            IsShowAgentExpenseFilter = !IsShowAgentExpenseFilter;
        }

        private void OnSearchAgentCardCommand() {
            Load_AgentCard();
        }

        private void LoadPointsStatus() {
            UcCreditDescVM.AgentCodeIn = AgentCodeIn;
            UcCreditDescVM.OnSearchData();
        }


        private async void LoadExpenseTotal() {
            try {


                GetExpenseTotalAmountRp _Rp = await __repository.GetExpenseTotalAmount(new GetByAgentCodeIn() {
                    pAgentCodeIn = AgentCodeIn

                });
                if (_Rp.msg == "OK") {

                    List<GetExpenseTotalAmountResult> GetExpenseTotalAmountResultList = new List<AgentService.GetExpenseTotalAmountResult>();

                    GetExpenseTotalAmountResultList = _Rp.wLst.ToList();

                    wEatAmt = GetExpenseTotalAmountResultList.Where(x => x.wExpCategory.Equals("DINE")).Select(x => x.wTotalAmount).FirstOrDefault() ?? 0;
                    wLiveAmt = GetExpenseTotalAmountResultList.Where(x => x.wExpCategory.Equals("STAY")).Select(x => x.wTotalAmount).FirstOrDefault() ?? 0;
                    wWalkAmt = GetExpenseTotalAmountResultList.Where(x => x.wExpCategory.Equals("TRAVEL")).Select(x => x.wTotalAmount).FirstOrDefault() ?? 0;
                    wShoppingAmt = GetExpenseTotalAmountResultList.Where(x => x.wExpCategory.Equals("SHOPPING")).Select(x => x.wTotalAmount).FirstOrDefault() ?? 0;
                    wFunAmt = GetExpenseTotalAmountResultList.Where(x => x.wExpCategory.Equals("ENTERTAINMENT")).Select(x => x.wTotalAmount).FirstOrDefault() ?? 0;



                } else {

                    ShowMessage(DialogType.Error, Lang.global_msgNoRecord + "\n" + _Rp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }

        }

        private void OnSearchExpenseCommand() {
            // FilterExpCategory = string.Empty;
            FilterExpTypeCode = string.Empty;
            _UcPagerVM.PageNum = 1;
            LoadAgentExpenseData();
        }

        private async void LoadAgentExpenseData() {
            try {
                //IsAgentExpenseBusy = true;

                GetAgentSummary_ExpTranRp _Rp = await __repository.GetAgentSummary_ExpTranAsync(new GetAgentSummary_ExpTranRt() {
                    pAgentCodeIn = AgentCodeIn,
                    pYearMth = UcDateVM.wYearMth,
                    pExpCategory = FilterExpCategory,
                    pExpTypeCode = FilterExpTypeCode,
                    pLineGrp = LoginInfo.wLineGrp,
                    bPageNum = UcPagerVM.PageNum,
                    bPageSize = UcPagerVM.PageSize

                });
                if (_Rp.msg == "OK") {
                    //AgentExpenseList = new ObservableCollection<GetAgentSummary_ExpTranResult>();
                    //List<GetAgentSummary_ExpTranResult> _lst = new List<GetAgentSummary_ExpTranResult>(_Rp.wLst);
                    AgentExpenseList = new ObservableCollection<GetAgentSummary_ExpTranResult>(_Rp.wLst);
                    TotalAmount = AgentExpenseList.Count > 0 ? AgentExpenseList.FirstOrDefault().wTotalAmount ?? 0 : 0;
                    UcPagerVM.RecordCount = AgentExpenseList.Count > 0 ? AgentExpenseList.FirstOrDefault().wRecordCount ?? 0 : 0;
                } else {
                    AgentExpenseList = new ObservableCollection<GetAgentSummary_ExpTranResult>();
                    ShowMessage(DialogType.Error, Lang.global_msgNoRecord + "\n" + _Rp.msg);
                }
            } finally {
                // IsAgentExpenseBusy = false;
            }
        }

        private async void LoadAgentSummary_ExpTranData(string ExpCategory, int? topNum) {
            try {
                //IsAgentExpenseBusy = true;
                ExpList = new List<GetAgentSummary_ExpTran_ByExpCategoryResult>();
                GetAgentSummary_ExpTran_ByExpCategoryRp _Rp = await __repository.GetAgentSummary_ExpTran_ByExpCategoryAsync(new GetAgentSummary_ExpTran_ByExpCategoryRt() {
                    pAgentCodeIn = AgentCodeIn,
                    pExpCategory = ExpCategory,
                    pLineGrp = LoginInfo.wLineGrp,
                    pTopNum = topNum
                });

                if (_Rp.msg == "OK") {
                    if (topNum > 0) {
                        DINE_ExpList = _Rp.wLst.Where(r => r.wExpCategory == "DINE").ToList();
                        STAY_ExpList = _Rp.wLst.Where(r => r.wExpCategory == "STAY").ToList();
                        TRAVEL_ExpList = _Rp.wLst.Where(r => r.wExpCategory == "TRAVEL").ToList();
                        SHOPPING_ExpList = _Rp.wLst.Where(r => r.wExpCategory == "SHOPPING").ToList();
                        ENTERTAINMENT_ExpList = _Rp.wLst.Where(r => r.wExpCategory == "ENTERTAINMENT").ToList();
                    } else {
                        ExpList = _Rp.wLst.ToList();

                        CreatePopup_List(new Base.Model.PopupListModel() {
                            pView = GetBindingGridView(ExpCategory),
                            pDataSet = new List<object>(ExpList),
                            pTitle = Lang.txtDetailInfo
                        });

                    }

                } else {

                    if (topNum > 0) {
                        if (DINE_ExpList != null) {
                            DINE_ExpList.Clear();
                        }
                        if (STAY_ExpList != null) {
                            STAY_ExpList.Clear();
                        }
                        if (TRAVEL_ExpList != null) {
                            TRAVEL_ExpList.Clear();
                        }
                        if (SHOPPING_ExpList != null) {
                            SHOPPING_ExpList.Clear();
                        }
                        if (ENTERTAINMENT_ExpList != null) {
                            ENTERTAINMENT_ExpList.Clear();
                        }
                    } else {
                        if (ExpList != null) {
                            ExpList.Clear();
                        }
                    }

                    ShowMessage(DialogType.Error, Lang.global_msgNoRecord + "\n" + _Rp.msg);
                }
            } finally {
                // IsAgentExpenseBusy = false;
            }
        }

        private void OnShowAgentExpDtlCommand(string param) {
            LoadAgentSummary_ExpTranData(param, null);
        }

        private void OnShowMemberIDTelNoCommand(object pValue) {
            string _pShowField = (pValue as object[])[0].ToString();
            string _pValue = (pValue as object[]).Count() > 1 ? (pValue as object[])[1].ToString() : "";
            object _pRecord = (pValue as object[]).Count() > 2 ? (pValue as object[])[2] : null;
            GetAgentCardInfo_MDDResult GetAgentCardInfo_MDDResult = new GetAgentCardInfo_MDDResult();

            switch (_pShowField) {
                case "ShowMemberIDNo":
                    SearchStr = "會員卡 - 證件號碼";
                    GetAgentCardInfo_MDDResult = _pRecord as GetAgentCardInfo_MDDResult;
                    Check_ActionCodeProcess("SHOWMEMBERIDNO", new ModelBase { bFunctionCd = ViewModelCode.AGENT_SUMMARY, bData = GetAgentCardInfo_MDDResult, bType = "ShowMemberIDNo" }, "MEMBERCARD", null);
                    SearchStr = "";
                    break;

                case "ShowMemberTelNo":
                    SearchStr = "會員卡 - 電話號碼";
                    GetAgentCardInfo_MDDResult = _pRecord as GetAgentCardInfo_MDDResult;
                    Check_ActionCodeProcess("SHOWMEMBERTELNO", new ModelBase { bFunctionCd = ViewModelCode.AGENT_SUMMARY, bData = GetAgentCardInfo_MDDResult, bType = "ShowMemberTelNo" }, "MEMBERCARD", null);
                    SearchStr = "";
                    break;
            }

        }


        private GridView GetBindingGridView(string type) {
            GridView _GridView = new GridView();
            GridViewColumn _Col_wNum = new GridViewColumn { Header = Lang.txtPosition, DisplayMemberBinding = new Binding("wNum") };
            _GridView.Columns.Add(_Col_wNum);

            switch (type) {
                case "DINE":
                case "SHOPPING":
                case "ENTERTAINMENT":
                    GridViewColumn _Col_wShopName = new GridViewColumn { Header = Lang.wShopName, DisplayMemberBinding = new Binding("wShopName") };
                    _GridView.Columns.Add(_Col_wShopName);
                    break;
                case "STAY":
                    GridViewColumn _Col_wCompCName = new GridViewColumn { Header = Lang.global_txtComp, DisplayMemberBinding = new Binding("wCompCName") };
                    _GridView.Columns.Add(_Col_wCompCName);

                    GridViewColumn _Col_wRom = new GridViewColumn { Header = Lang.wRoomNo, DisplayMemberBinding = new Binding("wRoomNo") };
                    _GridView.Columns.Add(_Col_wRom);

                    GridViewColumn _Col_wExpTypeCode = new GridViewColumn { Header = Lang.wExpTypeCode, DisplayMemberBinding = new Binding("wExpTypeCode") };
                    _GridView.Columns.Add(_Col_wExpTypeCode);

                    break;
                case "TRAVEL":
                    GridViewColumn _Col_wDepartureAirport = new GridViewColumn { Header = Lang.wDepartureAirport, DisplayMemberBinding = new Binding("wDepartureAirport") };
                    _GridView.Columns.Add(_Col_wDepartureAirport);

                    GridViewColumn _Col_wArrivalAirport = new GridViewColumn { Header = Lang.wArrivalAirport, DisplayMemberBinding = new Binding("wArrivalAirport") };
                    _GridView.Columns.Add(_Col_wArrivalAirport);
                    break;
                default:
                    break;
            }

            GridViewColumn _Col_wTtlCount = new GridViewColumn { Header = Lang.global_txtTotalCount, DisplayMemberBinding = new Binding("wTotalCount") };
            _GridView.Columns.Add(_Col_wTtlCount);

            GridViewColumn _Col_wTtlAmount = new GridViewColumn { Header = Lang.global_txtTotalExpAmount, DisplayMemberBinding = new Binding("wTotalAmount") };
            _GridView.Columns.Add(_Col_wTtlAmount);

            return _GridView;
        }



        #endregion

    }


}
