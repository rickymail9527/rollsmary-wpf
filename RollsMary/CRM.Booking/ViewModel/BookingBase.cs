using CRM.Share.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
using System;
using System.Linq;
using System.Threading.Tasks;

namespace CRM.Booking.ViewModel {
    public class BookingBase : ViewModelBase {
        public override void Cleanup() {
            this.PropertyChanged -= BookingBase_PropertyChanged;
            //Clean all the vm which u use in this vm            
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BookingBase>(TypeKey);
            /**************************************************************/
        }
        public BookingBase() {
            __passengerGridStatusHandler = new GridStatusHandler();
            __voucherGridStatusHandler = new GridStatusHandler();
            __additionalExpGridStatusHandler = new GridStatusHandler();
            __allotmentGridStatusHandler = new GridStatusHandler();
        }

        #region Setters/Getters

        /// <summary>
        /// Get Set Passenger Grid Visibility
        /// </summary>
        private GridStatusHandler __passengerGridStatusHandler;
        public GridStatusHandler PassengerGridStatusHandler {
            get { return __passengerGridStatusHandler; }
            set {
                Set(() => PassengerGridStatusHandler, ref __passengerGridStatusHandler, value);
                RaisePropertyChanged("PassengerGridStatusHandler");
            }
        }

        /// <summary>
        /// Get Set Voucher Grid Visibility
        /// </summary>
        private GridStatusHandler __voucherGridStatusHandler;
        public GridStatusHandler VoucherGridStatusHandler {
            get { return __voucherGridStatusHandler; }
            set {
                Set(() => VoucherGridStatusHandler, ref __voucherGridStatusHandler, value);
                RaisePropertyChanged("VoucherGridStatusHandler");
            }
        }

        /// <summary>
        /// Get Set Additional Expenses Grid Visibility
        /// </summary>
        private GridStatusHandler __additionalExpGridStatusHandler;
        public GridStatusHandler AdditionalExpGridStatusHandler {
            get { return __additionalExpGridStatusHandler; }
            set {
                Set(() => AdditionalExpGridStatusHandler, ref __additionalExpGridStatusHandler, value);
                RaisePropertyChanged("AdditionalExpGridStatusHandler");
            }
        }

        /// <summary>
        /// Get Set Allotment Grid Visibility
        /// </summary>
        private GridStatusHandler __allotmentGridStatusHandler;
        public GridStatusHandler AllotmentGridStatusHandler {
            get { return __allotmentGridStatusHandler; }
            set {
                Set(() => AllotmentGridStatusHandler, ref __allotmentGridStatusHandler, value);
                RaisePropertyChanged("AllotmentGridStatusHandler");
            }
        }


        /// <summary>
        /// Get Set Voucher Grid Visibility
        /// </summary>

        // use for ticket collection
        private bool __isCollected;
        public bool IsCollected {
            get { return __isCollected; }
            set {
                Set(() => IsCollected, ref __isCollected, value);
                RaisePropertyChanged("IsCollected");
            }
        }

        //use for hotel module
        private char __wHasStaffGetKey;
        public char wHasStaffGetKey {
            get { return __wHasStaffGetKey; }
            set {
                Set(() => wHasStaffGetKey, ref __wHasStaffGetKey, value);
                RaisePropertyChanged("wHasStaffGetKey");
            }
        }

        //use for hotel module
        private char __wHasClientGetKey;
        public char wHasClientGetKey {
            get { return __wHasClientGetKey; }
            set {
                Set(() => wHasClientGetKey, ref __wHasClientGetKey, value);
                RaisePropertyChanged("wHasClientGetKey");
            }
        }

        //use for hotel module
        private bool __IsCounterKeyVisible = true;
        public bool IsCounterKeyVisible {
            get { return __IsCounterKeyVisible; }
            set {
                Set(() => IsCounterKeyVisible, ref __IsCounterKeyVisible, value);
                RaisePropertyChanged("IsCounterKeyVisible");
            }
        }

        public bool __isChangeOrderVisible = true;
        public bool IsChangeOrderVisible {
            get { return __isChangeOrderVisible; }
            set {
                Set(() => IsChangeOrderVisible, ref __isChangeOrderVisible, value);
                RaisePropertyChanged("IsChangeOrderVisible");
            }
        }
        //use for hotel request
        public bool __isRefundVisible = true;
        public bool IsRefundVisible {
            get { return __isRefundVisible; }
            set {
                Set(() => IsRefundVisible, ref __isRefundVisible, value);
                RaisePropertyChanged("IsRefundVisible");
            }
        }
        private string __lockUnLock;
        public string LockUnLock {
            get { return __lockUnLock; }
            set {
                Set(() => LockUnLock, ref __lockUnLock, value);
                RaisePropertyChanged("LockUnLock");
            }
        }

        private string __bookingStatus;
        public string BookingStatus {
            get { return __bookingStatus; }
            set {
                Set(() => BookingStatus, ref __bookingStatus, value);
                UpdateActionBarStausButtonHandler();
                RaisePropertyChanged("BookingStatus");
            }
        }

        private string __parentBookingStatus;
        public string ParentBookingStatus {
            get { return __parentBookingStatus; }
            set {
                Set(() => ParentBookingStatus, ref __parentBookingStatus, value);
                RaisePropertyChanged("ParentBookingStatus");
            }
        }

        /// <summary>
        /// Get Set BookingType
        /// </summary>
        private BookingType __typeOfBooking = BookingType.NONE;
        public BookingType TypeOfBooking {
            get { return __typeOfBooking; }
            set {
                Set(() => TypeOfBooking, ref __typeOfBooking, value);
            }
        }

        private BookingType __parentBookingType = BookingType.NONE;
        public BookingType ParentBookingType {
            get { return __parentBookingType; }
            set {
                Set(() => ParentBookingType, ref __parentBookingType, value);
                RaisePropertyChanged("ParentBookingType");
            }
        }

        #endregion

        /// <summary>
        /// Function to show and hide Add, Edit and Delete grid buttons
        /// </summary>
        /// <param name="status"></param>
        public void UpdateGridVisibilityHandler(string status) {

            if (string.IsNullOrEmpty(status)) {
                InProcessBookingStatusHandler();
            } else {
                SetGridValues(status);
            }
        }

        /// <summary>
        /// Function to show and hide button on Action bar
        /// </summary>
        public void UpdateActionBarStausButtonHandler() {
            LabelExt1 = LabelExt2 = LabelExt3 = LabelExt4 = string.Empty;
            if (string.IsNullOrEmpty(BookingStatus) || TypeOfBooking == BookingType.NONE)
                return;
            switch (BookingStatus.ToLower()) {
                case "p":
                    // Added dynamic confirm payment button
                    if (TypeOfBooking != BookingType.PASSENGER) {

                        if (ParentBookingType != BookingType.AIRTICKET && ParentBookingType != BookingType.PRIVATEPLANE && ParentBookingType != BookingType.CHECKINSERVICE && ParentBookingType != BookingType.HELI) {
                            var uriSourceCP = new Uri(@"/RollsMary.Share;Component/Resources/images/payment_confirmation.png", UriKind.Relative);
                            ImageSourceExt1 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCP);
                            LabelExt1 = Lang.Action_ConfirmPayment;
                            Ext1ActionType = "CONFIRMPAYMENT";
                            Set_CommandVisibilty(CommandLst.Ext1Command);


                        }

                        // Added dynamic cancel booking button
                        var uriSourceCL = new Uri(@"/RollsMary.Share;Component/Resources/images/cancel_booking.png", UriKind.Relative);
                        ImageSourceExt2 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCL);
                        LabelExt2 = Lang.Action_CancelBooking;
                        //for hotel action type is cancel booking and for other is cancelled
                        if (TypeOfBooking == BookingType.HOTEL || TypeOfBooking == BookingType.TOURGUIDE || TypeOfBooking == BookingType.ROOM ||
                            TypeOfBooking == BookingType.SHOWTICKET || TypeOfBooking == BookingType.PICKUPSERVICE ||
                            TypeOfBooking == BookingType.LEADINGSERVICE)
                            Ext2ActionType = "CANCELBOOKING";
                        else
                            Ext2ActionType = "CANCELLED";
                        Set_CommandVisibilty(CommandLst.Ext2Command);

                        // Added dynamic unqulified button
                        var uriSourceUQ = new Uri(@"/RollsMary.Share;Component/Resources/images/Unqualified.png", UriKind.Relative);
                        ImageSourceExt3 = new System.Windows.Media.Imaging.BitmapImage(uriSourceUQ);
                        LabelExt3 = Lang.Action_Unqualified;
                        Ext3ActionType = "UNQUALIFIED";
                        Set_CommandVisibilty(CommandLst.Ext3Command);
                    }

                    break;
                case "c":
                    if (TypeOfBooking != BookingType.RESTAURANT && ParentBookingType != BookingType.CHECKINSERVICE && ParentBookingType != BookingType.PICKUPSERVICE) {
                        // Added dynamic refund button
                        //客戶資料頁只有直升機非包機、飛機、簽證這3個才會設為true
                        if (IsRefundVisible) {
                            var uriSourceRF = new Uri(@"/RollsMary.Share;Component/Resources/images/refund.png", UriKind.Relative);
                            ImageSourceExt1 = new System.Windows.Media.Imaging.BitmapImage(uriSourceRF);
                            LabelExt1 = Lang.Action_Refund;
                            Ext1ActionType = "REFUND";
                            Set_CommandVisibilty(CommandLst.Ext1Command);
                        }
                    }

                    if ((TypeOfBooking == BookingType.CHECKINSERVICE || TypeOfBooking == BookingType.AIRTICKET || TypeOfBooking == BookingType.FERRY || TypeOfBooking == BookingType.SHOWTICKET || TypeOfBooking == BookingType.VISA) && !IsCollected) {
                        // Added dynamic ticket collection button
                        var uriSourceCCKEY = new Uri(@"/RollsMary.Share;Component/Resources/images/Counter Collected Key.png", UriKind.Relative);
                        ImageSourceExt2 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCCKEY);
                        LabelExt2 = Lang.wTicketCollection;
                        if (TypeOfBooking == BookingType.SHOWTICKET)
                            Ext2ActionType = "TICKETCOLL";
                        else if (TypeOfBooking == BookingType.VISA || TypeOfBooking == BookingType.CHECKINSERVICE) {
                            Ext2ActionType = "TICKETCOLLECT";
                        } else
                            Ext2ActionType = "TICKETCOLLECTED";
                        Set_CommandVisibilty(CommandLst.Ext2Command);
                        Set_CommandEnable(CommandLst.Ext2Command, true);
                    } else if (TypeOfBooking == BookingType.ROOM) {
                        // Added dynamic change check-in button
                        var uriSourceCCDKEY = new Uri(@"/RollsMary.Share;Component/Resources/images/Check-In Date.png", UriKind.Relative);
                        ImageSourceExt2 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCCDKEY);
                        LabelExt2 = Lang.Action_ChnageCheckIn;
                        Ext2ActionType = "CHANGECHECKIN";
                        Set_CommandVisibilty(CommandLst.Ext2Command);

                        if (wHasStaffGetKey != 'Y' || (wHasStaffGetKey == 'Y' && wHasClientGetKey == 'Y')) {
                            // Added dynamic counter collect key button
                            var uriSourceCCKEY = new Uri(@"/RollsMary.Share;Component/Resources/images/Counter Collected Key.png", UriKind.Relative);
                            ImageSourceExt3 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCCKEY);
                            LabelExt3 = Lang.Action_CollectKey;
                            Ext3ActionType = "COLLECTEDKEY";
                            Set_CommandVisibilty(CommandLst.Ext3Command);
                        } else if (wHasClientGetKey != 'Y' && wHasStaffGetKey == 'Y') {
                            // Added dynamic client collect key button
                            var uriSourceCCKEY = new Uri(@"/RollsMary.Share;Component/Resources/images/Collect_Key.png", UriKind.Relative);
                            ImageSourceExt3 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCCKEY);
                            LabelExt3 = Lang.Action_ClientCltKey;
                            Ext3ActionType = "CLIENTCLTKEY";
                            Set_CommandVisibilty(CommandLst.Ext3Command);
                        }
                    } else if (TypeOfBooking == BookingType.PASSENGER && !string.IsNullOrEmpty(ParentBookingStatus) && ParentBookingStatus.ToLower() == "c") {
                        if (IsChangeOrderVisible && (ParentBookingType == BookingType.AIRTICKET || ParentBookingType == BookingType.HELI)) {
                            // Added dynamic cancel check out button
                            var uriSourceCCO = new Uri(@"/RollsMary.Share;Component/Resources/images/Check-In Date.png", UriKind.Relative);
                            ImageSourceExt2 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCCO);
                            LabelExt2 = Lang.Action_ChangeOrder;
                            Ext2ActionType = "CHANGEORDER";
                            Set_CommandVisibilty(CommandLst.Ext2Command);

                            // Added dynamic confirm payment button
                            var uriSourceCP = new Uri(@"/RollsMary.Share;Component/Resources/images/payment_confirmation.png", UriKind.Relative);
                            ImageSourceExt4 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCP);
                            LabelExt4 = Lang.Action_Complete;
                            Ext4ActionType = "CONFIRMPAYMENT";
                            Set_CommandVisibilty(CommandLst.Ext4Command);
                        }
                        if (ParentBookingType == BookingType.AIRTICKET) {
                            // Added dynamic cancel check out button
                            //task：#39114 原來在客人記錄的待飛功能可以remove
                            //var uriSourceWTD = new Uri(@"/RollsMary.Share;Component/Resources/images/waiting_Departure.png", UriKind.Relative);
                            //ImageSourceExt3 = new System.Windows.Media.Imaging.BitmapImage(uriSourceWTD);
                            //LabelExt3 = Lang.Action_WaitingToDepart;
                            //Ext3ActionType = "WAITINGTODEPART";
                            //Set_CommandVisibilty(CommandLst.Ext3Command);
                        }
                    } else if (TypeOfBooking == BookingType.HELI) {
                        if (IsChangeOrderVisible) {
                            // Added dynamic cancel check out button
                            var uriSourceCCO = new Uri(@"/RollsMary.Share;Component/Resources/images/Check-In Date.png", UriKind.Relative);
                            ImageSourceExt2 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCCO);
                            LabelExt2 = Lang.Action_ChangeOrder;
                            Ext2ActionType = "CHANGEORDER";
                            Set_CommandVisibilty(CommandLst.Ext2Command);

                            // Added dynamic confirm payment button
                            var uriSourceCP = new Uri(@"/RollsMary.Share;Component/Resources/images/payment_confirmation.png", UriKind.Relative);
                            ImageSourceExt4 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCP);
                            LabelExt4 = Lang.Action_Complete;
                            Ext4ActionType = "CONFIRMPAYMENT";
                            Set_CommandVisibilty(CommandLst.Ext4Command);
                        }
                    } else if (TypeOfBooking == BookingType.RESTAURANT) {
                        // Added dynamic cancel booking button
                        var uriSourceCL = new Uri(@"/RollsMary.Share;Component/Resources/images/cancel_booking.png", UriKind.Relative);
                        ImageSourceExt2 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCL);
                        LabelExt2 = Lang.Action_CancelBooking;
                        Ext2ActionType = "CANCELLED";
                        Set_CommandVisibilty(CommandLst.Ext2Command);
                    }
                    break;
                case "ci":
                    // Added dynamic refund button
                    var uriSourceRF1 = new Uri(@"/RollsMary.Share;Component/Resources/images/refund.png", UriKind.Relative);
                    ImageSourceExt1 = new System.Windows.Media.Imaging.BitmapImage(uriSourceRF1);
                    LabelExt1 = Lang.Action_Refund;
                    Ext1ActionType = "REFUND";
                    Set_CommandVisibilty(CommandLst.Ext1Command);

                    // Added dynamic Change check-in button
                    var uriSourceCCDKEY1 = new Uri(@"/RollsMary.Share;Component/Resources/images/Check-In Date.png", UriKind.Relative);
                    ImageSourceExt2 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCCDKEY1);
                    LabelExt2 = Lang.Action_ChnageCheckIn;
                    Ext2ActionType = "CHANGECHECKIN";
                    Set_CommandVisibilty(CommandLst.Ext2Command);

                    if ((wHasStaffGetKey != 'Y') || (IsCounterKeyVisible)) {
                        // Added dynamic counter collect key button
                        var uriSourceCCKEY = new Uri(@"/RollsMary.Share;Component/Resources/images/Counter Collected Key.png", UriKind.Relative);
                        ImageSourceExt3 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCCKEY);
                        LabelExt3 = Lang.Action_CollectKey;
                        Ext3ActionType = "COLLECTEDKEY";
                        Set_CommandVisibilty(CommandLst.Ext3Command);
                    }

                    if ((wHasClientGetKey != 'Y' && wHasStaffGetKey == 'Y') || (!IsCounterKeyVisible)) {
                        // Added dynamic client collect key button
                        var uriSourceCCCKEY = new Uri(@"/RollsMary.Share;Component/Resources/images/Collect_Key.png", UriKind.Relative);
                        ImageSourceExt3 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCCCKEY);
                        LabelExt3 = Lang.Action_ClientCltKey;
                        Ext3ActionType = "CLIENTCLTKEY";
                        Set_CommandVisibilty(CommandLst.Ext3Command);
                    }
                    // Added dynamic check out button
                    var uriSourceCO = new Uri(@"/RollsMary.Share;Component/Resources/images/Check-Out.png", UriKind.Relative);
                    ImageSourceExt4 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCO);
                    LabelExt4 = Lang.Action_CheckOut;
                    Ext4ActionType = "CHECKOUT";
                    Set_CommandVisibilty(CommandLst.Ext4Command);
                    break;
                case "co":
                    if ((TypeOfBooking == BookingType.PASSENGER) || (TypeOfBooking == BookingType.HELI)) {
                        // Added dynamic confirm payment button
                        var uriSourceCCO = new Uri(@"/RollsMary.Share;Component/Resources/images/payment_confirmation.png", UriKind.Relative);
                        ImageSourceExt1 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCCO);
                        LabelExt1 = Lang.Action_ConfirmPayment;
                        Ext1ActionType = "CONFIRMPAYMENT";
                        Set_CommandVisibilty(CommandLst.Ext1Command);
                    } else if (TypeOfBooking == BookingType.ROOM) {
                        // Added dynamic cancel check out button
                        var uriSourceCCO = new Uri(@"/RollsMary.Share;Component/Resources/images/Cancel Check Out.png", UriKind.Relative);
                        ImageSourceExt1 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCCO);
                        LabelExt1 = Lang.Action_CancelCheckOut;
                        Ext1ActionType = "CANCELCHECKOUT";
                        Set_CommandVisibilty(CommandLst.Ext1Command);
                    }
                    break;
            }

            Set_CommandEnable();
            ReinitializeCommandBarState();
        }

        public void UpdateActionBarHandlerForHotelRequest(string status) {
            //取消、不達標狀態，不顯示鎖單
            if (!new[] { "CL", "UQ" }.Contains(status?.ToUpper())) {
                switch (LockUnLock) {
                    case Share.Global.Constants.ConstantString.HOTELREQUESTLOCK:
                        var uriSourceLK = new Uri(@"/RollsMary.Share;Component/Resources/images/lock.png", UriKind.Relative);
                        ImageSourceExt1 = new System.Windows.Media.Imaging.BitmapImage(uriSourceLK);
                        LabelExt1 = Lang.Action_RequestLock;
                        Ext1ActionType = "REQUESTLOCK";
                        Set_CommandVisibilty(CommandLst.Ext1Command);
                        break;
                    case Share.Global.Constants.ConstantString.HOTELREQUESTUNLOCK:
                        var uriSourceULK = new Uri(@"/RollsMary.Share;Component/Resources/images/unlock.png", UriKind.Relative);
                        ImageSourceExt1 = new System.Windows.Media.Imaging.BitmapImage(uriSourceULK);
                        LabelExt1 = Lang.Action_RequestUnlock;
                        Ext1ActionType = "REQUESTUNLOCK";
                        Set_CommandVisibilty(CommandLst.Ext1Command);
                        break;
                    default:
                        break;
                }
            }

            //取消按鈕，只在處理中狀態下顯示
            if (status?.ToUpper() == "P") {
                // Added dynamic cancel booking button
                var uriSourceCL = new Uri(@"/RollsMary.Share;Component/Resources/images/cancel_booking.png", UriKind.Relative);
                ImageSourceExt2 = new System.Windows.Media.Imaging.BitmapImage(uriSourceCL);
                LabelExt2 = Lang.Action_CancelBooking;
                Ext2ActionType = "CANCELLED";
                Set_CommandVisibilty(CommandLst.Ext2Command);
            }

            //不達標按鈕，只在處理中、部份完成狀態下顯示
            if (new[] { "P", "PC" }.Contains(status?.ToUpper())) {
                // Added dynamic unqulified button
                var uriSourceUQ = new Uri(@"/RollsMary.Share;Component/Resources/images/Unqualified.png", UriKind.Relative);
                ImageSourceExt3 = new System.Windows.Media.Imaging.BitmapImage(uriSourceUQ);
                LabelExt3 = Lang.Action_Unqualified;
                Ext3ActionType = "UNQUALIFIED";
                Set_CommandVisibilty(CommandLst.Ext3Command);
            }
        }

        public void ResetActionBarStatusButton() {
            LabelExt1 = LabelExt2 = LabelExt3 = LabelExt4 = string.Empty;
            Set_CommandVisibilty(CommandLst.Ext1Command);
            Set_CommandVisibilty(CommandLst.Ext2Command);
            Set_CommandVisibilty(CommandLst.Ext3Command);
            Set_CommandVisibilty(CommandLst.Ext4Command);
            Set_CommandVisibilty(CommandLst.Ext5Command);
        }

        /// <summary>
        /// Function to set visibility variables
        /// </summary>
        /// <param name="status"></param>
        private void SetGridValues(string status) {

            PassengerGridStatusHandler.AddVisibility = false;
            PassengerGridStatusHandler.EditVisibility = false;
            PassengerGridStatusHandler.DeleteVisibility = false;

            VoucherGridStatusHandler.AddVisibility = false;
            VoucherGridStatusHandler.EditVisibility = false;
            VoucherGridStatusHandler.DeleteVisibility = false;

            AdditionalExpGridStatusHandler.AddVisibility = false;
            AdditionalExpGridStatusHandler.EditVisibility = false;
            AdditionalExpGridStatusHandler.DeleteVisibility = false;

            AllotmentGridStatusHandler.AddVisibility = false;
            AllotmentGridStatusHandler.EditVisibility = false;
            AllotmentGridStatusHandler.DeleteVisibility = false;

            switch (status.ToLower()) {
                case "p":  // In progress
                    InProcessBookingStatusHandler();
                    break;
                case "co": // Change order
                    InProcessBookingStatusHandler();
                    if (TypeOfBooking == BookingType.ROOM) {
                        PassengerGridStatusHandler.EditVisibility = true;
                        AdditionalExpGridStatusHandler.EditVisibility = true;
                    }
                    break;
                case "c": // Completed
                    if (TypeOfBooking == BookingType.AIRTICKET || TypeOfBooking == BookingType.VISA || TypeOfBooking == BookingType.HELI) {
                        PassengerGridStatusHandler.EditVisibility = true;
                        PassengerGridStatusHandler.DeleteVisibility = false;
                        PassengerGridStatusHandler.AddVisibility = false;
                    } else {
                        PassengerGridStatusHandler.EditVisibility = true;
                        PassengerGridStatusHandler.DeleteVisibility = true;
                        PassengerGridStatusHandler.AddVisibility = true;
                    }
                    AdditionalExpGridStatusHandler.EditVisibility = true;
                    AdditionalExpGridStatusHandler.DeleteVisibility = true;
                    AdditionalExpGridStatusHandler.AddVisibility = true;
                    break;
                case "cl": // Cancelled
                    PassengerGridStatusHandler.AddVisibility = false;
                    PassengerGridStatusHandler.EditVisibility = false;
                    PassengerGridStatusHandler.DeleteVisibility = false;
                    break;
                case "rf":
                case "r":// Refunded  
                    PassengerGridStatusHandler.AddVisibility = false;
                    AdditionalExpGridStatusHandler.AddVisibility = true;
                    AdditionalExpGridStatusHandler.DeleteVisibility = true;
                    AdditionalExpGridStatusHandler.EditVisibility = true;
                    PassengerGridStatusHandler.DeleteVisibility = false;
                    break;
                case "uq": // Unqualified
                    PassengerGridStatusHandler.EditVisibility = false;
                    break;
                case "ci":
                    if (TypeOfBooking == BookingType.ROOM) {
                        PassengerGridStatusHandler.EditVisibility = false;
                        AdditionalExpGridStatusHandler.EditVisibility = true;  // 无特别不给修改消费记录的需求
                    }
                    break;
                case "dl":
                    PassengerGridStatusHandler.DeleteVisibility = false;
                    break;
                default:
                    break;
            }
        }

        /// <summary>
        /// Function to set visibility for In Process Status
        /// </summary>
        private void InProcessBookingStatusHandler() {
            PassengerGridStatusHandler.AddVisibility = true;
            PassengerGridStatusHandler.EditVisibility = true;
            PassengerGridStatusHandler.DeleteVisibility = true;

            VoucherGridStatusHandler.AddVisibility = true;
            VoucherGridStatusHandler.EditVisibility = true;
            VoucherGridStatusHandler.DeleteVisibility = true;

            AdditionalExpGridStatusHandler.AddVisibility = true;
            AdditionalExpGridStatusHandler.EditVisibility = true;
            AdditionalExpGridStatusHandler.DeleteVisibility = true;

            AllotmentGridStatusHandler.AddVisibility = true;
            AllotmentGridStatusHandler.EditVisibility = true;
            AllotmentGridStatusHandler.DeleteVisibility = true;
        }

        #region Status button command

        public override bool Before_Ext1Command() {
            if (((TypeOfBooking == BookingType.AIRTICKET) && (BookingStatus == "C" || BookingStatus == "P")) || (TypeOfBooking == BookingType.TRAVEL_PACKAGE && BookingStatus == "P")) {
                //refund command -> C, confirm payment command -> P,no need to input action code
                Run_Ext1Command();
                return false;
            } else {
                return base.Before_Ext1Command();
            }
        }

        public override bool Before_Ext2Command() {
            if (TypeOfBooking == BookingType.AIRTICKET && BookingStatus == "C") {
                //Ticket Collection command,no need to input action code
                Run_Ext2Command();
                return false;
            } else {
                return base.Before_Ext2Command();
            }
        }

        public override void Run_Ext1Command() {
            if (TypeOfBooking == BookingType.HOTELREQUEST) {
                LabelExt1 = string.Empty;
                switch (LockUnLock) {
                    case CRM.Share.Global.Constants.ConstantString.HOTELREQUESTLOCK:
                        var uriSourceULK = new Uri(@"/RollsMary.Share;Component/Resources/images/unlock.png", UriKind.Relative);
                        ImageSourceExt1 = new System.Windows.Media.Imaging.BitmapImage(uriSourceULK);
                        LabelExt1 = Lang.Action_RequestUnlock;
                        Ext1ActionType = "REQUESTUNLOCK";
                        LockUnLock = Share.Global.Constants.ConstantString.HOTELREQUESTUNLOCK;
                        Set_CommandVisibilty(CommandLst.Ext1Command);
                        break;

                    case CRM.Share.Global.Constants.ConstantString.HOTELREQUESTUNLOCK:
                        var uriSourceLK = new Uri(@"/RollsMary.Share;Component/Resources/images/lock.png", UriKind.Relative);
                        ImageSourceExt1 = new System.Windows.Media.Imaging.BitmapImage(uriSourceLK);
                        LabelExt1 = Lang.Action_RequestLock;
                        Ext1ActionType = "REQUESTLOCK";
                        LockUnLock = Share.Global.Constants.ConstantString.HOTELREQUESTLOCK;
                        Set_CommandVisibilty(CommandLst.Ext1Command);
                        break;
                }
            } else {
                if (string.IsNullOrEmpty(BookingStatus))
                    return;
                switch (BookingStatus.ToLower()) {
                    case "p":
                        Run_ConfirmPaymentCommand();
                        break;
                    case "c":
                        Run_RefundCommand();
                        break;
                    case "ci":
                        Run_RefundCommand();
                        break;
                    case "co":
                        if (TypeOfBooking == BookingType.PASSENGER || TypeOfBooking == BookingType.HELI)
                            Run_ConfirmPaymentCommand();
                        else
                            Run_CancelCheckOutCommand();
                        break;
                }
            }
        }

        public override void Run_Ext2Command() {
            if (string.IsNullOrEmpty(BookingStatus))
                return;
            switch (BookingStatus.ToLower()) {
                case "p":
                    Run_CancelCommand();
                    break;
                case "c":
                    if (TypeOfBooking == BookingType.AIRTICKET || TypeOfBooking == BookingType.FERRY ||
                        TypeOfBooking == BookingType.SHOWTICKET || TypeOfBooking == BookingType.VISA ||
                        TypeOfBooking == BookingType.CHECKINSERVICE) {
                        Run_TicketCollectionCommand();
                    } else if (TypeOfBooking == BookingType.ROOM) {
                        Run_ChangeCheckInCommand();
                    } else if (TypeOfBooking == BookingType.PASSENGER || TypeOfBooking == BookingType.HELI) {
                        Run_ChangeOrderCommand();
                    } else if (TypeOfBooking == BookingType.RESTAURANT) {
                        Run_CancelCommand();
                    }

                    break;
                case "ci":
                    Run_ChangeCheckInCommand();
                    break;
            }
        }

        public override void Run_Ext3Command() {
            if (string.IsNullOrEmpty(BookingStatus))
                return;
            switch (BookingStatus.ToLower()) {
                case "p":
                    Run_UnqualifiedCommand();
                    break;
                case "c":
                    if (TypeOfBooking == BookingType.ROOM) {
                        if (wHasStaffGetKey != 'Y' || IsCounterKeyVisible) {
                            if (Run_CounterCollectKeyCommand()) {
                                LabelExt3 = string.Empty;
                                var uriSource = new Uri(@"/RollsMary.Share;Component/Resources/images/Collect_Key.png", UriKind.Relative);
                                ImageSourceExt3 = new System.Windows.Media.Imaging.BitmapImage(uriSource);
                                LabelExt3 = Lang.Action_ClientCltKey;
                                Ext3ActionType = "CLIENTCLTKEY";
                                Set_CommandVisibilty(CommandLst.Ext3Command);
                            }

                        } else if ((wHasClientGetKey != 'Y' && wHasStaffGetKey == 'Y') || !IsCounterKeyVisible) {
                            if (Run_ClientCollectKeyCommand()) {
                                var uriSource = new Uri(@"/RollsMary.Share;Component/Resources/images/Counter Collected Key.png", UriKind.Relative);
                                ImageSourceExt3 = new System.Windows.Media.Imaging.BitmapImage(uriSource);
                                LabelExt3 = Lang.Action_CollectKey;
                                Ext3ActionType = "COLLECTEDKEY";
                                Set_CommandVisibilty(CommandLst.Ext3Command);
                            }
                        }
                    } else if (TypeOfBooking == BookingType.PASSENGER) {
                        Run_WaitingToDepartCommand();
                    }
                    break;
                case "ci":
                    if (TypeOfBooking == BookingType.ROOM) {
                        if ((wHasStaffGetKey != 'Y') || (IsCounterKeyVisible)) {
                            if (Run_CounterCollectKeyCommand()) {
                                LabelExt3 = string.Empty;
                                var uriSource = new Uri(@"/RollsMary.Share;Component/Resources/images/Collect_Key.png", UriKind.Relative);
                                ImageSourceExt3 = new System.Windows.Media.Imaging.BitmapImage(uriSource);
                                LabelExt3 = Lang.Action_ClientCltKey;
                                Ext3ActionType = "CLIENTCLTKEY";
                                Set_CommandVisibilty(CommandLst.Ext3Command);
                            }
                        } else if ((wHasClientGetKey != 'Y' && wHasStaffGetKey == 'Y') || (!IsCounterKeyVisible)) {
                            if (Run_ClientCollectKeyCommand()) {
                                var uriSource = new Uri(@"/RollsMary.Share;Component/Resources/images/Counter Collected Key.png", UriKind.Relative);
                                ImageSourceExt3 = new System.Windows.Media.Imaging.BitmapImage(uriSource);
                                LabelExt3 = Lang.Action_CollectKey;
                                Ext3ActionType = "COLLECTEDKEY";
                                Set_CommandVisibilty(CommandLst.Ext3Command);
                            }
                        }
                    }
                    break;
            }
        }

        public override void Run_Ext4Command() {
            if (TypeOfBooking == BookingType.PASSENGER || TypeOfBooking == BookingType.HELI) {
                Run_ConfirmPaymentCommand();
            } else {
                Run_CheckOutCommand();
            }
        }

        public override bool Before_CloseCommand() {
            bool result = base.Before_CloseCommand();

            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }
        #endregion

        #region Status button Command virtual method to bubble the event on main viewmodel
        public virtual void Run_ConfirmPaymentCommand() {
        }

        public virtual void Run_CancelCommand() {
        }

        public virtual void Run_UnqualifiedCommand() {
        }

        public virtual void Run_RefundCommand() {
        }

        public virtual void Run_TicketCollectionCommand() {
        }

        public virtual void Run_ChangeCheckInCommand() {
        }

        public virtual bool Run_CounterCollectKeyCommand() {
            return true;
        }

        public virtual bool Run_ClientCollectKeyCommand() {
            return true;
        }

        public virtual void Run_CheckOutCommand() {
        }

        public virtual void Run_CancelCheckOutCommand() {
        }

        public virtual void Run_ChangeOrderCommand() {
        }

        public virtual void Run_WaitingToDepartCommand() {

        }

        #endregion

        #region Receipt

        protected virtual long? BookingRefRid { get; }

        protected virtual BookingReceipt.GetBookingReceiptRt GetBookingReceiptRt() {
            return null;
        }

        private void SetPrintCommand() {
            if (this.BookingRefRid.HasValue && this.BookingRefRid.Value > 0) {
                this.Set_CommandEnable(CommandLst.PrintCommand, this.Check_RoleFunction("PRINT", this.FunctionCd));
            } else {
                this.Set_CommandEnable(CommandLst.PrintCommand, false);
            }
        }

        public override void Preload() {
            this.PreCheckUpdateActionBar();

            base.Preload();

            Task.Factory.StartNew(async () => {
                await Task.Delay(3000);
                IsInitState = false;
            });


            this.SetPrintCommand();
            this.PropertyChanged += BookingBase_PropertyChanged;
            //object _loadedData = RollsMary.Share.Utils.ProcessDeepCopy(this);
        }

        private void BookingBase_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (!IsInitState && !e.PropertyName.Contains("AgentRemark") && !e.PropertyName.Contains("IsBusy") && !e.PropertyName.Contains("BookingRelatedExpTran") && !e.PropertyName.Contains("IsInitState")
                && !e.PropertyName.Contains("AdditionalExpensesLst") && !e.PropertyName.Contains("TaskSheetLst"))
                IsDirty = true;
        }

        /// <summary>
        ///用于更新擴展Button(e.g.Ext1Command)之前的判斷，某些條件下才更新UpdateActionBarStausButtonHandler
        //是從Set_ViewModel提取出來，因為放到Set_ViewModel時，Data還沒Get到，會導致擴展Button一直不可見.
        //Updated @2017-8-18
        /// </summary>
        protected virtual void PreCheckUpdateActionBar() {
            LoadActionBarEnableButton();
        }

        /// <summary>
        /// 根據權限重新設置ActionBar是否可以Click(Enable)
        /// </summary>
        private void LoadActionBarEnableButton() {
            Set_CommandEnable(CommandLst.Ext1Command, true, false);
            Set_CommandEnable(CommandLst.Ext2Command, true, false);
            Set_CommandEnable(CommandLst.Ext3Command, true, false);
            Set_CommandEnable(CommandLst.Ext4Command, true, false);
            Set_CommandEnable(CommandLst.Ext5Command, true, false);
        }

        public override void Run_SaveCommand() {
            IsDirty = false;
            base.Run_SaveCommand();

            this.SetPrintCommand();
        }

        public override bool Before_PrintCommand() {
            if (!this.BookingRefRid.HasValue || this.BookingRefRid.Value < 1) {
                ShowMessage(DialogType.Warning, "打印收據前請先保存訂單。");

                return false;
            }

            return base.Before_PrintCommand();
        }

        public override void Run_PrintCommand() {
            try {
                this.PrintReceipt(this.GetBookingReceiptRt());
            } catch (CustomException e) {
                ShowMessage(e.dialogType, e.Message);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            }

            base.Run_PrintCommand();
        }

        private async void PrintReceipt(BookingReceipt.GetBookingReceiptRt pRt) {
            this.IsBusy = true;

            var response = await new BookingReceipt.BookingReceipt().GetExcelReceipt(pRt);
            if (response.Msg == "OK") {
                if (response.Data == null || response.Data.Length == 0) {
                    throw new CustomException(Lang.global_msgNoRecord);
                }
                Open_Files(response.Data, pRt.FunctionCd, ExportFileType.EXCEL, 0);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + response.Msg);
            }

            this.IsBusy = false;
        }
        #endregion

        #region 获取扣數櫃台的貨幣
        protected string GetDebitCounterCurrrCode(long debitCounterRid) {
            return SysInfo.mServiceCounter.FirstOrDefault(x => x.RowID == debitCounterRid)?.wCurrCode ?? "HKD";
        }
        #endregion
    }
}
