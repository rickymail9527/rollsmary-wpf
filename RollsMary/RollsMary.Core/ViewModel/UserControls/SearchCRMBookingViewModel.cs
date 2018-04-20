using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Core.CoreService;
using RollsMary.Core.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Core.ViewModel.UserControls {
    public class SearchCRMBookingViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SearchCRMBookingViewModel>(TypeKey);
        }

        #region properties
        private ICoreRepository __repository;
        #endregion

        #region constructor
        public SearchCRMBookingViewModel() {
            IsSearchShow = Visibility.Hidden;
            __repository = new CoreRepository();
            SearchCommand = new RelayCommand(OnSearchCommand);
        }
        #endregion

        #region getter and setter

        private string __wSearchLabel = Lang.txtSearchCRMBookingNo;
        public string wSearchLabel { get { return __wSearchLabel; } set { Set(() => wSearchLabel, ref __wSearchLabel, value); } }

        private string __wSearchText;
        public string wSearchText { get { return __wSearchText; } set { Set(() => wSearchText, ref __wSearchText, value); } }

        private bool __isSearchEnable = true;
        public bool IsSearchEnable { get { return __isSearchEnable; } set { Set(() => IsSearchEnable, ref __isSearchEnable, value); } }

        private Visibility __isSearchShow = Visibility.Hidden;
        public Visibility IsSearchShow { get { return __isSearchShow; } set { Set(() => IsSearchShow, ref __isSearchShow, value); } }

        public bool IsSearchBookingVisbility {
            get { return Check_RoleFunction("SEARCH", "SEARCHBOOKING"); }
        }

        #endregion getter and setter

        #region private functions

        private void OnSearchCommand() {
            IsSearchEnable = false;
            try {
                if (!string.IsNullOrEmpty(wSearchText)) {
                    GetCRMBookingByBookingRefNoRp _rp = __repository.GetCRMBookingByBookingRefNo(new GetCRMBookingByBookingRefNoRt { pBookingRefNo = wSearchText.Trim() });
                    if (_rp?.msg == "OK") {
                        if (_rp.wLst?.Length > 0) {
                            var _result = _rp.wLst.FirstOrDefault();
                            this.TryShowCRMBooking(_result.wBookingType, _result.wBookingRid);
                        } else {
                            ShowMessage(DialogType.Information, Lang.txtMsgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp?.msg);
                    }
                }

            } finally {
                IsSearchEnable = true;
            }

        }
        #endregion

        #region Open CRM Booking
        private void TryShowCRMBooking(string pBookingType, long pBookingRid) {
            switch (pBookingType?.ToLower()) {
                //其他消費 RefNo like 'D%'
                case "additionalexpenses":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.AdditionalExpensesInfoDtlView", pBookingRid);
                    break;
                //機票預訂  RefNo like 'A%'
                case "airticket":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingAirTicketDtlView", pBookingRid);
                    break;
                //流動登機  RefNo like 'C%'
                case "chk_in_svc":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingCheckInDtlView", pBookingRid);
                    break;
                //船票訂務  RefNo like 'F%'
                case "ferry":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingFerryDtlView", pBookingRid);
                    break;
                //直升機票預訂  RefNo like 'L%'
                case "heli":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingHeliDtlView", pBookingRid);
                    break;
                //警察開路預訂  RefNo like 'E%'
                case "leading_service":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.LeadingServiceDtlView", pBookingRid);
                    break;
                //機場貴賓服務  RefNo like 'U%'
                case "pickup_service":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.PickupServiceDtlView", pBookingRid);
                    break;
                //私人飛機預訂  RefNo like 'P%'
                case "pp":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingPrivatePlaneDtlView", pBookingRid);
                    break;
                //餐廳預訂  RefNo like 'R'
                case "restaurant":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingRestaurantDtlView", pBookingRid);
                    break;
                //表演門票預訂  RefNo like 'S%'
                case "showticket":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingShowTicketInfoDtlView", pBookingRid);
                    break;
                //導遊預訂  RefNo like 'G%'
                case "tour":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.TourGuideDtlView", pBookingRid);
                    break;
                //旅遊套票  RefNo like 'K%'
                case "travel_package":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingTravelPackageDtlView", pBookingRid);
                    break;
                //簽證  RefNo like 'V%'
                case "visa":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingVisaApplicationDtlView", pBookingRid);
                    break;
                //房間預訂 eBookingRoom.RowID
                case "room":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.RoomBookingDtlView", pBookingRid);
                    break;
                //酒店查詢
                case "hotel":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.HotelBookingDtlView", pBookingRid);
                    break;
                default:
                    break;
            }
        }

        private void TryShowRelatedView(string assemblyName, string className, long rowId) {
            if (rowId > 0) {
                ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd, bRowID = rowId };
                CreatePopup(assemblyName, className, "", _param, true, _param.bActionType);
            } else {
                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
            }
        }
        #endregion

        #region iCommand

        public ICommand SearchCommand { get; set; }

        #endregion iCommand
    }
}
