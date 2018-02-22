using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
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
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {
    class TravelAgencyInvoiceLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }
            SearchPanelVM.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TravelAgencyInvoiceLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region PRIVATE FIELD
        private IBookingRepository __repository;

        private string __nonceGuid = Guid.NewGuid().ToString();
        #endregion private properties

        #region PUBLIC PROPERTY
        private SearchPanelViewModel __searchPanelVM;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__searchPanelVM == null) {
                    __searchPanelVM = new SearchPanelViewModel(this.FunctionCd);
                    __searchPanelVM.SearchPanelModel = new List<SearchPanelModel>();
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
                    __ucPagerVM = new UcPagerViewModel { PageNum = 1, PageSize = 100 };
                    __ucPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }

        private ObservableCollection<SetAllotmentTicketResult> __TicketAllotmentLstData;
        public ObservableCollection<SetAllotmentTicketResult> TicketAllotmentLstData {
            get { return __TicketAllotmentLstData; }
            set { Set(() => TicketAllotmentLstData, ref __TicketAllotmentLstData, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private ObservableCollection<Option> __hotelLst;
        public ObservableCollection<Option> HotelLst {
            get { return this.__hotelLst; }
            set { Set(() => HotelLst, ref __hotelLst, value); }
        }

        private ObservableCollection<Option> __travelAgencyInvoiceRefNoLst;
        public ObservableCollection<Option> TravelAgencyInvoiceRefNoLst {
            get { return this.__travelAgencyInvoiceRefNoLst; }
            set { Set(() => TravelAgencyInvoiceRefNoLst, ref __travelAgencyInvoiceRefNoLst, value); }
        }

        private ObservableCollection<GetTravelAgencyInvoiceResult> __travelAgencyInvoiceData;
        public ObservableCollection<GetTravelAgencyInvoiceResult> TravelAgencyInvoiceData {
            get { return __travelAgencyInvoiceData; }
            set { Set(() => TravelAgencyInvoiceData, ref __travelAgencyInvoiceData, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __editTravelAgency;
        public ICommand editTravelAgency {
            get { return __editTravelAgency ?? (__editTravelAgency = new RelayCommand<object>((param) => EditTravelAgency(param))); }
        }

        private ICommand __removeTravelAgency;
        public ICommand removeTravelAgency {
            get { return __removeTravelAgency ?? (__removeTravelAgency = new RelayCommand<object>((param) => RemoveTravelAgency(param))); }
        }
        #endregion

        #region CONTRUCTOR
        public TravelAgencyInvoiceLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.TRAVELAGENCYINVOICELST;
            ModuleTitle = "TRAVELAGENCYINVOICELST";
            TitleName = Lang.typeTRAVELAGENCYINVOICELST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.OnLoaded();
        }

        public async void OnLoaded() {
            this.IsBusy = true;
            await this.LoadSearchPanelData();
            await this.LoadData();
            base.Preload();
            this.IsBusy = false;
        }

        public async override void Run_ResetCommand() {
            SearchPanelVM.Reset();
            SearchPanelVM.UcDateVM.wDate = null;
            SearchPanelVM.UcDate2VM.wDate = null;

            this.IsBusy = true;
            await LoadData();
            LoadStatus();
            this.IsBusy = false;
        }

        public override void Run_SearchCommand() {
            __ucPagerVM.PageNum = 1;
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            try {
                this.IsBusy = true;
                var rp = await Task.Factory.StartNew(() => this.LoadData(1, int.MaxValue));
                if (rp.msg == "OK") {
                    if (rp.wLst?.Length > 0) {
                        ExportToExcel.ExportFromListView<GetTravelAgencyInvoiceResult>(pListView as ListView, rp.wLst);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + rp.msg);
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.typeTRAVELAGENCYINVOICEDTL_Core, e.Message));
            } finally {
                this.IsBusy = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            this.OnDeleteData(pParam.bData as GetTravelAgencyInvoiceResult);
        }
        #endregion

        #region Function
        private async void _UcPagerVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    this.IsBusy = true;
                    await LoadData();
                    this.IsBusy = false;
                    break;
            }
        }

        private async void EditTravelAgency(object pRecord) {
            GetTravelAgencyInvoiceResult _result = pRecord as GetTravelAgencyInvoiceResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bData = _result, bPageActionType = "TravelAgencyListView", bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.TRAVELAGENCYDTL };
            CreatePopup(typeof(TravelAgencyInvoiceDtlView), "", _param, true, ActionType.UPDATE);
            this.IsBusy = true;
            await LoadData();
            this.IsBusy = false;
        }

        private void RemoveTravelAgency(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }

        private async void OnDeleteData(GetTravelAgencyInvoiceResult pRecord) {
            this.IsBusy = true;
            await this.DeleteData(pRecord);
            await this.LoadData();
            this.IsBusy = false;
        }

        private async Task DeleteData(GetTravelAgencyInvoiceResult result) {
            var rt = new SetTravelAgencyInvoiceRt {
                bIp = LoginInfo.wCurrentIp,
                bMainCompNo = LoginInfo.wCompMainNo,
                pLst = new[] {
                    new SetTravelAgencyInvoiceResult {
                        RowID = result.RowID,
                        wStatus = 'T',
                        wUpdDt = RollsMary.Share.Utils.Now,
                        wUpdBy = base.UpdateUserRid ?? 0,
                    }
                }
            };

            try {
                var rp = await Task.Factory.StartNew(() => __repository.SetTravelAgencyInvoice(rt, ActionType.DELETE));
                if (rp.msg != "OK")
                    ShowMessage(DialogType.Information, string.Format("{0} {1} - {2}", Lang.typeTRAVELAGENCYINVOICEDTL_Core, ActionType.DELETE, Lang.global_msgOperateSettleDeleted));
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.typeTRAVELAGENCYINVOICEDTL_Core, e.Message));
            }
        }

        private async Task LoadSearchPanelData() {
            try {
                //先Get完數據再統一Update UI Binding Property
                ObservableCollection<Option> statusLst = null;
                GetHotelListRp hotelRp = null;
                GetTravelAgencyInvoiceRp taRp = null;

                await Task.Factory.StartNew(() => {
                    statusLst = LoadStatus();
                    hotelRp = LoadHotelDropDown();
                    taRp = LoadAgencyDataForDropDown();
                });

                //狀態
                StatusLst = statusLst;
                //酒店
                List<Option> _hotelLst = new List<Option> { new Option { Title = string.Empty, Key = "" } };
                if (hotelRp.msg == "OK" && hotelRp.wLst?.Length > 0) {
                    _hotelLst.AddRange(hotelRp.wLst.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));
                }
                HotelLst = new ObservableCollection<Option>(_hotelLst);

                //編號
                List<Option> _taLst = new List<Option> { new Option { Title = "", Key = "" } };
                if (taRp.msg == "OK" && taRp.wLst?.Length > 0) {
                    //TravelAgencyInvoiceData = new ObservableCollection<GetTravelAgencyInvoiceResult>(taRp.wLst);
                    _taLst.AddRange(taRp.wLst.Select(item => new Option { Title = item.wInvoiceNo, Key = item.wInvoiceNo }));
                }
                TravelAgencyInvoiceRefNoLst = new ObservableCollection<Option>(_taLst);

                this.SearchPanelVM = this.SetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadStatus() {
            return Helper.Utils.GetLookupList("COMMON_STATUS");
        }

        private GetHotelListRp LoadHotelDropDown() {
            GetHotelListRt _rt = new GetHotelListRt() {
                pIsLoadBaseHotel = '1',
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = 999,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetHotelList(_rt);
        }

        private GetTravelAgencyInvoiceRp LoadAgencyDataForDropDown() {
            GetTravelAgencyInvoiceRt _rt = new GetTravelAgencyInvoiceRt() {
                pAgentCodeIn = string.Empty,
                pHotelRid = -1,
                pHotelBookingRid = -1,
                pTravelAgencyInvoiceRid = -1,
                pTravelAgencyInvoiceRefNo = string.Empty,
                pStatus = ' ',
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = UcPagerVM.PageNum,
                bPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetTravelAgencyInvoice(_rt);
        }

        private async Task LoadData() {
            SearchPanelVM.ShowShortSearchPanel();
            try {
                var rp = await Task.Factory.StartNew(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                if (rp.msg == "OK") {
                    if (rp.wLst?.Length > 0) {
                        TravelAgencyInvoiceData = new ObservableCollection<GetTravelAgencyInvoiceResult>(rp.wLst);
                        __ucPagerVM.RecordCount = rp.wLst.FirstOrDefault()?.wRecordCount ?? 0;
                    } else {
                        TravelAgencyInvoiceData?.Clear();
                        __ucPagerVM.RecordCount = 0;

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + rp.msg);
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.typeTRAVELAGENCYINVOICEDTL_Core, e.Message));
            }
        }

        private GetTravelAgencyInvoiceRp LoadData(int pageNum, int pageSize) {
            var request = new GetTravelAgencyInvoiceRt() {
                pAgentCodeIn = string.IsNullOrEmpty(SearchPanelVM.UcAgentCodeVM.wAgentCodeIn) ? "" : SearchPanelVM.UcAgentCodeVM.wAgentCodeIn,
                pHotelRid = Convert.ToInt64(string.IsNullOrEmpty(SearchPanelVM.UcList1VM.Key) ? "-1" : SearchPanelVM.UcList1VM.Key),
                pTravelAgencyInvoiceRefNo = string.IsNullOrEmpty(SearchPanelVM.UcList2VM.Key) ? "" : SearchPanelVM.UcList2VM.Key,
                pStatus = Convert.ToChar(string.IsNullOrEmpty(SearchPanelVM.UcList3VM.Key) ? " " : SearchPanelVM.UcList3VM.Key),
                pStartDateFrom = SearchPanelVM.UcDateVM.wDate,
                pEndDateFrom = SearchPanelVM.UcDate2VM.wDate,
                pHotelBookingRid = -1,
                pTravelAgencyInvoiceRid = -1,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = pageNum,
                bPageSize = pageSize,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetTravelAgencyInvoice(request);
        }

        private SearchPanelViewModel SetSearchPanelVM() {
            var _searchPanelVM = new SearchPanelViewModel(this.FunctionCd);
            _searchPanelVM.SearchPanelModel = new List<SearchPanelModel>();
            _searchPanelVM.wTextMinWidth = 160;

            _searchPanelVM.SearchPanelModel.Add(
              new SearchPanelModel {
                  pControl = SearchControl.AgentCode,
                  _pAgentCode_Text = Lang.wAccount,
                  pSeq = 1,
                  pVisibility = true,
                  pParentPanel = ParentPanel.NormalPanel
              });
            _searchPanelVM.UcAgentCodeVM.wAgentCodeMinWidth = 160;

            _searchPanelVM.SearchPanelModel.Add(
              new SearchPanelModel {
                  pControl = SearchControl.UcList1,
                  pUcList_ItemListName = Lang.wHotelName,
                  pVisibility = true,
                  pSeq = 2,
                  pParentPanel = ParentPanel.NormalPanel,
                  pUcList_ItemList = HotelLst?.ToList() ?? new List<Option>(),
                  pUcList_SelectionMode = SelectionMode.Single,
                  pUcList_ShowType = UcListShowType.ComboBox
              });

            _searchPanelVM.UcList1VM.wTextMinWidth = 160;

            _searchPanelVM.SearchPanelModel.Add(
            new SearchPanelModel {
                pControl = SearchControl.UcList2,
                pUcList_ItemListName = Lang.wRefNo,
                pVisibility = true,
                pSeq = 3,
                pParentPanel = ParentPanel.NormalPanel,
                pUcList_ItemList = TravelAgencyInvoiceRefNoLst?.ToList() ?? new List<Option>(),
                pUcList_SelectionMode = SelectionMode.Single,
                pUcList_ShowType = UcListShowType.ComboBox
            });

            _searchPanelVM.UcList2VM.wTextMinWidth = 160;

            _searchPanelVM.SearchPanelModel.Add(
          new SearchPanelModel {
              pControl = SearchControl.Date,
              pUcList_ItemListName = string.Format("{0}{1}{2}", Lang.wCheckInDate, " ", Lang.txtFrom),//Lang.wDateFrom,
              pDate_DateText = string.Format("{0}{1}{2}", Lang.wCheckInDate, " ", Lang.txtFrom),
              pVisibility = true,
              pSeq = 4,
              pParentPanel = ParentPanel.NormalPanel,
              pDateIsShowDate = true,
          });

            _searchPanelVM.UcDateVM.wDateTextMinWidth = 160;

            _searchPanelVM.SearchPanelModel.Add(
            new SearchPanelModel {
                pControl = SearchControl.Date2,
                pUcList_ItemListName = string.Format("{0}{1}{2}", Lang.wCheckOutDate, " ", Lang.txtFrom),//Lang.wDateTo,
                pDate_DateText = string.Format("{0}{1}{2}", Lang.wCheckOutDate, " ", Lang.txtFrom),
                pVisibility = true,
                pSeq = 5,
                pParentPanel = ParentPanel.NormalPanel,
                pDateIsShowDate = true
            });
            _searchPanelVM.UcDate2VM.wDateTextMinWidth = 160;

            _searchPanelVM.SearchPanelModel.Add(
            new SearchPanelModel {
                pControl = SearchControl.UcList3,
                pUcList_ItemListName = Lang.wStatus,
                pVisibility = true,
                pSeq = 6,
                pParentPanel = ParentPanel.NormalPanel,
                pUcList_ItemList = StatusLst?.ToList() ?? new List<Option>(),
                pUcList_SelectionMode = SelectionMode.Single,
                pUcList_ShowType = UcListShowType.ComboBox
            });

            _searchPanelVM.UcList3VM.wTextMinWidth = 160;
            _searchPanelVM.UcDate2VM.IsShowTime = false;
            _searchPanelVM.UcDateVM.IsShowTime = false;
            _searchPanelVM.ShowShortSearchPanel();

            return _searchPanelVM;
        }
        #endregion
    }
}