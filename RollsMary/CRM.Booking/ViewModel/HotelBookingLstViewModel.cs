using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Share.Helper;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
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
using System.Windows.Input;

namespace CRM.Booking.ViewModel {
    public class HotelBookingLstViewModel : ViewModelBase {
        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (UcPagerVM != null) {
                UcPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                UcPagerVM.Cleanup();
            }

            SearchPanelVM.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<HotelBookingLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private DateTime? __fromEndDateKey;
        private DateTime? __fromStartDateKey;
        private DateTime? __toEndDateKey;
        private DateTime? __toStartDateKey;
        private IBookingRepository __repository;
        private List<MultipleSelection<long>> __debitCounterRidXMLKeys;
        private string __debitAgentCodeInKey = string.Empty;
        private string __refNoKey = string.Empty;
        private string __regionKey = string.Empty;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private SearchPanelViewModel __searchPanelVM;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__searchPanelVM == null) {
                    // Assign ItemList later in Preload()
                    __searchPanelVM = new SearchPanelViewModel(this.FunctionCd) {
                        SearchPanelModel = new List<SearchPanelModel>()
                    };
                    __searchPanelVM.ShowShortSearchPanel();

                }
                return __searchPanelVM;
            }
            set { Set(() => SearchPanelVM, ref __searchPanelVM, value); }
        }

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel() { PageSize = 100, PageNum = 1 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }

        //Search Panel Binding
        private DataList<Option> __regionLst;
        public DataList<Option> RegionLst {
            get { return __regionLst; }
            set { Set(() => RegionLst, ref __regionLst, value); }
        }

        private DataList<Option> __serviceCounterLst;
        public DataList<Option> ServiceCounterLst {
            get { return __serviceCounterLst; }
            set { Set(() => ServiceCounterLst, ref __serviceCounterLst, value); }
        }

        private ObservableCollection<GetBookingHotelLstResult> __hotelbookingDetailsResult;
        public ObservableCollection<GetBookingHotelLstResult> HotelBookingDetailsResult {
            get { return __hotelbookingDetailsResult; }
            set { Set(() => HotelBookingDetailsResult, ref __hotelbookingDetailsResult, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        #region Custom Query
        private CustomQueryView __customQueryData;
        public CustomQueryView CustomQueryData {
            get { return __customQueryData ?? (__customQueryData = new CustomQueryView()); }
        }

        private bool __sortedCustomQueryColumnAcsc;
        public bool SortedCustomQueryColumnAcsc {
            get { return __sortedCustomQueryColumnAcsc; }
            set { Set(() => SortedCustomQueryColumnAcsc, ref __sortedCustomQueryColumnAcsc, value); }
        }

        private Option __visibleCustomQueryColumn;
        public Option VisibleCustomColumn {
            get { return __visibleCustomQueryColumn; }
            set { Set(() => VisibleCustomColumn, ref __visibleCustomQueryColumn, value); }
        }

        private string __sortedCustomQueryColumn = "";
        public string SortedCustomQueryColumn {
            get { return __sortedCustomQueryColumn; }
            set { Set(() => SortedCustomQueryColumn, ref __sortedCustomQueryColumn, value); }
        }

        private string __sortedCustomQueryColumnName = "";
        public string SortedCustomQueryColumnName {
            get { return __sortedCustomQueryColumnName; }
            set { Set(() => SortedCustomQueryColumnName, ref __sortedCustomQueryColumnName, value); }
        }
        #endregion Custom Query
        #endregion PROPERTY

        #region ICOMMAND
        private ICommand __editHotelBookingRecord;
        public ICommand EditHotelBookingRecord {
            get { return __editHotelBookingRecord ?? (__editHotelBookingRecord = new RelayCommand<object>((param) => EditHotelBooking(param))); }
        }
        #endregion

        #region CONSTRUCTOR
        public HotelBookingLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.HOTELBOOKINGLST;
            ModuleTitle = "HOTELBOOKINGLST";
            TitleName = Lang.typeHOTELBOOKINGLST_Core;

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

        public override async void Run_ResetCommand() {
            SearchPanelVM?.Reset();

            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetBookingHotelLstResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
            #endregion Custom Query

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        public override bool Before_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();
            GetFilterResult(false);
            SearchStr_Org = SearchPanelVM.GetSearchStr();
            UcPagerVM.PageNum = 1;
            //LoadData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bRowID = -1, bData = null, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.HOTELBOOKINGDTL };
            CreatePopup(typeof(HotelBookingDtlView), "", _param, true, ActionType.INSERT);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            try {
                this.IsBusy = true;

                var _rp = await Task.Factory.StartNew(() => this.LoadData(1, int.MaxValue));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0)
                    ExportToExcel.ExportFromListView<GetBookingHotelLstResult>(pListView as ListView, list);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            } finally {
                this.IsBusy = false;
            }
        }
        #endregion OVERRIDE FUNCTIONS

        #region Load Data
        private async Task LoadSearchPanelData() {
            try {
                ObservableCollection<Option> _regionLst = null;
                ObservableCollection<Option> _serviceCounterLst = null;
                ObservableCollection<Option> _statusLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(1000), // 偽等待，不要刪除，否則界面看起來不是很流暢
                        () => _regionLst = Helper.Utils.GetLookupList("REGION", true, true),
                        () => _serviceCounterLst = this.LoadServiceCounter(),
                        () => _statusLst = Helper.Utils.GetLookupList("HOTEL_BOOKING_STATUS"));
                });

                RegionLst = new DataList<Option>(_regionLst);
                ServiceCounterLst = new DataList<Option>(_serviceCounterLst);
                StatusLst = _statusLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadServiceCounter() {
            var _serviceCounterLst = new ObservableCollection<Option>();

            if (SysInfo.mServiceCounter?.Count > 0)
                _serviceCounterLst.AddRange(SysInfo.mServiceCounter.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            return _serviceCounterLst;
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Factory.StartNew(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    HotelBookingDetailsResult = new ObservableCollection<GetBookingHotelLstResult>(list);
                    UcPagerVM.RecordCount = HotelBookingDetailsResult.FirstOrDefault()?.wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    HotelBookingDetailsResult?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetBookingHotelLstRp LoadData(int pPageNum, int pPageSize) {
            var _rt = new GetBookingHotelLstRt() {
                pRefNo = __refNoKey,
                pRegion = __regionKey,
                pDebitCounterRidXML = __debitCounterRidXMLKeys.ToArray(),
                pDebitAgentCodeIn = __debitAgentCodeInKey,
                pFromStartDate = __fromStartDateKey,
                pToStartDate = __toStartDateKey,
                pFromEndDate = __fromEndDateKey,
                pToEndDate = __toEndDateKey,
                pSort = SortedCustomQueryColumn,
                bPageNum = pPageNum,
                bPageSize = pPageSize,
                pBookingStatus = SearchPanelVM.UcList3VM.Key?.Trim(),
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp,
                pFromStartDt = __fromStartDateKey?.ToString(ConstantString.STR_DATETIME),
                pToStartDt = __toStartDateKey?.ToString(ConstantString.STR_DATETIME),
                pFromEndDt = __fromEndDateKey?.ToString(ConstantString.STR_DATETIME),
                pToEndDt = __toEndDateKey?.ToString(ConstantString.STR_DATETIME),
            };

            return __repository.GetBookingHotelLst(_rt);
        }

        private GetBookingHotelLstResult[] LoadDataCallback(GetBookingHotelLstRp _rp) {
            GetBookingHotelLstResult[] list = null;
            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    list = _rp.wLst;
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp?.msg);
            }

            return list;
        }
        #endregion

        #region PROPERTY CHANGED EVENTS
        private async void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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
        #endregion EVENTS

        #region PRIVATE FUNCTIONS
        private async void EditHotelBooking(object pRecord) {
            var result = pRecord as GetBookingHotelLstResult;
            var hotelRequestResult = new GetHotelBookingRequestResult {
                wBookingRowID = result.wBookingRid,
                wNumberOfRoom = result.wQuantity,
                wStatus = result.wBookingStatus,
                RowID = result.wHotelRequestRid.GetValueOrDefault(-1)
            };
            ModelBase _param = new ModelBase() { bRowID = result.wBookingRid, bData = hotelRequestResult, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.HOTELBOOKINGDTL };
            CreatePopup(typeof(HotelBookingDtlView), "", _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private void GetFilterResult(bool pIsInit) {
            __debitAgentCodeInKey = null;
            __debitCounterRidXMLKeys = new List<MultipleSelection<long>>();
            __fromEndDateKey = null;
            __fromStartDateKey = null;
            __refNoKey = null;
            __regionKey = null;
            __toEndDateKey = null;
            __toStartDateKey = null;

            if (!pIsInit) {
                __refNoKey = SearchPanelVM.wText1;
                __regionKey = SearchPanelVM.UcList1VM.Key;
                __debitAgentCodeInKey = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn;

                SearchPanelVM.UcList2VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __debitCounterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });

                if (SearchPanelVM.UcDateTimePeriodVM.wFmDate != null)
                    __fromStartDateKey = SearchPanelVM.UcDateTimePeriodVM.wFmDate.Value.Date;

                if (SearchPanelVM.UcDateTimePeriodVM.wToDate != null)
                    __toStartDateKey = SearchPanelVM.UcDateTimePeriodVM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);

                if (SearchPanelVM.UcDateTimePeriod2VM.wFmDate != null)
                    __fromEndDateKey = SearchPanelVM.UcDateTimePeriod2VM.wFmDate.Value.Date;

                if (SearchPanelVM.UcDateTimePeriod2VM.wToDate != null)
                    __toEndDateKey = SearchPanelVM.UcDateTimePeriod2VM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);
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
                    pName = "pRefNo",
                    pControl = SearchControl.Text1,
                    pSeq = 1,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryRefNo
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pRegion",
                    pControl = SearchControl.UcList1,
                    pSeq = 2,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = RegionLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryRegion,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pDebitCounterRidXML",
                    pControl = SearchControl.UcList2,
                    pSeq = 3,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = ServiceCounterLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryDebitServiceCounter,
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.ListBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pDebitAgentCodeIn",
                    pControl = SearchControl.AgentCode,
                    pSeq = 4,
                    pVisibility = true,
                    pAgentCode_Text = Lang.txtQueryAgentCode_Display
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pFromStartDate",
                    pControl = SearchControl.DateTimePeriod,
                    pSeq = 5,
                    pVisibility = true,
                    pDatePeriod_txtDatePeriod = Lang.txtQueryStartDate,
                    pDatePeriod_IsShowDateShift = false,
                    pDatePeriod_IsShowTime = false
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pFromEndDate",
                    pControl = SearchControl.DateTimePeriod2,
                    pSeq = 6,
                    pVisibility = true,
                    pDatePeriod_txtDatePeriod = Lang.txtQueryEndDate,
                    pDatePeriod_IsShowDateShift = false,
                    pDatePeriod_IsShowTime = false
                });

            _spvm.SearchPanelModel.Add(
               new SearchPanelModel {
                   pControl = SearchControl.UcList3,
                   pUcList_ItemListName = Lang.wStatus,
                   pVisibility = true,
                   pSeq = 7,
                   pParentPanel = ParentPanel.NormalPanel,
                   pUcList_ItemList = StatusLst.ToList(),
                   pUcList_SelectionMode = SelectionMode.Single,
                   pUcList_ShowType = UcListShowType.ComboBox
               });

            // Assign ItemList later in Preload()
            // Name must be CustomQueryView
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "CustomQueryView",
                    pControl = SearchControl.UcList4,
                    pUcList_ItemListName = Lang.txtVisibleColumn,
                    pVisibility = true,
                    pSeq = 8,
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
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetBookingHotelLstResult));

            //Avoid repeating property change after StartLoadingCustomQueryView
            SearchPanelVM.PropertyChanged -= SPVM_PropertyChanged;
            SearchPanelVM.PropertyChanged += SPVM_PropertyChanged;

            if (SearchPanelVM.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() != null)
                AddPropertyChangedForColumnCheckBox();

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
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
        /// Event OnSPVMSelectedItemPropertyChanged will handle category selection
        /// However, reset will also trigger this method
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnSPVMSelectedItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetBookingHotelLstResult), "", 0, (sender as Option).Key);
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

        #endregion Custom Query
        #endregion PRIVATE FUNCTIONS
    }
}