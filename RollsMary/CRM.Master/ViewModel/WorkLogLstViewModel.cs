using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.Helper;
using CRM.Share.Model;
using CRM.Share.View;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Helper.Report;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using System.Windows.Controls;

namespace CRM.Master.ViewModel {
    public sealed class WorkLogLstViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            this.UcPagerVM.Cleanup();
            this.SearchPanelVM.Cleanup();

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<WorkLogLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        private IMasterRepository __repository;
        private DateTime? __fromDateKey = DateTime.MinValue;
        private DateTime? __toDateKey = DateTime.MaxValue;
        private string __deptCdKey = string.Empty;
        private string __relatedAgentCodeInKey = string.Empty;
        private List<MultipleSelection<long>> __counterRidXMLKeys;
        private List<MultipleSelection<string>> __taskSheetStatusXMLKeys;
        #endregion

        #region Data Binding
        private SearchPanelViewModel __searchPanelVM;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__searchPanelVM == null) {
                    __searchPanelVM = new SearchPanelViewModel(this.FunctionCd) {
                        SearchPanelModel = new List<SearchPanelModel>()
                    };
                    __searchPanelVM.ShowShortSearchPanel();
                }

                return __searchPanelVM;
            }
            private set { Set(() => SearchPanelVM, ref __searchPanelVM, value); }
        }

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel { PageNum = 1 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }

        private ObservableCollection<GetTaskSheetLstResult> __workLogLst;
        public ObservableCollection<GetTaskSheetLstResult> WorkLogLst {
            get { return __workLogLst ?? (__workLogLst = new ObservableCollection<GetTaskSheetLstResult>()); }
            set { Set(() => WorkLogLst, ref __workLogLst, value); }
        }

        private ObservableCollection<Option> __departmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return __departmentLst; }
            set { Set(() => DepartmentLst, ref __departmentLst, value); }
        }

        private ObservableCollection<Option> __serviceCounterLst;
        public ObservableCollection<Option> ServiceCounterLst {
            get { return __serviceCounterLst; }
            set { Set(() => ServiceCounterLst, ref __serviceCounterLst, value); }
        }

        private ObservableCollection<Option> __taskSheetStatusLst;
        public ObservableCollection<Option> TaskSheetStatusLst {
            get { return __taskSheetStatusLst; }
            set { Set(() => TaskSheetStatusLst, ref __taskSheetStatusLst, value); }
        }

        #region Custom Query
        private CustomQueryView __customQueryData;
        public CustomQueryView CustomQueryData {
            get { return __customQueryData ?? (__customQueryData = new CustomQueryView()); }
        }

        private Option __visibleCustomQueryColumn;
        public Option VisibleCustomColumn {
            get { return __visibleCustomQueryColumn; }
            set { Set(() => VisibleCustomColumn, ref __visibleCustomQueryColumn, value); }
        }

        private string __sortedCustomQueryColumn = string.Empty;
        public string SortedCustomQueryColumn {
            get { return __sortedCustomQueryColumn; }
            set { Set(() => SortedCustomQueryColumn, ref __sortedCustomQueryColumn, value); }
        }

        private bool __sortedCustomQueryColumnAcsc;
        public bool SortedCustomQueryColumnAcsc {
            get { return __sortedCustomQueryColumnAcsc; }
            set { Set(() => SortedCustomQueryColumnAcsc, ref __sortedCustomQueryColumnAcsc, value); }
        }

        private string __sortedCustomQueryColumnName = string.Empty;
        public string SortedCustomQueryColumnName {
            get { return __sortedCustomQueryColumnName; }
            set { Set(() => SortedCustomQueryColumnName, ref __sortedCustomQueryColumnName, value); }
        }
        #endregion
        #endregion

        #region CONSTRUCTOR
        public WorkLogLstViewModel(IMasterRepository repository) {
            __repository = repository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            this.FunctionCd = ViewModelCode.WORK_LOGBOOK;
            ModuleTitle = "WORK_LOGBOOK";
            this.TitleName = Lang.typeCRM_UCTASKSHEETLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadSearchPanelData();
            this.SetCustomQuery();
            this.SearchPanelVM.ShowShortSearchPanel();

            this.IsBusy = false;

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_AddCommand() {
            ModelBase param = new TaskSheetModel() { bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            CreatePopup(typeof(TaskSheetDtlView), ViewModelCode.WORK_LOGBOOK, param, true, ActionType.INSERT);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_ResetCommand() {
            this.ResetCustomQuery();
        }

        public override void Run_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();
            GetFilterResult(false);
            SearchStr_Org = SearchPanelVM.GetSearchStr();
            UcPagerVM.PageNum = 1;
        }

        public async override void Real_Run_ListViewExportAllCommand(object pListView) {
            try {
                this.IsBusy = true;

                var _rp = await Task.Factory.StartNew(() => this.LoadData(1, int.MaxValue));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0)
                    ExportToExcel.ExportFromListView<GetTaskSheetLstResult>(pListView as ListView, list);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        // 报表
        public async override void Run_ExportCommand() {
            try {
                this.IsBusy = true;

                GetFilterResult(false);

                var _rt = new GetRptTaskSheetRt {
                    pDeptCd = __deptCdKey,
                    pCounterRid = string.Join(",", __counterRidXMLKeys.Select(item => item.SelectionItem)),
                    pAgentCodeIn = __relatedAgentCodeInKey,
                    pFromDate = __fromDateKey,
                    pToDate = __toDateKey,
                    pTaskSheetStatus = string.Join(",", __taskSheetStatusXMLKeys.Select(item => item.SelectionItem)),
                    pLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                var _rp = await Task.Factory.StartNew(() => this.__repository.GetRptTaskSheet(_rt));

                if (_rp.msg == "OK") {
                    if (_rp.wData?.Length > 0) {
                        Open_Files(_rp.wData, FunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception e) {
                this.ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            } finally {
                this.IsBusy = false;
            }
        }
        #endregion

        #region PROEPRTY CHANGED EVENTS
        private async void UcPagerVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != SearchPanelVM.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        this.IsBusy = true;
                        await this.LoadData();
                        this.IsBusy = false;
                    }
                    break;
            }
        }
        #endregion

        #region EVENTS
        public async void EditWorkLog(GetTaskSheetLstResult log) {
            if (log != null) {
                ModelBase param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd, bRowID = log.RowID };
                CreatePopup(typeof(TaskSheetDtlView), ViewModelCode.WORK_LOGBOOK, param, true, ActionType.UPDATE);

                this.IsBusy = true;
                await this.LoadData();
                this.IsBusy = false;
            }
        }
        #endregion

        #region ASYNC CALL
        private async Task LoadSearchPanelData() {
            try {
                ObservableCollection<Option> _serviceCounterLst = null;
                ObservableCollection<Option> _departmentLst = null;
                ObservableCollection<Option> _taskSheetStatulsLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(500),
                        () => _serviceCounterLst = this.LoadServiceCounter(),
                        () => _departmentLst = this.LoadDepartment(),
                        () => _taskSheetStatulsLst = Helper.Utils.GetLookupList("TASKSHEET_STATUS", false));
                });

                ServiceCounterLst = _serviceCounterLst;
                DepartmentLst = _departmentLst;
                TaskSheetStatusLst = _taskSheetStatulsLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadDepartment() {
            var _departmentLst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } };
            _departmentLst.AddRange(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDeptWithCode);

            return _departmentLst;
        }

        private ObservableCollection<Option> LoadServiceCounter() {
            var _serviceCounterLst = new ObservableCollection<Option>();
            _serviceCounterLst.AddRange(SysInfo.mServiceCounter?.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            return _serviceCounterLst;
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Factory.StartNew(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    WorkLogLst = new ObservableCollection<GetTaskSheetLstResult>(list);
                    UcPagerVM.RecordCount = WorkLogLst.FirstOrDefault()?.wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    WorkLogLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                this.ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetWorkLogRp LoadData(int pPageNum, int pPageSize) {
            var rt = new GetWorkLogRt {
                pDeptCd = __deptCdKey,
                pCounterRidXML = __counterRidXMLKeys.ToArray(),
                pRelatedAgentCodeIn = __relatedAgentCodeInKey,
                pFromDate = __fromDateKey,
                pToDate = __toDateKey,
                pTaskSheetStatusXML = __taskSheetStatusXMLKeys.ToArray(),
                pSort = SortedCustomQueryColumn,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageSize = pPageSize,
                bPageNum = pPageNum,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetWorkLog(rt);
        }

        private GetTaskSheetLstResult[] LoadDataCallback(GetWorkLogRp _rp) {
            GetTaskSheetLstResult[] _list = null;

            if (_rp.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    _list = _rp.wLst;
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

            return _list;
        }
        #endregion

        #region PRIVATE FUNCTION
        private void GetFilterResult(bool pIsInit) {
            __taskSheetStatusXMLKeys = new List<MultipleSelection<string>>();
            __relatedAgentCodeInKey = null;
            __counterRidXMLKeys = new List<MultipleSelection<long>>();
            __toDateKey = null;
            __fromDateKey = null;
            __deptCdKey = null;

            if (!pIsInit) {
                __deptCdKey = SearchPanelVM.UcList1VM.Key;
                __relatedAgentCodeInKey = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn;

                if (SearchPanelVM.UcDateTimePeriodVM.wFmDate != null)
                    __fromDateKey = SearchPanelVM.UcDateTimePeriodVM.wFmDate.Value.Date;

                if (SearchPanelVM.UcDateTimePeriodVM.wToDate != null)
                    __toDateKey = SearchPanelVM.UcDateTimePeriodVM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);

                SearchPanelVM.UcList2VM.ItemList.Where(item => item.IsSelected).Foreach(item => { __counterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(item.Key) }); });

                SearchPanelVM.UcList3VM.ItemList.Where(item => item.IsSelected).Foreach(item => { __taskSheetStatusXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = item.Key }); });
            }
        }

        private SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                SearchPanelModel = new List<SearchPanelModel>(),
                ItemList = new DataList<Option>(),
                SelectedItem = new Option(),
                ItemListConfig = true
            };

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pDeptCd",
                    pControl = SearchControl.UcList1,
                    pSeq = 1,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = DepartmentLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryDepartment,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pCounterRidXML",
                    pControl = SearchControl.UcList2,
                    pSeq = 2,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = ServiceCounterLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryServiceCounterName,
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.ListBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pDate",
                    pControl = SearchControl.DateTimePeriod,
                    pSeq = 3,
                    pVisibility = true,
                    pDatePeriod_txtDatePeriod = Lang.txtQueryWorkLogDate,
                    pDatePeriod_IsShowDateShift = false,
                    pDatePeriod_IsShowTime = false
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pRelateAgentCodeIn",
                    pControl = SearchControl.AgentCode,
                    pSeq = 4,
                    pVisibility = true,
                    pAgentCode_Text = Lang.txtQueryReqAgentCode_Display,

                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pTaskSheetStatusXML",
                    pControl = SearchControl.UcList3,
                    pUcList_ItemListName = Lang.txtQueryTaskSheetStatus,
                    pVisibility = true,
                    pSeq = 5,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = TaskSheetStatusLst.ToList(),
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.ListBox
                });

            // Assign ItemList later in Preload()
            // Name must be CustomQueryView
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "CustomQueryView",
                    pControl = SearchControl.UcList4,
                    pUcList_ItemListName = Lang.txtVisibleColumn,
                    pVisibility = true,
                    pSeq = 6,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = new List<Option>(),
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.CheckBox
                });

            _spvm.UcAgentCodeVM.IsPopup = false;
            _spvm.UcAgentCodeVM.IsShowAgentRemark = false;

            return _spvm;
        }

        #region Custom Query
        private void SetCustomQuery() {
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList4VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList4VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetTaskSheetLstResult));

            //Avoid repeating property change after StartLoadingCustomQueryView
            SearchPanelVM.PropertyChanged -= SPVM_PropertyChanged;
            SearchPanelVM.PropertyChanged += SPVM_PropertyChanged;

            if (SearchPanelVM.ItemList.FirstOrDefault(item => item.IsSelected) != null)
                AddPropertyChangedForColumnCheckBox();

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.FirstOrDefault(item => item.IsSelected) == null);
        }

        private void ResetCustomQuery() {
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetTaskSheetLstResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.FirstOrDefault(item => item.IsSelected) == null);
        }

        /// <summary>
        /// Event SPVM_PropertyChanged will handle spvm property notification
        /// This must be created before event OnSPVMSelectedItemPropertyChanged so that category notification can be received
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void SPVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            SearchPanelViewModel _item = sender as SearchPanelViewModel;
            if (e.PropertyName != "SelectedItem" || _item.SelectedItem == null)
                return;

            _item.SelectedItem.PropertyChanged -= OnSPVMSelectedItemPropertyChanged;
            _item.SelectedItem.PropertyChanged += OnSPVMSelectedItemPropertyChanged;
        }

        /// <summary>
        /// Event OnSPVMSelectedItemPropertyChanged will handle category selection
        /// However, reset will also trigger this method
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnSPVMSelectedItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetTaskSheetLstResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

                Run_Base_Command(CommandLst.SearchCommand);
                SearchPanelVM.RefreshLayout();
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            try {
                foreach (Option _item in SearchPanelVM.UcList4VM.ItemList.ToList()) {
                    _item.PropertyChanged -= OnUcList4VMItemPropertyChanged;
                    _item.PropertyChanged += OnUcList4VMItemPropertyChanged;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Event OnUcList4VMItemPropertyChanged will listen to all column check boxes
        /// It will also be useful when initialize the column check boxes list
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnUcList4VMItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                VisibleCustomColumn = null;
                VisibleCustomColumn = sender as Option;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }
        #endregion
        #endregion
    }
}
