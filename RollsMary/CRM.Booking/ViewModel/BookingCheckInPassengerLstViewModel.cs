using CRM.Booking.BookingService;
using CRM.Booking.Model;
using CRM.Booking.Service;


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
using System.Threading;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {
    public class BookingCheckInPassengerLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingCheckInPassengerLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region FIELDS
        private IBookingRepository __repository;
        private string __statusKey = string.Empty;
        private string __passengerType;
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
                    __ucPagerVM = new UcPagerViewModel { PageNum = 1 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }

                return __ucPagerVM;
            }
        }

        private ObservableCollection<GetCheckInPassengerDetailListResult> __checkInPassengerLst;
        public ObservableCollection<GetCheckInPassengerDetailListResult> CheckInPassengerLst {
            get { return __checkInPassengerLst; }
            set { Set(() => CheckInPassengerLst, ref __checkInPassengerLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __editPassengerDetailCmd;
        public ICommand EditPassengerDetailCmd {
            get { return __editPassengerDetailCmd ?? (__editPassengerDetailCmd = new RelayCommand<object>((param) => EditPassengerDetails(param))); }
        }

        private ICommand __deletePassengerInfoCmd;
        public ICommand DeletePassengerInfoCmd {
            get { return __deletePassengerInfoCmd ?? (__deletePassengerInfoCmd = new RelayCommand<object>((param) => DeletePassengerDetails(param))); }
        }
        #endregion

        #region CONSTRUCTOR
        public BookingCheckInPassengerLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BOOKINGCHECKINPASSENGERLST;
            ModuleTitle = "BOOKINGCHECKINPASSENGERLST";

            base.Set_ViewModel();
        }

        private void SetViewModelForPickupService() {
            FunctionCd = ViewModelCode.PICKUPPASSENGERLIST;
            ModuleTitle = "PICKUPPASSENGERLIST";
            TitleName = Lang.typePICKUPPASSENGERLIST_Core;

            base.Set_ViewModel();
        }

        private void SetViewModelForCheckInService() {
            FunctionCd = ViewModelCode.BOOKINGCHECKINPASSENGERLST;
            ModuleTitle = "BOOKINGCHECKINPASSENGERLST";
            TitleName = Lang.typeCHECK_IN_SERVICE_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn?.bFunctionCd == ViewModelCode.BOOKINGCHECKINPASSENGERLST) {
                __passengerType = PASSENGER_TYPE.CHECKIN_SERVICE;
                SetViewModelForCheckInService();
            } else if (ParamIn?.bFunctionCd == ViewModelCode.PICKUPPASSENGERLIST) {
                __passengerType = PASSENGER_TYPE.PICKUPSERVICE;
                SetViewModelForPickupService();
            }

            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadSearchPanelData();
            this.SearchPanelVM.ShowShortSearchPanel();

            this.IsBusy = false;

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override async void Run_ResetCommand() {
            SearchPanelVM?.Reset();

            __statusKey = " ";

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        public override void Run_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();
            SearchStr_Org = SearchPanelVM.GetSearchStr();
            __statusKey = SearchPanelVM.UcList1VM.Key == " " ? null : SearchPanelVM.UcList1VM.Key;
            UcPagerVM.PageNum = 1;
        }

        public override async void Run_ListViewExportAllCommand(object pListView) {
            try {
                this.IsBusy = true;

                var _rp = await Task.Factory.StartNew(() => this.LoadData(1, int.MaxValue));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0)
                    ExportToExcel.ExportFromListView<GetCheckInPassengerDetailListResult>(pListView as ListView, list);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetCheckInPassengerDetailListResult);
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
        #endregion

        #region ASYNC CALL
        private async Task LoadSearchPanelData() {
            try {
                ObservableCollection<Option> _statusLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(500),
                        () => _statusLst = Helper.Utils.GetLookupList("PASSENGER_STATUS"));
                });

                StatusLst = new ObservableCollection<Option>();
                StatusLst.AddRange(_statusLst?.Where(item => item.Key != "CO"));

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Factory.StartNew(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    CheckInPassengerLst = new ObservableCollection<GetCheckInPassengerDetailListResult>(list);
                    UcPagerVM.RecordCount = CheckInPassengerLst.FirstOrDefault().wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    CheckInPassengerLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }


        private GetCheckInPassengerDetailListRp LoadData(int pPageNum, int pPageSize) {
            var _rt = new GetCheckInPassengerDetailListRt {
                pwType = __passengerType,
                pwStatus = string.IsNullOrEmpty(__statusKey) ? "" : __statusKey,
                bPageNum = pPageNum,
                bPageSize = pPageSize,
                pwLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetCheckInPassengerDetailList(_rt);
        }

        private GetCheckInPassengerDetailListResult[] LoadDataCallback(GetCheckInPassengerDetailListRp _rp) {
            GetCheckInPassengerDetailListResult[] list = null;

            if (_rp.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    list = _rp.wLst;
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

            return list;
        }
        #endregion

        #region PRIVATE FUNTION
        private async void EditPassengerDetails(object pRecord) {
            GetCheckInPassengerDetailListResult result = pRecord as GetCheckInPassengerDetailListResult;
            ModelBase _param = new ModelBase() { bData = new UcPassengerInfoModel(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = result.wPersonRid;
            _param.bPageActionType = "UpdatePassengerInfoPageGridDetails";
            _param.bData = CreatePassengerInfoDetails(result);
            CreatePopup(typeof(View.UserControls.UcPassengerInfoView), "", _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private void DeletePassengerDetails(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }

        private UcPassengerInfoModel CreatePassengerInfoDetails(GetCheckInPassengerDetailListResult result) {
            var _passenger = new UcPassengerInfoModel();

            if (result != null) {
                _passenger.BookingRefNo = result.wBookingRefNo;
                _passenger.GetPassengerDetailsResult = new GetPassengerDetailsByBookingId_BookingResult();
                _passenger.GetPassengerDetailsResult.RowID = result.RowID;
                _passenger.GetPassengerDetailsResult.wAccount = result.wAccount;
                _passenger.GetPassengerDetailsResult.wAgentCode_Display = result.wDebitAccountName;
                _passenger.GetPassengerDetailsResult.wAirlineId = result.wAirlineId;
                _passenger.GetPassengerDetailsResult.wAirTicketBookingRid = result.wAirTicketBookingRid;
                _passenger.GetPassengerDetailsResult.wAirTicketGroupBookingRid = result.wAirTicketGroupBookingRid;
                _passenger.GetPassengerDetailsResult.wPersonRid = result.wPersonRid;
                _passenger.GetPassengerDetailsResult.wCancelDt = result.wCancelDt;
                _passenger.GetPassengerDetailsResult.wCancelReasonCd = result.wCancelReasonCd;
                _passenger.GetPassengerDetailsResult.wPersonTravelDocNo = result.wPersonTravelDocNo;
                _passenger.GetPassengerDetailsResult.wClientTicketNo = result.wClientTicketNo;
                _passenger.GetPassengerDetailsResult.wDestination = result.wDestination;
                _passenger.GetPassengerDetailsResult.wCancelDt = result.wCancelDt;
                _passenger.GetPassengerDetailsResult.wCancelDebitDt = result.wCancelDebitDt;
                _passenger.GetPassengerDetailsResult.wCancelReasonCd = result.wCancelReasonCd;
                _passenger.GetPassengerDetailsResult.wAirlineId = result.wAirlineId;
                _passenger.GetPassengerDetailsResult.wDepartFlightNo = result.wDepartFlightNo;
                _passenger.GetPassengerDetailsResult.wTakeOffDt = result.wTakeOffDt;
                _passenger.GetPassengerDetailsResult.wDestination = result.wDestination;
                _passenger.GetPassengerDetailsResult.wType = result.wType;
                _passenger.GetPassengerDetailsResult.wIsValidDateLessThanSixMnth = result.wIsValidDateLessThanSixMnth;
                _passenger.GetPassengerDetailsResult.wRequesterAcc = result.wAgentCodeIn;
                _passenger.GetPassengerDetailsResult.wCheckInServiceOrderNo = result.WOrderNo;
                _passenger.GetPassengerDetailsResult.wBookingRid = result.wBookingRid;
                _passenger.GetPassengerDetailsResult.wCancelReasonCd = result.wCancelReasonCd;
                _passenger.GetPassengerDetailsResult.wOtherReason = result.wOtherReason;
                _passenger.GetPassengerDetailsResult.wCheckInServiceBookingRid = result.wCheckInServiceBookingRid;
                _passenger.GetPassengerDetailsResult.wPassengerSeqNo = result.wPassengerSeqNo == null ? 0 : Convert.ToInt16(result.wPassengerSeqNo);
                _passenger.ReqAgentCodeIn = Convert.ToInt64(result.wReqAgentCodeIn);
                _passenger.wDebitDt = result.wDebitDt;
                _passenger.wExpDt = result.wExpDt;
                _passenger.BookingType = result.wType == PASSENGER_TYPE.PICKUPSERVICE ? BookingType.PICKUPSERVICE : BookingType.CHECKINSERVICE;
                _passenger.BookingRid = result.wBookingRid;
                _passenger.IsPassengerType = true;
                _passenger.BookingClientStatus = result.wPassengerBookingStatus;
                _passenger.GetPassengerDetailsResult.wPassengerBookingStatus = result.wPassengerBookingStatus;
                _passenger.GetPassengerDetailsResult.wStatus = result.wStatus;
                _passenger.GetPassengerDetailsResult.wRemark = result.wRemark;
            }

            return _passenger;
        }

        private async void OnDeleteData(GetCheckInPassengerDetailListResult result) {
            try {
                // To Update Passenger detail if it is from Passenger Detail List UI.
                var resultList = new[] {
                new SetPassengerDetailsResult {
                        RowID = result.RowID,
                        wBookingRid = result.wBookingRid,
                        wStatus = result.wStatus,
                        wPassengerBookingStatus = "CL",
                        wPassengerSeqNo = result.wPassengerSeqNo,
                        wUpdDt = result.wUpdDt,
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wType = __passengerType,
                        wIsValidDateLessThanSixMnth = result.wIsValidDateLessThanSixMnth,
                        wIsWaiting = 'N',
                        wRefRid = result.wRefRid,
                        wCancelBy = (long)LoginInfo.wUserRid,
                        wCancelReasonCd = string.Empty
                    }
            };

                ParamIn.bActionType = ActionType.DELETE;
                var rt = new SetPassengerDetailsRt {
                    pLst = resultList,
                    bActionType = ParamIn.bActionType.ToString()[0],
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Factory.StartNew(() => __repository.SetPassengerDetails(rt, ParamIn.bActionType));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Passenger Info Details", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    await this.LoadData();
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Check-In Service Passenger  Delete", e.Message));
            } finally {
                this.IsBusy = false;
            }
        }

        private SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                SearchPanelModel = new List<SearchPanelModel>()
            };

            _spvm.SearchPanelModel.Add(
              new SearchPanelModel {
                  pControl = SearchControl.UcList1,
                  pUcList_ItemListName = Lang.wStatus,
                  pVisibility = true,
                  pSeq = 1,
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
