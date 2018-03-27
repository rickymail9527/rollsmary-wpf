using CRM.Booking.BookingService;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Models;
using System;

namespace CRM.Booking.Model {

    public class PrivatePlaneRouteModel {

        public PrivatePlaneRouteModel() {
            UcDepartureDateTime = new UcDateViewModel();
            UcDepartureDateTime.IsShowYear = false;
            UcDepartureDateTime.IsShowYearMth = false;
            UcDepartureDateTime.IsShowDateText = false;
            UcDepartureDateTime.IsShowDate = true;
            UcDepartureDateTime.IsShowTime = true;
            UcDepartureDateTime.CanShowDefaultTime = true;
            UcArrivalDateTime = new UcDateViewModel();
            UcArrivalDateTime.IsShowYear = false;
            UcArrivalDateTime.IsShowYearMth = false;
            UcArrivalDateTime.IsShowDateText = false;
            UcArrivalDateTime.IsShowDate = true;
            UcArrivalDateTime.IsShowTime = true;
            UcArrivalDateTime.CanShowDefaultTime = true;
        }

        public Option ArrivalAirport { get; set; }

        public Option DepartureAirport { get; set; }

        public Option City { get; set; }

        public GetPrivatePlaneRouteDtlLstResult PrivatePlaneRoute { get; set; }
        public UcDateViewModel UcDepartureDateTime { get; set; }
        public UcDateViewModel UcArrivalDateTime { get; set; }
        public bool IsVisibleDeleteBtn { get; set; }
        public bool IsEnableReturnBtn { get; set; }

        public DateTime DepartureDateTime { get; set; }
        public DateTime ArrivalDateTime { get; set; }

        public string DepartureAirportName { get; set; }
        public string ArrivalAirportName { get; set; }
    }
}