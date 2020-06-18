using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Share.Global.Constants;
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
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {
    public class UpdateFerryHelicopterTicketsCostLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UpdateFerryHelicopterTicketsCostLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        private IBookingRepository __repository;

        private char? __status;
        private string __route;
        private string __classCd;
        private string __ticketType;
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

        private ObservableCollection<GetUpdateFerryHelicopterTicketsCostResult> __ticketPriceCostLst;
        public ObservableCollection<GetUpdateFerryHelicopterTicketsCostResult> TicketPriceCostLst {
            get { return __ticketPriceCostLst; }
            set { Set(() => TicketPriceCostLst, ref __ticketPriceCostLst, value); }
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

        private ObservableCollection<Option> __routeLst;
        public ObservableCollection<Option> RouteLst {
            get { return __routeLst; }
            set { Set(() => RouteLst, ref __routeLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __editCommand;
        public ICommand EditCommand {
            get { return __editCommand ?? (__editCommand = new RelayCommand<GetUpdateFerryHelicopterTicketsCostResult>(Edit)); }
        }
        #endregion

        #region CONSTRUCTOR
        public UpdateFerryHelicopterTicketsCostLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UPDATETICKETCOSTS;
            ModuleTitle = "UPDATETICKETCOSTS";
            TitleName = Lang.typeUPDATEFERRYHELICOPTERTICKETSCOSTLST_Core;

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
            this.SearchPanelVM.ShowShortSearchPanel();

            this.IsBusy = false;

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_AddCommand() {
            var _param = new ModelBase() {
                bData = new GetUpdateFerryHelicopterTicketsCostResult(),
                bActionType = ActionType.INSERT,
                bFunctionCd = FunctionCd
            };
            CreatePopup(typeof(UpdateFerryHelicopterTicketsCostDtlView), string.Empty, _param, true, ActionType.INSERT);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_ResetCommand() {
            SearchPanelVM.Reset();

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
                ExportToExcel.ExportFromListView<GetUpdateFerryHelicopterTicketsCostResult>(pListView as ListView, list);
            }

            this.IsBusy = false;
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
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _classCdLst = null;
                ObservableCollection<Option> _ticketTypeLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(500), // 此處要加個延時，否則線程切換會導致界面卡比較長時間
                        () => _statusLst = CRM.Share.Global.OptionLst.LookupLst.Get("COMMON_STATUS"),
                        () => _classCdLst = CRM.Share.Global.OptionLst.LookupLst.Get(CRMConstant.FerryClass),
                        () => _ticketTypeLst = CRM.Share.Global.OptionLst.LookupLst.Get("FERRY_TICKET_TYPE"));
                });

                StatusLst = _statusLst;
                ClassCdLst = _classCdLst;
                TicketTypeLst = _ticketTypeLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Run(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    TicketPriceCostLst = new ObservableCollection<GetUpdateFerryHelicopterTicketsCostResult>(list);
                    UcPagerVM.RecordCount = list.First()?.wRecordCount ?? 0;

                    SetRoute();

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    TicketPriceCostLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetUpdateFerryHelicopterTicketsCostRp LoadData(int pPageNum, int pPageSize) {
            var _rt = new GetUpdateFerryHelicopterTicketsCostRt() {
                pTicketType = __ticketType,
                pStartDate = __startDate,
                pEndDate = __endDate,
                pRoute = __route,
                pClassCd = __classCd,
                pStatus = __status,
                bPageNum = pPageNum,
                bPageSize = pPageSize,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetUpdateFerryHelicopterTicketsCost(_rt);
        }

        private GetUpdateFerryHelicopterTicketsCostResult[] LoadDataCallback(GetUpdateFerryHelicopterTicketsCostRp _rp) {
            var _lst = default(GetUpdateFerryHelicopterTicketsCostResult[]);

            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    _lst = _rp.wLst;

                    string _sort = UcPagerVM.SortParam ?? string.Empty;
                    if (!string.IsNullOrEmpty(_sort)) {
                        if (_sort.IndexOf("|txtTickettype_DESC|") == 0) {//wSvCtrCode
                            _lst = _lst.OrderByDescending(s => s.wTicType).ToArray();
                        } else if (_sort.IndexOf("|txtTickettype|") == 0) {
                            _lst = _lst.OrderBy(s => s.wTicType).ToArray();
                        } else if (_sort.IndexOf("|txtStartdate_DESC|") == 0) {//wIssueLocation
                            _lst = _lst.OrderByDescending(s => s.wStartDate).ToArray();
                        } else if (_sort.IndexOf("|txtStartdate|") == 0) {
                            _lst = _lst.OrderBy(s => s.wStartDate).ToArray();
                        } else if (_sort.IndexOf("|txtEnddate_DESC|") == 0) { //wTicketNo
                            _lst = _lst.OrderByDescending(s => s.wEndDate).ToArray();
                        } else if (_sort.IndexOf("|txtEnddate|") == 0) {
                            _lst = _lst.OrderBy(s => s.wEndDate).ToArray();
                        } else if (_sort.IndexOf("|txtRate_DESC|") == 0) {//wValidDate
                            _lst = _lst.OrderByDescending(s => s.wRate).ToArray();
                        } else if (_sort.IndexOf("|wValidDate|") == 0) {
                            _lst = _lst.OrderBy(s => s.wRate).ToArray();
                        } else if (_sort.IndexOf("|txtTax_DESC|") == 0) { //wTicketType
                            _lst = _lst.OrderByDescending(s => s.wTax).ToArray();
                        } else if (_sort.IndexOf("|wTicketType|") == 0) {
                            _lst = _lst.OrderBy(s => s.wTax).ToArray();
                        } else if (_sort.IndexOf("|txtTravelClass_DESC|") == 0) { //wFerryClass
                            _lst = _lst.OrderByDescending(s => s.wFerryClass).ToArray();
                        } else if (_sort.IndexOf("|txtTravelClass|") == 0) {
                            _lst = _lst.OrderBy(s => s.wFerryClass).ToArray();
                        } else if (_sort.IndexOf("|wCurrCode|") == 0) {
                            _lst = _lst.OrderBy(s => s.wCurrCode).ToArray();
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

            foreach (var item in TicketPriceCostLst) {
                _routeFromName = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "FERRY_ROUTE_LOCATION" && x.wCode == item.wRouteFrom)?.wTitle;
                _routeToName = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "FERRY_ROUTE_LOCATION" && x.wCode == item.wRouteTo)?.wTitle;
                _symbol = !new[] { 'Y', 'N' }.Contains(item.wIsTwoWay.GetValueOrDefault()) ? string.Empty : (item.wIsTwoWay == 'Y' ? "<->" : "->");

                item.wRoute = item.wRouteFrom + ' ' + _routeFromName + _symbol + item.wRouteTo + ' ' + _routeToName;
            }
        }
        #endregion

        #region PRIVATE FUNCTION
        private async void Edit(GetUpdateFerryHelicopterTicketsCostResult result) {
            var _param = new ModelBase() {
                bRowID = result.RowID,
                bData = result,
                bActionType = ActionType.UPDATE,
                bFunctionCd = FunctionCd
            };
            CreatePopup(typeof(UpdateFerryHelicopterTicketsCostDtlView), string.Empty, _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private void GetFilterResult(bool pIsInit) {
            __classCd = null;
            __endDate = null;
            __route = null;
            __startDate = null;
            __status = null;
            __ticketType = null;

            if (!pIsInit) {
                __route = SearchPanelVM.wText1;
                __classCd = SearchPanelVM.UcList2VM.Key;
                __status = SearchPanelVM.UcList3VM.Key.IsNull(" ")[0];
                __ticketType = SearchPanelVM.UcList1VM.Key;
                __startDate = SearchPanelVM.UcDateVM.wDate?.Date;
                __endDate = SearchPanelVM.UcDate2VM.wDate?.Date;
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
                    pControl = SearchControl.UcList1,
                    pSeq = 1,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = TicketTypeLst.ToList(),
                    pUcList_ItemListName = Lang.txtFerryTicketType,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.Date,
                    pSeq = 2,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDate_DateText = Lang.wStartDate,
                    pDateIsShowDate = true
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.Date2,
                    pSeq = 3,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDate_DateText = Lang.wEndDate,
                    pDateIsShowDate = true
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.Text1,
                    pSeq = 4,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.wRoute,
                    pIsEnable = true
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList2,
                    pSeq = 5,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = ClassCdLst.ToList(),
                    pUcList_ItemListName = Lang.wFerryClass,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList3,
                    pUcList_ItemListName = Lang.wStatus,
                    pVisibility = true,
                    pSeq = 6,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = StatusLst.ToList(),
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            return _spvm;
        }
        #endregion
    }
}
