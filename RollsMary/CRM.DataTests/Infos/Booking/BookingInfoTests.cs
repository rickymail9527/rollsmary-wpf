using CRM.Data.DataContext.BookingDataContext;
using CRM.Data.RequestModels.Booking;
using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Share.Global.Constants;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Transactions;

namespace CRM.Data.Infos.Booking.Tests {
    [TestFixture()]
    public class BookingInfoTests {
        private List<TestCaseModel> __testCaseList = null;
        private BookingInfo __info = null;

        [OneTimeSetUp]
        public void Setup() {
            RollsMary.UnitTest.Data.Repository.InitRepository("CRM");

            if (__testCaseList == null)
                __testCaseList = RollsMary.UnitTest.Data.Repository.GetUnitTestQueryList("", "Booking", "CRM");

            if (__info == null)
                __info = new BookingInfo();
        }

        //[Test()]
        //public void SetShopTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetShop").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        int? _errCode = -1;
        //        Stopwatch _sw = Stopwatch.StartNew();

        //        using (TransactionScope scope = new TransactionScope()) {
        //            List<SetShopResult> _rtnList = __info.SetShop(JsonConvert.DeserializeObject<SetShopRt>(_t.wInputJson), ActionType.INSERT, ref _errCode, ref _rtnMsg);
        //        }

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
        //    //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

        //    //if (_mismatchColList.Count() > 0)
        //    //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}


        //[Test()]
        //public void SetAgentSMSTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetAgentSMS").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        int? _errCode = -1;
        //        Stopwatch _sw = Stopwatch.StartNew();

        //        using (TransactionScope scope = new TransactionScope()) {
        //            List<SetAgentSMSResult> _rtnList = __info.SetAgentSMS(JsonConvert.DeserializeObject<SetAgentSMSRt>(_t.wInputJson), ActionType.INSERT, ref _errCode, ref _rtnMsg);
        //        }

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
        //    //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

        //    //if (_mismatchColList.Count() > 0)
        //    //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        //[Test()]
        //public void SetExpenseTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetExpense").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        int? _errCode = -1;
        //        Stopwatch _sw = Stopwatch.StartNew();

        //        using (TransactionScope scope = new TransactionScope()) {
        //            List<SetExpenseResult> _rtnList = __info.SetExpense(JsonConvert.DeserializeObject<SetExpenseRt>(_t.wInputJson), ActionType.INSERT, ref _errCode, ref _rtnMsg);
        //        }

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
        //    //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

        //    //if (_mismatchColList.Count() > 0)
        //    //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        //[Test()]
        //public void SetExpenseDtlTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetExpenseDtl").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        int? _errCode = -1;
        //        Stopwatch _sw = Stopwatch.StartNew();

        //        using (TransactionScope scope = new TransactionScope()) {
        //            List<SetExpenseDtlResult> _rtnList = __info.SetExpenseDtl(JsonConvert.DeserializeObject<SetExpenseDtlRt>(_t.wInputJson), ActionType.INSERT, ref _errCode, ref _rtnMsg);
        //        }

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
        //    //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

        //    //if (_mismatchColList.Count() > 0)
        //    //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        //[Test()]
        //public void SetGiftDtlTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetGiftDtl").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        int? _errCode = -1;
        //        Stopwatch _sw = Stopwatch.StartNew();

        //        using (TransactionScope scope = new TransactionScope()) {
        //            List<SetGiftDtlResult> _rtnList = __info.SetGiftDtl(JsonConvert.DeserializeObject<SetGiftDtlRt>(_t.wInputJson), ActionType.INSERT, ref _errCode, ref _rtnMsg);
        //        }

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
        //    //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

        //    //if (_mismatchColList.Count() > 0)
        //    //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        //[Test()]
        //public void SetPickUpPlaceTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetPickUpPlace").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        int? _errCode = -1;
        //        Stopwatch _sw = Stopwatch.StartNew();

        //        using (TransactionScope scope = new TransactionScope()) {
        //            List<SetPickUpPlaceResult> _rtnList = __info.SetPickUpPlace(JsonConvert.DeserializeObject<SetPickUpPlaceRt>(_t.wInputJson), ActionType.INSERT, ref _errCode, ref _rtnMsg);
        //        }

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
        //    //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

        //    //if (_mismatchColList.Count() > 0)
        //    //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        //[Test()]
        //public void SetPierTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetPier").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        int? _errCode = -1;
        //        Stopwatch _sw = Stopwatch.StartNew();

        //        using (TransactionScope scope = new TransactionScope()) {
        //            List<SetPierResult> _rtnList = __info.SetPier(JsonConvert.DeserializeObject<SetPierRt>(_t.wInputJson), ActionType.INSERT, ref _errCode, ref _rtnMsg);
        //        }

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
        //    //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

        //    //if (_mismatchColList.Count() > 0)
        //    //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        //[Test()]
        //public void SetTransportTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetTransport").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        int? _errCode = -1;
        //        Stopwatch _sw = Stopwatch.StartNew();

        //        using (TransactionScope scope = new TransactionScope()) {
        //            List<SetTransportResult> _rtnList = __info.SetTransport(JsonConvert.DeserializeObject<SetTransportRt>(_t.wInputJson), ActionType.INSERT, ref _errCode, ref _rtnMsg);
        //        }

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
        //    //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

        //    //if (_mismatchColList.Count() > 0)
        //    //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        //[Test()]
        //public void SetTicket_GenerateTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetTicket_Generate").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        int? _errCode = -1;
        //        Stopwatch _sw = Stopwatch.StartNew();

        //        using (TransactionScope scope = new TransactionScope()) {
        //            List<SetTicket_GenerateResult> _rtnList = __info.SetTicket_Generate(JsonConvert.DeserializeObject<SetTicket_GenerateRt>(_t.wInputJson), ActionType.INSERT, ref _errCode, ref _rtnMsg);
        //        }

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
        //    //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

        //    //if (_mismatchColList.Count() > 0)
        //    //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        //[Test()]
        //public void SetTicketTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetTicket").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        int? _errCode = -1;
        //        Stopwatch _sw = Stopwatch.StartNew();

        //        using (TransactionScope scope = new TransactionScope()) {
        //            List<SetTicketResult> _rtnList = __info.SetTicket(JsonConvert.DeserializeObject<SetTicketRt>(_t.wInputJson), ActionType.INSERT, ref _errCode, ref _rtnMsg);
        //        }

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
        //    //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

        //    //if (_mismatchColList.Count() > 0)
        //    //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        [Test()]
        public void SetTravelAgencyTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetTravelAgency").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope()) {
                    List<SetTravelAgencyResult> _rtnList = __info.SetTravelAgency(JsonConvert.DeserializeObject<RequestModels.Booking.SetTravelAgencyRt>(_t.wInputJson), ActionType.INSERT, ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetActivityLogTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetActivityLog").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetActivityLogResult> _rtnList = __info.GetActivityLog(JsonConvert.DeserializeObject<GetActivityLogRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetActivityLogResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetActivityLog", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAdditionalExpensesByRowIdTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAdditionalExpensesByRowId").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAdditionalExpensesByRowIdResult> _rtnList = __info.GetAdditionalExpensesByRowId(JsonConvert.DeserializeObject<GetAdditionalExpensesByRowIdRt>(_t.wInputJson), out _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAdditionalExpensesByRowIdResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAdditionalExpensesByRowId", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAdditionalExpensesByBookingIdTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAdditionalExpensesByBookingId").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAdditionalExpensesByBookingIdResult> _rtnList = __info.GetAdditionalExpensesByBookingId(JsonConvert.DeserializeObject<GetAdditionalExpensesByBookingIdRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAdditionalExpensesByBookingIdResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAdditionalExpensesByBookingId", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAdditionalExpenseTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAdditionalExpense").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAdditionalExpenseResult> _rtnList = __info.GetAdditionalExpense(JsonConvert.DeserializeObject<GetAdditionalExpenseRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAdditionalExpenseResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAdditionalExpense", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAdditionalExpenseLstTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAdditionalExpenseLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAdditionalExpenseLstResult> _rtnList = __info.GetAdditionalExpenseLst(JsonConvert.DeserializeObject<GetAdditionalExpenseRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAdditionalExpenseLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAdditionalExpenseLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRoomExpensesByRoomBookingIdTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoomExpensesByRoomBookingId").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRoomExpensesByRoomBookingIdResult> _rtnList = __info.GetRoomExpensesByRoomBookingId(JsonConvert.DeserializeObject<GetRoomExpensesByRoomBookingIdRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetRoomExpensesByRoomBookingIdResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetRoomExpensesByRoomBookingId", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMUsr_ByIdTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMUsr_ById").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMUsr_ById_BookingResult> _rtnList = __info.GetMUsr_ById(JsonConvert.DeserializeObject<GetMUsr_ByIdRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetMUsr_ById_BookingResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetMUsr_ById", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void CRM_GetAgentAuthList_ByAgentCodeTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "CRM_GetAgentAuthList_ByAgentCode").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<CRM_GetAgentAuthList_ByAgentCode_BookingResult> _rtnList = __info.CRM_GetAgentAuthList_ByAgentCode(JsonConvert.DeserializeObject<CRM_GetAgentAuthList_ByAgentCodeRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(CRM_GetAgentAuthList_ByAgentCode_BookingResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "CRM_GetAgentAuthList_ByAgentCode", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentAuthList_ByAgentCodeInForPassengerTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentAuthList_ByAgentCodeInForPassenger").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentAuthList_ByAgentCodeInForPassenger_BookingResult> _rtnList = __info.GetAgentAuthList_ByAgentCodeInForPassenger(JsonConvert.DeserializeObject<GetAgentAuthList_ByAgentCodeInForPassengerRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAgentAuthList_ByAgentCodeInForPassenger_BookingResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAgentAuthList_ByAgentCodeInForPassenger", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAirportListForBookingTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAirportListForBooking").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAirportListForBookingResult> _rtnList = __info.GetAirportListForBooking(JsonConvert.DeserializeObject<GetAirportListForBookingRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAirportListForBookingResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAirportListForBooking", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetTravelAgencyListTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTravelAgencyList_Booking").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTravelAgencyList_BookingResult> _rtnList = __info.GetTravelAgencyList(JsonConvert.DeserializeObject<GetTravelAgencyListRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTravelAgencyList_BookingResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTravelAgencyList_Booking", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCasinoByPersonTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCasinoByPerson").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCasinoByPersonResult> _rtnList = __info.GetCasinoByPerson(JsonConvert.DeserializeObject<GetCasinoByPersonRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCasinoByPersonResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCasinoByPerson", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void CRMSetDocumentTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "CRMSetDocument").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope()) {
                    List<SetDocumentResult> _rtnList = __info.CRMSetDocument(JsonConvert.DeserializeObject<SetDocumentRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void GetCRMDocumentByRowIDTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetDocumentByRowIDResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetDocumentByRowID", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void SetPassengerDetailsTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetPassengerDetails").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope()) {
                    List<SetPassengerDetailsResult> _rtnList = __info.SetPassengerDetails(JsonConvert.DeserializeObject<SetPassengerDetailsRt>(_t.wInputJson), ActionType.DELETE, ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void GetPassengerDetailsByBookingIdTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPassengerDetailsByBookingIdResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPassengerDetailsByBookingId", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetPassengerDetailListByTypeTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPassengerDetailListByType_Booking").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPassengerDetailListByType_BookingResult> _rtnList = __info.GetPassengerDetailListByType(JsonConvert.DeserializeObject<GetPassengerDetailListByTypeRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPassengerDetailListByType_BookingResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPassengerDetailListByType_Booking", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetPersonTravelDocListTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPersonTravelDocList").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPersonTravelDocListResult> _rtnList = __info.GetPersonTravelDocList(JsonConvert.DeserializeObject<GetPersonTravelDocListRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPersonTravelDocListResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPersonTravelDocList", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetPersonTravelDocTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetPersonTravelDoc").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                ActionType actiontype;
                switch (JsonConvert.DeserializeObject<SetPersonTravelDocRt>(_t.wInputJson).bActionType) {
                    case 'I':
                        actiontype = ActionType.INSERT;
                        break;
                    case 'U':
                        actiontype = ActionType.UPDATE;
                        break;
                    case 'D':
                        actiontype = ActionType.DELETE;
                        break;
                    default:
                        actiontype = ActionType.INSERT;
                        break;
                }
                using (TransactionScope scope = new TransactionScope()) {
                    List<SetPersonTravelDocResult> _rtnList = __info.SetPersonTravelDoc(JsonConvert.DeserializeObject<RequestModels.Booking.SetPersonTravelDocRt>(_t.wInputJson), actiontype, ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAirTicketRouteLstTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAirTicketRouteLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAirTicketRouteLstResult> _rtnList = __info.GetAirTicketRouteLst(JsonConvert.DeserializeObject<GetAirTicketRouteLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAirTicketRouteLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAirTicketRouteLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetPassengerDuplicateValuesTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPassengerDuplicateValues").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPassengerDuplicateValuesResult> _rtnList = __info.GetPassengerDuplicateValues(JsonConvert.DeserializeObject<GetPassengerDuplicateValuesRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPassengerDuplicateValuesResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPassengerDuplicateValues", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetPassengerTravelDocsTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPassengerTravelDocs").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPassengerTravelDocsResult> _rtnList = __info.GetPassengerTravelDocs(JsonConvert.DeserializeObject<GetPassengerTravelDocRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPassengerTravelDocsResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPassengerTravelDocs", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetPassengerDetailsByAirTicketNoTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPassengerDetailsByAirTicketNo").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPassengerDetailsByAirTicketNoResult> _rtnList = __info.GetPassengerDetailsByAirTicketNo(JsonConvert.DeserializeObject<GetPassengerDetailsByAirTicketNoRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPassengerDetailsByAirTicketNoResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPassengerDetailsByAirTicketNo", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBookingAirTicketTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingAirTicket").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingAirTicketResult> _rtnList = __info.GetBookingAirTicket(JsonConvert.DeserializeObject<GetBookingAirTicketRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingAirTicketResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingAirTicket", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBookingAirTicketLstTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingAirTicketLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingAirTicketLstResult> _rtnList = __info.GetBookingAirTicketLst(JsonConvert.DeserializeObject<GetBookingAirTicketLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingAirTicketLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingAirTicketLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAirTicketPassengerLstTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAirTicketPassengerLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAirTicketPassengerLstResult> _rtnList = __info.GetAirTicketPassengerLst(JsonConvert.DeserializeObject<GetAirTicketPassengerLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAirTicketPassengerLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAirTicketPassengerLst", "CRM"), new List<string> { "wDepartureAirportAndCity", "wArrivalAirportAndCity", "wFirstDepartureAirportAndCity", "wLastAirportAndCity", "wRefNoAndSeqNo" });

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void ActionBookingAirTicketTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionBookingAirTicketResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "ActionBookingAirTicket", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void ActionCheckInServiceTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionCheckInServiceResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "ActionCheckInService", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void ActionPassengerDetailsTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionPassengerDetailsResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "ActionPassengerDetails", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetCheckInPassengerDetailListTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCheckInPassengerDetailList").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCheckInPassengerDetailListResult> _rtnList = __info.GetCheckInPassengerDetailList(JsonConvert.DeserializeObject<GetCheckInPassengerDetailListRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCheckInPassengerDetailListResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCheckInPassengerDetailList", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCheckInServiceTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCheckInService").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCheckInServiceResult> _rtnList = __info.GetCheckInService(JsonConvert.DeserializeObject<GetCheckInServiceRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCheckInServiceResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCheckInService", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCheckInServiceLstTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCheckInServiceLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCheckInServiceLstResult> _rtnList = __info.GetCheckInServiceLst(JsonConvert.DeserializeObject<GetCheckInServiceRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCheckInServiceLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCheckInServiceLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetBookingTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetBooking").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        int? _errCode = -1;
        //        Stopwatch _sw = Stopwatch.StartNew();

        //        using (TransactionScope scope = new TransactionScope()) {
        //            List<SetBookingResult> _rtnList = __info.SetBooking(JsonConvert.DeserializeObject<SetBookingRt>(_t.wInputJson), ActionType.INSERT, ref _errCode, ref _rtnMsg);
        //        }

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
        //    //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

        //    //if (_mismatchColList.Count() > 0)
        //    //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        [Test()]
        public void GetBookingLeadingLstTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingLeadingLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingLeadingLstResult> _rtnList = __info.GetBookingLeadingLst(JsonConvert.DeserializeObject<GetBookingLeadingLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingLeadingLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingLeadingLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBookingLeadingTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingLeading").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingLeadingResult> _rtnList = __info.GetBookingLeading(JsonConvert.DeserializeObject<GetBookingLeadingRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingLeadingResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingLeading", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void ActionBookingLeadingTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionBookingLeadingResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "ActionBookingLeading", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}        

        [Test()]
        public void GetBookingShowTicketTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingShowTicket").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingShowTicketResult> _rtnList = __info.GetBookingShowTicket(JsonConvert.DeserializeObject<GetShowTicketBookingLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingShowTicketResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingShowTicket", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBookingShowTicketLstTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingShowTicketLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingShowTicketLstResult> _rtnList = __info.GetBookingShowTicketLst(JsonConvert.DeserializeObject<GetShowTicketBookingLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingShowTicketLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingShowTicketLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void ActionBookingShowTicketTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionBookingShowTicketResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "ActionBookingShowTicket", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetShowTicketPriceByBookingShowIdTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetShowTicketPriceByBookingShowId").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetShowTicketPriceByBookingShowIdResult> _rtnList = __info.GetShowTicketPriceByBookingShowId(JsonConvert.DeserializeObject<GetShowTicketPriceByBookingShowIdRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetShowTicketPriceByBookingShowIdResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetShowTicketPriceByBookingShowId", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void ActionBookingPickUpTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionBookingPickUpResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "ActionBookingPickUp", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetBookingPickUpTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingPickUp").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingPickUpResult> _rtnList = __info.GetBookingPickUp(JsonConvert.DeserializeObject<GetBookingPickUpRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingPickUpResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingPickUp", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBookingPickUpLstTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingPickUpLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingPickUpLstResult> _rtnList = __info.GetBookingPickUpLst(JsonConvert.DeserializeObject<GetBookingPickUpLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingPickUpLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingPickUpLst", "CRM"), new List<string> { "wDepartAirportByCodeAndNameAndCity", "wDestinationByCodeAndNameAndCity" });

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAllotmentsofFerryRecordTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAllotmentsofFerryRecord").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAllotmentsofFerryRecordResult> _rtnList = __info.GetAllotmentsofFerryRecord(JsonConvert.DeserializeObject<GetAllotmentsofFerryRecordRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAllotmentsofFerryRecordResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAllotmentsofFerryRecord", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetAllotmentsofFerryRecordTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetAllotmentsofFerryRecord").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                ActionType actiontype;
                switch (JsonConvert.DeserializeObject<SetAllotmentsofFerryRecordRt>(_t.wInputJson).bActionType) {
                    case 'I':
                        actiontype = ActionType.INSERT;
                        break;
                    case 'U':
                        actiontype = ActionType.UPDATE;
                        break;
                    case 'D':
                        actiontype = ActionType.DELETE;
                        break;
                    default:
                        actiontype = ActionType.INSERT;
                        break;
                }
                using (TransactionScope scope = new TransactionScope()) {
                    List<SetAllotmentsofFerryRecordResult> _rtnList = __info.SetAllotmentsofFerryRecord(JsonConvert.DeserializeObject<SetAllotmentsofFerryRecordRt>(_t.wInputJson), actiontype, ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBookingFerryTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingFerry").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingFerryResult> _rtnList = __info.GetBookingFerry(JsonConvert.DeserializeObject<GetBookingFerryRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingFerryResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingFerry", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBookingFerryLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingFerryLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                //1. check time limit exceed
                Stopwatch _sw = Stopwatch.StartNew();
                //2. can run successful?
                List<GetBookingFerryLstResult> _rtnList = __info.GetBookingFerryLst(JsonConvert.DeserializeObject<GetBookingFerryRt>(_t.wInputJson), ref _rtnMsg);

                //4. result return data exactly the same or not (optional)
                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            //3. result set match with current database structure
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingFerryLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingFerryLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void ActionBookingHeliTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionBookingHeliResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "ActionBookingHeli", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetAllotmentTicketTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAllotmentTicket").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAllotmentTicketResult> _rtnList = __info.GetAllotmentTicket(JsonConvert.DeserializeObject<GetAllotmentTicketRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAllotmentTicketResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAllotmentTicket", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetAllotmentTicketTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetAllotmentTicket").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        int? _errCode = -1;
        //        Stopwatch _sw = Stopwatch.StartNew();

        //        using (TransactionScope scope = new TransactionScope()) {
        //            List<SetAllotmentTicketResult> _rtnList = __info.SetAllotmentTicket(JsonConvert.DeserializeObject<SetAllotmentTicketRt>(_t.wInputJson), ActionType.INSERT, ref _errCode, ref _rtnMsg);
        //        }

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
        //    //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

        //    //if (_mismatchColList.Count() > 0)
        //    //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        [Test()]
        public void GetBookingTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBooking").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingResult> _rtnList = __info.GetBooking(JsonConvert.DeserializeObject<GetBookingRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBooking", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void ActionBookingFerryTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void GetMaxRecieptNoFerryTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetMaxRecieptNoFerryResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetMaxRecieptNoFerry", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GeteVoucherTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GeteVoucher").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GeteVoucherResult> _rtnList = __info.GeteVoucher(JsonConvert.DeserializeObject<GeteVoucherRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GeteVoucherResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GeteVoucher", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SeteVoucherTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SeteVoucher").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        int? _errCode = -1;
        //        Stopwatch _sw = Stopwatch.StartNew();

        //        using (TransactionScope scope = new TransactionScope()) {
        //            List<SeteVoucherResult> _rtnList = __info.SeteVoucher(JsonConvert.DeserializeObject<SeteVoucherRt>(_t.wInputJson), ActionType.INSERT, ref _errCode, ref _rtnMsg);
        //        }

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
        //    //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

        //    //if (_mismatchColList.Count() > 0)
        //    //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        [Test()]
        public void GetTicketCollectionTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTicketCollection").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTicketCollectionResult> _rtnList = __info.GetTicketCollection(JsonConvert.DeserializeObject<GetTicketCollectionRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTicketCollectionResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTicketCollection", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetTicketPricingTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTicketPricing").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTicketPricingResult> _rtnList = __info.GetTicketPricing(JsonConvert.DeserializeObject<GetTicketPricingRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTicketPricingResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTicketPricing", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetTicketPricingTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetTicketPricing").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                ActionType actiontype;
                switch (JsonConvert.DeserializeObject<SetTicketPricingRt>(_t.wInputJson).bActionType) {
                    case 'I':
                        actiontype = ActionType.INSERT;
                        break;
                    case 'U':
                        actiontype = ActionType.UPDATE;
                        break;
                    case 'D':
                        actiontype = ActionType.DELETE;
                        break;
                    default:
                        actiontype = ActionType.INSERT;
                        break;
                }
                using (TransactionScope scope = new TransactionScope()) {
                    var pRt = JsonConvert.DeserializeObject<SetTicketPricingRt>(_t.wInputJson);
                    long? pRowId = pRt.pLst.FirstOrDefault().RowID;

                    List<SetTicketPricingResult> _rtnList = __info.SetTicketPricing(JsonConvert.DeserializeObject<SetTicketPricingRt>(_t.wInputJson), actiontype, ref _errCode, ref _rtnMsg, ref pRowId);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetUnitPriceAndCostByRowIdTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetUnitPriceAndCostByRowId").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                ActionType actiontype;
                switch (JsonConvert.DeserializeObject<SetUnitPriceAndCostByRowIdRt>(_t.wInputJson).bActionType) {
                    case 'I':
                        actiontype = ActionType.INSERT;
                        break;
                    case 'U':
                        actiontype = ActionType.UPDATE;
                        break;
                    case 'D':
                        actiontype = ActionType.DELETE;
                        break;
                    default:
                        actiontype = ActionType.INSERT;
                        break;
                }
                using (TransactionScope scope = new TransactionScope()) {
                    List<SetUnitPriceAndCostByRowIdResult> _rtnList = __info.SetUnitPriceAndCostByRowId(JsonConvert.DeserializeObject<SetUnitPriceAndCostByRowIdRt>(_t.wInputJson), actiontype, ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetUpdateFerryHelicopterTicketsCostTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetUpdateFerryHelicopterTicketsCost").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetUpdateFerryHelicopterTicketsCostResult> _rtnList = __info.GetUpdateFerryHelicopterTicketsCost(JsonConvert.DeserializeObject<GetUpdateFerryHelicopterTicketsCostRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetUpdateFerryHelicopterTicketsCostResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetUpdateFerryHelicopterTicketsCost", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetUpdateFerryHelicopterTicketsCostTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetUpdateFerryHelicopterTicketsCost").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                ActionType actiontype;
                switch (JsonConvert.DeserializeObject<SetUpdateFerryHelicopterTicketsCostRt>(_t.wInputJson).bActionType) {
                    case 'I':
                        actiontype = ActionType.INSERT;
                        break;
                    case 'U':
                        actiontype = ActionType.UPDATE;
                        break;
                    case 'D':
                        actiontype = ActionType.DELETE;
                        break;
                    default:
                        actiontype = ActionType.INSERT;
                        break;
                }
                using (TransactionScope scope = new TransactionScope()) {
                    List<SetUpdateFerryHelicopterTicketsCostResult> _rtnList = __info.SetUpdateFerryHelicopterTicketsCost(JsonConvert.DeserializeObject<SetUpdateFerryHelicopterTicketsCostRt>(_t.wInputJson), actiontype, ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void GetRouteWithAvailbleTicketsTest() {

        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRouteWithAvailbleTickets").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetRouteWithAvailbleTicketsResult> _rtnList = __info.GetRouteWithAvailbleTickets(JsonConvert.DeserializeObject<GetRouteWithAvailbleTicketsRt>(_t.wInputJson), ref _rtnMsg);

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetRouteWithAvailbleTicketsResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetRouteWithAvailbleTickets", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        [Test()]
        public void GetBookingHeliTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingHeli").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingHeliResult> rtnList = __info.GetBookingHeli(JsonConvert.DeserializeObject<GetBookingHeliRt[]>(_t.wInputJson).FirstOrDefault(), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingHeliResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingHeli", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBookingHeliLstTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingHeliLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingHeliLstResult> _rtnList = __info.GetBookingHeliLst(JsonConvert.DeserializeObject<GetBookingHeliRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingHeliLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingHeliLst", "CRM"), new List<string> { "wRouteFromAndTo" });

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRestaurantSettingsTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRestaurantSettings_Booking").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRestaurantSettings_BookingResult> _rtnList = __info.GetRestaurantSettings(JsonConvert.DeserializeObject<GetRestaurantSettingsRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetRestaurantSettings_BookingResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetRestaurantSettings_Booking", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBookingRestaurantTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingRestaurant").ToList();

            foreach (TestCaseModel _t in _tcl) {

                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingRestaurantResult> _rtnList = __info.GetBookingRestaurant(JsonConvert.DeserializeObject<GetBookingRestaurantRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingRestaurantResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingRestaurant", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBookingRestaurantLstTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingRestaurantLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingRestaurantLstResult> _rtnList = __info.GetBookingRestaurantLst(JsonConvert.DeserializeObject<GetBookingRestaurantRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingRestaurantLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingRestaurantLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void ActionBookingRestaurantTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetRestaurantSettingByNameTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRestaurantSettingByName_Booking").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRestaurantSettingByName_BookingResult> _rtnList = __info.GetRestaurantSettingByName(JsonConvert.DeserializeObject<GetRestaurantSettingByNameRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetRestaurantSettingByName_BookingResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetRestaurantSettingByName_Booking", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBookingTravelPackageTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingTravelPackage").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingTravelPackageResult> _rtnList = __info.GetBookingTravelPackage(JsonConvert.DeserializeObject<GetBookingTravelPackageRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingTravelPackageResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingTravelPackage", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBookingTravelPackageLstTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingTravelPackageLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingTravelPackageLstResult> _rtnList = __info.GetBookingTravelPackageLst(JsonConvert.DeserializeObject<GetBookingTravelPackageRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingTravelPackageLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingTravelPackageLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetFerryDetailsByPackageIdTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetFerryDetailsByPackageId").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetFerryDetailsByPackageIdResult> _rtnList = __info.GetFerryDetailsByPackageId(JsonConvert.DeserializeObject<GetFerryDetailsByPackageIdRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetFerryDetailsByPackageIdResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetFerryDetailsByPackageId", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBookingTourDetailsByPackageIdTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingTourDetailsByPackageId").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingTourDetailsByPackageIdResult> _rtnList = __info.GetBookingTourDetailsByPackageId(JsonConvert.DeserializeObject<GetBookingTourDetailsByPackageIdRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingTourDetailsByPackageIdResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingTourDetailsByPackageId", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetHeliDetailsByPackageIdTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHeliDetailsByPackageId").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHeliDetailsByPackageIdResult> _rtnList = __info.GetHeliDetailsByPackageId(JsonConvert.DeserializeObject<GetHeliDetailsByPackageIdRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHeliDetailsByPackageIdResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHeliDetailsByPackageId", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetPriceCostAndHandlingFeeTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPriceCostAndHandlingFee").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPriceCostAndHandlingFeeResult> _rtnList = __info.GetPriceCostAndHandlingFee(JsonConvert.DeserializeObject<GetPriceCostAndHandlingFeeRt[]>(_t.wInputJson).FirstOrDefault(), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPriceCostAndHandlingFeeResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPriceCostAndHandlingFee", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetHotelBookingsByRequestRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelBookingsByRequestRid").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHotelBookingsByRequestRidResult> _rtnList = __info.GetHotelBookingsByRequestRid(JsonConvert.DeserializeObject<GetHotelBookingsByRequestRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelBookingsByRequestRidResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelBookingsByRequestRid", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAirTicketDetailsByPackageIdTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAirTicketDetailsByPackageId").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAirTicketDetailsByPackageIdResult> _rtnList = __info.GetAirTicketDetailsByPackageId(JsonConvert.DeserializeObject<GetAirTicketDetailsByPackageIdRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAirTicketDetailsByPackageIdResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAirTicketDetailsByPackageId", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAddExpDetailsByPackageIdTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAddExpDetailsByPackageId").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAddExpDetailsByPackageIdResult> _rtnList = __info.GetAddExpDetailsByPackageId(JsonConvert.DeserializeObject<GetAddExpDetailsByPackageIdRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAddExpDetailsByPackageIdResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAddExpDetailsByPackageId", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetShowTicketBookingDetailsByPkgIdTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetShowTicketBookingDetailsByPkgId").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetShowTicketBookingDetailsByPkgIdResult> _rtnList = __info.GetShowTicketBookingDetailsByPkgId(JsonConvert.DeserializeObject<GetShowTicketBookingDetailsByPkgIdRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetShowTicketBookingDetailsByPkgIdResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetShowTicketBookingDetailsByPkgId", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetHotelBookingRequestDetailsByPkgIdTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelBookingRequestDetailsByPkgId").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHotelBookingRequestDetailsByPkgIdResult> _rtnList = __info.GetHotelBookingRequestDetailsByPkgId(JsonConvert.DeserializeObject<GetHotelBookingRequestDetailsByPkgIdRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelBookingRequestDetailsByPkgIdResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelBookingRequestDetailsByPkgId", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void ActionBookingTravelPackageTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}        

        //[Test()]
        //public void ActionBookingAdditionalExpensesTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void ActionBookingTourTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetBookingTourGuideLstTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingTourGuideLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingTourGuideLstResult> _rtnList = __info.GetBookingTourGuideLst(JsonConvert.DeserializeObject<GetBookingTourGuideLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingTourGuideLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingTourGuideLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBookingTourGuideTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingTourGuide").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingTourGuideResult> _rtnList = __info.GetBookingTour(JsonConvert.DeserializeObject<GetBookingTourGuideRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingTourGuideResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingTourGuide", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBookingVisaTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingVisa").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingVisaResult> _rtnList = __info.GetBookingVisa(JsonConvert.DeserializeObject<GetBookingVisaRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingVisaResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingVisa", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBookingVisaLstTest() {


            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingVisaLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingVisaLstResult> _rtnList = __info.GetBookingVisaLst(JsonConvert.DeserializeObject<GetBookingVisaRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingVisaLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingVisaLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void ActionBookingVisaTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetVisaCollectionTest() {


            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVisaCollection").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetVisaCollectionResult> _rtnList = __info.GetVisaCollection(JsonConvert.DeserializeObject<GetVisaCollectionRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetVisaCollectionResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetVisaCollection", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetVisaCollectionTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetVisaCollection").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        int? _errCode = -1;
        //        Stopwatch _sw = Stopwatch.StartNew();

        //        using (TransactionScope scope = new TransactionScope()) {
        //            var list = JsonConvert.DeserializeObject<SetVisaCollectionRt>(_t.wInputJson);

        //            List<SetVisaCollectionResult> _rtnList = __info.SetVisaCollection(list, ActionType.INSERT, ref _errCode, ref _rtnMsg, list?.pLst?.FirstOrDefault().wBookingRid);
        //        }

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
        //    //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

        //    //if (_mismatchColList.Count() > 0)
        //    //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}


        [Test()]
        public void GetBookingPrivatePlaneTest() {


            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingPrivatePlane").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingPrivatePlaneResult> _rtnList = __info.GetBookingPrivatePlane(JsonConvert.DeserializeObject<GetBookingPrivatePlaneRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingPrivatePlaneResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingPrivatePlane", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBookingPrivatePlaneLstTest() {


            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingPrivatePlaneLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingPrivatePlaneLstResult> _rtnList = __info.GetBookingPrivatePlaneLst(JsonConvert.DeserializeObject<GetBookingPrivatePlaneRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingPrivatePlaneLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingPrivatePlaneLst", "CRM"), new List<string> { "wDepartureAirportAndCity", "wArrivalAirportAndCity" });

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void ActionBookingPrivatePlaneTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetPrivatePlaneRouteDtlLstTest() {


            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPrivatePlaneRouteDtlLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPrivatePlaneRouteDtlLstResult> _rtnList = __info.GetPrivatePlaneRouteDtlLst(JsonConvert.DeserializeObject<GetPrivatePlaneRouteDtlLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPrivatePlaneRouteDtlLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPrivatePlaneRouteDtlLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetBookingPrivatePlaneTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetBookingPrivatePlane").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        int? _errCode = -1;
        //        Stopwatch _sw = Stopwatch.StartNew();

        //        using (TransactionScope scope = new TransactionScope()) {
        //            List<GetBookingPrivatePlaneResult> _rtnList = __info.SetBookingPrivatePlane(JsonConvert.DeserializeObject<GetBookingPrivatePlaneRt>(_t.wInputJson), ActionType.INSERT, ref _errCode, ref _rtnMsg);
        //        }

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
        //    //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

        //    //if (_mismatchColList.Count() > 0)
        //    //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}


        [Test()]
        public void GetBookingHotelByBookingRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingHotelByBookingRid").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingHotelByBookingRidResult> _rtnList = __info.GetBookingHotelByBookingRid(JsonConvert.DeserializeObject<GetBookingHotelByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingHotelByBookingRidResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingHotelByBookingRid", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetHotelListTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelList").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHotelListResult> _rtnList = __info.GetHotelList(JsonConvert.DeserializeObject<GetHotelListRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelListResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelList", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void ActionHotelBookingRequestTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}        

        //[Test()]
        //public void ActionRoomBookingDetailsTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}        

        [Test()]
        public void GetHotelBookingRequestTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelBookingRequest").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHotelBookingRequestResult> _rtnList = __info.GetHotelBookingRequest(JsonConvert.DeserializeObject<GetHotelBookingRequestDtlRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelBookingRequestResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelBookingRequest", "CRM"), new List<string> { "wBookingRowID" });

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetServiceCoutnerListByHotelTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetServiceCoutnerListByHotel").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetServiceCoutnerListByHotelResult> _rtnList = __info.GetServiceCoutnerListByHotel(JsonConvert.DeserializeObject<GetServiceCoutnerListByHotelRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetServiceCoutnerListByHotelResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetServiceCoutnerListByHotel", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRoomAllotmentDailyRecordTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoomAllotmentDailyRecord").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRoomAllotmentDailyRecordResult> _rtnList = __info.GetRoomAllotmentDailyRecord(JsonConvert.DeserializeObject<GetRoomAllotmentDailyRecordRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetRoomAllotmentDailyRecordResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetRoomAllotmentDailyRecord", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetRoomAllotmentDailyRecordTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetRoomAllotmentDailyRecord").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                ActionType actiontype;
                switch (JsonConvert.DeserializeObject<SetRoomAllotmentDailyRecordRt>(_t.wInputJson).bActionType) {
                    case 'I':
                        actiontype = ActionType.INSERT;
                        break;
                    case 'U':
                        actiontype = ActionType.UPDATE;
                        break;
                    case 'D':
                        actiontype = ActionType.DELETE;
                        break;
                    default:
                        actiontype = ActionType.INSERT;
                        break;
                }
                using (TransactionScope scope = new TransactionScope()) {
                    List<SetRoomAllotmentDailyRecordResult> _rtnList = __info.SetRoomAllotmentDailyRecord(JsonConvert.DeserializeObject<SetRoomAllotmentDailyRecordRt>(_t.wInputJson), actiontype, ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetHotelAllotmentDailyRecordTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelAllotmentDailyRecord").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHotelAllotmentDailyRecordResult> _rtnList = __info.GetHotelAllotmentDailyRecord(JsonConvert.DeserializeObject<GetHotelAllotmentDailyRecordRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelAllotmentDailyRecordResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelAllotmentDailyRecord", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void ActionBookingHotelTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetBookingHotelTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingHotel").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingHotelResult> _rtnList = __info.GetBookingHotel(JsonConvert.DeserializeObject<GetBookingHotelRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingHotelResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingHotel", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBookingHotelLstTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingHotelLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingHotelLstResult> _rtnList = __info.GetBookingHotelLst(JsonConvert.DeserializeObject<GetBookingHotelLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingHotelLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingHotelLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetHotelRequestPriorityHotelsTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelRequestPriorityHotels").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHotelRequestPriorityHotelsResult> _rtnList = __info.GetHotelRequestPriorityHotels(JsonConvert.DeserializeObject<GetHotelRequestPriorityHotelsRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelRequestPriorityHotelsResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelRequestPriorityHotels", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAssignedHotelBookingDetailsTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAssignedHotelBookingDetails").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAssignedHotelBookingDetailsResult> _rtnList = __info.GetAssignedHotelBookingDetails(JsonConvert.DeserializeObject<GetAssignedHotelBookingDetailsRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAssignedHotelBookingDetailsResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAssignedHotelBookingDetails", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetHotelDailyCheckInRecordTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelDailyCheckInRecord").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHotelDailyCheckInRecordResult> _rtnList = __info.GetHotelDailyCheckInRecord(JsonConvert.DeserializeObject<GetHotelDailyCheckInRecordListRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelDailyCheckInRecordResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelDailyCheckInRecord", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetHotelDailyCheckInRecordTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetHotelDailyCheckInRecord").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                ActionType actiontype;
                switch (JsonConvert.DeserializeObject<SetHotelDailyCheckInRecordRt>(_t.wInputJson).bActionType) {
                    case 'I':
                        actiontype = ActionType.INSERT;
                        break;
                    case 'U':
                        actiontype = ActionType.UPDATE;
                        break;
                    case 'D':
                        actiontype = ActionType.DELETE;
                        break;
                    default:
                        actiontype = ActionType.INSERT;
                        break;
                }
                using (TransactionScope scope = new TransactionScope()) {
                    List<SetHotelDailyCheckInRecordResult> _rtnList = __info.SetHotelDailyCheckInRecord(JsonConvert.DeserializeObject<SetHotelDailyCheckInRecordRt>(_t.wInputJson), actiontype, ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetHotelRequestDtlTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelRequestDtl").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHotelRequestDtlResult> _rtnList = __info.GetHotelRequestDtl(JsonConvert.DeserializeObject<GetHotelRequestDtlRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelRequestDtlResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelRequestDtl", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetLockServiceCounterForHotelRequestTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetLockServiceCounterForHotelRequest").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetLockServiceCounterForHotelRequestResult> _rtnList = __info.GetLockServiceCounterForHotelRequest(JsonConvert.DeserializeObject<GetLockServiceCounterForHotelRequestRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetLockServiceCounterForHotelRequestResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetLockServiceCounterForHotelRequest", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetLockServiceCounterForHotelRequestTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetLockServiceCounterForHotelRequest").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                ActionType actiontype;
                switch (JsonConvert.DeserializeObject<SetLockServiceCounterForHotelRequestRt>(_t.wInputJson).bActionType) {
                    case 'I':
                        actiontype = ActionType.INSERT;
                        break;
                    case 'U':
                        actiontype = ActionType.UPDATE;
                        break;
                    case 'D':
                        actiontype = ActionType.DELETE;
                        break;
                    default:
                        actiontype = ActionType.INSERT;
                        break;
                }
                using (TransactionScope scope = new TransactionScope()) {
                    List<SetLockServiceCounterForHotelRequestResult> _rtnList = __info.SetLockServiceCounterForHotelRequest(JsonConvert.DeserializeObject<SetLockServiceCounterForHotelRequestRt>(_t.wInputJson), actiontype, ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetHotelRequestDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetHotelRequestDtl").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                ActionType actiontype;
                switch (JsonConvert.DeserializeObject<SetHotelRequestDtlRt>(_t.wInputJson).bActionType) {
                    case 'I':
                        actiontype = ActionType.INSERT;
                        break;
                    case 'U':
                        actiontype = ActionType.UPDATE;
                        break;
                    case 'D':
                        actiontype = ActionType.DELETE;
                        break;
                    default:
                        actiontype = ActionType.INSERT;
                        break;
                }
                using (TransactionScope scope = new TransactionScope()) {
                    List<SetHotelRequestDtlResult> _rtnList = __info.SetHotelRequestDtl(JsonConvert.DeserializeObject<SetHotelRequestDtlRt>(_t.wInputJson), actiontype, ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetHotelRequestTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetHotelRequest").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                ActionType actiontype;
                switch (JsonConvert.DeserializeObject<SetHotelRequestRt>(_t.wInputJson).bActionType) {
                    case 'I':
                        actiontype = ActionType.INSERT;
                        break;
                    case 'U':
                        actiontype = ActionType.UPDATE;
                        break;
                    case 'D':
                        actiontype = ActionType.DELETE;
                        break;
                    default:
                        actiontype = ActionType.INSERT;
                        break;
                }
                using (TransactionScope scope = new TransactionScope()) {
                    List<SetHotelRequestResult> _rtnList = __info.SetHotelRequest(JsonConvert.DeserializeObject<SetHotelRequestRt>(_t.wInputJson), actiontype, ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetTravelInvoiceByBookingIdTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTravelInvoiceByBookingId").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTravelInvoiceByBookingIdResult> _rtnList = __info.GetTravelInvoiceByBookingId(JsonConvert.DeserializeObject<GetTravelInvoiceByBookingIdRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTravelInvoiceByBookingIdResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTravelInvoiceByBookingId", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetTravelAgencyInvoiceTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetTravelAgencyInvoice").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                ActionType actiontype;
                switch (JsonConvert.DeserializeObject<SetTravelAgencyInvoiceRt>(_t.wInputJson).bActionType) {
                    case 'I':
                        actiontype = ActionType.INSERT;
                        break;
                    case 'U':
                        actiontype = ActionType.UPDATE;
                        break;
                    case 'D':
                        actiontype = ActionType.DELETE;
                        break;
                    default:
                        actiontype = ActionType.INSERT;
                        break;
                }
                using (TransactionScope scope = new TransactionScope()) {
                    var pRt = JsonConvert.DeserializeObject<SetTravelAgencyInvoiceRt>(_t.wInputJson);
                    long? pTravelAgencyRid = pRt.pLst.FirstOrDefault().wTravelAgencyRid;

                    List<SetTravelAgencyInvoiceResult> _rtnList = __info.SetTravelAgencyInvoice(pRt, actiontype, ref pTravelAgencyRid, ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetTravelAgencyInvoiceTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTravelAgencyInvoice").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTravelAgencyInvoiceResult> _rtnList = __info.GetTravelAgencyInvoice(JsonConvert.DeserializeObject<GetTravelAgencyInvoiceRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTravelAgencyInvoiceResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTravelAgencyInvoice", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetHotelChangeDateCheckInByBookingRoomIdTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelChangeDateCheckInByBookingRoomId").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHotelChangeDateCheckInByBookingRoomIdResult> _rtnList = __info.GetHotelChangeDateCheckInByBookingRoomId(JsonConvert.DeserializeObject<GetHotelChangeByBookingRoomIdRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelChangeDateCheckInByBookingRoomIdResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelChangeDateCheckInByBookingRoomId", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void ActionHotelChangeCheckInTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetRoomBookingDetailsTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoomBookingDetails").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRoomBookingDetailsResult> _rtnList = __info.GetRoomBookingDetails(JsonConvert.DeserializeObject<GetRoomBookingDetailsRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetRoomBookingDetailsResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetRoomBookingDetails", "CRM"), new List<string> { "wHints", "wHotelRoomCodeAndName" });

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetHotelDailyCheckInRecordByRoombookingIdTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelDailyCheckInRecordByRoombookingId").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHotelDailyCheckInRecordByRoombookingIdResult> _rtnList = __info.GetHotelDailyCheckInRecordByRoombookingId(JsonConvert.DeserializeObject<GetHotelDailyCheckInRecordByRoombookingIdRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelDailyCheckInRecordByRoombookingIdResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelDailyCheckInRecordByRoombookingId", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetHotelChangeCheckInListByRoomBookingRIdTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelChangeCheckInListByRoomBookingRId").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHotelChangeCheckInListByRoomBookingRIdResult> _rtnList = __info.GetHotelChangeCheckInListByRoomBookingRId(JsonConvert.DeserializeObject<GetChangeCheckInListByRoomBookingRIdRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelChangeCheckInListByRoomBookingRIdResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelChangeCheckInListByRoomBookingRId", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetHotelChangeCheckInListTest() {
            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelChangeCheckInListResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelChangeCheckInList", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelChangeCheckInList").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHotelChangeCheckInListResult> _rtnList = __info.GetHotelChangeCheckInList(JsonConvert.DeserializeObject<GetHotelChangeCheckInListRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelChangeCheckInListResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelChangeCheckInList", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRoomPricingDetailsByRoomIdAllotmentIdTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoomPricingDetailsByRoomIdAllotmentId").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRoomPricingDetailsByRoomIdAllotmentIdResult> _rtnList = __info.GetRoomPricingDetailsByRoomIdAllotmentId(JsonConvert.DeserializeObject<GetRoomPricingDetailsByRoomIdAllotmentIdRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetRoomPricingDetailsByRoomIdAllotmentIdResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetRoomPricingDetailsByRoomIdAllotmentId", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAssignedRoomBookingDetailsTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAssignedRoomBookingDetails").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAssignedRoomBookingDetailsResult> _rtnList = __info.GetAssignedRoomBookingDetails(JsonConvert.DeserializeObject<GetAssignedRoomBookingDetailsRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAssignedRoomBookingDetailsResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAssignedRoomBookingDetails", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAllotmentHotelDtlTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAllotmentHotelDtl").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAllotmentHotelDtl_BookingResult> _rtnList = __info.GetAllotmentHotelDtl(JsonConvert.DeserializeObject<GetAllotmentHotelDtlRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAllotmentHotelDtl_BookingResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAllotmentHotelDtl_Booking", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAirticketDetailsByOrderNoTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAirticketDetailsByOrderNo").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAirticketDetailsByOrderNoResult> _rtnList = __info.GetAirticketDetailsByOrderNo(JsonConvert.DeserializeObject<GetAirTicketDetailsByOrderNoRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAirticketDetailsByOrderNoResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAirticketDetailsByOrderNo", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
    }
}