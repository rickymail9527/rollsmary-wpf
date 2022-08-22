
using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;

namespace CRM.DataTests.Model.Booking {

    public class UcPassengerInfoModel {
        public GetPassengerByBookingRidResult GetPassengerDetailsResult { get; set; }
        public List<SetPassengerTravelDocResult> SetPassengerTravelDocResult { get; set; }
        public DateTime? wExpDt { get; set; }
        public DateTime? wDebitDt { get; set; }
        public BookingType BookingType { get; set; }
        public long BookingRid { get; set; }
        public bool IsPassengerType { get; set; }
        public int wPassengerSeqNo { get; set; }
        public string BookingRefNo { get; set; }
        public string BookingStatus { get; set; }
        public string PassengerBookingStatus { get; set; }
        public string ReqAgentCode { get; set; }
        public long ReqAgentCodeIn { get; set; }
        public string Currency { get; set; }
        public string BookingFlightTypeName { get; set; }
        public List<GetAirTicketRouteLstResult> AirTicketRoutesResultList { get; set; }
        public List<UcAirTicketRouteModel> UcAirTicketRouteModelList { get; set; }

        //Heli Booking
        public long wRouteRid { get; set; }
        public decimal wHandlingFee { get; set; }
        public decimal wTicketPrice { get; set; }
        public DateTime wDepartDt { get; set; }
        public bool IsCharteredFlight { get; set; }
        public List<string> ClientAirTicketNoList { get; set; }
    }
}