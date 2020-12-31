using CRM.UnitTest.Booking.Ferry;
using CRM.UnitTest.BookingService;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace CRM.UnitTest.Booking {
    [TestClass]
    public partial class FerryTest : ServiceBase {
        #region Positive Scenarios

        #region Filters
        [TestMethod]
        public void GetAllFerryList() {
            try {
                var _rtn = BookingClient().GetBookingFerryLst(GetFerryObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                System.Diagnostics.Trace.WriteLine("Record Count: " + _rtn.wRecordCount.ToString());

            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void GetFerryItem() {
            try {
                var _rtnLst = BookingClient().GetBookingFerryLst(GetFerryObject.GetAllRecordsObject()).wLst.First();
                var _rtn = BookingClient().GetBookingFerry(new GetBookingFerryRt { pBookingRefRid = _rtnLst.wBookingRid }).wLst.First();

                Assert.AreEqual<long>(_rtnLst.wBookingRid, _rtn.wBookingRid);
            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void GetInProgressFerryList() {
            try {
                var _rtn = BookingClient().GetBookingFerryLst(GetFerryObject.GetStatusRecordsObject("P"));
                Assert.AreEqual<string>("OK", _rtn.msg);
                System.Diagnostics.Trace.WriteLine("Record Count: " + _rtn.wRecordCount.ToString());

            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }


        [TestMethod]
        public void GetCompletedFerryList() {
            try {
                var _rtn = BookingClient().GetBookingFerryLst(GetFerryObject.GetStatusRecordsObject("C"));
                Assert.AreEqual<string>("OK", _rtn.msg);
                System.Diagnostics.Trace.WriteLine("Record Count: " + _rtn.wRecordCount.ToString());

            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }


        [TestMethod]
        public void GetCancelFerryList() {
            try {
                var _rtn = BookingClient().GetBookingFerryLst(GetFerryObject.GetStatusRecordsObject("CL"));
                Assert.AreEqual<string>("OK", _rtn.msg);
                System.Diagnostics.Trace.WriteLine("Record Count: " + _rtn.wRecordCount.ToString());

            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }


        [TestMethod]
        public void GetUnqualifiedFerryList() {
            try {
                var _rtn = BookingClient().GetBookingFerryLst(GetFerryObject.GetStatusRecordsObject("UQ"));
                Assert.AreEqual<string>("OK", _rtn.msg);
                System.Diagnostics.Trace.WriteLine("Record Count: " + _rtn.wRecordCount.ToString());

            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }


        [TestMethod]
        public void GetRefundFerryList() {
            try {
                var _rtn = BookingClient().GetBookingFerryLst(GetFerryObject.GetStatusRecordsObject("RF"));
                Assert.AreEqual<string>("OK", _rtn.msg);
                System.Diagnostics.Trace.WriteLine("Record Count: " + _rtn.wRecordCount.ToString());

            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }


        [TestMethod]
        public void GetBookingFerryListByTravelPackageId() {
            try {
                var _rtn = BookingClient().GetFerryDetailsByPackageId(GetFerryObject.GetFerryDetailsObjectByPackageId());
                Assert.AreEqual<string>("OK", _rtn.msg);
                System.Diagnostics.Trace.WriteLine("Record Count: " + _rtn.wRecordCount.ToString());

            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        #endregion

        #region Insert 
        [TestMethod]
        public void InsertUpdateDeleteFerryWithRequiredFields() {
            try {

                ActionBookingFerryRt _rt = GetFerryObject.GetBookingFerryObjectWithRequiredField(ActionType.INSERT);
                var _rp = BookingClient().ActionBookingFerry(_rt, ActionType.INSERT);

                Assert.AreEqual<string>("OK", _rp.msg, "Failed Test Case While insert record- Error occur: " + _rp.msg);
                if (_rp.msg == "OK") {                   
                    Console.WriteLine("Record Save succesfully, Record Id: " + _rp.wBookingId);

                    //Update  Ferry Records
                    var _rtn = BookingClient().GetBookingFerry(new GetBookingFerryRt { pBookingRefRid = _rp.wBookingId }).wLst.First();
                    if (_rtn != null)
                        _rt = GetFerryObject.GetBookingFerryObjectWithRequiredField(ActionType.UPDATE, _rtn);                    
                    _rp = BookingClient().ActionBookingFerry(_rt, ActionType.UPDATE);
                    Assert.AreEqual<string>("OK", _rp.msg , "Failed Test Case While update record- Error occur: " + _rp.msg);
                    if (_rp.msg == "OK") {
                        Console.WriteLine("Record Update succesfully, Record Id: " + _rp.wBookingId);
                    }

                    //Delete Ferry Record
                    if (_rtn != null)
                        _rt = GetFerryObject.GetBookingFerryObjectWithRequiredField(ActionType.DELETE, _rtn);
                    _rp = BookingClient().ActionBookingFerry(_rt, ActionType.DELETE);
                    Assert.AreEqual<string>("OK", _rp.msg, "Failed Test Case While delete record- Error occur: " + _rp.msg);
                    if (_rp.msg == "OK") {
                        Console.WriteLine("Record Delete succesfully, Record Id: " + _rp.wBookingId);
                    }
                }
            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void InsertUpdateDeleteFerryWithAllFields() {
            try {

                ActionBookingFerryRt _rt = GetFerryObject.GetBookingFerryObjectWithAllField(ActionType.INSERT);
                var _rp = BookingClient().ActionBookingFerry(_rt, ActionType.INSERT);

                Assert.AreEqual<string>("OK", _rp.msg, "Failed Test Case While insert record- Error occur: " + _rp.msg);
                if (_rp.msg == "OK") {
                    Console.WriteLine("Record Save succesfully, Record Id: " + _rp.wBookingId);

                    //Update  Ferry Records
                    var _rtn = BookingClient().GetBookingFerry(new GetBookingFerryRt { pBookingRefRid = _rp.wBookingId }).wLst.First();
                  
                    //Delete Ferry Record
                    if (_rtn != null)
                        _rt = GetFerryObject.GetBookingFerryObjectWithRequiredField(ActionType.DELETE, _rtn);
                    _rp = BookingClient().ActionBookingFerry(_rt, ActionType.DELETE);
                    Assert.AreEqual<string>("OK", _rp.msg, "Failed Test Case While delete record- Error occur: " + _rp.msg);
                    if (_rp.msg == "OK") {
                        Console.WriteLine("Record Delete succesfully, Record Id: " + _rp.wBookingId);
                    }
                }


            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        #endregion


        #region Update

        [TestMethod]
        public void UpdateFerryWithInsertClient() {
            try {

                ActionBookingFerryRt _rt = GetFerryObject.GetBookingFerryObjectWithAllField(ActionType.INSERT);
                var _rp = BookingClient().ActionBookingFerry(_rt, ActionType.INSERT);

                Assert.AreEqual<string>("OK", _rp.msg, "Failed Test Case While insert record- Error occur: " + _rp.msg);
                if (_rp.msg == "OK") {
                    Console.WriteLine("Record Save succesfully, Record Id: " + _rp.wBookingId);

                    //Update  Ferry Records
                    var _rtn = BookingClient().GetBookingFerry(new GetBookingFerryRt { pBookingRefRid = _rp.wBookingId }).wLst.First();

                    //Update Ferry Record with insert Voucher
                    if (_rtn != null)
                        _rt = GetFerryObject.GetBookingFerryObjectWithVoucher(_rtn);

                    _rp = BookingClient().ActionBookingFerry(_rt, ActionType.UPDATE);
                    Assert.AreEqual<string>("OK", _rp.msg, "Failed Test Case while update record- Error occur: " + _rp.msg);
                    if (_rp.msg == "OK") {
                        Console.WriteLine("Record Update with client succesfully, Record Id: " + _rp.wBookingId);
                    }
                }


            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        #endregion

        #endregion
    }
}
