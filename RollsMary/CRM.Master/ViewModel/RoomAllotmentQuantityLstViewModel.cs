using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Master.View;
using CRM.Share.Helper;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Master.ViewModel {
    public class RoomAllotmentQuantityLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoomAllotmentQuantityLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private char? __isSpecialDateKey = ' ';
        private char? __statusKey = ' ';
        private DateTime? __startDateKey;
        private IMasterRepository __repository;
        private List<MultipleSelection<long>> __counterRidXMLKeys;
        private long? __allotmentGroupRidKey = 0;
        private long? __hotelRidKey = 0;
        private long? __roomRidKey = 0;
        private GetHotelRoom_MasterResult[] __hotelRoomLst;
        #endregion private properties

        #region PROPERTY
        private SearchPanelViewModel __searchPanelVM;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__searchPanelVM == null) {
                    __searchPanelVM = new SearchPanelViewModel(this.FunctionCd) {
                        SearchPanelModel = new List<SearchPanelModel>(),
                        ItemList = new DataList<Option>(),
                        SelectedItem = new Option(),
                        ItemListConfig = true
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

        private ObservableCollection<GetAllotmentHotelResult> __RoomAllotmentQuantityResultData;
        public ObservableCollection<GetAllotmentHotelResult> RoomAllotmentQuantityResultData {
            get { return __RoomAllotmentQuantityResultData; }
            set { Set(() => RoomAllotmentQuantityResultData, ref __RoomAllotmentQuantityResultData, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private DataList<Option> __hotelLst;
        public DataList<Option> HotelLst {
            get { return __hotelLst; }
            set { Set(() => HotelLst, ref __hotelLst, value); }
        }

        private DataList<Option> __roomLst;
        public DataList<Option> RoomLst {
            get { return __roomLst; }
            set { Set(() => RoomLst, ref __roomLst, value); }
        }

        private DataList<Option> __allotmentGroupLst;
        public DataList<Option> AllotmentGroupLst {
            get { return __allotmentGroupLst; }
            set { Set(() => AllotmentGroupLst, ref __allotmentGroupLst, value); }
        }

        private DataList<Option> __isSpecialDateLst;
        public DataList<Option> IsSpecialDateLst {
            get { return __isSpecialDateLst; }
            set { Set(() => IsSpecialDateLst, ref __isSpecialDateLst, value); }
        }

        private DataList<Option> __counterLst;
        public DataList<Option> CounterLst {
            get { return __counterLst; }
            set { Set(() => CounterLst, ref __counterLst, value); }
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

        private bool __sortedCustomQueryColumnAcsc = false;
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
        private ICommand __editRoomAllotmentQuantity;
        public ICommand EditRoomAllotmentQuantity {
            get { return __editRoomAllotmentQuantity ?? (__editRoomAllotmentQuantity = new RelayCommand<object>((param) => EditRoomAllotmentQuantityDtl(param))); }
        }

        private ICommand __removeRoomAllotmentQuantity;
        public ICommand RemoveRoomAllotmentQuantity {
            get { return __removeRoomAllotmentQuantity ?? (__removeRoomAllotmentQuantity = new RelayCommand<object>((param) => RemoveRoomAllotmentQuantityDtl(param))); }
        }
        #endregion

        #region CONSTRUCTOR
        public RoomAllotmentQuantityLstViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROOMALLOTMENTQTYLST;
            ModuleTitle = "ROOMALLOTMENTQTYLST";
            TitleName = Lang.typeROOMALLOTMENTQUANTITYLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);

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

        public override void Run_ResetCommand() {
            SearchPanelVM?.Reset();

            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetAllotmentHotelResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
            #endregion

            LoadRoomAllotmentQuantity();
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            GetFilterResult(false);
            SearchStr_Org = SearchPanelVM.GetSearchStr();
            UcPagerVM.PageNum = 1;
            //LoadRoomAllotmentQuantityData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = RoomAllotmentQuantityResultData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.ROOMALLOTMENTQTYDTL };
            CreatePopup(typeof(RoomAllotmentQuantityDtlView), "", _param, true, ActionType.UPDATE);
            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_ListViewExportCommand(object pListView) {
            base.Base_ListViewExport<GetAllotmentHotelResult>(pListView);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetAllotmentHotelResult);
        }

        #endregion

        #region ASYNC CALLS
        private async Task LoadSearchPanelData() {
            try {
                ObservableCollection<Option> _statusLst = null;
                DataList<Option> _counterLst = null;
                DataList<Option> _isSpecialDateLst = null;
                DataList<Option> _hotelLst = null;
                DataList<Option> _roomLst = null;
                DataList<Option> _allotmentGroupLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _statusLst = this.LoadStatus(),
                        () => _counterLst = this.LoadCounter(),
                        () => _isSpecialDateLst = this.LoadIsSpecialDate(),
                        () => _hotelLst = this.LoadHotel(),
                        () => _roomLst = this.LoadRoom(__hotelRidKey),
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

        private ObservableCollection<Option> LoadStatus() {
            var _statusLst = Helper.Utils.GetLookupList("COMMON_STATUS", false);
            _statusLst.Insert(0, new Option() { Title = string.Empty, Key = " " });

            return _statusLst;
        }

        private DataList<Option> LoadCounter() {
            var _counterLst = new DataList<Option>();

            if (SysInfo.mServiceCounter?.Count > 0)
                _counterLst.AddRange(SysInfo.mServiceCounter.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            return _counterLst;
        }

        private DataList<Option> LoadIsSpecialDate() {
            var _isSpecialDateLst = new DataList<Option>() { new Option { Title = string.Empty, Key = " " } };

            if (CRMYesNoOptionLst.Options?.Count > 0)
                _isSpecialDateLst.AddRange(CRMYesNoOptionLst.Options);

            return _isSpecialDateLst;
        }

        private DataList<Option> LoadHotel() {
            var _hotelLst = new DataList<Option>() { new Option { Title = string.Empty, Key = "0" } };

            var _rt = new GetHotelRt {
                pStatus = 'A',
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetHotel(_rt);
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0)
                _hotelLst.AddRange(_rp.wLst.OrderBy(item => item.wHotelCode).Select(item => new Option { Title = item.wHotelCode + " - " + item.wName, Key = item.RowID.ToString() }));

            return _hotelLst;
        }

        private DataList<Option> LoadRoom(long? pHotelRid) {
            // 只load一次
            if (this.__hotelRoomLst?.Any() != true) {
                var _rt = new GetHotelRoomRt() {
                    pStatus = 'A',
                    bPageNum = 1,
                    bPageSize = int.MaxValue,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = __repository.GetHotelRoom(_rt);
                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0)
                    this.__hotelRoomLst = _rp.wLst;
            }

            var _roomLst = new DataList<Option> { new Option() { Title = string.Empty, Key = "0" } };
            if (pHotelRid > 0 && this.__hotelRoomLst?.Length > 0)
                _roomLst.AddRange(this.__hotelRoomLst.Where(item => item.wHotelRid == pHotelRid).Select(item => new Option { Title = item.wHotelEname + " - " + item.wName, Key = item.RowID.ToString() }));

            return _roomLst;
        }

        private DataList<Option> LoadAllotmentGroup() {
            var _allotmentGroupLst = new DataList<Option>() { new Option() { Title = string.Empty, Key = "0" } };

            var _rt = new GetRoomAllotmentRt() {
                pStatus = 'A',
                bPageNum = 1,
                bPageSize = int.MaxValue,
                pwServiceCounterRid = LoginInfo.wServiceCounterRid,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __repository.GetRoomAllotment(_rt);

            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0)
                _allotmentGroupLst.AddRange(_rp.wLst.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            return _allotmentGroupLst;
        }

        private async void LoadRoomAllotmentQuantity() {
            try {
                this.IsBusy = true;
                var _rt = new GetAllotmentHotelRt() {
                    pHotelRid = __hotelRidKey,
                    pRoomRid = __roomRidKey,
                    pAllotmentGroupRid = __allotmentGroupRidKey,
                    pIsSpecialDate = __isSpecialDateKey,
                    pCounterRidXML = __counterRidXMLKeys.ToArray(),
                    pStartDate = __startDateKey,
                    pStatus = __statusKey,
                    pSort = SortedCustomQueryColumn,
                    bPageNum = UcPagerVM.PageNum,
                    bPageSize = UcPagerVM.PageSize,
                    pwLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                this.LoadRoomAllotmentQuantityCallback(await Task.Factory.StartNew(() => __repository.GetAllotmentHotel(_rt)));
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        private void LoadRoomAllotmentQuantityCallback(GetAllotmentHotelRp _rp) {
            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    var _lst = _rp.wLst;

                    string _sort = UcPagerVM.SortParam ?? "";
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

                    RoomAllotmentQuantityResultData = new ObservableCollection<GetAllotmentHotelResult>(_lst);
                    UcPagerVM.RecordCount = _lst.FirstOrDefault()?.wRecordCount ?? 0;
                    SearchPanelVM?.ShowShortSearchPanel();
                } else {
                    RoomAllotmentQuantityResultData?.Clear();
                    UcPagerVM.RecordCount = 0;
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }
        #endregion

        #region PROPERTY CHANGED EVENTS
        void UcPagerVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != SearchPanelVM.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadRoomAllotmentQuantity();
                    }

                    break;
            }
        }

        private void UcList1VM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            __hotelRidKey = long.Parse(SearchPanelVM.UcList1VM.Key ?? "0");
            LoadRoom(__hotelRidKey);
            SearchPanelVM.UcList2VM.ItemList = RoomLst.ToList();
        }
        #endregion

        #region PRIVATE FUNCTIONS
        private void EditRoomAllotmentQuantityDtl(object pRecord) {
            GetAllotmentHotelResult _result = pRecord as GetAllotmentHotelResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.ROOMALLOTMENTQTYDTL };
            CreatePopup(typeof(RoomAllotmentQuantityDtlView), "", _param, true, ActionType.UPDATE);
            LoadRoomAllotmentQuantity();
        }

        private void RemoveRoomAllotmentQuantityDtl(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }

        private void OnDeleteData(GetAllotmentHotelResult result) {
            try {
                this.IsBusy = true;

                ParamIn.bActionType = ActionType.DELETE;

                var _rt = new ActionAllotmentHotelRt {
                    pResult = new ActionAllotmentHotelSubRt {
                        pAllotmentHotelResult = new SetAllotmentHotelResult {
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
                            wUpdDt = DateTime.Now,
                            wDepartment = result.wDepartment
                        },
                        pAllotmentHotelDtlResults = new SetAllotmentHotelDtlResult[0]
                    },
                    bActionType = 'D',
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp,
                };

                var _rp = __repository.ActionAllotmentHotel(_rt, ParamIn.bActionType);
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Room Allotment Details", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    this.LoadRoomAllotmentQuantity();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "RoomAllotment Delete", ex.Message));
            } finally {
                this.IsBusy = false;
            }
        }

        private void GetFilterResult(bool pIsInit) {
            __allotmentGroupRidKey = null;
            __counterRidXMLKeys = new List<MultipleSelection<long>>();
            __hotelRidKey = null;
            __isSpecialDateKey = null;
            __roomRidKey = null;
            __startDateKey = null;
            __statusKey = null;

            if (!pIsInit) {
                __allotmentGroupRidKey = long.Parse(SearchPanelVM.UcList3VM.Key);
                __hotelRidKey = long.Parse(SearchPanelVM.UcList1VM.Key);
                __isSpecialDateKey = char.Parse(SearchPanelVM.UcList5VM.Key);
                __roomRidKey = long.Parse(SearchPanelVM.UcList2VM.Key);
                __statusKey = char.Parse(SearchPanelVM.UcList6VM.Key);

                if (SearchPanelVM.UcDateVM.wDate != null)
                    __startDateKey = SearchPanelVM.UcDateVM.wDate.Value.Date;

                SearchPanelVM.UcList4VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __counterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });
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
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetAllotmentHotelResult));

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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetAllotmentHotelResult), "", 0, (sender as Option).Key);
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
                foreach (Option _item in SearchPanelVM.UcList7VM.ItemList.ToList()) {
                    _item.PropertyChanged -= OnUcList7VMItemPropertyChanged;
                    _item.PropertyChanged += OnUcList7VMItemPropertyChanged;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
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
        #endregion
        #endregion
    }
}






