using GalaSoft.MvvmLight.CommandWpf;
using RollsMary.Agent.AgentService;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;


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
        }

        #region commands
        public RelayCommand<object> ShowAgentExpensePanel_Command { get; private set; }
        public RelayCommand SearchExpenseCommand { get; set; }
        #endregion commands

        #region getters and setters



        private bool __IsShowPointsStatus = false;
        public bool IsShowPointsStatus { get { return __IsShowPointsStatus; } set { Set(() => IsShowPointsStatus, ref __IsShowPointsStatus, value); } }

        private bool __IsShowAgentExpenseRecord = false;
        public bool IsShowAgentExpenseRecord { get { return __IsShowAgentExpenseRecord; } set { Set(() => IsShowAgentExpenseRecord, ref __IsShowAgentExpenseRecord, value); } }

        private bool __IsShowUpLvlExpCreditAmt = false;
        public bool IsShowUpLvlExpCreditAmt { get { return __IsShowUpLvlExpCreditAmt; } set { Set(() => IsShowUpLvlExpCreditAmt, ref __IsShowUpLvlExpCreditAmt, value); } }

        private string _btnDLAgentExpCredit = Lang.wDLAgentExpCredit;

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
        private UcCreditDescViewModel _UcCreditDescVM;

        public UcCreditDescViewModel UcCreditDescVM {
            get {
                if (_UcCreditDescVM == null) {
                    _UcCreditDescVM = new UcCreditDescViewModel();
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

        private string __FilterExpCategory;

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

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    //LoadData();
                    break;
            }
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
            IsShowPointsStatus = true;

        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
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


        private void LoadPointsStatus() {
            UcCreditDescVM.AgentCodeIn = AgentCodeIn;
            UcCreditDescVM.OnSearchData();
        }

        private void OnSearchExpenseCommand() {
            FilterExpCategory = string.Empty;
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






        #endregion

    }
}
