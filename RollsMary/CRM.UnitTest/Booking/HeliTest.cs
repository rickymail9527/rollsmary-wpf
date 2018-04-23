using CRM.UnitTest.Booking.Helli;
using CRM.UnitTest.BookingService;
using CRM.UnitTest.Helper;
using CRM.UnitTest.ShareService;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;

namespace CRM.UnitTest.Booking {
    [TestClass]
    public partial class HeliTest : ServiceBase {

        private long? _bookingId;
        public long BookingId {
            get {
                if (!_bookingId.HasValue) {
                    _bookingId = InsertAndGetBookingId();
                }
                return _bookingId.Value;
            }
            set {
                _bookingId = value;
            }
        }

        Utils UtilsHelpers => new Utils();

        #region Positive Scenarios

        #region Filters

        [TestMethod]
        public void GetAllHeliList() {
            try {
                GetBookingHeliLstRp _rtn = BookingClient().GetBookingHeliLst(GetHeliObject.GetAllRecordsObject());
                Assert.AreEqual<string>("OK", _rtn.msg);
                System.Diagnostics.Trace.WriteLine("Record Count: " + _rtn.wRecordCount.ToString());
            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void GetHeliItem() {
            try {
                var _rtnLst = BookingClient().GetBookingHeliLst(GetHeliObject.GetAllRecordsObject()).wLst.First();
                var _rtn = GetHeliItemById();

                Assert.AreEqual<long>(_rtnLst.wBookingRid, _rtn.wBookingRid); ;
            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void GetInProgressHeliList() {
            try {
                var _rtn = BookingClient().GetBookingHeliLst(GetHeliObject.GetStatusRecordsObject("P"));
                Assert.AreEqual<string>("OK", _rtn.msg);
                System.Diagnostics.Trace.WriteLine("Record Count: " + _rtn.wRecordCount.ToString());
            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void GetCompletedHeliList() {
            try {
                var _rtn = BookingClient().GetBookingHeliLst(GetHeliObject.GetStatusRecordsObject("C"));
                Assert.AreEqual<string>("OK", _rtn.msg);
                System.Diagnostics.Trace.WriteLine("Record Count: " + _rtn.wRecordCount.ToString());

            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void GetCancelHeliList() {
            try {
                var _rtn = BookingClient().GetBookingHeliLst(GetHeliObject.GetStatusRecordsObject("CL"));
                Assert.AreEqual<string>("OK", _rtn.msg);
                System.Diagnostics.Trace.WriteLine("Record Count: " + _rtn.wRecordCount.ToString());

            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void GetUnqualifiedHeliList() {
            try {
                var _rtn = BookingClient().GetBookingHeliLst(GetHeliObject.GetStatusRecordsObject("UQ"));
                Assert.AreEqual<string>("OK", _rtn.msg);
                System.Diagnostics.Trace.WriteLine("Record Count: " + _rtn.wRecordCount.ToString());

            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void GetRefundHeliList() {
            try {
                var _rtn = BookingClient().GetBookingHeliLst(GetHeliObject.GetStatusRecordsObject("RF"));
                Assert.AreEqual<string>("OK", _rtn.msg);
                System.Diagnostics.Trace.WriteLine("Record Count: " + _rtn.wRecordCount.ToString());

            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void GetHeliByTravelByPackageId() {
            try {
                var _rtn = BookingClient().GetHeliDetailsByPackageId(GetHeliObject.GetHeliObjectByTravelPkgId());
                Assert.AreEqual<string>("OK", _rtn.msg);
                System.Diagnostics.Trace.WriteLine("Record Count: " + _rtn.wRecordCount.ToString());
            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        #endregion Filters

        #region Insert 

        [TestMethod]
        public void InsertHeliWithRequiredFields() {
            try {
                BookingId = InsertAndGetBookingId();
                Assert.IsTrue(BookingId > 0);
            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void UpdateHeliWithRequiredFields() {
            try {

                long? bookingId = null;

                var _rt = GetHeliObject.GetHeliObjectById(BookingId);

                _rt.pBookingResult.wUpdBy = Utils.LoginUsrId;
                _rt.pBookingResult.wUpdDt = DateTime.Now;
                _rt.pBookingResult.wAsstBookerEmail = "test@gmail.com";
                _rt.pBookingResult.wStaffTelephone = "12121";

                var _rp = BookingClient().ActionBookingHeli(_rt, ref bookingId, ActionType.UPDATE);

                Assert.AreEqual("OK", _rp.msg);

            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void UpdateBookingHeliWithInsertClient() {
            try {
                //get dummy object for the client
                long? bookingId = null;
                var _rt = GetHeliObject.GetHeliObjectById(BookingId);
                //add client to the inserted heli item
                _rt = GetHeliObject.GetClientInsertData(_rt, BookingId);

                var _rp = BookingClient().ActionBookingHeli(_rt, ref bookingId, ActionType.UPDATE);

                Assert.AreEqual("OK", _rp.msg);

            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void UpdateBookingHeliWithUpdateClient() {
            try {
                long? bookingId = null;

                //Run dependent test case.
                UpdateBookingHeliWithInsertClient();

                var _rt = GetHeliObject.GetHeliObjectById(BookingId);
                _rt.pPassengerDetailsResult.First().wUpdDt = DateTime.Now;
                _rt.pPassengerDetailsResult.First().wRemark = "Unit test cases";

                var _rp = BookingClient().ActionBookingHeli(_rt, ref bookingId, ActionType.UPDATE);

                Assert.AreEqual("OK", _rp.msg);
            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void UpdateBookingHeliWithDeleteClient() {
            try {
                long? bookingId = null;

                //Run dependent test case.
                UpdateBookingHeliWithInsertClient();

                var _rt = GetHeliObject.GetHeliObjectById(BookingId);

                _rt.pPassengerDetailsResult.ToList().ForEach(x=>x.wStatus="T");

                var _rp = BookingClient().ActionBookingHeli(_rt, ref bookingId, ActionType.UPDATE);

                Assert.AreEqual("OK", _rp.msg);
            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void UpdateBookingHeliWithInsertVoucher() {
            try {
                long? bookingId = null;

                var _rt = GetHeliObject.GetHeliObjectById(BookingId);

                _rt.pVoucherResult = new SeteVoucherResult[] { UtilsHelpers.GetBookingVoucherForInsert(BookingId) };

                var _rp = BookingClient().ActionBookingHeli(_rt, ref bookingId, ActionType.UPDATE);

                Assert.AreEqual("OK", _rp.msg);

            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void UpdateBookingHeliWithUpdateVoucher() {
            try {
                long? bookingId = null;

                //run dependent test case
                UpdateBookingHeliWithInsertVoucher();

                var _rt = GetHeliObject.GetHeliObjectById(BookingId);

                _rt.pVoucherResult.First().wUpdBy = Utils.LoginUsrId;
                _rt.pVoucherResult.First().wUpdDt = DateTime.Now;

                var _rp = BookingClient().ActionBookingHeli(_rt, ref bookingId, ActionType.UPDATE);

                Assert.AreEqual("OK", _rp.msg);

            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void UpdateBookingHeliWithDeleteVoucher() {
            try {
                long? bookingId = null;

                //run dependent test case
                UpdateBookingHeliWithInsertVoucher();

                var _rt = GetHeliObject.GetHeliObjectById(BookingId);

                _rt.pVoucherResult.ToList().ForEach(x => x.wStatus = "T"); ;

                var _rp = BookingClient().ActionBookingHeli(_rt, ref bookingId, ActionType.UPDATE);

                Assert.AreEqual("OK", _rp.msg);

            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void UpdateBookingHeliInsertDocument() {
            try {

                long? bookingId = null;
                var _rt = GetHeliObject.GetHeliObjectById(BookingId);

                _rt.pSetPassengerTravelDocResult = new SetPassengerTravelDocResult[] {
                        new SetPassengerTravelDocResult() {
                            wPassengerDetailsRid=_rt.pPassengerDetailsResult.First().RowID,
                            wPersonTravelDocRid=GetHeliObject.GetDocumentInsertData(),
                            wUpdBy="aloha",
                            wUpdDt=DateTime.Now,
                            RowID=0,
                            wSeqNo=1,
                            ExtensionData=null
                        }
                    };

                var _rp = BookingClient().ActionBookingHeli(_rt, ref bookingId, ActionType.UPDATE);
                Assert.AreEqual("OK", _rp.msg);

            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void InsertUpdateDeleteHeliWithRequiredFields() {
            try {
                var _rt = GetHeliObject.GetBookingHeliObjectWithRequiredField();

                TestInsertUpdateAndDelete(_rt);
            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void InsertUpdateDeleteFerryWithAllFields() {
            try {

                var _rt = GetHeliObject.GetBookingHeliObjectWithRequiredField();

                TestInsertUpdateAndDelete(_rt);
            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void UpdateBookingHeliInsertAdditionalExpense() {
            try {
                long? bookingId = null;
                var _rt = GetHeliObject.GetHeliObjectById(BookingId);

                _rt.pAdditionalExpenses = new AdditionalExpensesResult[] { UtilsHelpers.GetAdditionalExpenseModelForInsert(BookingId) };
                _rt.pAdditionalExpenses.First().wSetBookingResult.wBookingType = UtilConstantString.HELI;

                var _rp = BookingClient().ActionBookingHeli(_rt, ref bookingId, ActionType.UPDATE);

                Assert.AreEqual("OK", _rp.msg);
            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void UpdateBookingHeliInsertUpdateAdditionalExpense() {
            try {
                long? bookingId = null;
                //Run dependent test case.
                UpdateBookingHeliInsertAdditionalExpense();

                var _rt = GetHeliObject.GetHeliObjectById(BookingId);

                _rt.pAdditionalExpenses.First().wSetBookingResult.wBookingType = UtilConstantString.HELI;
                _rt.pAdditionalExpenses.First().wSetBookingResult.wUpdBy = Utils.LoginUsrId;
                _rt.pAdditionalExpenses.First().wSetBookingResult.wUpdDt = DateTime.Now;
                _rt.pAdditionalExpenses.First().wSetBookingResult.wOtherReason = "Unit testing for Heli";
                _rt.pAdditionalExpenses.First().wSetBookingResult.wDepositAmt = 100;

                var _rp = BookingClient().ActionBookingHeli(_rt, ref bookingId, ActionType.UPDATE);

                Assert.AreEqual("OK", _rp.msg);
            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void UpdateBookingHeliInsertDeleteAdditionalExpense() {
            try {
                long? bookingId = null;
                //Run dependent test case.
                UpdateBookingHeliInsertAdditionalExpense();

                var _rt = GetHeliObject.GetHeliObjectById(BookingId);

                _rt.pAdditionalExpenses.ToList().RemoveAt(0);

                var _rp = BookingClient().ActionBookingHeli(_rt, ref bookingId, ActionType.UPDATE);

                Assert.AreEqual("OK", _rp.msg);
            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        [TestMethod]
        public void DeleteHeliObject() {
            try {

                long? bookingId = null;

                var _rt = GetHeliObject.GetHeliObjectById(BookingId);

                _rt.pBookingHeliResult.wBookingStatus = "DL";
                _rt.pBookingHeliResult.wStatus = 'T';

                var _rp = BookingClient().ActionBookingHeli(_rt, ref bookingId, ActionType.DELETE);

                Assert.AreEqual("OK", _rp.msg);

            } catch (Exception ex) {
                Assert.Fail(ex.Message);
            }
        }

        #endregion

        #endregion Positive Scenarios

        #region Negative Scenarios
        #endregion

        #region Helpers

        private GetBookingHeliResult GetHeliItemById() {
            var _rtnLst = BookingClient().GetBookingHeliLst(GetHeliObject.GetAllRecordsObject()).wLst.First();
            return BookingClient().GetBookingHeli(new GetBookingHeliRt {
                pBookingRefRid = _rtnLst.wBookingRid
            }).wLst.First();
        }

        [TestMethod]
        public long? TestInsertUpdateAndDelete(ActionBookingHeliRt _rt) {
            long? bookingId = null;

            var _rp = BookingClient().ActionBookingHeli(_rt, ref bookingId, ActionType.INSERT);

            if (_rp.msg != "OK")
                throw new Exception(_rp.msg);

            if (bookingId.HasValue) {
                Assert.IsTrue(bookingId.HasValue && bookingId.Value > 0);
                Console.WriteLine("Record Save succesfully, Record Id: " + bookingId.Value);

                //update 
                var _rtn = BookingClient().GetBookingHeli(new GetBookingHeliRt {
                    pBookingRefRid = bookingId.Value
                }).wLst.First();

                _rt = GetHeliObject.GetBookingHeliObjectWithRequiredField();
                _rp = BookingClient().ActionBookingHeli(_rt, ref bookingId, ActionType.UPDATE);

                if (_rp.msg != "OK")
                    throw new Exception(_rp.msg);

                //delete

                _rt = GetHeliObject.GetBookingHeliObjectWithRequiredField();
                _rp = BookingClient().ActionBookingHeli(_rt, ref bookingId, ActionType.DELETE);

                Assert.AreEqual("OK", _rp.msg);

                return bookingId;
            } else {
                //if record not saved don't try to update or delete .
                return null;
            }
        }

        private long InsertAndGetBookingId() {
            long? bookingId = null;
            var _rt = GetHeliObject.GetBookingHeliObjectWithRequiredField();
            var _rp = BookingClient().ActionBookingHeli(_rt, ref bookingId, ActionType.INSERT);

            if (bookingId.HasValue)
                return bookingId.Value;

            throw new Exception("Error while saving heli booking." + _rp.msg);
        }

        #endregion Helpers
    }
}
