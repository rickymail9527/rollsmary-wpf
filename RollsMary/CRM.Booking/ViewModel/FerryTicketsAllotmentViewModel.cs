using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Share.Global.Constants;
using CRM.Share.Helper;
using GalaSoft.MvvmLight.Command;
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
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {
    public class FerryTicketsAllotmentViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }

            if (__searchPanelVM != null) {
                __searchPanelVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<FerryTicketsAllotmentViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELD
        private IBookingRepository __repository;

        // 刷新操作是否已執行
        private bool __isResetSearchDone = false;

        private long? __routeRID;
        private string __status;
        private string __ticketNo;
        private string __ticketType;
        private string __initialsTkt;
        private List<MultipleSelection<long>> __counterRIDXML;
        #endregion

        #region PROPERTY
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
                    __ucPagerVM = new UcPagerViewModel() { PageSize = 100, PageNum = 1 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }

                return __ucPagerVM;
            }
        }

        private ObservableCollection<GetAllotmentsofFerryRecordResult> __ferryAllotmentLst;
        public ObservableCollection<GetAllotmentsofFerryRecordResult> FerryAllotmentLst {
            get { return __ferryAllotmentLst; }
            set { Set(() => FerryAllotmentLst, ref __ferryAllotmentLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private ObservableCollection<Option> __counterLst;
        public ObservableCollection<Option> CounterLst {
            get { return __counterLst; }
            set { Set(() => CounterLst, ref __counterLst, value); }
        }

        private ObservableCollection<Option> __routeLst;
        public ObservableCollection<Option> RouteLst {
            get { return __routeLst; }
            set { Set(() => RouteLst, ref __routeLst, value); }
        }

        private ObservableCollection<Option> __ticketTypeLst;
        public ObservableCollection<Option> TicketTypeLst {
            get { return __ticketTypeLst; }
            set { Set(() => TicketTypeLst, ref __ticketTypeLst, value); }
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

        #region ICOMMAND
        private ICommand __editCommand;
        public ICommand EditCommand {
            get { return __editCommand ?? (__editCommand = new RelayCommand<GetAllotmentsofFerryRecordResult>(Edit)); }
        }

        private ICommand __removeCommand;
        public ICommand RemoveCommand {
            get { return __removeCommand ?? (__removeCommand = new RelayCommand<GetAllotmentsofFerryRecordResult>(Remove)); }
        }
        #endregion

        #region CONSTRUCTOR
        public FerryTicketsAllotmentViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.ALLOTMENTOFFERRYRECORDLST;
            ModuleTitle = "ALLOTMENTOFFERRYRECORDLST";
            TitleName = Lang.typeALLOTMENTOFFERRYRECORDLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.SearchStr = null;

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
            var _param = new ModelBase() {
                bData = new GetAllotmentsofFerryRecordResult(),
                bActionType = ActionType.INSERT,
                bFunctionCd = ViewModelCode.ALLOTMENTOFFERRYRECORDDTL
            };
            CreatePopup(typeof(FerryTicketsAllotmentDtlView), string.Empty, _param, true, ActionType.INSERT);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_ResetCommand() {
            this.__isResetSearchDone = false;

            SearchPanelVM.Reset();

            this.ResetCustomQuery();

            // 如果ResetCustomQuery已經搜索過一次，就不再進行搜索
            if (!this.__isResetSearchDone)
                Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_SearchCommand() {
            GetFilterResult(false);
            SearchStr = SearchPanelVM.GetSearchStr();

            UcPagerVM.PageNum = 1;
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;

            var _rp = await Task.Run(() => this.LoadData(1, int.MaxValue));
            var list = this.LoadDataCallback(_rp);
            if (list?.Any() == true) {
                ExportToExcel.ExportFromListView<GetAllotmentsofFerryRecordResult>(pListView as ListView, list);
            }

            this.IsBusy = false;
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteFerryAllotment(pParam.bData as GetAllotmentsofFerryRecordResult);
        }
        #endregion

        #region PROPERTY CHANGED EVENT
        private async void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    // 翻頁時，如果搜索條件有改變，必須要輸入行動碼才能Load數據
                    if (SearchStr != SearchPanelVM.GetSearchStr()) {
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

        #region Load Data
        private async Task LoadSearchPanelData() {
            try {
                ObservableCollection<Option> _routeLst = null;
                ObservableCollection<Option> _counterLst = null;
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _ticketTypeLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(500), // 此處要加個延時，否則線程切換會導致界面卡比較長時間
                        () => _routeLst = this.LoadRouteLst(),
                        () => _counterLst = this.LoadCounterLst(),
                        () => _statusLst = Helper.Utils.GetLookupList("FERRY_TICKET_STATUS"),
                        () => _ticketTypeLst = Helper.Utils.GetLookupList(CRMConstant.FerryTicketType));
                });

                this.RouteLst = _routeLst;
                this.StatusLst = _statusLst;
                this.CounterLst = _counterLst;
                this.TicketTypeLst = _ticketTypeLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadRouteLst() {
            var _rt = new GetRouteRt {
                pStatus = "A",
                pVehicle = "FERRY",
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __repository.GetRoute(_rt);

            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            _lst.AddRange(_rp.wLst?.Select(item => new Option { Title = item.wRouteFromCode + " - " + item.wRouteFrom + (item.wIsTwoWay == 'Y' ? "<->" : "->") + item.wRouteToCode + " - " + item.wRouteTo, Key = item.RowID.ToString() }));

            return _lst;
        }

        private ObservableCollection<Option> LoadCounterLst() {
            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            _lst.AddRange(SysInfo.mServiceCounter?.Select(item => new Option { Title = item.wCode + '-' + item.wName, Key = item.RowID.ToString() }));

            return _lst;
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Run(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    FerryAllotmentLst = new ObservableCollection<GetAllotmentsofFerryRecordResult>(list);
                    FerryAllotmentLst.Where(item => item.wValidDate.GetValueOrDefault().Date == DateTime.MinValue.Date).Foreach(item => item.wValidDate = null);
                    UcPagerVM.RecordCount = list.First()?.wRecordCount ?? 0;

                    SetRoute();

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    FerryAllotmentLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetAllotmentsofFerryRecordRp LoadData(int pPageNum, int pPageSize) {
            var _rt = new GetAllotmentsofFerryRecordRt() {
                pRouteRid = __routeRID,
                pTicketType = __ticketType,
                pIsVisibleCnt = false,
                pCounterRidXML = __counterRIDXML.ToArray(),
                pTicketNo = __ticketNo,
                pInitialsTkt = __initialsTkt,
                pStatus = __status,
                bSort = SortedCustomQueryColumn,
                bPageNum = pPageNum,
                bPageSize = pPageSize,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetAllotmentsofFerryRecord(_rt);
        }

        private GetAllotmentsofFerryRecordResult[] LoadDataCallback(GetAllotmentsofFerryRecordRp _rp) {
            var _lst = default(GetAllotmentsofFerryRecordResult[]);

            if (_rp.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    _lst = _rp.wLst;

                    string _sort = UcPagerVM.SortParam ?? string.Empty;
                    if (!string.IsNullOrEmpty(_sort)) {
                        if (_sort.IndexOf("|wCounterCName_DESC|") == 0) {//wSvCtrCode
                            _lst = _lst.OrderByDescending(s => s.wCounterCName).ToArray();
                        } else if (_sort.IndexOf("|wCounterCName|") == 0) {
                            _lst = _lst.OrderBy(s => s.wCounterCName).ToArray();
                        } else if (_sort.IndexOf("|wAllotmentTicketNo_DESC|") == 0) { //wAllotmentTicketNo
                            _lst = _lst.OrderByDescending(s => s.wAllotmentTicketNo).ToArray();
                        } else if (_sort.IndexOf("|wAllotmentTicketNo|") == 0) {
                            _lst = _lst.OrderBy(s => s.wAllotmentTicketNo).ToArray();
                        } else if (_sort.IndexOf("|wValidDate_DESC|") == 0) {//wValidDate
                            _lst = _lst.OrderByDescending(s => s.wValidDate).ToArray();
                        } else if (_sort.IndexOf("|wValidDate|") == 0) {
                            _lst = _lst.OrderBy(s => s.wValidDate).ToArray();
                        } else if (_sort.IndexOf("|wTicketTypeCode_DESC|") == 0) { //wTicketTypeCode
                            _lst = _lst.OrderByDescending(s => s.wTicketTypeCode).ToArray();
                        } else if (_sort.IndexOf("|wTicketTypeCode|") == 0) {
                            _lst = _lst.OrderBy(s => s.wTicketTypeCode).ToArray();
                        } else if (_sort.IndexOf("|wRoute_DESC|") == 0) { //wRoute
                            _lst = _lst.OrderByDescending(s => s.wRoute).ToArray();
                        } else if (_sort.IndexOf("|wRoute|") == 0) {
                            _lst = _lst.OrderBy(s => s.wRoute).ToArray();
                        } else if (_sort.IndexOf("|wFerryClassCode_DESC|") == 0) { //wFerryClass
                            _lst = _lst.OrderByDescending(s => s.wFerryClassCode).ToArray();
                        } else if (_sort.IndexOf("|wFerryClassCode|") == 0) {
                            _lst = _lst.OrderBy(s => s.wFerryClassCode).ToArray();
                        } else if (_sort.IndexOf("|wPrice_DESC|") == 0) { //wAmount
                            _lst = _lst.OrderByDescending(s => s.wAmount).ToArray();
                        } else if (_sort.IndexOf("|wPrice|") == 0) {
                            _lst = _lst.OrderBy(s => s.wAmount).ToArray();
                        } else if (_sort.IndexOf("|wAllotmentStatusCode_DESC|") == 0) { //wStatus
                            _lst = _lst.OrderByDescending(s => s.wAllotmentStatusCode).ToArray();
                        } else if (_sort.IndexOf("|wAllotmentStatusCode|") == 0) {
                            _lst = _lst.OrderBy(s => s.wAllotmentStatusCode).ToArray();
                        } else if (_sort.IndexOf("|wUpdByCName_DESC|") == 0) { //wUpdBy
                            _lst = _lst.OrderByDescending(s => s.wUpdByCName).ToArray();
                        } else if (_sort.IndexOf("|wUpdByCName|") == 0) {
                            _lst = _lst.OrderBy(s => s.wUpdByCName).ToArray();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

            return _lst;
        }

        private void SetRoute() {
            var _routeFromName = string.Empty;
            var _routeToName = string.Empty;
            var _symbol = string.Empty;

            FerryAllotmentLst?.Foreach(item => {
                _routeFromName = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "FERRY_ROUTE_LOCATION" && x.wCode == item.wRouteFrom)?.wTitle;
                _routeToName = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "FERRY_ROUTE_LOCATION" && x.wCode == item.wRouteTo)?.wTitle;
                _symbol = item.wIsTwoWay == 'Y' ? "<->" : "->";

                item.wRoute = item.wRouteFrom + ' ' + _routeFromName + _symbol + item.wRouteTo + ' ' + _routeToName;
            });
        }
        #endregion

        #region PRIVATE FUNCTION
        private async void Edit(GetAllotmentsofFerryRecordResult result) {
            var _param = new ModelBase() {
                bRowID = result.RowID,
                bData = result,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.ALLOTMENTOFFERRYRECORDLST
            };
            CreatePopup(typeof(FerryTicketsAllotmentDtlView), string.Empty, _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private void Remove(GetAllotmentsofFerryRecordResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result });
            }
        }

        private async void OnDeleteFerryAllotment(GetAllotmentsofFerryRecordResult result) {
            try {
                // Check經手人，如果沒有，提示經手人錯誤
                long pUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                if (pUpdBy <= 0)
                    throw new ArgumentException(Lang.global_msgMissActionCode);

                this.IsBusy = true;

                var _rt = new SetAllotmentsofFerryRecordRt {
                    bActionType = 'D',
                    bNonceToken = Guid.NewGuid().ToString(),
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };
                _rt.pLst = new[] {
                    new SetAllotmentsofFerryRecordResult {
                        RowID = result.RowID,
                        wAllotmentStatus = result.wAllotmentStatusCode,
                        wStatus = 'T',
                        wUpdBy = pUpdBy,
                        wUpdDt = DateTime.Now
                    }
                };

                var _rp = await Task.Run(() => __repository.SetAllotmentsofFerryRecord(_rt, ActionType.DELETE));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Ferry Ticket Allotment Delete", _rp.msg));
                } else {
                    await this.LoadData();
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Ferry Ticket Allotment Delete", e.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void GetFilterResult(bool pIsInit) {
            __initialsTkt = null;
            __routeRID = null;
            __status = null;
            __ticketNo = null;
            __ticketType = null;
            __counterRIDXML = new List<MultipleSelection<long>>();

            if (!pIsInit) {
                __initialsTkt = SearchPanelVM.wText1;
                __routeRID = SearchPanelVM.UcList1VM.Key.TryParse<long>();
                __status = SearchPanelVM.UcList3VM.Key;
                __ticketNo = SearchPanelVM.wText2;
                __ticketType = SearchPanelVM.UcList2VM.Key;

                SearchPanelVM.UcList4VM.ItemList.Where(item => item.IsSelected).Foreach(item => { __counterRIDXML.Add(new MultipleSelection<long>() { SelectionItem = item.Key.TryParse<long>() }); });
            }
        }

        private SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                ItemList = new DataList<Option>(),
                SelectedItem = new Option(),
                SearchPanelModel = new List<SearchPanelModel>(),
                ItemListConfig = true
            };

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pRouteRid",
                    pControl = SearchControl.UcList1,
                    pSeq = 1,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemListName = Lang.wRoute,
                    pUcList_ItemList = RouteLst.ToList(),
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pTicketType",
                    pControl = SearchControl.UcList2,
                    pSeq = 2,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemListName = Lang.wFerryTicketType,
                    pUcList_ItemList = TicketTypeLst.ToList(),
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pStatus",
                    pControl = SearchControl.UcList3,
                    pVisibility = true,
                    pSeq = 3,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemListName = Lang.wStatus,
                    pUcList_ItemList = StatusLst.ToList(),
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox,
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pCounterRidXML",
                    pControl = SearchControl.UcList4,
                    pVisibility = true,
                    pSeq = 4,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemListName = Lang.wRoomAllotmentServiceCounter,
                    pUcList_ItemList = CounterLst.ToList(),
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.ListBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pInitialsTkt",
                    pControl = SearchControl.Text1,
                    pSeq = 5,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.wFirstAlphabetoftheTktAllotment,
                    pIsEnable = true
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pTicketNo",
                    pControl = SearchControl.Text2,
                    pSeq = 6,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.wTicketNo,
                    pIsEnable = true
                });

            // Assign ItemList later in Preload()
            // Name must be CustomQueryView
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "CustomQueryView",
                    pControl = SearchControl.UcList5,
                    pUcList_ItemListName = Lang.txtVisibleColumn,
                    pVisibility = true,
                    pSeq = 7,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = new List<Option>(),
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.CheckBox
                });

            return _spvm;
        }
        #endregion

        #region Custom Query
        private void SetCustomQuery() {
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList5VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList5VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetAllotmentsofFerryRecordResult));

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
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetAllotmentsofFerryRecordResult));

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
            var _spvm = sender as SearchPanelViewModel;
            if (e.PropertyName != "SelectedItem" || _spvm.SelectedItem == null)
                return;

            _spvm.SelectedItem.PropertyChanged -= OnSPVMSelectedItemPropertyChanged;
            _spvm.SelectedItem.PropertyChanged += OnSPVMSelectedItemPropertyChanged;
        }

        /// <summary>
        /// Event OnSPVMSelectedItemPropertyChanged will handle category selection
        /// However, reset will also trigger this method
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnSPVMSelectedItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetAllotmentsofFerryRecordResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

                SearchPanelVM.RefreshLayout();

                if (!this.__isResetSearchDone)
                    Run_Base_Command(CommandLst.SearchCommand);

                this.__isResetSearchDone = true;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            try {
                foreach (var item in SearchPanelVM.UcList5VM.ItemList.ToList()) {
                    item.PropertyChanged -= OnUcList5VMItemPropertyChanged;
                    item.PropertyChanged += OnUcList5VMItemPropertyChanged;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Event OnUcList5VMItemPropertyChanged will listen to all column check boxes
        /// It will also be useful when initialize the column check boxes list
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnUcList5VMItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                VisibleCustomColumn = null;
                VisibleCustomColumn = sender as Option;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }
        #endregion
    }
}
