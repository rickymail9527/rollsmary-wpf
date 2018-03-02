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
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {
    public class BookingCheckInPassengerLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingCheckInPassengerLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region Private Properties
        private IBookingRepository __repository;
        private string __statusKey = string.Empty;
        private string __passengerType;
        private GetCheckInPassengerDetailListResult _editPassInfo = null;
        #endregion

        public BookingCheckInPassengerLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }

        // Property for get set CheckIn Service Result Data.
        private ActionCheckInServiceRt _actionCheckInServiceDtlResult;
        public ActionCheckInServiceRt ActionCheckInServiceDtlResultData {
            get { return _actionCheckInServiceDtlResult; }
            set {
                Set(() => ActionCheckInServiceDtlResultData, ref _actionCheckInServiceDtlResult, value);
                RaisePropertyChanged("ActionCheckInServiceDtlResultData");
            }
        }

        private UcPagerViewModel __UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    // __UcPagerVM.PageSize = 999;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        public override void Preload() {
            if (ParamIn != null && ParamIn.bFunctionCd == ViewModelCode.BOOKINGCHECKINPASSENGERLST) {
                __passengerType = PASSENGER_TYPE.CHECKIN_SERVICE;
                SetViewModelForCheckInService();
            } else if (ParamIn != null && ParamIn.bFunctionCd == ViewModelCode.PICKUPPASSENGERLIST) {
                __passengerType = PASSENGER_TYPE.PICKUPSERVICE;
                SetViewModelForPickupService();
            }

            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);

            Run_Base_Command(CommandLst.SearchCommand);
            //LoadData();
            base.Preload();
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;

            var list = await this.LoadData(1, int.MaxValue);
            if (list?.Any() == true) {
                ExportToExcel.ExportFromListView<GetCheckInPassengerDetailListResult>(pListView as ListView, list);
            }

            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }

        private void SetViewModelForPickupService() {
            FunctionCd = ViewModelCode.PICKUPPASSENGERLIST;
            ModuleTitle = "PICKUPPASSENGERLIST";
            TitleName = Lang.typePICKUPPASSENGERLIST_Core;
            Set_ViewModel();
        }

        private void SetViewModelForCheckInService() {
            FunctionCd = ViewModelCode.BOOKINGCHECKINPASSENGERLST;
            ModuleTitle = "BOOKINGCHECKINPASSENGERLST";
            TitleName = Lang.typeCHECK_IN_SERVICE_Core;
            Set_ViewModel();
        }

        #region Reset Command
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            __statusKey = " ";
            LoadData();
            base.Run_ResetCommand();
        }
        #endregion
        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            __statusKey = __spvm.UcList1VM.Key == " " ? null : __spvm.UcList1VM.Key;
            UcPagerVM.PageNum = 1;
            //LoadData();This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        private ObservableCollection<GetCheckInPassengerDetailListResult> __checkInServicePassengerInfoResultData;
        public ObservableCollection<GetCheckInPassengerDetailListResult> CheckInServicePassengerInfoResultData {
            get { return __checkInServicePassengerInfoResultData; }
            set { Set(() => CheckInServicePassengerInfoResultData, ref __checkInServicePassengerInfoResultData, value); }
        }

        #region Passenger Edit and Delete
        private ICommand __editPassengerDetailcmd;
        public ICommand EditPassengerDetailCmd {
            get {
                if (__editPassengerDetailcmd == null) {
                    __editPassengerDetailcmd = new RelayCommand<object>((param) => EditPassengerDetails(param));
                }
                return __editPassengerDetailcmd;
            }
        }

        private ICommand __deletePassengerInfocmd;
        public ICommand DeletePassengerInfoCmd {
            get {
                if (__deletePassengerInfocmd == null) {
                    __deletePassengerInfocmd = new RelayCommand<object>((param) => DeletePassengerDetails(param));
                }
                return __deletePassengerInfocmd;
            }
        }

        private void EditPassengerDetails(object pRecord) {
            GetCheckInPassengerDetailListResult result = pRecord as GetCheckInPassengerDetailListResult;
            //__editPassInfo = result;
            ModelBase _param = new ModelBase() { bData = new UcPassengerInfoModel(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = result.wPersonRid;
            _param.bPageActionType = "UpdatePassengerInfoPageGridDetails";
            _param.bData = CreatePassengerInfoDetails(result);
            CreatePopup(typeof(View.UserControls.UcPassengerInfoView), "", _param, true, ActionType.UPDATE);
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pFunctionCd.ToUpper().Equals(ViewModelCode.UCPASSENGERINFO)) {
                LoadData();
            }
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }


        private UcPassengerInfoModel CreatePassengerInfoDetails(GetCheckInPassengerDetailListResult result) {
            UcPassengerInfoModel _ucPassengerInfoModel = new UcPassengerInfoModel();

            if (result != null) {
                _ucPassengerInfoModel.BookingRefNo = result.wBookingRefNo;
                //Open Passenger Info Page from booking page to update data
                _ucPassengerInfoModel.GetPassengerDetailsResult = new GetPassengerDetailsByBookingId_BookingResult();
                _ucPassengerInfoModel.GetPassengerDetailsResult.RowID = result.RowID;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wAccount = result.wAccount;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wAgentCode_Display = result.wDebitAccountName;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wAirlineId = result.wAirlineId;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wAirTicketBookingRid = result.wAirTicketBookingRid;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wAirTicketGroupBookingRid = result.wAirTicketGroupBookingRid;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wPersonRid = result.wPersonRid;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelDt = result.wCancelDt;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelReasonCd = result.wCancelReasonCd;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wPersonTravelDocNo = result.wPersonTravelDocNo;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wClientTicketNo = result.wClientTicketNo;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wDestination = result.wDestination;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelDt = result.wCancelDt;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelDebitDt = result.wCancelDebitDt;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelReasonCd = result.wCancelReasonCd;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wAirlineId = result.wAirlineId;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wDepartFlightNo = result.wDepartFlightNo;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wTakeOffDt = result.wTakeOffDt;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wDestination = result.wDestination;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wType = result.wType;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wIsValidDateLessThanSixMnth = result.wIsValidDateLessThanSixMnth;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wRequesterAcc = result.wAgentCodeIn;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCheckInServiceOrderNo = result.WOrderNo;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wBookingRid = result.wBookingRid;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCancelReasonCd = result.wCancelReasonCd;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wOtherReason = result.wOtherReason;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wCheckInServiceBookingRid = result.wCheckInServiceBookingRid;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerSeqNo = result.wPassengerSeqNo == null ? 0 : Convert.ToInt16(result.wPassengerSeqNo);
                _ucPassengerInfoModel.ReqAgentCodeIn = Convert.ToInt64(result.wReqAgentCodeIn);
                _ucPassengerInfoModel.wDebitDt = result.wDebitDt;
                _ucPassengerInfoModel.wExpDt = result.wExpDt;
                _ucPassengerInfoModel.BookingType = result.wType == PASSENGER_TYPE.PICKUPSERVICE ? BookingType.PICKUPSERVICE : BookingType.CHECKINSERVICE;
                _ucPassengerInfoModel.BookingRid = result.wBookingRid;
                _ucPassengerInfoModel.IsPassengerType = true;
                _ucPassengerInfoModel.BookingClientStatus = result.wPassengerBookingStatus;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wPassengerBookingStatus = result.wPassengerBookingStatus;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wStatus = result.wStatus;
                _ucPassengerInfoModel.GetPassengerDetailsResult.wRemark = result.wRemark;
            }
            return _ucPassengerInfoModel;
        }

        private void DeletePassengerDetails(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }


        private void OnDeleteData(GetCheckInPassengerDetailListResult pRecord) {
            GetCheckInPassengerDetailListResult result = pRecord;
            // To Update Passenger detail if it is from Passenger Detail List UI.
            List<SetPassengerDetailsResult> resultList = new List<SetPassengerDetailsResult>();
            resultList.Add(
                    new SetPassengerDetailsResult {
                        RowID = result.RowID,
                        wBookingRid = result.wBookingRid,
                        wStatus = result.wStatus,
                        wPassengerBookingStatus = "CL",
                        wPassengerSeqNo = result.wPassengerSeqNo,
                        wUpdDt = result.wUpdDt,
                        //wUpdBy = (long)LoginInfo.wUserRid,
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wType = __passengerType,
                        wIsValidDateLessThanSixMnth = result.wIsValidDateLessThanSixMnth,
                        wIsWaiting = 'N',
                        wRefRid = result.wRefRid,
                        wCancelBy = (long)LoginInfo.wUserRid,
                        wCancelReasonCd = string.Empty
                    });

            ParamIn.bActionType = ActionType.DELETE;
            SetPassengerDetailsRt rt = new SetPassengerDetailsRt();
            rt.pLst = resultList.ToArray();
            rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
            rt.bMainCompNo = LoginInfo.wCompMainNo;
            rt.bIp = LoginInfo.wCurrentIp;
            SetPassengerDetailsRp _rp = __repository.SetPassengerDetails(rt, ParamIn.bActionType);
            if (!_rp.msg.Equals("OK")) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Passenger Info Details", ParamIn.bActionType.ToString(), _rp.msg));
            }
            LoadData();
        }


        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetCheckInPassengerDetailListResult);
        }
        #endregion

        #endregion

        private void SetCheckInServiceActivityLogForDelete(GetCheckInServiceResult result) {
            if (result == null) {
                return;
            }
            string wCategory = string.Empty;
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel item in SysInfo.mCRMDBLookup.Where(x => x.wType == "CheckIn_Service_Category" && x.wStatus == 'A').ToList()) {
                    if (item.wTitle.ToUpper().Equals("Check-In Service")) {
                        wCategory = item.wCode;
                        break;
                    }
                }
            }
            if (string.IsNullOrEmpty(wCategory)) {
                wCategory = "Check-In";
            }
        }

        private async void LoadData() {
            this.IsBusy = true;

            var list = await this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize);
            if (list?.Any() == true) {
                CheckInServicePassengerInfoResultData = new ObservableCollection<GetCheckInPassengerDetailListResult>(list);
                __UcPagerVM.RecordCount = CheckInServicePassengerInfoResultData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                if (__spvm != null) {
                    __spvm.ShowShortSearchPanel();
                }
            } else {
                if (CheckInServicePassengerInfoResultData != null)
                    CheckInServicePassengerInfoResultData.Clear();

                __UcPagerVM.RecordCount = 0;
            }

            this.IsBusy = false;
        }


        private async Task<GetCheckInPassengerDetailListResult[]> LoadData(int pageNum, int pageSize) {
            var request = new GetCheckInPassengerDetailListRt {
                pwType = __passengerType,
                pwStatus = string.IsNullOrEmpty(__statusKey) ? "" : __statusKey,
                pwLangCd = LoginInfo.wUsrSysLang,
                bPageNum = pageNum,
                bPageSize = pageSize,
                bIp = LoginInfo.wCurrentIp
            };

            try {
                var response = await __repository.GetCheckInPassengerDetailListAsync(request);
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

        #region Data Binding
        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }
        #endregion

        // New prop for User Control VM.
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BOOKINGCHECKINPASSENGERLST;
            ModuleTitle = "BOOKINGCHECKINPASSENGERLST";
            base.Set_ViewModel();
        }

        #region UC
        //Search Panel Binding
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    LoadStatus();

                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pControl = SearchControl.UcList1,
                          pUcList_ItemListName = Lang.wStatus,
                          pVisibility = true,
                          pSeq = 1,
                          pParentPanel = ParentPanel.NormalPanel,
                          pUcList_ItemList = StatusLst.ToList(),
                          pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                          pUcList_ShowType = UcListShowType.ComboBox
                      });
                }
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

        #region Function
        private void LoadStatus() {
            IsBusy = true;
            try {
                StatusLst = Helper.Utils.GetLookupList("PASSENGER_STATUS");

                if (StatusLst != null)
                    StatusLst = new ObservableCollection<Option>(StatusLst.Where(x => x.Key != "CO"));

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        #endregion
    }
}
