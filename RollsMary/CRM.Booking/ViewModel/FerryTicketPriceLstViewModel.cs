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
using RollsMary.Share.Global.OptionLst;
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
    public class FerryTicketPriceLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<FerryTicketPriceLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        public const string FERRYTICKETPRICE = "FERRYTICKETPRICE";

        private IBookingRepository __repository;

        // 刷新操作是否已執行
        private bool __isResetSearchDone = false;

        private char? __status = ' ';
        private char? __isSpecialPeriod = ' ';
        private long? __ferryRouteRID = 0;
        private long? __heliRouteRID = 0;
        private string __classCd = string.Empty;
        private string __ticketType = string.Empty;
        private DateTime? __startDate;
        private DateTime? __endDate;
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

        private ObservableCollection<GetTicketPricingLstResult> __ticketPriceLst;
        public ObservableCollection<GetTicketPricingLstResult> TicketPriceLst {
            get { return __ticketPriceLst; }
            set { Set(() => TicketPriceLst, ref __ticketPriceLst, value); }
        }

        private ObservableCollection<Option> __ferryRouteLst;
        public ObservableCollection<Option> FerryRouteLst {
            get { return __ferryRouteLst; }
            set { Set(() => FerryRouteLst, ref __ferryRouteLst, value); }
        }

        private ObservableCollection<Option> __heliRouteLst;
        public ObservableCollection<Option> HeliRouteLst {
            get { return __heliRouteLst; }
            set { Set(() => HeliRouteLst, ref __heliRouteLst, value); }
        }

        private ObservableCollection<Option> __ticketTypeLst;
        public ObservableCollection<Option> TicketTypeLst {
            get { return __ticketTypeLst; }
            set { Set(() => TicketTypeLst, ref __ticketTypeLst, value); }
        }

        private ObservableCollection<Option> __classCdLst;
        public ObservableCollection<Option> ClassCdLst {
            get { return __classCdLst; }
            set { Set(() => ClassCdLst, ref __classCdLst, value); }
        }

        private ObservableCollection<Option> __isSpecialPeriodLst;
        public ObservableCollection<Option> IsSpecialPeriodLst {
            get { return __isSpecialPeriodLst; }
            set { Set(() => IsSpecialPeriodLst, ref __isSpecialPeriodLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private string __wHeaderTitle;
        public string wHeaderTitle {
            get { return __wHeaderTitle; }
            set { Set(() => wHeaderTitle, ref __wHeaderTitle, value); }
        }

        private bool __isFerry;
        public bool IsFerry {
            get { return __isFerry; }
            set { Set(() => IsFerry, ref __isFerry, value); }
        }

        private string __vehicleType;
        public string VehicleType {
            get { return __vehicleType; }
            set { Set(() => VehicleType, ref __vehicleType, value); }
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
            get { return __editCommand ?? (__editCommand = new RelayCommand<GetTicketPricingLstResult>(Edit)); }
        }

        private ICommand __removeCommand;
        public ICommand RemoveCommand {
            get { return __removeCommand ?? (__removeCommand = new RelayCommand<GetTicketPricingLstResult>(Remove)); }
        }
        #endregion

        #region CONSTRUCTOR
        public FerryTicketPriceLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.TICKETPRICINGLST;
            ModuleTitle = "TICKETPRICINGLST";
            TitleName = Lang.typeTICKETPRICINGLST_Core;
            wHeaderTitle = TitleName;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.SearchStr = null;

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            if (ParamIn?.bFunctionCd == FERRYTICKETPRICE) {
                IsFerry = true;
                VehicleType = "FERRY"; // Ferry

                FunctionCd = ViewModelCode.TICKETPRICINGLST;
                ModuleTitle = "TICKETPRICINGLST";
                TitleName = Lang.typeTICKETPRICINGLST_Core;
                wHeaderTitle = TitleName;
            } else {
                IsFerry = false;
                VehicleType = "HELI"; // Heli

                FunctionCd = ViewModelCode.HELICOPTERTICKETPRICELST;
                ModuleTitle = "HELICOPTERTICKETPRICELST";
                TitleName = Lang.typeHELICOPTERTICKETPRICELST_Core;
                wHeaderTitle = TitleName;
            }

            await this.LoadSearchPanelData();
            this.SetCustomQuery();
            this.SearchPanelVM.ShowShortSearchPanel();

            // Hide the filters of HELICOPTERTICKETPRICELST
            if (IsFerry) {
                SearchPanelVM.SearchPanelModel.Where(item => item.pSeq == 2 || item.pSeq == 5 || item.pSeq == 8).Foreach(item => item.pVisibility = false);
                SearchPanelVM.RefreshLayout();
            } else { // Hide the filters of FERRYTICKETPRICE
                SearchPanelVM.SearchPanelModel.Where(item => item.pSeq == 4 || item.pSeq == 6 || item.pSeq == 7).Foreach(item => item.pVisibility = false);
                SearchPanelVM.RefreshLayout();
            }

            this.IsBusy = false;

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_AddCommand() {
            var _param = new ModelBase() {
                bData = new GetTicketPricingLstResult(),
                bActionType = ActionType.INSERT,
                bFunctionCd = ParamIn.bFunctionCd != FERRYTICKETPRICE ? ViewModelCode.HELICOPTERTICKETPRICEDTL : ViewModelCode.TICKETPRICINGDTL
            };
            CreatePopup(typeof(FerryTicketPriceDtlView), string.Empty, _param, true, ActionType.INSERT);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_ResetCommand() {
            this.__isResetSearchDone = false;

            SearchPanelVM.Reset();

            this.ResetCustomQuery();

            // Hide the filters of HELICOPTERTICKETPRICELST
            if (IsFerry) {
                SearchPanelVM.SearchPanelModel.Where(item => item.pSeq == 2 || item.pSeq == 5 || item.pSeq == 8).Foreach(item => item.pVisibility = false);
                SearchPanelVM.RefreshLayout();
            } else { // Hide the filters of FERRYTICKETPRICE
                SearchPanelVM.SearchPanelModel.Where(item => item.pSeq == 4 || item.pSeq == 6 || item.pSeq == 7).Foreach(item => item.pVisibility = false);
                SearchPanelVM.RefreshLayout();
            }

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
                ExportToExcel.ExportFromListView<GetTicketPricingLstResult>(pListView as ListView, list);
            }

            this.IsBusy = false;
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteTicketPrice(pParam.bData as GetTicketPricingLstResult);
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
                ObservableCollection<Option> _isSpecialPeriodLst = null;
                Tuple<ObservableCollection<Option>, ObservableCollection<Option>> _routeLst = null;
                ObservableCollection<Option> _classCdLst = null;
                ObservableCollection<Option> _statusLst = null;
                List<Option> _ticketTypeLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(500), // 此處要加個延時，否則線程切換會導致界面卡比較長時間
                        () => _isSpecialPeriodLst = this.LoadIsSpecialPeriod(),
                        () => _routeLst = this.LoadRouteLst(),
                        () => _classCdLst = Helper.Utils.GetLookupList(CRMConstant.FerryClass),
                        () => _statusLst = Helper.Utils.GetLookupList("COMMON_STATUS"),
                        () => _ticketTypeLst = Helper.Utils.GetLookupList(CRMConstant.FerryTicketType).Where(item => item.Key != "CO").ToList());
                });

                IsSpecialPeriodLst = _isSpecialPeriodLst;
                HeliRouteLst = _routeLst.Item1;
                FerryRouteLst = _routeLst.Item2;
                ClassCdLst = _classCdLst;
                StatusLst = _statusLst;
                TicketTypeLst = new ObservableCollection<Option>();
                TicketTypeLst.AddRange(_ticketTypeLst);

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadIsSpecialPeriod() {
            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } };
            _lst.AddRange(CRMYesNoOptionLst.Options);

            return _lst;
        }

        private Tuple<ObservableCollection<Option>, ObservableCollection<Option>> LoadRouteLst() {
            var _rt = new GetRouteRt {
                pStatus = "A",
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetRoute(_rt);

            var _heliRouteLst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            _heliRouteLst.AddRange(_rp.wLst?.Where(item => item.wVehicle == "HELI").Select(item => new Option { Title = item.wRouteFromCode + "->" + item.wRouteToCode + ", " + item.wRouteFrom + " -> " + item.wRouteTo, Key = item.RowID.ToString() }));


            var _ferryRouteLst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            _ferryRouteLst.AddRange(_rp.wLst?.Where(item => item.wVehicle == "FERRY").Select(item => new Option { Title = item.wRouteFromCode + (item.wIsTwoWay == 'Y' ? "<->" : "->") + item.wRouteToCode + ", " + item.wRouteFrom + (item.wIsTwoWay == 'Y' ? "<->" : "->") + item.wRouteTo, Key = item.RowID.ToString() }));

            return new Tuple<ObservableCollection<Option>, ObservableCollection<Option>>(_heliRouteLst, _ferryRouteLst);
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Run(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    TicketPriceLst = new ObservableCollection<GetTicketPricingLstResult>(list);
                    UcPagerVM.RecordCount = list.First()?.wRecordCount ?? 0;

                    SetRoute();

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    TicketPriceLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetTicketPricingLstRp LoadData(int pPageNum, int pPageSize) {
            var _rt = new GetTicketPricingLstRt() {
                pStartDate = __startDate,
                pEndDate = __endDate,
                pIsSpecialPeriod = __isSpecialPeriod,
                pRouteRID = VehicleType == "HELI" ? __heliRouteRID : __ferryRouteRID,
                pTicketType = __ticketType,
                pClassCd = __classCd,
                pVehicleType = VehicleType,
                pStatus = __status,
                bSort = SortedCustomQueryColumn,
                bPageNum = pPageNum,
                bPageSize = pPageSize,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetTicketPricingLst(_rt);
        }

        private GetTicketPricingLstResult[] LoadDataCallback(GetTicketPricingLstRp _rp) {
            var _lst = default(GetTicketPricingLstResult[]);

            if (_rp.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    _lst = _rp.wLst;

                    string _sort = UcPagerVM.SortParam ?? string.Empty;
                    if (!string.IsNullOrEmpty(_sort)) {
                        if (_sort.IndexOf("|wClassCd_DESC|") == 0) {//wClassCd
                            _lst = _lst.OrderByDescending(s => s.wClassCd).ToArray();
                        } else if (_sort.IndexOf("|wClassCd|") == 0) {
                            _lst = _lst.OrderBy(s => s.wClassCd).ToArray();
                        } else if (_sort.IndexOf("|wCurrCode_DESC|") == 0) {//wIssueLocation
                            _lst = _lst.OrderByDescending(s => s.wCurrCode).ToArray();
                        } else if (_sort.IndexOf("|wCurrCode|") == 0) {
                            _lst = _lst.OrderBy(s => s.wCurrCode).ToArray();
                        } else if (_sort.IndexOf("|wRouteId_DESC|") == 0) { //wTicketNo
                            _lst = _lst.OrderByDescending(s => s.wRouteId).ToArray();
                        } else if (_sort.IndexOf("|wRouteId|") == 0) {
                            _lst = _lst.OrderBy(s => s.wRouteId).ToArray();
                        } else if (_sort.IndexOf("|wCost_DESC|") == 0) {//wValidDate
                            _lst = _lst.OrderByDescending(s => s.wCost).ToArray();
                        } else if (_sort.IndexOf("|wCost|") == 0) {
                            _lst = _lst.OrderBy(s => s.wCost).ToArray();
                        } else if (_sort.IndexOf("|wPrice_DESC|") == 0) { //wTicketType
                            _lst = _lst.OrderByDescending(s => s.wAmount).ToArray();
                        } else if (_sort.IndexOf("|wPrice|") == 0) {
                            _lst = _lst.OrderBy(s => s.wAmount).ToArray();
                        } else if (_sort.IndexOf("|wStartDt_DESC|") == 0) { //wRoute
                            _lst = _lst.OrderByDescending(s => s.wStartDt).ToArray();
                        } else if (_sort.IndexOf("|wStartDt|") == 0) {
                            _lst = _lst.OrderBy(s => s.wStartDt).ToArray();
                        } else if (_sort.IndexOf("|wEndDt_DESC|") == 0) { //wFerryClass
                            _lst = _lst.OrderByDescending(s => s.wEndDt).ToArray();
                        } else if (_sort.IndexOf("|wEndDt|") == 0) {
                            _lst = _lst.OrderBy(s => s.wEndDt).ToArray();
                        } else if (_sort.IndexOf("|wStatus_DESC|") == 0) { //wAmount
                            _lst = _lst.OrderByDescending(s => s.wStatus).ToArray();
                        } else if (_sort.IndexOf("|wStatus|") == 0) {
                            _lst = _lst.OrderBy(s => s.wStatus).ToArray();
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
                if (_rp != null)
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

            return _lst;
        }

        private void SetRoute() {
            var _routeFromName = string.Empty;
            var _routeToName = string.Empty;
            var _symbol = string.Empty;

            TicketPriceLst.Foreach(item => {
                if (VehicleType == "HELI") {
                    _routeFromName = SysInfo.mCRMDBLookup?.FirstOrDefault(x => x.wType == "HELICOPTER_ROUTE_LOCATION" && x.wCode == item.wRouteFrom)?.wTitle;
                    _routeToName = SysInfo.mCRMDBLookup?.FirstOrDefault(x => x.wType == "HELICOPTER_ROUTE_LOCATION" && x.wCode == item.wRouteTo)?.wTitle;
                    _symbol = " to ";
                } else if (VehicleType == "FERRY") {
                    _routeFromName = SysInfo.mCRMDBLookup?.FirstOrDefault(x => x.wType == "FERRY_ROUTE_LOCATION" && x.wCode == item.wRouteFrom)?.wTitle;
                    _routeToName = SysInfo.mCRMDBLookup?.FirstOrDefault(x => x.wType == "FERRY_ROUTE_LOCATION" && x.wCode == item.wRouteTo)?.wTitle;
                    _symbol = item.wIsTwoWay == 'Y' ? "<->" : "->";
                }

                item.wRoute = item.wRouteFrom + ' ' + _routeFromName + _symbol + item.wRouteTo + ' ' + _routeToName;
            });
        }
        #endregion

        #region PRIVATE FUNCTION
        private async void Edit(GetTicketPricingLstResult result) {
            var _param = new ModelBase() {
                bRowID = result.RowID,
                bData = result,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ParamIn.bFunctionCd != FERRYTICKETPRICE ? ViewModelCode.HELICOPTERTICKETPRICEDTL : ViewModelCode.TICKETPRICINGDTL,
            };
            CreatePopup(typeof(FerryTicketPriceDtlView), string.Empty, _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private void Remove(GetTicketPricingLstResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result }, string.IsNullOrEmpty(FunctionCd) ? "TICKETPRICINGLST" : FunctionCd);
            }
        }

        private async void OnDeleteTicketPrice(GetTicketPricingLstResult result) {
            try {
                // Check經手人，如果沒有，提示經手人錯誤
                long pUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                if (pUpdBy <= 0)
                    throw new ArgumentException(Lang.global_msgMissActionCode);

                this.IsBusy = true;

                var _rt = new SetTicketPricingRt {
                    bActionType = 'D',
                    bNonceToken = Guid.NewGuid().ToString(),
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };
                _rt.pLst = new[] {
                    new SetTicketPricingResult {
                        RowID = result.RowID,
                        wStatus = 'T',
                        wIsSpecialPeriod = result.wIsSpecialPeriod,
                        wUpdBy = pUpdBy,
                        wUpdDt = DateTime.Now
                    }
                };

                var _rp = await Task.Run(() => __repository.SetTicketPricing(_rt, ActionType.DELETE));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Ticket Price Delete", _rp.msg));
                } else {
                    await this.LoadData();
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Ticket Price Delete", e.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void GetFilterResult(bool pIsInit) {
            __isSpecialPeriod = null;
            __status = null;
            __startDate = null;
            __endDate = null;
            __ferryRouteRID = null;
            __heliRouteRID = null;
            __classCd = null;
            __ticketType = null;

            if (!pIsInit) {
                __isSpecialPeriod = SearchPanelVM.UcList1VM.Key.IsNull(" ")[0];
                __ferryRouteRID = SearchPanelVM.UcList2VM.Key.TryParse<long>();
                __heliRouteRID = SearchPanelVM.UcList7VM.Key.TryParse<long>();
                __ticketType = SearchPanelVM.UcList3VM.Key;
                __classCd = SearchPanelVM.UcList4VM.Key;
                __status = SearchPanelVM.UcList5VM.Key.IsNull(" ")[0];
                __startDate = SearchPanelVM.UcDateVM.wDate?.Date;
                __endDate = SearchPanelVM.UcDate2VM.wDate?.Date;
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
                    pName = "pStartDate",
                    pControl = SearchControl.Date,
                    pSeq = 1,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDate_DateText = Lang.txtQueryStartDt,
                    pDateIsShowDate = true
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pEndDate",
                    pControl = SearchControl.Date2,
                    pSeq = 2,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDate_DateText = Lang.txtQueryEndDt,
                    pDateIsShowDate = true
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pIsSpecialPeriod",
                    pControl = SearchControl.UcList1,
                    pSeq = 3,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = IsSpecialPeriodLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryIsSpecialPeriod,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });
            //船票的航線
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pRouteId",
                    pControl = SearchControl.UcList2,
                    pSeq = 4,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = FerryRouteLst.ToList(),
                    pUcList_ItemListName = Lang.wRoute,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });
            //直升機的航線
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pRouteId",
                    pControl = SearchControl.UcList7,
                    pSeq = 5,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = HeliRouteLst.ToList(),
                    pUcList_ItemListName = Lang.wRoute,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            // Function HELICOPTERTICKETPRICELST hides this filter by Custom Query
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pTicketType",
                    pControl = SearchControl.UcList3,
                    pSeq = 6,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = TicketTypeLst.ToList(),
                    pUcList_ItemListName = Lang.txtFerryTicketType,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            // Function HELICOPTERTICKETPRICELST hides this filter by Custom Query
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pClassCd",
                    pControl = SearchControl.UcList4,
                    pSeq = 7,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = ClassCdLst.ToList(),
                    pUcList_ItemListName = Lang.wFerryClass,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pStatus",
                    pControl = SearchControl.UcList5,
                    pUcList_ItemListName = Lang.wStatus,
                    pVisibility = true,
                    pSeq = 8,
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
                    pControl = SearchControl.UcList6,
                    pUcList_ItemListName = Lang.txtVisibleColumn,
                    pVisibility = true,
                    pSeq = 9,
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
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList6VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList6VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetTicketPricingLstResult));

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
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetTicketPricingLstResult));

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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetTicketPricingLstResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

                // Hide the filters of HELICOPTERTICKETPRICELST
                if (IsFerry) {
                    SearchPanelVM.SearchPanelModel.Where(item => item.pSeq == 2 || item.pSeq == 5 || item.pSeq == 8).Foreach(item => item.pVisibility = false);
                } else { // Hide the filters of FERRYTICKETPRICE
                    SearchPanelVM.SearchPanelModel.Where(item => item.pSeq == 4 || item.pSeq == 6 || item.pSeq == 7).Foreach(item => item.pVisibility = false);
                }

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
                foreach (var item in SearchPanelVM.UcList6VM.ItemList.ToList()) {
                    item.PropertyChanged -= OnUcList6VMItemPropertyChanged;
                    item.PropertyChanged += OnUcList6VMItemPropertyChanged;
                }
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
        #endregion
    }
}
