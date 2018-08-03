using CRM.UnitTest.BookingService;
using CRM.UnitTest.Helper;
using System;

namespace CRM.UnitTest.Booking.ShowTickets {
    static class GetShowTicketObject {
        static Utils UtilsHelpers => new Utils();

        #region Filters

        internal static GetShowTicketBookingLstRt GetAllRecordsObject() {
            return new GetShowTicketBookingLstRt {
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = UtilConstantString.LangCd_EN_GB,
                pBookingStatus = ""
            };
        }

        internal static GetShowTicketBookingLstRt GetStatusRecordsObject(string statusCode) {
            return new GetShowTicketBookingLstRt {
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = UtilConstantString.LangCd_EN_GB,
                pBookingStatus = statusCode
            };
        }

        internal static GetShowTicketBookingDetailsByPkgIdRt GetShowTicketObjectByTravelPkgId() {
            return new GetShowTicketBookingDetailsByPkgIdRt {
                pwTravelPackageId = UtilsHelpers.GetTravelPackageId()
            };
        }

        internal static GetShowTicketPriceByBookingShowIdRt GetShowTicketObjectByBookingShowID(long bookingShowId) {
            return new GetShowTicketPriceByBookingShowIdRt {
                BookingShowId= bookingShowId
            };
        }

        #endregion
    }
}
