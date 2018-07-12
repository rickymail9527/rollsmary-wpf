using CRM.UnitTest.Booking.ShowTickets;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using System;

namespace CRM.UnitTest.Booking {
    [TestClass]
    public class ShowTicketTest : ServiceBase {
        #region Positive Scenarios

        #region Filters

        [TestMethod]
        public void GetShowTicketList() {
            try {
                var _rtn = BookingClient().GetShowTicketBooking(GetShowTicketObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                System.Diagnostics.Trace.WriteLine("Record Count: " + _rtn.wRecordCount.ToString());
            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void GetInProgressShowTicketList() {
            try {
                var _rtn = BookingClient().GetShowTicketBooking(GetShowTicketObject.GetStatusRecordsObject("P"));
                Assert.AreEqual<string>("OK", _rtn.msg);
                System.Diagnostics.Trace.WriteLine("Record Count: " + _rtn.wRecordCount.ToString());
            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void GetCompletedShowTicketsList() {
            try {
                var _rtn = BookingClient().GetShowTicketBooking(GetShowTicketObject.GetStatusRecordsObject("P"));
                Assert.AreEqual<string>("OK", _rtn.msg);
                System.Diagnostics.Trace.WriteLine("Record Count: " + _rtn.wRecordCount.ToString());
            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void GetCancelShowTicketsList() {
            try {
                var _rtn = BookingClient().GetShowTicketBooking(GetShowTicketObject.GetStatusRecordsObject("P"));
                Assert.AreEqual<string>("OK", _rtn.msg);
                System.Diagnostics.Trace.WriteLine("Record Count: " + _rtn.wRecordCount.ToString());
            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void GetUnqualifiedShowTicketsList() {
            try {
                var _rtn = BookingClient().GetShowTicketBooking(GetShowTicketObject.GetStatusRecordsObject("P"));
                Assert.AreEqual<string>("OK", _rtn.msg);
                System.Diagnostics.Trace.WriteLine("Record Count: " + _rtn.wRecordCount.ToString());
            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void GetRefundShowTicketsList() {
            try {
                var _rtn = BookingClient().GetShowTicketBooking(GetShowTicketObject.GetStatusRecordsObject("P"));
                Assert.AreEqual<string>("OK", _rtn.msg);
                System.Diagnostics.Trace.WriteLine("Record Count: " + _rtn.wRecordCount.ToString());
            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void GetShowTicketByTravelByPackageId() {
            try {
                var _rtn = BookingClient().GetShowTicketBookingDetailsByPkgId(GetShowTicketObject.GetShowTicketObjectByTravelPkgId());
                Assert.AreEqual<string>("OK", _rtn.msg);
                System.Diagnostics.Trace.WriteLine("Record Count: " + _rtn.wRecordCount.ToString());
            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }
        

        #endregion Filters

        #endregion Positive Scenarios
    }
}
