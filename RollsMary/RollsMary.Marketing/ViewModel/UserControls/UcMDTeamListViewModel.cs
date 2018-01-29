using GalaSoft.MvvmLight.CommandWpf;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;

namespace RollsMary.Marketing.UserControls.ViewModel {

    public class UcMDTeamListViewModel : ViewModelBase {

        public event EventHandler OnRowSelecting;
        public event EventHandler OnCompareButtonClick;

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMDTeamListViewModel>(TypeKey);
        }

        private MarketingRepository __repository = new MarketingRepository();

        public UcMDTeamListViewModel() {

        }

        public override void Preload() {
            base.Preload();
        }

        private DateTime __loadDateTime;
        public DateTime LoadDateTime {
            get { return __loadDateTime; }
            set { Set(() => LoadDateTime, ref __loadDateTime, value); }
        }

        private string _Title = Lang.txtMDAgentList;
        public string Title { get { return _Title; } set { Set(() => Title, ref _Title, value); } }

        private long _usrID = 0;
        public long UsrID { get { return _usrID; } set { Set(() => UsrID, ref _usrID, value); } }

        private string _sort = "DEFAULT";
        public string Sort { get { return _sort; } set { Set(() => Sort, ref _sort, value); } }

        private Visibility __IsShowDtlColumns = Visibility.Collapsed;
        public Visibility IsShowDtlColumns { get { return __IsShowDtlColumns; } set { Set(() => IsShowDtlColumns, ref __IsShowDtlColumns, value); } }

        private GetMDTeamList_MDD_V2Result _SelectedDataSetTeam;
        public GetMDTeamList_MDD_V2Result SelectedDataSetTeam {
            get {
                return _SelectedDataSetTeam;
            }
            set {
                Set(() => SelectedDataSetTeam, ref _SelectedDataSetTeam, value);
                LoadData(value, null);
            }
        }

        #region commands

        private ICommand _KPI_Command;
        public ICommand KPICommand {
            get {
                if (_KPI_Command == null) {
                    _KPI_Command = new RelayCommand<object>((param) => OnKPI_Command(param, null));
                }
                return _KPI_Command;
            }
        }

        private ICommand _Compare_Command;
        public ICommand Compare_Command {
            get {
                if (_Compare_Command == null) {
                    _Compare_Command = new RelayCommand<object>((param) => OnCompare_Command(param, null));
                }
                return _Compare_Command;
            }
        }

        private ICommand _CheckedCommand;
        public ICommand CheckedCommand {
            get {
                if (_CheckedCommand == null) {
                    _CheckedCommand = new RelayCommand<object>((param) => OnCheckedCommand(param));
                }
                return _CheckedCommand;
            }
        }

        public RelayCommand<object> PopPageCommand { get; private set; }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCMDTEAMLIST;
            ModuleTitle = "";
            TitleName = "";

            base.Set_ViewModel();
        }

        public RelayCommand _SearchLstCommand = null;
        public RelayCommand SearchLstCommand {
            get {
                if (_SearchLstCommand == null) {
                    _SearchLstCommand = new RelayCommand(
                       () => this.onSearchAgentLstCommand(),
                      () => true);
                }
                return _SearchLstCommand;
            }
        }

        public RelayCommand _VisSearchPanelCommand = null;
        public RelayCommand VisSearchPanelCommand {
            get {
                if (_VisSearchPanelCommand == null) {
                    _VisSearchPanelCommand = new RelayCommand(
                       () => this.onVisAgentLstCommand(),
                      () => true);
                }
                return _VisSearchPanelCommand;
            }
        }

        private RelayCommand<object> __SetSortingCommand;

        public RelayCommand<object> SetSortingCommand {
            get {
                if (__SetSortingCommand == null) {
                    __SetSortingCommand = new RelayCommand<object>((param) => OnSetSortingCommand(param));
                }
                return __SetSortingCommand;
            }
        }

        #endregion commands

        private GridView __DisplayView_Detail;
        public GridView DisplayView_Detail { get { return __DisplayView_Detail; } set { Set(() => DisplayView_Detail, ref __DisplayView_Detail, value); } }

        private List<object> __DataSet_Detail;
        public List<object> DataSet_Detail {
            get { return __DataSet_Detail; }
            set {
                Set(() => DataSet_Detail, ref __DataSet_Detail, value);
            }
        }

        private Visibility __visSearchPanel = Visibility.Collapsed;
        public Visibility VisSearchPanel { get { return __visSearchPanel; } set { Set(() => VisSearchPanel, ref __visSearchPanel, value); } }

        private Visibility __VisDetailButton = Visibility.Collapsed;
        public Visibility VisDetailButton { get { return __VisDetailButton; } set { Set(() => VisDetailButton, ref __VisDetailButton, value); } }

        private Visibility __VisSearchButton = Visibility.Collapsed;
        public Visibility VisSearchButton { get { return __VisSearchButton; } set { Set(() => VisSearchButton, ref __VisSearchButton, value); } }

        private ObservableCollection<GetMDTeamList_MDD_V2Result> __DataSet_TeamLst_FULL;
        public ObservableCollection<GetMDTeamList_MDD_V2Result> DataSet_TeamLst_FULL { get { return __DataSet_TeamLst_FULL; } set { Set(() => DataSet_TeamLst_FULL, ref __DataSet_TeamLst_FULL, value); } }

        private ObservableCollection<GetMDTeamList_MDD_V2Result> __DataSet_TeamLst;
        public ObservableCollection<GetMDTeamList_MDD_V2Result> DataSet_TeamLst { get { return __DataSet_TeamLst; } set { Set(() => DataSet_TeamLst, ref __DataSet_TeamLst, value); } }

        private int __RecordCount = 0;
        public int RecordCount { get { return __RecordCount; } set { Set(() => RecordCount, ref __RecordCount, value); } }

        private string __YearMth;
        public string YearMth { get { return __YearMth; } set { Set(() => YearMth, ref __YearMth, value); } }

        private ICommand __DialCommand;
        public ICommand DialCommand {
            get {
                if (__DialCommand == null)
                    __DialCommand = new RelayCommand<object>((param) => GetMDTeamContact(param));

                return __DialCommand;
            }
        }

        private SearchPanelV2ViewModel __spV2;
        public SearchPanelV2ViewModel SearchPanelVM {
            get {
                if (__spV2 == null) {
                    __spV2 = new SearchPanelV2ViewModel(this.FunctionCd);
                }
                return __spV2;
            }
        }

        private string __role;
        public string Role {
            get { return __role; }
            set { Set(() => Role, ref __role, value); }
        }

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.UseNewStyle = true;
                    //_UcPagerVM.PageSize = 40;
                    _UcPagerVM.PageSize = 10;
                    _UcPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private async void GetMDTeamContact(object pRecord) {
            GetMDTeamList_MDD_V2Result _pResult = ((GetMDTeamList_MDD_V2Result)pRecord);

            long? _wTeamRid = _pResult.wTeamRID;

            try {
                this.IsBusy = true;

                GetMDTeamContactByTeamRt _rt = new GetMDTeamContactByTeamRt() {
                    pTeamRid = _wTeamRid,
                    pYearMth = YearMth
                };

                GetMDTeamContactByTeamRp _u = await __repository.GetMDTeamContactByTeam(_rt);

                if (_u.msg == "OK") {
                    if (_u.wLst != null && _u.wRecordCount > 0) {

                        //wTitle = wTitle + " (" + (_u.wRecordCount - 1).ToString() + ")";
                        //GetMDTeamContactLst = _u.wLst.ToList();

                        var gridview = new GridView();
                        gridview.Columns.Add(new GridViewColumn { Header = Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_AgentCode") as DataTemplate });
                        //gridview.Columns.Add(new GridViewColumn { Header = Lang.mAgentCode, DisplayMemberBinding = new Binding("wAgentCode_Display") });
                        gridview.Columns.Add(new GridViewColumn { Header = Lang.txtQueryDepartment, DisplayMemberBinding = new Binding("wDeptCName") });
                        gridview.Columns.Add(new GridViewColumn { Header = Lang.txtTeamName, DisplayMemberBinding = new Binding("wName") });
                        gridview.Columns.Add(new GridViewColumn { Header = Lang.wContactPersonCName, DisplayMemberBinding = new Binding("wCName") });
                        gridview.Columns.Add(new GridViewColumn { Header = Lang.wContactMethod, DisplayMemberBinding = new Binding("wContactMethod") { Converter = new Share.Helper.Converters.OptionConverter(), ConverterParameter = Share.Global.OptionLst.AgentContactMethodLst.Options } });
                        gridview.Columns.Add(new GridViewColumn { Header = Lang.global_GroupBy, DisplayMemberBinding = new Binding("wContactCategory") { Converter = new Share.Helper.Converters.OptionConverter(), ConverterParameter = Share.Global.OptionLst.AgentContactCategoryLst.OptionsWithContactTran } });
                        gridview.Columns.Add(new GridViewColumn { Header = Lang.wContactDate, DisplayMemberBinding = new Binding("wContactDateTime") });
                        gridview.Columns.Add(new GridViewColumn { Header = Lang.global_txtTelNo, DisplayMemberBinding = new Binding("wContactNumber") });
                        gridview.Columns.Add(new GridViewColumn { Header = Lang.txtCurrency, DisplayMemberBinding = new Binding("wCurrCode") { Converter = new Share.Helper.Converters.OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } });
                        gridview.Columns.Add(new GridViewColumn { Header = Lang.txtExpenseAmt, DisplayMemberBinding = new Binding("wExpenseAmt") });
                        gridview.Columns.Add(new GridViewColumn { Header = Lang.txtPreparation, DisplayMemberBinding = new Binding("wContactContent") });
                        gridview.Columns.Add(new GridViewColumn { Header = Lang.txtResult, DisplayMemberBinding = new Binding("wRemark") });

                        CreatePopup_List(new PopupListModel() {
                            pView = gridview,
                            pDataSet = new List<object>(_u.wLst),
                            pTitle = Lang.txtDetailInfo
                        });
                    } else {
                        ShowMessage(DialogType.Information, Lang.txtNoData);
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        private void onSearchAgentLstCommand() {
            UcPagerVM.PageNum = 1;
            LoadGroupLst();
        }

        private void onVisAgentLstCommand() {
            VisSearchPanel = VisSearchPanel == Visibility.Collapsed ? Visibility.Visible : Visibility.Collapsed;
        }

        private void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "SortParam")
                Sort = _UcPagerVM.SortParam;

            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    DataSetFilter(DataSet_TeamLst_FULL);
                    break;
            }
        }

        private async void LoadGroupLst() {
            try {
                this.IsBusy = true;

                GetMDTeamList_MDD_V2Rt _rt = new GetMDTeamList_MDD_V2Rt();
                _rt.pUsrRid = 10000000010060;//UsrID;
                _rt.pYearMonth = "201510";//YearMth;
                _rt.bSort = "|w" + Sort + "|";
                _rt.pPageNum = UcPagerVM.PageNum;
                _rt.pPageSize = UcPagerVM.PageSize;
                _rt.pRole = "LEADER";//Role;
                _rt.pLineGrp = _rt.pLineGrp ?? "";

                GetMDTeamList_MDD_V2Rp _rp = await __repository.GetMDTeamList_MDD_V2Async(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        DataSet_TeamLst_FULL = new ObservableCollection<GetMDTeamList_MDD_V2Result>(_rp.wLst);
                        UcPagerVM.RecordCount = DataSet_TeamLst_FULL.Count;

                        DataSetFilter(DataSet_TeamLst_FULL);
                        SelectedDataSetTeam = DataSet_TeamLst.First();
                    } else {
                        if (DataSet_TeamLst_FULL != null) {
                            DataSet_TeamLst_FULL.Clear();
                            DataSet_TeamLst.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        UcPagerVM.RecordCount = 0;
                    }

                    LoadDateTime = DateTime.UtcNow.AddHours(8);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

            } finally {
                this.IsBusy = false;
            }
        }

        void LoadData(object sender, EventArgs e) {
            OnRowSelecting?.Invoke(sender, e);
        }

        private void OnSetSortingCommand(object pData) {

            if (pData.ToString() == this.Sort.Replace("_Desc", "")) {
                if (this.Sort.Contains("_Desc"))
                    this.Sort = pData.ToString();
                else
                    this.Sort = pData.ToString() + "_Desc";

            } else {
                this.Sort = pData.ToString();
            }




            DataSetFilter(DataSet_TeamLst_FULL);
        }

        private void DataSetFilter(ObservableCollection<GetMDTeamList_MDD_V2Result> pDataSet_TeamLst_FULL) {
            if (pDataSet_TeamLst_FULL != null) {

                var sortkey = typeof(GetMDTeamList_MDD_V2Result).GetProperty(Sort.Replace("_Desc", ""));

                if (sortkey == null) {
                    sortkey = typeof(GetMDTeamList_MDD_V2Result).GetProperty("wLocation");
                }

                if (Sort.Contains("_Desc")) {
                    DataSet_TeamLst = new ObservableCollection<GetMDTeamList_MDD_V2Result>(pDataSet_TeamLst_FULL.OrderByDescending(o => sortkey.GetValue(o, null)).Skip((UcPagerVM.PageNum - 1) * UcPagerVM.PageSize).Take(UcPagerVM.PageSize));
                } else {
                    DataSet_TeamLst = new ObservableCollection<GetMDTeamList_MDD_V2Result>(pDataSet_TeamLst_FULL.OrderBy(o => sortkey.GetValue(o, null)).Skip((UcPagerVM.PageNum - 1) * UcPagerVM.PageSize).Take(UcPagerVM.PageSize));

                }
            }
        }

        private void OnCompare_Command(object sender, EventArgs e) {
            OnCompareButtonClick?.Invoke("TeamCompare", e);
        }

        private void OnKPI_Command(object sender, EventArgs e) {
            CreatePopup(typeof(View.AccountDataAnalysisV2View), "", new Model.MDPopupModel { pUsrRID = UsrID, pTeamRID = ((GetMDTeamList_MDD_V2Result)sender).wTeamRID ?? 0 }, true, ActionType.NONE, false, true, true);
        }

        private void OnCheckedCommand(object obj) {
            var _list = (GetMDTeamList_MDD_V2Result)obj;
            _list.wIsChecked = !_list.wIsChecked;
        }
    }
}