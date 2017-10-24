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
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TravelAgencyInvoiceLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IBookingRepository __repository;

        private string __nonceGuid = Guid.NewGuid().ToString();
        #endregion private properties

        private UcPagerViewModel __UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    __UcPagerVM.PageSize = 100;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        private ObservableCollection<SetAllotmentTicketResult> __TicketAllotmentLstData;
        public ObservableCollection<SetAllotmentTicketResult> TicketAllotmentLstData {
            get { return __TicketAllotmentLstData; }
            set { Set(() => TicketAllotmentLstData, ref __TicketAllotmentLstData, value); }
        }

        public TravelAgencyInvoiceLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.TRAVELAGENCYINVOICELST;
            ModuleTitle = "TRAVELAGENCYINVOICELST";
            TitleName = Lang.typeTRAVELAGENCYINVOICELST_Core;
            base.Set_ViewModel();

        }
        public override void Preload() {
            Set_CommandEnable(CommandLst.AddCommand, false);
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);
            LoadData();
            base.Preload();
        }

        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
                __spvm.UcDateVM.wDate = null;
                __spvm.UcDate2VM.wDate = null;
            }
            LoadData();
            LoadStatus();
            base.Run_ResetCommand();
        }
        public override void Run_SearchCommand() {
            __UcPagerVM.PageNum = 1;
            //LoadData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;

            var list = await this.LoadData(1, int.MaxValue);
            if (list?.Any() == true) {
                ExportToExcel.ExportFromListView<GetTravelAgencyInvoiceResult>(pListView as ListView, list);
            }

            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }

        #region EditCommand
        private ICommand _editTravelAgency;
        public ICommand editTravelAgency {
            get {
                if (_editTravelAgency == null) {
                    _editTravelAgency = new RelayCommand<object>((param) => EditTravelAgency(param));
                }
                return _editTravelAgency;
            }
        }
        private void EditTravelAgency(object pRecord) {
            GetTravelAgencyInvoiceResult _result = pRecord as GetTravelAgencyInvoiceResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bData = _result, bPageActionType = "TravelAgencyListView", bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.TRAVELAGENCYDTL };
            CreatePopup(typeof(TravelAgencyInvoiceDtlView), "", _param, true, ActionType.UPDATE);
            LoadData();
        }
        #endregion

        #region RemoveHotelCommand

        private ICommand __removeTravelAgency;
        public ICommand removeTravelAgency {
            get {
                if (__removeTravelAgency == null)
                    __removeTravelAgency = new RelayCommand<object>((param) => RemoveTravelAgency(param));
                return __removeTravelAgency;
            }
        }

        private void RemoveTravelAgency(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }

        }

        private void OnDeleteData(GetTravelAgencyInvoiceResult pRecord) {
            IsBusy = true;
            try {
                IsBusy = true;
                GetTravelAgencyInvoiceResult result = pRecord;
                List<SetTravelAgencyInvoiceResult> list = new List<SetTravelAgencyInvoiceResult>();
                list.Add(
                     new SetTravelAgencyInvoiceResult {
                         RowID = result.RowID,
                         wStatus = 'T',
                         wUpdDt = DateTime.Now,
                         //wUpdBy = LoginInfo.wUserRid.GetValueOrDefault(),
                         wUpdBy = base.UpdateUserRid ?? 0,
                     });

                SetTravelAgencyInvoiceRt rt = new SetTravelAgencyInvoiceRt();
                rt.pLst = list.ToArray();
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                SetTravelAgencyInvoiceRp _rp = __repository.SetTravelAgencyInvoice(rt, ActionType.DELETE);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Information, string.Format("{0} {1} - {2}", Lang.typeTRAVELAGENCYINVOICEDTL_Core, ActionType.DELETE, Lang.global_msgOperateSettleDeleted));
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.typeTRAVELAGENCYINVOICEDTL_Core, ex.Message));
            } finally {
                IsBusy = false;
            }
            LoadData();
        }

        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetTravelAgencyInvoiceResult);
        }
        #endregion


        #endregion

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private ObservableCollection<Option> __hotelLst;
        public ObservableCollection<Option> HotelLst {
            get { return this.__hotelLst; }
            set {
                Set(() => HotelLst, ref __hotelLst, value);
                RaisePropertyChanged("HotelLst");
            }
        }

        private ObservableCollection<Option> __travelAgencyInvoiceRefNoLst;
        public ObservableCollection<Option> TravelAgencyInvoiceRefNoLst {
            get { return this.__travelAgencyInvoiceRefNoLst; }
            set {
                Set(() => TravelAgencyInvoiceRefNoLst, ref __travelAgencyInvoiceRefNoLst, value);
                RaisePropertyChanged("TravelAgencyInvoiceRefNoLst");
            }
        }
        #region Data Binding
        private ObservableCollection<GetTravelAgencyInvoiceResult> __travelAgencyInvoiceData;
        public ObservableCollection<GetTravelAgencyInvoiceResult> TravelAgencyInvoiceData {
            get { return __travelAgencyInvoiceData; }
            set { Set(() => TravelAgencyInvoiceData, ref __travelAgencyInvoiceData, value); }
        }
        #endregion

        #region Function
        private async void LoadData() {
            this.IsBusy = true;

            var list = await this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize);
            if (list?.Any() == true) {
                TravelAgencyInvoiceData = new ObservableCollection<GetTravelAgencyInvoiceResult>(list);
                __UcPagerVM.RecordCount = TravelAgencyInvoiceData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                if (__spvm != null) {
                    __spvm.ShowShortSearchPanel();
                }
            } else {
                if (TravelAgencyInvoiceData != null)
                    TravelAgencyInvoiceData.Clear();

                __UcPagerVM.RecordCount = 0;
            }

            this.IsBusy = false;
        }

        private async Task<GetTravelAgencyInvoiceResult[]> LoadData(int pageNum, int pageSize) {
            var request = new GetTravelAgencyInvoiceRt() {
                bLangCd = LoginInfo.wUsrSysLang,
                pHotelBookingRid = -1,
                pTravelAgencyInvoiceRid = -1,
                bPageNum = pageNum,
                bPageSize = pageSize
            };
            request.pAgentCodeIn = Convert.ToString(string.IsNullOrEmpty(__spvm.UcAgentCodeVM.wAgentCodeIn) ? "" : __spvm.UcAgentCodeVM.wAgentCodeIn);
            request.pHotelRid = Convert.ToInt64(string.IsNullOrEmpty(__spvm.UcList1VM.Key) ? "-1" : __spvm.UcList1VM.Key);
            request.pTravelAgencyInvoiceRefNo = Convert.ToString(string.IsNullOrEmpty(__spvm.UcList2VM.Key) ? "" : __spvm.UcList2VM.Key);
            request.pStatus = Convert.ToChar(string.IsNullOrEmpty(__spvm.UcList3VM.Key) ? " " : __spvm.UcList3VM.Key);
            if (__spvm.UcDateVM.wDate.HasValue)
                request.pStartDateFrom = __spvm.UcDateVM.wDate;
            if (__spvm.UcDate2VM.wDate.HasValue)
                request.pEndDateFrom = __spvm.UcDate2VM.wDate;

            try {
                var response = await __repository.GetTravelAgencyInvoiceAsync(request);
                if (response.msg == "OK") {
                    if (response.wRecordCount > 0) {
                        return response.wLst;
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + response.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }

            return null;
        }

        private void LoadAgencyDataForDropDown() {

            IsBusy = true;
            try {
                GetTravelAgencyInvoiceRt _rt = new GetTravelAgencyInvoiceRt() {
                    bLangCd = RollsMary.Share.Global.LoginInfo.wUsrSysLang,
                    pHotelBookingRid = -1,
                    pTravelAgencyInvoiceRid = -1,
                    bPageNum = UcPagerVM.PageNum,
                    bPageSize = int.MaxValue
                };
                _rt.pAgentCodeIn = string.Empty;
                _rt.pHotelRid = -1;
                _rt.pTravelAgencyInvoiceRefNo = string.Empty;
                _rt.pStatus = ' ';

                GetTravelAgencyInvoiceRp _u = __repository.GetTravelAgencyInvoice(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetTravelAgencyInvoiceResult[] _lst = _u.wLst;
                        TravelAgencyInvoiceData = new ObservableCollection<GetTravelAgencyInvoiceResult>(_lst);
                        TravelAgencyInvoiceRefNoLst = new ObservableCollection<Option>();
                        TravelAgencyInvoiceRefNoLst.Add(new Option { Title = "", Key = "" });
                        foreach (GetTravelAgencyInvoiceResult item in _u.wLst) {
                            TravelAgencyInvoiceRefNoLst.Add(new Option { Title = item.wInvoiceNo, Key = item.wInvoiceNo.ToString() });
                        }
                    } else {
                        TravelAgencyInvoiceRefNoLst = new ObservableCollection<Option>();
                        TravelAgencyInvoiceRefNoLst.Add(new Option { Title = "", Key = "" });
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadStatus() {
            IsBusy = true;
            try {
                StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS");
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private void LoadHotelDropDown() {
            List<Option> _hotelLst = new List<Option>();
            _hotelLst.Add(new Option { Title = string.Empty, Key = "" });
            GetHotelListRt _rt = new GetHotelListRt() {
                pIsLoadBaseHotel = '1',
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = 999
            };
            GetHotelListRp _u = __repository.GetHotelList(_rt);
            if (_u.msg.Equals("OK") && _u.wLst.Count() > 0) {
                foreach (GetHotelListResult item in _u.wLst) {
                    _hotelLst.Add(new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() });
                }
                HotelLst = new ObservableCollection<Option>(_hotelLst);
            }
        }
        private void LoadDropDown() {
            LoadStatus();
            LoadHotelDropDown();
            LoadAgencyDataForDropDown();
        }

        #endregion

        #region UC
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();
                    __spvm.wTextMinWidth = 160;
                    LoadDropDown();

                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pControl = SearchControl.AgentCode,
                          _pAgentCode_Text = Lang.wAccount,
                          pSeq = 1,
                          pVisibility = true,
                          pParentPanel = ParentPanel.NormalPanel
                      });
                    __spvm.UcAgentCodeVM.wAgentCodeMinWidth = 160;

                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pControl = SearchControl.UcList1,
                          pUcList_ItemListName = Lang.wHotelName,
                          pVisibility = true,
                          pSeq = 2,
                          pParentPanel = ParentPanel.NormalPanel,
                          pUcList_ItemList = HotelLst.ToList(),
                          pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                          pUcList_ShowType = UcListShowType.ComboBox
                      });

                    __spvm.UcList1VM.wTextMinWidth = 160;

                    __spvm.SearchPanelModel.Add(
                    new SearchPanelModel {
                        pControl = SearchControl.UcList2,
                        pUcList_ItemListName = Lang.wRefNo,
                        pVisibility = true,
                        pSeq = 3,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = TravelAgencyInvoiceRefNoLst.ToList(),
                        pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                        pUcList_ShowType = UcListShowType.ComboBox
                    });

                    __spvm.UcList2VM.wTextMinWidth = 160;

                    __spvm.SearchPanelModel.Add(
                  new SearchPanelModel {
                      pControl = SearchControl.Date,
                      pUcList_ItemListName = string.Format("{0}{1}{2}", Lang.wCheckInDate, " ", Lang.txtFrom),//Lang.wDateFrom,
                      pDate_DateText = string.Format("{0}{1}{2}", Lang.wCheckInDate, " ", Lang.txtFrom),
                      pVisibility = true,
                      pSeq = 4,
                      pParentPanel = ParentPanel.NormalPanel,
                      pDateIsShowDate = true,
                  });

                    __spvm.UcDateVM.wDateTextMinWidth = 160;

                    __spvm.SearchPanelModel.Add(
                    new SearchPanelModel {
                        pControl = SearchControl.Date2,
                        pUcList_ItemListName = string.Format("{0}{1}{2}", Lang.wCheckOutDate, " ", Lang.txtFrom),//Lang.wDateTo,
                        pDate_DateText = string.Format("{0}{1}{2}", Lang.wCheckOutDate, " ", Lang.txtFrom),
                        pVisibility = true,
                        pSeq = 5,
                        pParentPanel = ParentPanel.NormalPanel,
                        pDateIsShowDate = true
                    });
                    __spvm.UcDate2VM.wDateTextMinWidth = 160;


                    __spvm.SearchPanelModel.Add(
                    new SearchPanelModel {
                        pControl = SearchControl.UcList3,
                        pUcList_ItemListName = Lang.wStatus,
                        pVisibility = true,
                        pSeq = 6,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = StatusLst.ToList(),
                        pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                        pUcList_ShowType = UcListShowType.ComboBox
                    });

                    __spvm.UcList3VM.wTextMinWidth = 160;
                }
                __spvm.UcDate2VM.IsShowTime = false;
                __spvm.UcDateVM.IsShowTime = false;
                return __spvm;
            }
        }

        #endregion

        #region UcPagerVM
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadData();
                    break;
            }
        }

        #endregion
    }
}