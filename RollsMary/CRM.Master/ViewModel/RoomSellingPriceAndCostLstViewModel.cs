using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Master.View;
using CRM.Share.Global.Constants;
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
    public class RoomSellingPriceAndCostLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoomSellingPriceAndCostLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region PRIVATE FIELDS
        private IMasterRepository __repository;

        // 刷新操作是否已執行
        private bool __isResetSearchDone = false;

        private long? __hotelRidKey;
        private long? __hotelRoomRidKey;
        private char? __isSpecialDateKey;
        private char? __statusKey;
        private string __currCodeKey;
        private DateTime? __startDateKey;
        private DateTime? __endDateKey;
        private DateTime? __crtDtKey;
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
                    __ucPagerVM = new UcPagerViewModel { PageNum = 1, PageSize = 100 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }

                return __ucPagerVM;
            }
        }

        private ObservableCollection<GetHotelRoomPricingResult> __hotelRoomPriceLst;
        public ObservableCollection<GetHotelRoomPricingResult> HotelRoomPriceLst {
            get { return __hotelRoomPriceLst ?? (__hotelRoomPriceLst = new ObservableCollection<GetHotelRoomPricingResult>()); }
            set { Set(() => HotelRoomPriceLst, ref __hotelRoomPriceLst, value); }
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

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private ObservableCollection<Option> __currCodeLst;
        public ObservableCollection<Option> CurrCodeLst {
            get { return __currCodeLst; }
            set { Set(() => CurrCodeLst, ref __currCodeLst, value); }
        }

        private ObservableCollection<Option> __isSpecialDateLst;
        public ObservableCollection<Option> IsSpecialDateLst {
            get { return __isSpecialDateLst; }
            set { Set(() => IsSpecialDateLst, ref __isSpecialDateLst, value); }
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
        private ICommand __editHotelRoomPriceCommand;
        public ICommand EditHotelRoomPriceCommand {
            get { return __editHotelRoomPriceCommand ?? (__editHotelRoomPriceCommand = new RelayCommand<GetHotelRoomPricingResult>(EditHotelRoomPrice)); }
        }

        private ICommand __removeHotelRoomPriceCommand;
        public ICommand RemoveHotelRoomPriceCommand {
            get { return __removeHotelRoomPriceCommand ?? (__removeHotelRoomPriceCommand = new RelayCommand<GetHotelRoomPricingResult>(RemoveHotelRoomPrice)); }
        }
        #endregion

        #region CONSTRUCTOR
        public RoomSellingPriceAndCostLstViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.ROOMSELLINGPRICEANDCOSTLST;
            ModuleTitle = "ROOMSELLINGPRICEANDCOSTLST";
            TitleName = Lang.typeROOMSELLINGPRICEANDCOSTLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);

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
            ModelBase _param = new ModelBase() {
                bData = HotelRoomPriceLst,
                bActionType = ActionType.INSERT,
                bFunctionCd = ViewModelCode.ROOMSELLINGPRICEANDCOSTDTL
            };
            CreatePopup(typeof(RoomSellingPriceAndCostDtlView), string.Empty, _param, true, ActionType.INSERT);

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
            OnDeleteHotelRoomPricing(pParam.bData as GetHotelRoomPricingResult);
        }
        #endregion

        #region PROPERTY CHANGE EVENTS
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

        #region ASYNC CALLS
        private async Task LoadSearchPanelData() {
            try {
                ObservableCollection<Option> _hotelLst = null;
                ObservableCollection<Option> _roomLst = null;
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _currCodeLst = null;
                ObservableCollection<Option> _isSpecialDateLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(500), // 此處要加個延時，否則線程切換會導致界面卡比較長時間
                        () => _hotelLst = this.LoadHotel(),
                        () => _roomLst = this.LoadRoom(),
                        () => _statusLst = this.LoadStatus(),
                        () => _currCodeLst = this.LoadCurrCode(),
                        () => _isSpecialDateLst = this.LoadIsSpecialDate());
                });

                HotelLst = _hotelLst;
                RoomLst = _roomLst;
                StatusLst = _statusLst;
                CurrCodeLst = _currCodeLst;
                IsSpecialDateLst = _isSpecialDateLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadStatus() {
            var _lst = new ObservableCollection<Option> { new Option() { Title = string.Empty, Key = " " } };
            _lst.AddRange(Helper.Utils.GetLookupList("COMMON_STATUS", false));

            return _lst;
        }

        private ObservableCollection<Option> LoadCurrCode() {
            return Helper.Utils.GetLookupList(CRMConstant.Currency);
        }

        private ObservableCollection<Option> LoadIsSpecialDate() {
            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = " " } };
            _lst.AddRange(CRMYesNoOptionLst.Options);

            return _lst;
        }

        private ObservableCollection<Option> LoadHotel() {
            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };

            var _rt = new GetAllotmentHotelRt {
                pCounterRidXML = new[] { new MultipleSelection<long>() { SelectionItem = LoginInfo.wServiceCounterRid } },
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp,
                bLangCd = LoginInfo.wUsrSysLang
            };

            var _rp = __repository.GetAllotmentHotel(_rt);
            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    foreach (var item in _rp.wLst.Select(item => new { item.wHotelRid, item.wHotelCode, item.wHotelName }).Distinct().OrderBy(item => item.wHotelCode)) {
                        _lst.Add(new Option { Title = item.wHotelCode + " - " + item.wHotelName, Key = item.wHotelRid.ToString() });
                    }
                }
            } else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, _rp.msg);
            }

            return _lst;
        }

        private ObservableCollection<Option> LoadRoom() {
            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };

            var _rt = new GetHotelRoomRt() {
                pStatus = 'A',
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp,
                bLangCd = LoginInfo.wUsrSysLang,
            };

            var _rp = __repository.GetHotelRoom(_rt);
            if (_rp?.msg == "OK") {
                _lst.AddRange(_rp.wLst?.Select(item => new Option { Title = item.wHotelEname + " - " + item.wName, Key = item.RowID.ToString(), wDescr = item.wHotelRid.ToString() }));
            } else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, _rp.msg);
            }

            return _lst;
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Run(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    HotelRoomPriceLst = new ObservableCollection<GetHotelRoomPricingResult>(list);
                    UcPagerVM.RecordCount = list.First()?.wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    HotelRoomPriceLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetHotelRoomPricingRp LoadData(int pageNum, int pageSize) {
            var _rt = new GetHotelRoomPricingRt() {
                pHotelRid = __hotelRidKey,
                pHotelRoomRid = __hotelRoomRidKey,
                pIsSpecialDate = __isSpecialDateKey,
                pCurrCode = __currCodeKey,
                pStartDate = __startDateKey,
                pEndDate = __endDateKey,
                pStatus = __statusKey,
                pCrtDt = __crtDtKey,
                pSort = SortedCustomQueryColumn,
                bPageNum = pageNum,
                bPageSize = pageSize,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetHotelRoomPricing(_rt);
        }

        private GetHotelRoomPricingResult[] LoadDataCallback(GetHotelRoomPricingRp _rp) {
            GetHotelRoomPricingResult[] list = null;

            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    list = _rp.wLst;

                    string _sort = UcPagerVM.SortParam ?? string.Empty;
                    if (!string.IsNullOrEmpty(_sort)) {
                        if (_sort.IndexOf("|wHotelRoomName_DESC|") == 0) {//wHotelRoomName
                            list = list.OrderByDescending(s => s.wHotelRoomName).ToArray();
                        } else if (_sort.IndexOf("|wHotelRoomName|") == 0) {
                            list = list.OrderBy(s => s.wHotelRoomName).ToArray();
                        } else if (_sort.IndexOf("|wRegion_DESC|") == 0) { //wRegion
                            //  _lst = _lst.OrderByDescending(s => s.wRegion).ToArray();
                        } else if (_sort.IndexOf("|wRegion|") == 0) {
                            //  _lst = _lst.OrderBy(s => s.wRegion).ToArray();
                        } else if (_sort.IndexOf("|wHasAllotment_DESC|") == 0) { //wHasAllotment
                            //  _lst = _lst.OrderByDescending(s => s.wHasAllotment).ToArray();
                        } else if (_sort.IndexOf("|wHasAllotment|") == 0) {
                            //   _lst = _lst.OrderBy(s => s.wHasAllotment).ToArray();
                        } else if (_sort.IndexOf("|wCode_DESC|") == 0) {//wCode
                            //  _lst = _lst.OrderByDescending(s => s.wCode).ToArray();
                        } else if (_sort.IndexOf("|wCode|") == 0) {
                            //  _lst = _lst.OrderBy(s => s.wCode).ToArray();
                        } else if (_sort.IndexOf("|wHotelRoomName_DESC|") == 0) {//wHotelRoomName
                            list = list.OrderByDescending(s => s.wHotelRoomName).ToArray();
                        } else if (_sort.IndexOf("|wHotelRoomName|") == 0) {
                            list = list.OrderBy(s => s.wHotelRoomName).ToArray();
                        } else if (_sort.IndexOf("|wCurrency_DESC|") == 0) {//wCurrency
                            list = list.OrderByDescending(s => s.wCurrCode).ToArray();
                        } else if (_sort.IndexOf("|wCurrency|") == 0) {
                            list = list.OrderBy(s => s.wCurrCode).ToArray();
                        } else if (_sort.IndexOf("|wStatus_DESC|") == 0) { //wStatus
                            //  _lst = _lst.OrderByDescending(s => s.wStatus).ToArray();
                        } else if (_sort.IndexOf("|wStatus|") == 0) {
                            //  _lst = _lst.OrderBy(s => s.wStatus).ToArray();
                        } else if (_sort.IndexOf("|wSeqNo_DESC|") == 0) { //wSeqNo
                            list = list.OrderByDescending(s => s.wSeqNo).ToArray();
                        } else if (_sort.IndexOf("|wSeqNo|") == 0) {
                            list = list.OrderBy(s => s.wSeqNo).ToArray();
                        } else if (_sort.IndexOf("|wCreateDate_DESC|") == 0) { //wCreateDate
                            list = list.OrderByDescending(s => s.wCrtDt).ToArray();
                        } else if (_sort.IndexOf("|wCrtDt|") == 0) {
                            list = list.OrderBy(s => s.wCrtDt).ToArray();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

            return list;
        }
        #endregion

        #region Function
        private async void EditHotelRoomPrice(GetHotelRoomPricingResult result) {
            ModelBase _param = new ModelBase() {
                bRowID = result.RowID,
                bData = result,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.ROOMSELLINGPRICEANDCOSTDTL
            };
            CreatePopup(typeof(RoomSellingPriceAndCostDtlView), string.Empty, _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private void RemoveHotelRoomPrice(GetHotelRoomPricingResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result });
            }
        }

        private async void OnDeleteHotelRoomPricing(GetHotelRoomPricingResult result) {
            try {
                // Check經手人，如果沒有，提示經手人錯誤
                long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                if (_wUpdBy <= 0) {
                    throw new ArgumentException(Lang.global_msgMissActionCode);
                } else {
                    this.IsBusy = true;

                    var rt = new SetHotelRoomPricingRt {
                        bActionType = 'D',
                        bNonceToken = Guid.NewGuid().ToString(),
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    rt.pLst = new[] {
                        new SetHotelRoomPricingResult {
                            RowID = result.RowID,
                            wHotelRoomRid = result.wHotelRoomRid,
                            wUpdBy = base.UpdateUserRid ?? 0,
                            wIsSpecialDate = result.wIsSpecialDate,
                            wStatus = result.wStatus
                        }
                    };

                    var _rp = await Task.Run(() => __repository.SetHotelRoomPricing(rt, ActionType.DELETE));
                    if (_rp?.msg != "OK") {
                        if (_rp != null)
                            ShowMessage(DialogType.Error, _rp.msg);
                    } else {
                        await this.LoadData();
                    }
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Hotel Room Price Delete", e.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void GetFilterResult(bool pIsInit) {
            __crtDtKey = null;
            __currCodeKey = null;
            __endDateKey = null;
            __hotelRidKey = null;
            __hotelRoomRidKey = null;
            __isSpecialDateKey = null;
            __startDateKey = null;
            __statusKey = null;

            if (!pIsInit) {
                __currCodeKey = SearchPanelVM.UcList4VM.Key;
                __hotelRidKey = long.Parse(SearchPanelVM.UcList1VM.Key);
                __hotelRoomRidKey = long.Parse(SearchPanelVM.UcList2VM.Key);
                __isSpecialDateKey = char.Parse(SearchPanelVM.UcList3VM.Key);
                __statusKey = char.Parse(SearchPanelVM.UcList5VM.Key);

                if (SearchPanelVM.UcDateVM.wDate != null)
                    __startDateKey = SearchPanelVM.UcDateVM.wDate.Value.Date;

                if (SearchPanelVM.UcDate2VM.wDate != null)
                    __endDateKey = SearchPanelVM.UcDate2VM.wDate.Value.Date;

                if (SearchPanelVM.UcDate3VM.wDate != null)
                    __crtDtKey = SearchPanelVM.UcDate3VM.wDate.Value.Date;
            }
        }

        public SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                ItemList = new DataList<Option>(),
                SelectedItem = new Option(),
                SearchPanelModel = new List<SearchPanelModel>(),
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
                    pName = "pHotelRoomRid",
                    pControl = SearchControl.UcList2,
                    pSeq = 2,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    //pUcList_ItemList = RoomLst.ToList(),
                    pUcList_ItemList = new List<Option> { new Option { Title = string.Empty, Key = "0" } },
                    pUcList_ItemListName = Lang.txtQueryRoomName,
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pIsSepcialDate",
                    pControl = SearchControl.UcList3,
                    pSeq = 3,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = IsSpecialDateLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryIsSpecialDate,
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pCurrCode",
                    pControl = SearchControl.UcList4,
                    pSeq = 4,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = CurrCodeLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryCurrCode,
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pStartDate",
                    pControl = SearchControl.Date,
                    pSeq = 5,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDate_DateText = Lang.txtQueryStartDt,
                    pDateIsShowDate = true
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pEndDate",
                    pControl = SearchControl.Date2,
                    pSeq = 6,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDate_DateText = Lang.txtQueryEndDt,
                    pDateIsShowDate = true
                });

            _spvm.SearchPanelModel.Add(
               new SearchPanelModel {
                   pName = "pwStatus",
                   pControl = SearchControl.UcList5,
                   pSeq = 7,
                   pVisibility = true,
                   pParentPanel = ParentPanel.NormalPanel,
                   pUcList_ItemList = StatusLst.ToList(),
                   pUcList_ItemListName = Lang.txtQueryStatus,
                   pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                   pUcList_ShowType = UcListShowType.ComboBox
               });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pCrtDt",
                    pControl = SearchControl.Date3,
                    pSeq = 8,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDate_DateText = Lang.txtQueryCrtDt,
                    pDateIsShowDate = true
                });

            // Assign ItemList later in Preload()
            // Name must be CustomQueryView
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "CustomQueryView",
                    pControl = SearchControl.UcList6,
                    pUcList_ItemListName = Lang.txtVisibleColumn,
                    pVisibility = true,
                    pSeq = 9,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = new List<Option>(),
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.CheckBox
                });

            _spvm.UcList1VM.PropertyChanged -= UcList1VM_PropertyChanged;
            _spvm.UcList1VM.PropertyChanged += UcList1VM_PropertyChanged;

            return _spvm;
        }

        private void UcList1VM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            __hotelRidKey = SearchPanelVM.UcList1VM.Key.TryParse<long>(0);

            var _lst = new List<Option> { new Option { Title = string.Empty, Key = "0" } };
            _lst.AddRange(this.RoomLst?.Where(item => item.wDescr == __hotelRidKey.Value.ToString()).Select(item => new Option { Title = item.Title, Key = item.Key }));

            SearchPanelVM.UcList2VM.ItemList = _lst;
        }
        #endregion

        #region Custom Query
        private void SetCustomQuery() {
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList6VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList6VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetHotelRoomPricingResult));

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
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetHotelRoomPricingResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.FirstOrDefault(item => item.IsSelected) == null);
        }

        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            if (SearchPanelVM.UcList6VM.ItemList != null) {
                foreach (var item in SearchPanelVM.UcList6VM.ItemList) {
                    item.PropertyChanged -= OnUcList6VMItemPropertyChanged;
                    item.PropertyChanged += OnUcList6VMItemPropertyChanged;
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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetHotelRoomPricingResult), "", 0, (sender as Option).Key);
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
        /// Event OnUcList6VMItemPropertyChanged will listen to all column check boxes
        /// It will also be useful when initialize the column check boxes list
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnUcList6VMItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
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
            var _spvm = sender as SearchPanelViewModel;
            if (e.PropertyName != "SelectedItem" || _spvm.SelectedItem == null)
                return;

            _spvm.SelectedItem.PropertyChanged -= OnSPVMSelectedItemPropertyChanged;
            _spvm.SelectedItem.PropertyChanged += OnSPVMSelectedItemPropertyChanged;
        }
        #endregion
    }
}