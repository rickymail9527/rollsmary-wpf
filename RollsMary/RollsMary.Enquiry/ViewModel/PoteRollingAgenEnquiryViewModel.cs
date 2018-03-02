using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Enquiry.EnquiryService;
using RollsMary.Enquiry.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;

namespace RollsMary.Enquiry.ViewModel {
    public class PoteRollingAgenEnquiryViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PoteRollingAgenEnquiryViewModel>(TypeKey);
        }

        #region properties

        private IEnquiryRepository __repository;
        private List<GetPotentialAgentResult> __AgentEnquiry;
        private List<PotentialAgentWkModel> __AgentWkEnquiry = new List<PotentialAgentWkModel>();
        private int __currentLoad;
        private int __numofWkstoLoad = 4;
        #endregion
        public PoteRollingAgenEnquiryViewModel(IEnquiryRepository repository) {
            __repository = repository;
        }

        #region getters and setters

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<SearchPanelModel>();
                    //類型
                    List<Option> options1 = new List<Option>();
                    options1.Add(new Option() { Key = "A", Title = Lang.txtRollingUnder10MLst });
                    options1.Add(new Option() { Key = "B", Title = Lang.txtCreditOver1MRollingUnder10MLst });
                    options1.Add(new Option() { Key = "C", Title = Lang.txtNoCreditThisWeekRollingOver10MLst });
                    options1.Add(new Option() { Key = "D", Title = Lang.txtNoCreditThisMonthRollingOver10MLst });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList1,
                        pVisibility = true,
                        pSeq = 1,
                        pUcList_ItemList = options1,
                        pUcList_ItemListName = Lang.global_txtTypeCode,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //週期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Date,
                        pVisibility = true,
                        pSeq = 2,
                        pDateIsShowYearMth = true,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //日期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.DateTimePeriod,
                        pVisibility = false,
                        pSeq = 3,
                        pDatePeriod_txtDatePeriod = Lang.wDate,
                        pDatePeriod_IsShowTime = false,
                        pDatePeriod_IsShowDateShift = false,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //戶口
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.AgentListCode,
                        pAgentCode_Text = Lang.global_txtAgent,
                        pVisibility = true,
                        pSeq = 4,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //等級
                    List<Option> options2 = new List<Option>();
                    options2.Add(new Option() { Key = "", Title = Lang.txtAll });
                    options2.Add(new Option() { Key = "NORMAL", Title = Lang.txtNormalAcc });
                    options2.Add(new Option() { Key = "VIP", Title = Lang.txtVIP });
                    options2.Add(new Option() { Key = "VVIP", Title = Lang.txtVVIP });
                    options2.Add(new Option() { Key = "GOLDEN", Title = Lang.txtGoldenAcc });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList2,
                        pVisibility = true,
                        pSeq = 5,
                        pUcList_ItemList = options2,
                        pUcList_ItemListName = Lang.txtAgentLevel,
                        pParentPanel = ParentPanel.NormalPanel,
                    });
                }
                _spvm.UcAgentListVM.UcAgentVM.IsShowAgentRemark = false;
                _spvm.UcList1VM.SelectedItem.Key = "A";
                _spvm.UcList2VM.SelectedItem.Key = "";
                _spvm.UcList1VM.PropertyChanged += UcList1VM_PropertyChanged;
                _spvm.UcDateTimePeriodVM.PropertyChanged += UcDateTimePeriodVM_PropertyChanged;
                return _spvm;
            }
            set {
                _spvm = value;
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

        private ObservableCollection<GetPotentialAgentResult> _AgentEnquiryLst;
        public ObservableCollection<GetPotentialAgentResult> AgentEnquiryLst { get { return _AgentEnquiryLst; } set { Set(() => AgentEnquiryLst, ref _AgentEnquiryLst, value); } }

        private ObservableCollection<PotentialAgentWkModel> _AgentEnquiryWKLst;
        public ObservableCollection<PotentialAgentWkModel> AgentEnquiryWKLst { get { return _AgentEnquiryWKLst; } set { Set(() => AgentEnquiryWKLst, ref _AgentEnquiryWKLst, value); } }

        private string _ListViewTitle;
        public string ListViewTitle { get { return _ListViewTitle; } set { Set(() => ListViewTitle, ref _ListViewTitle, value); } }

        private Visibility _VisEnquiry = Visibility.Visible;
        public Visibility VisEnquiry { get { return _VisEnquiry; } set { Set(() => VisEnquiry, ref _VisEnquiry, value); } }

        private Visibility _VisWkEnquiry = Visibility.Collapsed;
        public Visibility VisWkEnquiry { get { return _VisWkEnquiry; } set { Set(() => VisWkEnquiry, ref _VisWkEnquiry, value); } }

        private string _txtWkDayFrom;
        public string txtWkDayFrom { get { return _txtWkDayFrom; } set { Set(() => txtWkDayFrom, ref _txtWkDayFrom, value); } }

        private string _txtWkDayTo;
        public string txtWkDayTo { get { return _txtWkDayTo; } set { Set(() => txtWkDayTo, ref _txtWkDayTo, value); } }

        private string _txtWkDateFrom;
        public string txtWkDateFrom { get { return _txtWkDateFrom; } set { Set(() => txtWkDateFrom, ref _txtWkDateFrom, value); } }

        private string _txtWkDateTo;
        public string txtWkDateTo { get { return _txtWkDateTo; } set { Set(() => txtWkDateTo, ref _txtWkDateTo, value); } }

        private string _txtWkMthDateTo;
        public string txtWkMthDateTo { get { return _txtWkMthDateTo; } set { Set(() => txtWkMthDateTo, ref _txtWkMthDateTo, value); } }


        private string _txtWk1DateFrom;
        public string txtWk1DateFrom { get { return _txtWk1DateFrom; } set { Set(() => txtWk1DateFrom, ref _txtWk1DateFrom, value); } }

        private string _txtWk1DateTo;
        public string txtWk1DateTo { get { return _txtWk1DateTo; } set { Set(() => txtWk1DateTo, ref _txtWk1DateTo, value); } }


        private string _txtWk2DateFrom;
        public string txtWk2DateFrom { get { return _txtWk2DateFrom; } set { Set(() => txtWk2DateFrom, ref _txtWk2DateFrom, value); } }

        private string _txtWk2DateTo;
        public string txtWk2DateTo { get { return _txtWk2DateTo; } set { Set(() => txtWk2DateTo, ref _txtWk2DateTo, value); } }


        private string _txtWk3DateFrom;
        public string txtWk3DateFrom { get { return _txtWk3DateFrom; } set { Set(() => txtWk3DateFrom, ref _txtWk3DateFrom, value); } }

        private string _txtWk3DateTo;
        public string txtWk3DateTo { get { return _txtWk3DateTo; } set { Set(() => txtWk3DateTo, ref _txtWk3DateTo, value); } }

        #endregion

        #region ICommand

        //AgentInfoLite已经改成Template
        //private ICommand _AgentInfoLiteCommand;
        //public ICommand AgentInfoLiteCommand {
        //    get {
        //        if (_AgentInfoLiteCommand == null) {
        //            _AgentInfoLiteCommand = new RelayCommand<object>((param) => AgentInfoLiteData(param));
        //        }
        //        return _AgentInfoLiteCommand;
        //    }
        //}

        //修改為Base_ListViewExport
        //private RelayCommand<object> _ExportCommand;

        //public RelayCommand<object> ExportCommand {
        //    get {
        //        if (_ExportCommand == null) {
        //            _ExportCommand = new RelayCommand<object>((pListView) => OnExportCommand(pListView));
        //        }
        //        return _ExportCommand;
        //    }
        //}

        #endregion ICommand

        #region public functions

        public override void Set_ViewModel() {
            this.TitleName = Lang.typePOTEROLLINGAGENENQUIRY_Core;
            ModuleTitle = "PoteRollingAgenEnquiry";
            FunctionCd = ViewModelCode.POTEROLLINGAGENENQUIRY;
            base.Set_ViewModel();
        }

        public override void Preload() {
            InitPanel();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            LoadData();
            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            _spvm.Reset();
            _spvm.UcList1VM.SelectedItem.Key = "A";
            _spvm.UcList2VM.SelectedItem.Key = "";
            _spvm.UcDateVM.wYear = DateTime.UtcNow.AddHours(8).Year.ToString();
            _spvm.UcDateVM.wMonth = DateTime.UtcNow.AddHours(8).Month.ToString().PadLeft(2, '0');
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        //AgentInfoLite已经改成Template
        //public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
        //    if (pParam.bData is GetPotentialAgentResult) {
        //        GetPotentialAgentResult _data = pParam.bData as GetPotentialAgentResult;
        //        CreatePopup_AgentSummary(_data.wAgentCodeIn);
        //    }
        //    else {
        //        PotentialAgentWkModel _data = pParam.bData as PotentialAgentWkModel;
        //        CreatePopup_AgentSummary(_data.wAgentCodeIn);
        //    }
        //}

        //public override void Run_ListViewExportCommand(object pListView) {
        //    string _tag = Func.GetListViewTag(pListView);
        //    switch (_tag) {
        //        case "PotentialAgentWkModel":
        //            base.Base_ListViewExport<PotentialAgentWkModel>(pListView);
        //            break;
        //        case "GetPotentialAgentResult":
        //            base.Base_ListViewExport<GetPotentialAgentResult>(pListView);
        //            break;
        //    }
        //}

        #endregion public functions

        #region private functions

        void UcList1VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            InitSearchPanel(_spvm.UcList1VM.SelectedItem.Key == "C");
        }

        //當flag為false時第二項加載週期，否則就是日期
        private void InitSearchPanel(bool flag = false) {
            if (flag) {
                _spvm.SearchPanelModel[1].pVisibility = false;
                _spvm.SearchPanelModel[2].pVisibility = true;

            } else {
                _spvm.SearchPanelModel[1].pVisibility = true;
                _spvm.SearchPanelModel[2].pVisibility = false;
            }
            _spvm.RefreshLayout();
        }


        private void InitPanel() {
            ListViewTitle = Lang.txtRollingUnder10MLst;
            if (_spvm != null) {
                _spvm.UcDateTimePeriodVM.wToDateTime = (Utils.Now > (LoginInfo.wDateEndTime ?? LoginInfo.wInputDate)) ? Utils.Now : (LoginInfo.wDateEndTime ?? LoginInfo.wInputDate);
                _spvm.UcDateTimePeriodVM.wFmDateTime = _spvm.UcDateTimePeriodVM.wToDateTime.Value.AddDays(-6);
            }
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadDataByPager();
                    }
                    break;
            }
        }
        void UcDateTimePeriodVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wFmDate" && _spvm.UcDateTimePeriodVM.wFmDate != null) {
                _spvm.UcDateTimePeriodVM.wToDate = _spvm.UcDateTimePeriodVM.wFmDate.Value.AddDays(6);
            }
        }

        private void LoadData() {
            ListViewTitle = _spvm.UcList1VM.SelectedItem.Title;
            if (_spvm.UcList1VM.SelectedItem.Key == "C") {
                if (_spvm.UcDateTimePeriodVM.wFmDate.HasValue && _spvm.UcDateTimePeriodVM.wToDate.HasValue) {
                    if ((_spvm.UcDateTimePeriodVM.wToDate.Value - _spvm.UcDateTimePeriodVM.wFmDate.Value).Days == 6) {
                        __currentLoad = 0;
                        __AgentWkEnquiry.Clear();
                        VisEnquiry = Visibility.Collapsed;
                        VisWkEnquiry = Visibility.Visible;
                        LoadPotentialRollingAgentType(__currentLoad);
                    } else {
                        ShowMessage(DialogType.Information, Lang.txtInvalidYearMth);
                    }
                } else {
                    ShowMessage(DialogType.Information, Lang.global_MsgInfoDateMissing);
                }
            } else {
                VisEnquiry = Visibility.Visible;
                VisWkEnquiry = Visibility.Collapsed;
                LoadPotentialRollingAgent();
            }
        }

        private async void LoadPotentialRollingAgentType(int pLoad) {
            IsBusy = true;
            try {
                GetPotentialAgentRt _rt = new GetPotentialAgentRt() {
                    pAgentCodeIn = ConcatStringFromLstBox(),
                    pYear = GetPerviousWeekDate(_spvm.UcDateTimePeriodVM.wFmDate.Value, pLoad).ToString(ConstantString.STR_DATE_MONTH),
                    pMonth = GetPerviousWeekDate(_spvm.UcDateTimePeriodVM.wFmDate.Value, pLoad).ToString(ConstantString.STR_DATE_MONTH),
                    pFmDate = _spvm.UcDateTimePeriodVM.wFmDate,
                    pToDate = _spvm.UcDateTimePeriodVM.wToDate,
                    pLineGrp = LoginInfo.wLineGrp,
                    pAccountType = _spvm.UcList2VM.SelectedItem.Key,
                    pType = _spvm.UcList1VM.SelectedItem.Key,
                    pShowwDrink = "N"
                };
                GetPotentialAgentRp _u = await __repository.GetPotentialAgent(_rt);
                if (_u.wRecordCount > 0) {
                    foreach (GetPotentialAgentResult _data in _u.wLst.ToList()) {
                        PotentialAgentWkModel _existingAgent = __AgentWkEnquiry.Where(p => p.wAgentCodeIn.Equals(_data.wAgentCodeIn)).FirstOrDefault();
                        if (_existingAgent != null) {
                            switch (__currentLoad) {
                                case 1:
                                    _existingAgent.wWk1RollingAmt = _data.wWeekRollingAmt ?? 0;
                                    break;
                                case 2:
                                    _existingAgent.wWk2RollingAmt = _data.wWeekRollingAmt ?? 0;
                                    break;
                                case 3:
                                    _existingAgent.wWk3RollingAmt = _data.wWeekRollingAmt ?? 0;
                                    break;
                            }
                        } else {
                            if (__currentLoad == 0 && (_data.wWeekRollingAmt ?? 0) > 0) {
                                PotentialAgentWkModel _newAgent = new PotentialAgentWkModel();
                                _newAgent.wAgentCodeIn = _data.wAgentCodeIn;
                                _newAgent.wAgentCName = _data.wAgentCName;
                                _newAgent.wAgentCode_Display = _data.wAgentCode_Display;
                                _newAgent.wAccountTypeName = _data.wAccountTypeName;
                                _newAgent.wWkRollingAmt = _data.wWeekRollingAmt != null ? Convert.ToDecimal(_data.wWeekRollingAmt ?? 0) : 0;
                                _newAgent.wCreditAmount = _data.wCreditAmt;
                                _newAgent.wMthInterestAmt = _data.wMthInterestAmt;
                                __AgentWkEnquiry.Add(_newAgent);
                            }
                        }
                    }
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }

                }
                switch (pLoad) {
                    case 0:
                        txtWkDayFrom = Lang.ResourceManager.GetString("txt" + GetPerviousWeekDate(_spvm.UcDateTimePeriodVM.wFmDate.Value, pLoad).DayOfWeek.ToString());
                        txtWkDayTo = Lang.ResourceManager.GetString("txt" + GetPerviousWeekDate(_spvm.UcDateTimePeriodVM.wToDate.Value, pLoad).DayOfWeek.ToString());
                        txtWkDateFrom = GetPerviousWeekDate(_spvm.UcDateTimePeriodVM.wFmDate.Value, pLoad).ToString(ConstantString.STR_DATE);
                        txtWkDateTo = GetPerviousWeekDate(_spvm.UcDateTimePeriodVM.wToDate.Value, pLoad).ToString(ConstantString.STR_DATE);
                        txtWkMthDateTo = GetPerviousWeekDate(_spvm.UcDateTimePeriodVM.wToDate.Value, pLoad).ToString(ConstantString.STR_DATE);
                        break;
                    default:
                        InitTextBlock(pLoad);
                        break;
                }
                //batch load
                __currentLoad++;
                if (__currentLoad < __numofWkstoLoad) {
                    LoadPotentialRollingAgentType(__currentLoad);
                } else {
                    GetPotentialAgentRt _rtRolling = new GetPotentialAgentRt() {
                        pAgentCodeIn = ConcatStringFromLstBox(),
                        pYear = _spvm.UcDateTimePeriodVM.wFmDate.Value.ToString(ConstantString.STR_DATE_YEAR),
                        pMonth = _spvm.UcDateTimePeriodVM.wFmDate.Value.ToString(ConstantString.STR_DATE_MONTH),
                        pFmDate = null,
                        pToDate = null,
                        pLineGrp = LoginInfo.wLineGrp,
                        pAccountType = _spvm.UcList2VM.SelectedItem.Key,
                        pType = _spvm.UcList1VM.SelectedItem.Key,
                        pShowwDrink = "N"
                    };
                    GetPotentialAgentRp _uRolling = await __repository.GetPotentialAgent(_rtRolling);
                    if (_uRolling.wRecordCount > 0) {
                        foreach (GetPotentialAgentResult _data in _uRolling.wLst.ToList()) {
                            PotentialAgentWkModel _existingAgent = __AgentWkEnquiry.Where(p => p.wAgentCodeIn.Equals(_data.wAgentCodeIn)).FirstOrDefault();
                            if (_existingAgent != null) {
                                _existingAgent.wThisMthTotalRollingAmt = _data.wRollingAmt ?? 0;
                            }
                        }
                    }
                    UcPagerVM.RecordCount = __AgentWkEnquiry.Count;
                    if (__AgentWkEnquiry.Count == 0) {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        if (AgentEnquiryWKLst != null) {
                            AgentEnquiryWKLst.Clear();
                        }
                    } else {
                        //LoadDataByPager();
                        _UcPagerVM.PageNum = 1;
                    }

                }
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadPotentialRollingAgent() {
            IsBusy = true;
            try {
                GetPotentialAgentRt _rt = new GetPotentialAgentRt() {
                    pAgentCodeIn = ConcatStringFromLstBox(),
                    pYear = _spvm.UcDateVM.wYear,
                    pMonth = _spvm.UcDateVM.wMonth,
                    pFmDate = null,
                    pToDate = null,
                    pLineGrp = LoginInfo.wLineGrp,
                    pAccountType = _spvm.UcList2VM.SelectedItem.Key,
                    pType = _spvm.UcList1VM.SelectedItem.Key,
                    pShowwDrink = "N"
                };
                GetPotentialAgentRp _u = await __repository.GetPotentialAgent(_rt);
                if (_u.wRecordCount > 0) {
                    __AgentEnquiry = _u.wLst.OrderBy(p => p.wAgentCode).ToList();
                    UcPagerVM.RecordCount = __AgentEnquiry.Count;
                    //LoadDataByPager();
                    _UcPagerVM.PageNum = 1;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    if (AgentEnquiryLst != null) {
                        AgentEnquiryLst.Clear();
                    }
                    if (__AgentEnquiry != null) {
                        __AgentEnquiry.Clear();
                    }
                    _UcPagerVM.PageNum = 1;
                    UcPagerVM.RecordCount = 0;
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void LoadDataByPager() {
            int _takeCount = UcPagerVM.PageSize;
            int _skipCount = (UcPagerVM.PageNum == 1 ? 0 : UcPagerVM.PageNum - 1) * UcPagerVM.PageSize;
            if (VisEnquiry == Visibility.Visible && __AgentEnquiry != null) {
                AgentEnquiryLst = new ObservableCollection<GetPotentialAgentResult>(__AgentEnquiry.OrderBy(e => e.wAgentCode).Skip(_skipCount).Take(_takeCount));
            } else if (VisWkEnquiry == Visibility.Visible && __AgentWkEnquiry != null) {
                AgentEnquiryWKLst = new ObservableCollection<PotentialAgentWkModel>(__AgentWkEnquiry.OrderBy(e => e.wAgentCode_Display).Skip(_skipCount).Take(_takeCount));
            }
        }

        //private void AgentInfoLiteData(object pRecord) {
        //    if (pRecord != null) {
        //        Check_ActionCodeProcess(ActionType.SEARCH.ToString(), new ModelBase() { bData = pRecord });
        //    }
        //}

        private void OnExportCommand(object pListView) {
            IsBusy = true;
            try {
                if (pListView is ListView) {
                    if (UcPagerVM.RecordCount > 0) {
                        if (VisEnquiry == Visibility.Visible) {
                            Share.Helper.Report.ExportToExcel.ExportFromListView<GetPotentialAgentResult>(pListView as ListView, __AgentEnquiry.ToArray());
                        } else {
                            Share.Helper.Report.ExportToExcel.ExportFromListView<PotentialAgentWkModel>(pListView as ListView, __AgentWkEnquiry.ToArray());
                        }
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                }
            } finally {
                IsBusy = false;
            }
        }

        private string ConcatStringFromLstBox() {
            string _AgentCodeList = "";
            if (_spvm.UcAgentListVM.AgentList != null && _spvm.UcAgentListVM.AgentList.Count > 0) {
                _AgentCodeList = _spvm.UcAgentListVM.AgentList.Select(p => p.wAgentCodeIn).Aggregate((current, next) => current + "," + next);
            }
            return _AgentCodeList;
        }

        private DateTime GetPerviousWeekDate(DateTime pDate, int pIndex) {
            return pDate.AddDays(-7 * pIndex);
        }

        private void InitTextBlock(int pLoad) {
            switch (pLoad) {
                case 1:
                    txtWk1DateFrom = GetPerviousWeekDate(_spvm.UcDateTimePeriodVM.wFmDate.Value, pLoad).ToString(ConstantString.STR_DATE);
                    txtWk1DateTo = GetPerviousWeekDate(_spvm.UcDateTimePeriodVM.wToDate.Value, pLoad).ToString(ConstantString.STR_DATE);
                    break;
                case 2:
                    txtWk2DateFrom = GetPerviousWeekDate(_spvm.UcDateTimePeriodVM.wFmDate.Value, pLoad).ToString(ConstantString.STR_DATE);
                    txtWk2DateTo = GetPerviousWeekDate(_spvm.UcDateTimePeriodVM.wToDate.Value, pLoad).ToString(ConstantString.STR_DATE);
                    break;
                case 3:
                    txtWk3DateFrom = GetPerviousWeekDate(_spvm.UcDateTimePeriodVM.wFmDate.Value, pLoad).ToString(ConstantString.STR_DATE);
                    txtWk3DateTo = GetPerviousWeekDate(_spvm.UcDateTimePeriodVM.wToDate.Value, pLoad).ToString(ConstantString.STR_DATE);
                    break;
            }
        }

        #endregion  private functions
    }

    public class PotentialAgentWkModel {
        public PotentialAgentWkModel() {

        }
        public string wAgentCodeIn { get; set; }
        public string wAgentCode_Display { get; set; }
        public string wAgentCName { get; set; }
        public string wAccountTypeName { get; set; }
        public decimal wWk3RollingAmt { get; set; }
        public decimal wWk2RollingAmt { get; set; }
        public decimal wWk1RollingAmt { get; set; }
        public decimal wWkRollingAmt { get; set; }
        public decimal wThisMthTotalRollingAmt { get; set; }
        public decimal wMthInterestAmt { get; set; }
        public decimal wCreditAmount { get; set; }
        public decimal wDrinkNonShareAmount { get; set; }
        public decimal wDrinkShareAmount { get; set; }
    }
}
