using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.CreditControl.CreditControlService;
using RollsMary.CreditControl.Model;
using RollsMary.CreditControl.Service;
using RollsMary.CreditControl.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.CreditControl.ViewModel {
    public class CreditControlLstV3ViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CreditControlLstV3ViewModel>(TypeKey);
        }

        #region Global Properties
        private Service.ICreditControlRepository __iRepository;
        private CreditControlRepository __repository = new CreditControlRepository();
        private Amount10kConvertor __converter_10K = new Amount10kConvertor();

        #endregion

        #region Constructor
        public CreditControlLstV3ViewModel(Service.ICreditControlRepository pRepository) {
            __iRepository = pRepository;
        }

        #endregion

        #region Getters and Setters
        private UcAgentViewModel __UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__UcAgentVM == null) {
                    __UcAgentVM = new UcAgentViewModel(this.FunctionCd);
                    __UcAgentVM.PropertyChanged += _UcAgentVM_PropertyChanged;
                }
                return __UcAgentVM;
            }
        }

        private UserControls.Agent_V3ViewModel _AllDataAgentVM;
        public UserControls.Agent_V3ViewModel AllDataAgentVM {
            get {
                if (_AllDataAgentVM == null) {
                    _AllDataAgentVM = new UserControls.Agent_V3ViewModel();
                    _AllDataAgentVM.AgentChange += CallCreditControlV2;
                }
                return _AllDataAgentVM;
            }
        }

        private UserControls.FilterDayViewModel _FilterDayVM;
        public UserControls.FilterDayViewModel FilterDayVM {
            get {
                if (_FilterDayVM == null) {
                    _FilterDayVM = new UserControls.FilterDayViewModel();
                    _FilterDayVM.FilterItemChange += ReloadFilterList;
                }
                return _FilterDayVM;
            }
        }

        private UserControls.FilterAmountViewModel _FilterAmountVM;
        public UserControls.FilterAmountViewModel FilterAmountVM {
            get {
                if (_FilterAmountVM == null) {
                    _FilterAmountVM = new UserControls.FilterAmountViewModel();
                    _FilterAmountVM.FilterItemChange += ReloadFilterList;
                }
                return _FilterAmountVM;
            }
        }

        private UserControls.FilterCategoryViewModel _FilterCategoryVM;
        public UserControls.FilterCategoryViewModel FilterCategoryVM {
            get {
                if (_FilterCategoryVM == null) {
                    _FilterCategoryVM = new UserControls.FilterCategoryViewModel();
                    _FilterCategoryVM.FilterItemChange += ReloadFilterList;
                }
                return _FilterCategoryVM;
            }
        }

        private UserControls.FilterLabelViewModel _FilterLabelVM;
        public UserControls.FilterLabelViewModel FilterLabelVM {
            get {
                if (_FilterLabelVM == null) {
                    _FilterLabelVM = new UserControls.FilterLabelViewModel();
                    _FilterLabelVM.FilterItemChange += ReloadFilterList;
                }
                return _FilterLabelVM;
            }
        }

        private CreditControlDtlViewModel __UcCreditControlDtlVM;
        public CreditControlDtlViewModel UcCreditControlDtlVM {
            get {
                if (__UcCreditControlDtlVM == null) {
                    __UcCreditControlDtlVM = new CreditControlDtlViewModel();
                    //__UcCreditControlDtlVM.PropertyChanged += CallCreditControlV2;
                }
                return __UcCreditControlDtlVM;
            }
        }
        private string _SelectedFilterStr = "";
        public string SelectedFilterStr { get { return _SelectedFilterStr; } set { Set(() => SelectedFilterStr, ref _SelectedFilterStr, value); } }

        private string _LastLoadDataTimeStr = "";
        public string LastLoadDataTimeStr { get { return _LastLoadDataTimeStr; } set { Set(() => LastLoadDataTimeStr, ref _LastLoadDataTimeStr, value); } }

        private string _AgentCodeIn = "";
        public string AgentCodeIn { get { return _AgentCodeIn; } set { Set(() => AgentCodeIn, ref _AgentCodeIn, value); } }

        private int _FilterGrp_Day = 0;
        public int FilterGrp_Day { get { return _FilterGrp_Day; } set { Set(() => FilterGrp_Day, ref _FilterGrp_Day, value); } }

        private int _FilterGrp_Amount = 0;
        public int FilterGrp_Amount { get { return _FilterGrp_Amount; } set { Set(() => FilterGrp_Amount, ref _FilterGrp_Amount, value); } }

        private int _FilterGrp_Category = 0;
        public int FilterGrp_Category { get { return _FilterGrp_Category; } set { Set(() => FilterGrp_Category, ref _FilterGrp_Category, value); } }

        private ObservableCollection<GetCreditControlCreditSumResult> _GetCreditControlCreditSumLst;
        public ObservableCollection<GetCreditControlCreditSumResult> GetCreditControlCreditSumLst { get { return _GetCreditControlCreditSumLst; } set { Set(() => GetCreditControlCreditSumLst, ref _GetCreditControlCreditSumLst, value); } }

        private GetCreditControlCreditSumResult _HeaderData;
        public GetCreditControlCreditSumResult HeaderData { get { return _HeaderData; } set { Set(() => HeaderData, ref _HeaderData, value); } }

        private ObservableCollection<GetCreditControlFilterSetResult> _FilterDataLst;
        public ObservableCollection<GetCreditControlFilterSetResult> FilterDataLst { get { return _FilterDataLst; } set { Set(() => FilterDataLst, ref _FilterDataLst, value); } }

        private ObservableCollection<GetCreditControlAgentListByFilterSetResult> _AgentDataLst;
        public ObservableCollection<GetCreditControlAgentListByFilterSetResult> AgentDataLst { get { return _AgentDataLst; } set { Set(() => AgentDataLst, ref _AgentDataLst, value); } }

        private GetCreditControlAgentListByFilterSetResult _AgentData;
        public GetCreditControlAgentListByFilterSetResult AgentData { get { return _AgentData; } set { Set(() => AgentData, ref _AgentData, value); } }

        private ObservableCollection<FilterDayModel> _FilterDayList;
        public ObservableCollection<FilterDayModel> FilterDayList { get { return _FilterDayList; } set { Set(() => FilterDayList, ref _FilterDayList, value); } }

        private Visibility _VisVersionTwo = Visibility.Collapsed;
        public Visibility VisVersionTwo { get { return _VisVersionTwo; } set { Set(() => VisVersionTwo, ref _VisVersionTwo, value); } }

        private Visibility _VisDataList = Visibility.Visible;
        public Visibility VisDataList { get { return _VisDataList; } set { Set(() => VisDataList, ref _VisDataList, value); } }

        private Visibility _VisSelectedFilter = Visibility.Collapsed;
        public Visibility VisSelectedFilter { get { return _VisSelectedFilter; } set { Set(() => VisSelectedFilter, ref _VisSelectedFilter, value); } }

        private ICommand _BackCommand;
        public ICommand BackCommand {
            get {
                if (_BackCommand == null) {
                    _BackCommand = new RelayCommand(OnBackCommand);
                }
                return _BackCommand;
            }
        }

        private char _IsShowSubsidiary = 'N';
        public char IsShowSubsidiary {
            get { return _IsShowSubsidiary; }
            set {
                Set(() => IsShowSubsidiary, ref _IsShowSubsidiary, value);
            }
        }

        private GetCreditControlContact_ByAgentCodeInResult __ContactResult;
        public GetCreditControlContact_ByAgentCodeInResult ContactResult {
            get { return __ContactResult; }
            set { Set(() => ContactResult, ref __ContactResult, value); }
        }
        #endregion

        #region Commmand
        public override bool Before_SearchCommand() {
            __PageAgentCodeIn = UcAgentVM.wAgentCodeIn;
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            LoadData();
            base.Run_SearchCommand();
        }

        public override bool Before_SaveCommand() {
            if (UcCreditControlDtlVM.LabelItemSource.Where(q => q.IsSelected == true && (q.Key == "FAILSOLUTION" || q.Key == "SOLUTION")).Count() > 1) {
                ShowMessage(DialogType.Error, Lang.txt_msgSelectError);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            if (UcCreditControlDtlVM.CreditControlAgent != null)
                SaveContact();
            base.Run_SaveCommand();
        }
        #endregion

        #region Public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CREDITCONTROLLSTV3;
            ModuleTitle = Lang.typeCREDITCONTROLLSTV3_Core;

            base.TitleName = Lang.typeCREDITCONTROLLSTV3_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            //Get header data
            GetCreditControlCreditSumRp _rp = __repository.GetCreditControlCreditSum(new GetCreditControlCreditSumRt() { pAgentCodeIn = "", pLineGrp = LoginInfo.wLineGrp });
            GetCreditControlCreditSumLst = new ObservableCollection<GetCreditControlCreditSumResult>(_rp.wLst);

            if (_rp.wRecordCount > 0) {
                HeaderData = GetCreditControlCreditSumLst.FirstOrDefault();
            }

            //Get filter List
            GetCreditControlFilterSetRp _u = __repository.GetCreditControlFilterSet(new GetCreditControlFilterSetRt() { pVersionNumber = 3 });
            FilterDataLst = new ObservableCollection<GetCreditControlFilterSetResult>(_u.wLst);

            if (_u.wRecordCount > 0) {
                ObservableCollection<FilterDayModel> _filterDayList = new ObservableCollection<FilterDayModel>();
                ObservableCollection<FilterAmountModel> _filterAmountList = new ObservableCollection<FilterAmountModel>();
                ObservableCollection<FilterCategoryModel> _filterCategoryList = new ObservableCollection<FilterCategoryModel>();
                ObservableCollection<FilterLabelModel> _filterLabelList = new ObservableCollection<FilterLabelModel>();
                //Filter "DAY"
                foreach (var item in _u.wLst.Where(w => w.wFilterType == "DAY").OrderBy(o => o.wFilterGrp)) {
                    _filterDayList.Add(new FilterDayModel {
                        wFilterGrp = item.wFilterGrp,
                        wTitle = item.wDesc,
                        wPercentage = 0,
                        wRecordCnt = 0,
                        wTotIOUAmountHKD = 0
                    });
                }
                FilterDayVM.FilterDayListFull = _filterDayList;
                FilterDayVM.FilterItem = _filterDayList.Where(w => w.wFilterGrp == 1).FirstOrDefault() ?? null;

                //Filter "AMOUNT"
                foreach (var item in _u.wLst.Where(w => w.wFilterType == "AMOUNT").OrderBy(o => o.wFilterGrp)) {
                    _filterAmountList.Add(new FilterAmountModel {
                        wFilterGrp = item.wFilterGrp,
                        wTitle = item.wDesc,
                        wRecordCnt = 0,
                        wTotIOUAmountHKD = 0
                    });
                }
                FilterAmountVM.FilterAmountListFull = _filterAmountList;
                FilterAmountVM.FilterItem = _filterAmountList.Where(w => w.wFilterGrp == 1).FirstOrDefault() ?? null;

                //Filter "CATEGORY"
                foreach (var item in _u.wLst.Where(w => w.wFilterType == "CATEGORY").OrderBy(o => o.wFilterGrp)) {
                    _filterCategoryList.Add(new FilterCategoryModel {
                        wFilterGrp = item.wFilterGrp,
                        wTitle = item.wDesc,
                        wRecordCnt = 0
                    });
                }
                FilterCategoryVM.FilterCategoryListFull = _filterCategoryList;
                FilterCategoryVM.FilterItem = _filterCategoryList.Where(w => w.wFilterGrp == 1).FirstOrDefault() ?? null;

                //Filter "LABEL"
                foreach (var item in _u.wLst.Where(w => w.wFilterType == "LABEL").OrderBy(o => o.wFilterGrp)) {
                    _filterLabelList.Add(new FilterLabelModel {
                        wFilterGrp = item.wFilterGrp,
                        wTitle = item.wDesc,
                        wRecordCnt = 0
                    });
                }
                FilterLabelVM.FilterLabelListFull = _filterLabelList;
                FilterLabelVM.FilterItem = _filterLabelList.Where(w => w.wFilterGrp == 1).FirstOrDefault() ?? null;
            } else {
                FilterDayVM.FilterDayListFull = new ObservableCollection<FilterDayModel>();
                FilterAmountVM.FilterAmountListFull = new ObservableCollection<FilterAmountModel>();
                FilterCategoryVM.FilterCategoryListFull = new ObservableCollection<FilterCategoryModel>();
                FilterLabelVM.FilterLabelListFull = new ObservableCollection<FilterLabelModel>();
            }

            base.Preload();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {

        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

        }


        #endregion

        #region Private function
        private async void LoadData() {
            IsBusy = true;
            try {
                AllDataAgentVM.IsTotal = (IsShowSubsidiary == 'D') ? true : false;
                LastLoadDataTimeStr = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME);
                RaisePropertyChanged("LastLoadDataTimeStr");

                //Get header data
                GetCreditControlCreditSumRp _rpHeader = __repository.GetCreditControlCreditSum(new GetCreditControlCreditSumRt() { pAgentCodeIn = "", pLineGrp = LoginInfo.wLineGrp });
                GetCreditControlCreditSumLst = new ObservableCollection<GetCreditControlCreditSumResult>(_rpHeader.wLst);

                if (_rpHeader.wRecordCount > 0) {
                    HeaderData = GetCreditControlCreditSumLst.FirstOrDefault();

                }

                GetCreditControlAgentListByFilterSetRp _rp = await __repository.GetCreditControlAgentListByFilterSet(
                                                                                new GetCreditControlAgentListByFilterSetRt() {
                                                                                    pAgentCodeIn = "",
                                                                                    pShowSubsidiary = IsShowSubsidiary,
                                                                                    pLineGrp = LoginInfo.wLineGrp
                                                                                });
                if (_rp.wRecordCount > 0) {
                    AgentDataLst = new ObservableCollection<GetCreditControlAgentListByFilterSetResult>(_rp.wLst);

                    if (AgentDataLst.Where(w => w.wAgentCodeIn == __PageAgentCodeIn).Any()) {
                        AgentData = AgentDataLst.Where(w => w.wAgentCodeIn == __PageAgentCodeIn).FirstOrDefault();
                        FilterGrp_Day = AgentData.wFilterGrp_DAY ?? 1;
                        FilterGrp_Amount = AgentData.wFilterGrp_AMOUNT ?? 1;
                        FilterGrp_Category = AgentData.wFilterGrp_CATEGORY ?? 1;
                    }

                    ObservableCollection<FilterDayModel> _filterDayList = new ObservableCollection<FilterDayModel>();
                    ObservableCollection<FilterAmountModel> _filterAmountList = new ObservableCollection<FilterAmountModel>();

                    //Filter "DAY"
                    foreach (var item in FilterDataLst.Where(w => w.wFilterType == "DAY").OrderBy(o => o.wFilterGrp)) {
                        int _wRecordCount = AgentDataLst.Where(w => (w.wFilterGrp_DAY == item.wFilterGrp || item.wFilterGrp == 1)).Count();
                        decimal _wTotIOUAmount = AgentDataLst.Where(w => (w.wFilterGrp_DAY == item.wFilterGrp || item.wFilterGrp == 1)).Sum(s => s.wAmountHKD) ?? 0;
                        decimal _wALLIOUAmount = AgentDataLst.Sum(s => s.wAmountHKD) ?? 0;
                        decimal _percentage = (_wTotIOUAmount / ((_wALLIOUAmount == 0) ? 1 : _wALLIOUAmount)) * 100;

                        _filterDayList.Add(new FilterDayModel {
                            wFilterGrp = item.wFilterGrp,
                            wTitle = item.wDesc,
                            wPercentage = _percentage,
                            wRecordCnt = _wRecordCount,
                            wTotIOUAmountHKD = _wTotIOUAmount
                        });
                    }
                    FilterDayList = _filterDayList;
                    FilterDayVM.FilterDayListFull = FilterDayList;
                    FilterDayVM.FilterItem = FilterDayList.Where(w => w.wFilterGrp == FilterGrp_Day).FirstOrDefault() ?? null;

                    //Filter "AMOUNT"
                    foreach (var item in FilterDataLst.Where(w => w.wFilterType == "AMOUNT").OrderBy(o => o.wFilterGrp)) {
                        int _wRecordCount = AgentDataLst.Where(w => (w.wFilterGrp_DAY == FilterGrp_Day || FilterGrp_Day == 1)
                                                                && (w.wFilterGrp_AMOUNT == item.wFilterGrp || item.wFilterGrp == 1)).Count();
                        decimal _wTotIOUAmount = AgentDataLst.Where(w => (w.wFilterGrp_DAY == FilterGrp_Day || FilterGrp_Day == 1)
                                                                && (w.wFilterGrp_AMOUNT == item.wFilterGrp || item.wFilterGrp == 1)).Sum(s => s.wAmountHKD) ?? 0;

                        _filterAmountList.Add(new FilterAmountModel {
                            wFilterGrp = item.wFilterGrp,
                            wTitle = item.wDesc,
                            wRecordCnt = _wRecordCount,
                            wTotIOUAmountHKD = _wTotIOUAmount
                        });
                    }
                    FilterAmountVM.FilterAmountListFull = _filterAmountList;
                    FilterAmountVM.FilterItem = _filterAmountList.Where(w => w.wFilterGrp == FilterGrp_Amount).FirstOrDefault() ?? null;

                    VisSelectedFilter = Visibility.Visible;
                } else {
                    LastLoadDataTimeStr = "";
                    VisSelectedFilter = Visibility.Collapsed;
                    AgentDataLst = new ObservableCollection<GetCreditControlAgentListByFilterSetResult>();
                }
            } finally {
                IsBusy = false;
            }
        }

        private void RefreshAgentData() {
            AllDataAgentVM.AgentListFull = new ObservableCollection<GetCreditControlAgentListByFilterSetResult>(AgentDataLst.Where(w => (w.wFilterGrp_DAY == FilterGrp_Day || FilterGrp_Day == 1) &&
                                                                                                                                        (w.wFilterGrp_AMOUNT == FilterGrp_Amount || FilterGrp_Amount == 1) &&
                                                                                                                                        (w.wFilterGrp_CATEGORY == FilterGrp_Category || FilterGrp_Category == 1)
                                                                                                                                        )
                                                                                                                );
            if (AgentData != null) {
                AllDataAgentVM.AgentItem = AgentData;
            }
        }

        private void CallCreditControlV2(object sender, EventArgs e) {
            if (sender != null) {
                if (sender is string) {
                    AgentCodeIn = sender.ToString();

                    VisVersionTwo = Visibility.Visible;
                    VisDataList = Visibility.Collapsed;

                    UcCreditControlDtlVM.IsBadDebtOnly = 'N';
                    UcCreditControlDtlVM.IsTotal = false;
                    UcCreditControlDtlVM.SelectedAgent(AgentCodeIn);
                }
            }
        }

        private void ReloadFilterList(object sender, EventArgs e) {
            ObservableCollection<FilterDayModel> _filterDayList = new ObservableCollection<FilterDayModel>();
            ObservableCollection<FilterAmountModel> _filterAmountList = new ObservableCollection<FilterAmountModel>();
            ObservableCollection<FilterCategoryModel> _filterCategoryList = new ObservableCollection<FilterCategoryModel>();

            if (sender != null) {
                //Set filter selected value
                if (sender is FilterDayModel) {
                    FilterGrp_Day = FilterDayVM.FilterItem.wFilterGrp;
                } else if (sender is FilterAmountModel) {
                    FilterGrp_Amount = FilterAmountVM.FilterItem.wFilterGrp;
                } else if (sender is FilterCategoryModel) {
                    FilterGrp_Category = FilterCategoryVM.FilterItem.wFilterGrp;
                }

                if (AgentDataLst != null) {
                    if (sender is FilterDayModel) {
                        foreach (var item in FilterDataLst.Where(w => w.wFilterType == "AMOUNT").OrderBy(o => o.wFilterGrp)) {
                            int _wRecordCount = AgentDataLst.Where(w => (w.wFilterGrp_DAY == FilterGrp_Day || FilterGrp_Day == 1)
                                                                    && (w.wFilterGrp_AMOUNT == item.wFilterGrp || item.wFilterGrp == 1)).Count();
                            decimal _wTotIOUAmount = AgentDataLst.Where(w => (w.wFilterGrp_DAY == FilterGrp_Day || FilterGrp_Day == 1)
                                                                    && (w.wFilterGrp_AMOUNT == item.wFilterGrp || item.wFilterGrp == 1)).Sum(s => s.wAmountHKD) ?? 0;

                            _filterAmountList.Add(new FilterAmountModel {
                                wFilterGrp = item.wFilterGrp,
                                wTitle = item.wDesc,
                                wRecordCnt = _wRecordCount,
                                wTotIOUAmountHKD = _wTotIOUAmount
                            });
                        }
                        FilterAmountVM.FilterAmountListFull = _filterAmountList;
                        FilterAmountVM.FilterItem = _filterAmountList.Where(w => w.wFilterGrp == FilterGrp_Amount).FirstOrDefault() ?? null;

                    } else if (sender is FilterAmountModel) {
                        foreach (var item in FilterDataLst.Where(w => w.wFilterType == "CATEGORY").OrderBy(o => o.wFilterGrp)) {
                            int _wRecordCount = AgentDataLst.Where(w => (w.wFilterGrp_DAY == FilterGrp_Day || FilterGrp_Day == 1)
                                                                    && (w.wFilterGrp_AMOUNT == FilterGrp_Amount || FilterGrp_Amount == 1)
                                                                    && (w.wFilterGrp_CATEGORY == item.wFilterGrp || item.wFilterGrp == 1)).Count();

                            _filterCategoryList.Add(new FilterCategoryModel {
                                wFilterGrp = item.wFilterGrp,
                                wTitle = item.wDesc,
                                wRecordCnt = _wRecordCount
                            });
                        }
                        FilterCategoryVM.FilterCategoryListFull = _filterCategoryList;
                        FilterCategoryVM.FilterItem = _filterCategoryList.Where(w => w.wFilterGrp == FilterGrp_Category).FirstOrDefault() ?? null;

                    } else if (sender is FilterCategoryModel) {
                    }

                    RefreshAgentData();
                    UpdateSelectedFilterStr();
                }
            }
        }

        private void _UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wAgentCodeIn") {
                __PageAgentCodeIn = UcAgentVM.wAgentCodeIn;

                if (AgentDataLst != null) {
                    if (AgentDataLst.Where(w => w.wAgentCodeIn == __PageAgentCodeIn).Any()) {
                        AgentData = AgentDataLst.Where(w => w.wAgentCodeIn == __PageAgentCodeIn).FirstOrDefault();
                        FilterGrp_Day = AgentData.wFilterGrp_DAY ?? 1;
                        FilterGrp_Amount = AgentData.wFilterGrp_AMOUNT ?? 1;
                        FilterGrp_Category = AgentData.wFilterGrp_CATEGORY ?? 1;

                        FilterDayVM.FilterItem = FilterDayList.Where(w => w.wFilterGrp == FilterGrp_Day).FirstOrDefault() ?? null;

                    }
                }
            }
        }

        private void OnBackCommand() {
            VisVersionTwo = Visibility.Collapsed;
            VisDataList = Visibility.Visible;
        }

        private async void SaveContact(bool pDel = false) {
            IsBusy = true;
            try {
                if (UcCreditControlDtlVM.CreditControlAgent != null) {
                    UcCreditControlDtlVM.SetDataBeforeSave();
                    ContactResult = UcCreditControlDtlVM.ContactDtlResult;
                    ContactResult.wShift = char.Parse(LoginInfo.wInputShift);
                    ContactResult.wUpdBy = base.UpdateUserRid ?? 0;

                    if (UcCreditControlDtlVM.wSolutionExpDate == null) {
                        ContactResult.wSolutionExtDay = 0;
                    }

                    List<GetCreditControlContactDtlResult> _Dtl = new List<GetCreditControlContactDtlResult>();
                    int _Seq = 0;
                    foreach (Option item in UcCreditControlDtlVM.LabelItemSource.Where(q => q.IsSelected == true)) {
                        _Dtl.Add(new GetCreditControlContactDtlResult() {
                            wLabel = item.Key,
                            wSeqNo = _Seq,
                            wUpdBy = UpdateUserRid ?? 0,
                            wUpdDt = DateTime.UtcNow.AddHours(8)
                        });

                        _Seq++;
                    }

                    if (_Dtl.Count == 0) {
                        _Dtl.Add(new GetCreditControlContactDtlResult() {
                            wLabel = "",
                            wSeqNo = 0,
                            wUpdBy = UpdateUserRid ?? 0,
                            wUpdDt = DateTime.UtcNow.AddHours(8)
                        });
                    }
                    //CreditAgent = UcCreditControlDtlVM.CreditControlAgent;

                    SetCreditControlContactRp _rtn = await __repository.SetCreditControlContactAsync(new SetCreditControlContactRt() {
                        bActionType = 'I',
                        bMainCompNo = LoginInfo.wCompMainNo,
                        pCreditControlContact = new List<GetCreditControlContact_ByRowIDResult>() {
                    new GetCreditControlContact_ByRowIDResult() {
                        RowID = -1,
                        wStatus = 'A',
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wCurDateTime = Share.Utils.Now,
                        wShift = (LoginInfo.wInputShift??"").FirstOrDefault(),
                        wAgentCodeIn= ContactResult.wAgentCodeIn,
                        wContactPersonRID = ContactResult.wContactPersonRID,
                        wType = ContactResult.wType,
                        wCallNo = ContactResult.wCallNo,
                        wLocation =ContactResult.wLocation,
                        wContactDate = ContactResult.wContactDate??DateTime.UtcNow.AddHours(8),
                        wResponse = ContactResult.wResponse,
                        wSolution = ContactResult.wSolution,
                        wRemark = ContactResult.wRemark,
                        wFollowDateTime = ContactResult.wFollowDateTime,
                        wAppointmentDate = ContactResult.wAppointmentDate,
                        wSolutionExpDate = ContactResult.wSolutionExpDate,
                        wUpdBy = UpdateUserRid ?? 0,
                        wUpdDt = DateTime.UtcNow.AddHours(8),
                        wAppointmentStatus = ContactResult.wAppointmentStatus,
                        wSolutionExtDay = ContactResult.wSolutionExtDay,
                        wResponseStatus = ContactResult.wResponseStatus,
                        wExpContactDate = ContactResult.wExpContactDate,
                        wCannotContactDate = ContactResult.wCannotContactDate,
                        wAppointmentDay =ContactResult.wAppointmentDay,
                        wIsNotice = ContactResult.wIsNotice,
                        wIsSolution = ContactResult.wIsSolution,
                        wIsFailSolution = ContactResult.wIsFailSolution,
                        wPeriodCodeIn = LoginInfo.wPeriodCodeIn.Trim(),
                        wIsCreditContract = ContactResult.wIsCreditContract,
                        wIsCashCheckNotice = ContactResult.wIsCashCheckNotice,
                        wIsCheckNotice = ContactResult.wIsCheckNotice,
                        wIsPromissoryNote= ContactResult.wIsPromissoryNote,
                        wIsCheck= ContactResult.wIsCheck
                    }
                     }.ToArray()
                        ,
                        pCreditControlContactDtl = _Dtl.ToArray()

                    });
                    if (_rtn.ErrCode == 0) {
                        ParamOut = new ModelBase() { bAgentCodeIn = ContactResult.wAgentCodeIn };
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        UcCreditControlDtlVM.Load_CreditControlContract(ContactResult.wAgentCodeIn);
                        ContactResult.RowID = _rtn.wLst.FirstOrDefault().RowID ?? 0;
                        UcCreditControlDtlVM.UcCreditTabItemVM.Load_ContactHistory(ContactResult.wAgentCodeIn);

                        //Back to v3
                        OnBackCommand();
                        //SelectedAgent(ContactResult.wAgentCodeIn);
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0}({1})", Lang.global_msgFail, _rtn.ErrCode) + "\n" + _rtn.msg);
                    }
                }
            } finally {
                IsBusy = false;
            }
        }

        private void UpdateSelectedFilterStr() {
            SelectedFilterStr = FilterDayVM.FilterItem.wTitle + "　＞　" + FilterAmountVM.FilterItem.wTitle + "　＞　" + FilterCategoryVM.FilterItem.wTitle;
            RaisePropertyChanged("SelectedFilterStr");
        }
        #endregion

    }
}
