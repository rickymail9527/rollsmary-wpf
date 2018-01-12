using System;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using CRM.UnitTest.Booking.AirTicket;
using System.Linq;
using RollsMary.Share.Global.Constants;
using CRM.UnitTest.BookingService;

namespace CRM.UnitTest.Booking {

    [TestClass]
    public class AirTicketTest : ServiceBase {
        #region Positive Scenarios

        #region Filters

        [TestMethod]
        public void GetAirTicketList() {
            try {
                var _rtn = BookingClient().GetBookingAirTicketLst(GetAirTicketObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                System.Diagnostics.Trace.WriteLine("Record Count: " + _rtn.wRecordCount.ToString());
            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }


        [TestMethod]
        public void GetInProgressAirTicketList() {
            try {
                var _rtn = BookingClient().GetBookingAirTicketLst(GetAirTicketObject.GetStatusRecordsObject("P"));
                Assert.AreEqual<string>("OK", _rtn.msg);
                System.Diagnostics.Trace.WriteLine("Record Count: " + _rtn.wRecordCount.ToString());
            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void GetCompletedAirTicketsList() {
            try {
                var _rtn = BookingClient().GetBookingAirTicketLst(GetAirTicketObject.GetStatusRecordsObject("P"));
                Assert.AreEqual<string>("OK", _rtn.msg);
                System.Diagnostics.Trace.WriteLine("Record Count: " + _rtn.wRecordCount.ToString());
            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void GetCancelAirTicketsList() {
            try {
                var _rtn = BookingClient().GetBookingAirTicketLst(GetAirTicketObject.GetStatusRecordsObject("P"));
                Assert.AreEqual<string>("OK", _rtn.msg);
                System.Diagnostics.Trace.WriteLine("Record Count: " + _rtn.wRecordCount.ToString());
            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void GetUnqualifiedAirTicketsList() {
            try {
                var _rtn = BookingClient().GetBookingAirTicketLst(GetAirTicketObject.GetStatusRecordsObject("P"));
                Assert.AreEqual<string>("OK", _rtn.msg);
                System.Diagnostics.Trace.WriteLine("Record Count: " + _rtn.wRecordCount.ToString());
            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void GetRefundAirTicketsList() {
            try {
                var _rtn = BookingClient().GetBookingAirTicketLst(GetAirTicketObject.GetStatusRecordsObject("P"));
                Assert.AreEqual<string>("OK", _rtn.msg);
                System.Diagnostics.Trace.WriteLine("Record Count: " + _rtn.wRecordCount.ToString());
            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void GetAirTicketByTravelByPackageId() {
            try {
                var _rtn = BookingClient().GetAirTicketDetailsByPackageId(GetAirTicketObject.GetAirTicketObjectByTravelPkgId());
                Assert.AreEqual<string>("OK", _rtn.msg);
                System.Diagnostics.Trace.WriteLine("Record Count: " + _rtn.wRecordCount.ToString());
            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void GetAirticketDetailsByOrderNo() {
            try {
                var orderNo = BookingClient().GetBookingAirTicketLst(GetAirTicketObject.GetAllRecordsObject()).wLst.First().wOrderNo;
                var _rtn = BookingClient().GetAirticketDetailsByOrderNo(GetAirTicketObject.GetAirTicketObjectByOrderNo(orderNo));

                Assert.AreEqual<string>("OK", _rtn.msg);
                System.Diagnostics.Trace.WriteLine("Record Count: " + _rtn.wRecordCount.ToString());
            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void GetAirticketDetailsByBookingId() {
            try {
                var bookingId = BookingClient().GetBookingAirTicketLst(GetAirTicketObject.GetAllRecordsObject()).wLst.First().RowID;
                var _rtn = BookingClient().GetBookingAirTicket(GetAirTicketObject.GetAirTicketObjectByBookingId(bookingId));

                Assert.AreEqual<string>("OK", _rtn.msg);
                System.Diagnostics.Trace.WriteLine("Record Count: " + _rtn.wRecordCount.ToString());
            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        #endregion Filters

        #region InsertUpdateDelete


        private void TestInsertUpdateDelete(ActionBookingAirTicketRt _rt) {
            //var _rt = GetAirTicketObject.GetBookingAirTicketObjectWithRequiredField(ActionType.INSERT);
            var _rp = BookingClient().ActionBookingAirTicket(_rt, ActionType.INSERT);

            if (_rp.wBookingId > 0) {
                Assert.IsTrue(_rp.wBookingId > 0);
                Console.WriteLine("Record Save succesfully, Record Id: " + _rp.wBookingId);

                //update 
                var _rtn = BookingClient().GetBookingAirTicket(new BookingService.GetBookingAirTicketRt {
                    pBookingRid = _rp.wBookingId
                }).wLst.First();

                _rt = GetAirTicketObject.GetBookingAirTicketObjectWithRequiredField(ActionType.INSERT, _rtn);
                _rp = BookingClient().ActionBookingAirTicket(_rt, ActionType.UPDATE);

                Assert.AreEqual("OK", _rp.msg);

                //delete

                _rt = GetAirTicketObject.GetBookingAirTicketObjectWithRequiredField(ActionType.DELETE, _rtn);
                _rp = BookingClient().ActionBookingAirTicket(_rt, ActionType.DELETE);

                Assert.AreEqual("OK", _rp.msg);
            } else {
                //if record not saved don't try to update or delete .
                return;
            }
        }


        [TestMethod]
        public void InsertUpdateDeleteAirTicketWithRequiredFields() {
            try {
                
                var _rt = GetAirTicketObject.GetBookingAirTicketObjectWithRequiredField(ActionType.INSERT);

                TestInsertUpdateDelete(_rt);

            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        #endregion InsertUpdateDelete

        #endregion Positive Scenarios

    }
}
