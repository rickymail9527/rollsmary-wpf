using CRM.Booking.BookingService;
using RollsMary.Share.Models;
using System;

namespace CRM.Booking.Model {

    public class PrivatePlaneRouteModel {

        public Option ArrivalAirport { get; set; }

        public Option DepartureAirport { get; set; }

        public Option City { get; set; }

        public GetPrivatePlaneRouteDtlLstResult PrivatePlaneRoute { get; set; }

        public bool IsVisibleDeleteBtn { get; set; }
        public bool IsEnableReturnBtn { get; set; }

        public DateTime DepartureDateTime { get; set; }
        public DateTime ArrivalDateTime { get; set; }

        public string DepartureAirportName { get; set; }
        public string ArrivalAirportName { get; set; }
    }
}