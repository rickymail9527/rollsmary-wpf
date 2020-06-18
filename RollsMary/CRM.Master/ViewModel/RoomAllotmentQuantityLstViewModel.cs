using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Master.View;
using CRM.Share.Global.OptionLst;
using CRM.Share.Helper;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper;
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
using System.Windows.Input;

namespace CRM.Master.ViewModel {
    public class RoomAllotmentQuantityLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoomAllotmentQuantityLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        private IMasterRepository __repository;
        private GetHotelRoomLstResult[] __hotelRoomLst;

        // 刷新操作是否已執行
        private bool __isResetSearchDone = false;

        private long? __hotelRID = 0;
        private long? __roomRID = 0;
        private long? __allotmentGroupRID = 0;
        private char? __status = ' ';
        private char? __isSpecialDate = ' ';
        private DateTime? __startDate;
        private List<MultipleSelection<long>> __counterRid;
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
                    __ucPagerVM = new UcPagerViewModel() { PageNum = 1, PageSize = 100 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }

                return __ucPagerVM;
            }
        }

        private ObservableCollection<GetAllotmentHotelLstResult> __roomAllotmentQuantityLst;
        public ObservableCollection<GetAllotmentHotelLstResult> RoomAllotmentQuantityLst {
            get { return __roomAllotmentQuantityLst ?? (__roomAllotmentQuantityLst = new ObservableCollection<GetAllotmentHotelLstResult>()); }
            set { Set(() => RoomAllotmentQuantityLst, ref __roomAllotmentQuantityLst, value); }
        }

        private ObservableCollection<Option> __hotelLst;
        public ObservableCollection<Option> HotelLst {
            get { return __hotelLst; }
            set { Set(() => HotelLst, ref __hotelLst, value); }
        }

        private ObservableCollection<Option> __roomLst;
        public ObservableCollection<Option> RoomLst {
            get { return __roomLst; }
            set { Set(() => RoomLst, ref __roomLst, value); }
        }

        private ObservableCollection<Option> __allotmentGroupLst;
        public ObservableCollection<Option> AllotmentGroupLst {
            get { return __allotmentGroupLst; }
            set { Set(() => AllotmentGroupLst, ref __allotmentGroupLst, value); }
        }

        private ObservableCollection<Option> __isSpecialDateLst;
        public ObservableCollection<Option> IsSpecialDateLst {
            get { return __isSpecialDateLst; }
            set { Set(() => IsSpecialDateLst, ref __isSpecialDateLst, value); }
        }

        private ObservableCollection<Option> __counterLst;
        public ObservableCollection<Option> CounterLst {
            get { return __counterLst; }
            set { Set(() => CounterLst, ref __counterLst, value); }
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
            get { return __editCommand ?? (__editCommand = new RelayCommand<GetAllotmentHotelLstResult>(Edit)); }
        }

        private ICommand __removeCommand;
        public ICommand RemoveCommand {
            get { return __removeCommand ?? (__removeCommand = new RelayCommand<GetAllotmentHotelLstResult>(Remove)); }
        }
        #endregion

        #region CONSTRUCTOR
        public RoomAllotmentQuantityLstViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.ROOMALLOTMENTQTYLST;
            ModuleTitle = "ROOMALLOTMENTQTYLST";
            TitleName = Lang.typeROOMALLOTMENTQUANTITYLST_Core;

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
            var _param = new ModelBase {
                bData = RoomAllotmentQuantityLst,
                bActionType = ActionType.INSERT,
                bFunctionCd = ViewModelCode.ROOMALLOTMENTQTYDTL
            };
            CreatePopup(typeof(RoomAllotmentQuantityDtlView), string.Empty, _param, true, ActionType.UPDATE);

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

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteRoomAllotmentQuantity(pParam.bData as GetAllotmentHotelLstResult);
        }
        #endregion

        #region PROPERTY CHANGED EVENTS
        private async void UcPagerVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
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
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _counterLst = null;
                ObservableCollection<Option> _isSpecialDateLst = null;
                ObservableCollection<Option> _hotelLst = null;
                ObservableCollection<Option> _roomLst = null;
                ObservableCollection<Option> _allotmentGroupLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(500), // 此處要加個延時，否則線程切換會導致界面卡比較長時間
                        () => _statusLst = LookupLst.Get("COMMON_STATUS"),
                        () => _counterLst = this.LoadCounter(),
                        () => _isSpecialDateLst = this.LoadIsSpecialDate(),
                        () => _hotelLst = this.LoadHotel(),
                        () => _roomLst = this.LoadRoom(__hotelRID),
                        () => _allotmentGroupLst = this.LoadAllotmentGroup());
                });

                StatusLst = _statusLst;
                CounterLst = _counterLst;
                IsSpecialDateLst = _isSpecialDateLst;
                HotelLst = _hotelLst;
                RoomLst = _roomLst;
                AllotmentGroupLst = _allotmentGroupLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadCounter() {
            var _lst = new ObservableCollection<Option>();
            _lst.AddRange(SysInfo.mServiceCounter?.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            return _lst;
        }

        private ObservableCollection<Option> LoadIsSpecialDate() {
            var _lst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = string.Empty } };
            _lst.AddRange(CRMYesNoOptionLst.Options);

            return _lst;
        }

        private ObservableCollection<Option> LoadHotel() {
            var _rt = new GetHotelLstRt {
                pStatus = 'A',
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetHotelLst(_rt);

            var _lst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = "0" } };
            _lst.AddRange(_rp?.wLst?.Select(item => new Option { Title = item.wHotelCode + " - " + item.wName, Key = item.RowID.ToString() }).OrderBy(item => item.Title));

            return _lst;
        }

        private ObservableCollection<Option> LoadRoom(long? pHotelRid) {
            // 只load一次
            if (this.__hotelRoomLst?.Any() != true) {
                var _rt = new GetHotelRoomLstRt() {
                    pStatus = 'A',
                    bPageNum = 1,
                    bPageSize = int.MaxValue,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = __repository.GetHotelRoomLst(_rt);
                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0)
                    this.__hotelRoomLst = _rp.wLst;
            }

            var _lst = new ObservableCollection<Option> { new Option() { Title = string.Empty, Key = "0" } };
            _lst.AddRange(this.__hotelRoomLst?.Where(item => item.wHotelRid == pHotelRid).Select(item => new Option { Title = item.wHotelEname + " - " + item.wName, Key = item.RowID.ToString() }));

            return _lst;
        }

        private ObservableCollection<Option> LoadAllotmentGroup() {
            var _rt = new GetRoomAllotmentLstRt() {
                pStatus = "A",
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __repository.GetRoomAllotmentLst(_rt);

            var _lst = new ObservableCollection<Option>() { new Option() { Title = string.Empty, Key = "0" } };
            _lst.AddRange(_rp?.wLst?.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            return _lst;
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Run(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    RoomAllotmentQuantityLst = new ObservableCollection<GetAllotmentHotelLstResult>(list);
                    UcPagerVM.RecordCount = list.First()?.wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    RoomAllotmentQuantityLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetAllotmentHotelLstRp LoadData(int pPageNum, int pPageSize) {
            var _rt = new GetAllotmentHotelLstRt() {
                pHotelRID = __hotelRID,
                pRoomRID = __roomRID,
                pAllotmentGroupRID = __allotmentGroupRID,
                pIsSpecialDate = __isSpecialDate,
                pCounterRidXML = __counterRid.ToArray(),
                pStartDate = __startDate,
                pStatus = __status,
                bPageNum = pPageNum,
                bPageSize = pPageSize,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetAllotmentHotelLst(_rt);
        }

        private GetAllotmentHotelLstResult[] LoadDataCallback(GetAllotmentHotelLstRp _rp) {
            var _lst = default(GetAllotmentHotelLstResult[]);

            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    _lst = _rp.wLst;

                    string _sort = UcPagerVM.SortParam ?? string.Empty;
                    if (!string.IsNullOrEmpty(_sort)) {
                        if (_sort.IndexOf("|txtHotelName_DESC|") == 0) {//wHotelName
                            _lst = _lst.OrderByDescending(s => s.wHotelName).ToArray();
                        } else if (_sort.IndexOf("|txtHotelName|") == 0) {
                            _lst = _lst.OrderBy(s => s.wHotelName).ToArray();
                        } else if (_sort.IndexOf("|txtRoom_DESC|") == 0) {//wRoomName
                            _lst = _lst.OrderByDescending(s => s.wRoomName).ToArray();
                        } else if (_sort.IndexOf("|txtRoom|") == 0) {//
                            _lst = _lst.OrderBy(s => s.wRoomName).ToArray();
                        } else if (_sort.IndexOf("|wStartDate_DESC|") == 0) { //wStartDate
                            _lst = _lst.OrderByDescending(s => s.wStartDt).ToArray();
                        } else if (_sort.IndexOf("|wStartDate|") == 0) {
                            _lst = _lst.OrderBy(s => s.wStartDt).ToArray();
                        } else if (_sort.IndexOf("|wEndDate_DESC|") == 0) { //wEndDate
                            _lst = _lst.OrderByDescending(s => s.wEndDt).ToArray();
                        } else if (_sort.IndexOf("|wEndDate|") == 0) {
                            _lst = _lst.OrderBy(s => s.wEndDt).ToArray();
                        } else if (_sort.IndexOf("|wStatus_DESC|") == 0) { //wStatus
                            _lst = _lst.OrderByDescending(s => s.wStatus).ToArray();
                        } else if (_sort.IndexOf("|wStatus|") == 0) {
                            _lst = _lst.OrderBy(s => s.wStatus).ToArray();
                        } else if (_sort.IndexOf("|wSeqNo_DESC|") == 0) { //wSeqNo
                            _lst = _lst.OrderByDescending(s => s.wSeqNo).ToArray();
                        } else if (_sort.IndexOf("|wSeqNo|") == 0) {
                            _lst = _lst.OrderBy(s => s.wSeqNo).ToArray();
                        } else if (_sort.IndexOf("|wCreateDate_DESC|") == 0) { //wCrtDt
                            _lst = _lst.OrderByDescending(s => s.wCrtDt).ToArray();
                        } else if (_sort.IndexOf("|wCreateDate|") == 0) {
                            _lst = _lst.OrderBy(s => s.wCrtDt).ToArray();
                        } else if (_sort.IndexOf("|wUpdBy_DESC|") == 0) { //wUpdBy
                            _lst = _lst.OrderByDescending(s => s.wUpdBy).ToArray();
                        } else if (_sort.IndexOf("|wUpdBy|") == 0) {
                            _lst = _lst.OrderBy(s => s.wUpdBy).ToArray();
                        } else if (_sort.IndexOf("|wUpdDt_DESC|") == 0) { //wUpdDt
                            _lst = _lst.OrderByDescending(s => s.wUpdDt).ToArray();
                        } else if (_sort.IndexOf("|wUpdDt") == 0) {
                            _lst = _lst.OrderBy(s => s.wUpdDt).ToArray();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

            return _lst;
        }
        #endregion

        #region PRIVATE FUNCTIONS
        private async void Edit(GetAllotmentHotelLstResult result) {
            var _param = new ModelBase() {
                bRowID = result.RowID,
                bData = result,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.ROOMALLOTMENTQTYDTL
            };
            CreatePopup(typeof(RoomAllotmentQuantityDtlView), string.Empty, _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private void Remove(GetAllotmentHotelLstResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result });
            }
        }

        private async void OnDeleteRoomAllotmentQuantity(GetAllotmentHotelLstResult result) {
            try {
                // Check經手人，如果沒有，提示經手人錯誤
                long pUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                if (pUpdBy <= 0) {
                    throw new ArgumentException(Lang.global_msgMissActionCode);
                } else {
                    this.IsBusy = true;

                    var _rt = new ActionAllotmentHotelRt {
                        bActionType = 'D',
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp,
                    };
                    _rt.pAllotmentHotelResult = new SetAllotmentHotelResult {
                        RowID = result.RowID,
                        wHotelRid = result.wHotelRid,
                        wRoomRid = result.wRoomRid,
                        wIsSpecialDate = result.wIsSpecialDate,
                        wStartDate = result.wStartDt,
                        wEndDate = result.wEndDt,
                        wSeqNo = result.wSeqNo,
                        wStatus = 'T',
                        wCrtDt = DateTime.Now,
                        wCrtBy = base.UpdateUserRid ?? 0,
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wUpdDt = DateTime.Now
                    };
                    _rt.pAllotmentHotelDtlResults = new SetAllotmentHotelDtlResult[0];

                    var _rp = await Task.Run(() => __repository.ActionAllotmentHotel(_rt, ActionType.DELETE));
                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Room Allotment Quantity Delete", _rp.msg));
                    } else {
                        await this.LoadData();
                    }
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Room Allotment Quantity Delete", e.Message));
            } finally {
                this.IsBusy = false;
            }
        }

        private void GetFilterResult(bool pIsInit) {
            __allotmentGroupRID = null;
            __counterRid = new List<MultipleSelection<long>>();
            __hotelRID = null;
            __isSpecialDate = null;
            __roomRID = null;
            __startDate = null;
            __status = null;

            if (!pIsInit) {
                __allotmentGroupRID = SearchPanelVM.UcList3VM.Key.TryParse<long>();
                __hotelRID = SearchPanelVM.UcList1VM.Key.TryParse<long>();
                __isSpecialDate = SearchPanelVM.UcList5VM.Key.IsNull(" ")[0];
                __roomRID = SearchPanelVM.UcList2VM.Key.TryParse<long>();
                __status = SearchPanelVM.UcList6VM.Key.IsNull(" ")[0];
                __startDate = SearchPanelVM.UcDateVM.wDate?.Date;

                SearchPanelVM.UcList4VM.ItemList.Where(item => item.IsSelected).Foreach(item => __counterRid.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(item.Key) }));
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
                    pName = "pHotelRid",
                    pControl = SearchControl.UcList1,
                    pSeq = 1,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = HotelLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryHotelName,
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pRoomRid",
                    pControl = SearchControl.UcList2,
                    pSeq = 2,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = RoomLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryRoomName,
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pAllotmentGroupRid",
                    pControl = SearchControl.UcList3,
                    pSeq = 3,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = AllotmentGroupLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryRoomAllotmentName,
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pCounterRidXML",
                    pControl = SearchControl.UcList4,
                    pSeq = 4,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = CounterLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryCounterRidByName,
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.ListBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pIsSepcialDate",
                    pControl = SearchControl.UcList5,
                    pSeq = 5,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = IsSpecialDateLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryIsSpecialDate,
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pStartDate",
                    pControl = SearchControl.Date,
                    pSeq = 6,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDate_DateText = Lang.txtQueryStartDt,
                    pDateIsShowDate = true
                });

            _spvm.SearchPanelModel.Add(
               new SearchPanelModel {
                   pName = "pwStatus",
                   pControl = SearchControl.UcList6,
                   pSeq = 7,
                   pVisibility = true,
                   pParentPanel = ParentPanel.NormalPanel,
                   pUcList_ItemList = StatusLst.ToList(),
                   pUcList_ItemListName = Lang.txtQueryStatus,
                   pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                   pUcList_ShowType = UcListShowType.ComboBox
               });

            // Assign ItemList later in Preload()
            // Name must be CustomQueryView
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "CustomQueryView",
                    pControl = SearchControl.UcList7,
                    pUcList_ItemListName = Lang.txtVisibleColumn,
                    pVisibility = true,
                    pSeq = 8,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = new List<Option>(),
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.CheckBox
                });

            _spvm.UcList1VM.PropertyChanged += UcList1VM_PropertyChanged;

            return _spvm;
        }

        #region Custom Query
        private void SetCustomQuery() {
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList7VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList7VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetAllotmentHotelLstResult));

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
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetAllotmentHotelLstResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.FirstOrDefault(item => item.IsSelected) == null);
        }

        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            if (SearchPanelVM.UcList7VM.ItemList != null) {
                foreach (var item in SearchPanelVM.UcList7VM.ItemList) {
                    item.PropertyChanged -= OnUcList7VMItemPropertyChanged;
                    item.PropertyChanged += OnUcList7VMItemPropertyChanged;
                }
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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetAllotmentHotelLstResult), "", 0, (sender as Option).Key);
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
        /// Event OnUcList7VMItemPropertyChanged will listen to all column check boxes
        /// It will also be useful when initialize the column check boxes list
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnUcList7VMItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                VisibleCustomColumn = null;
                VisibleCustomColumn = sender as Option;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void UcList1VM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            SearchPanelVM.UcList2VM.ItemList = LoadRoom(SearchPanelVM.UcList1VM.Key.TryParse<long>()).ToList();
        }
        #endregion
        #endregion
    }
}






