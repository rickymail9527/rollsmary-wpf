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

        [Test()]
        public void SetShopTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetShop").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope())
                {
                    List<SetShopResult> _rtnList = __info.SetShop(JsonConvert.DeserializeObject<SetShopRt>(_t.wInputJson), ActionType.INSERT, ref _errCode, ref _rtnMsg);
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
        public void SetAgentSMSTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetAgentSMS").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope())
                {
                    List<SetAgentSMSResult> _rtnList = __info.SetAgentSMS(JsonConvert.DeserializeObject<SetAgentSMSRt>(_t.wInputJson), ActionType.INSERT, ref _errCode, ref _rtnMsg);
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
        public void SetExpenseTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetExpense").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope())
                {
                    List<SetExpenseResult> _rtnList = __info.SetExpense(JsonConvert.DeserializeObject<SetExpenseRt>(_t.wInputJson), ActionType.INSERT, ref _errCode, ref _rtnMsg);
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
        public void SetExpenseDtlTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetExpenseDtl").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope())
                {
                    List<SetExpenseDtlResult> _rtnList = __info.SetExpenseDtl(JsonConvert.DeserializeObject<SetExpenseDtlRt>(_t.wInputJson), ActionType.INSERT, ref _errCode, ref _rtnMsg);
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
        public void SetGiftDtlTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetGiftDtl").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope())
                {
                    List<SetGiftDtlResult> _rtnList = __info.SetGiftDtl(JsonConvert.DeserializeObject<SetGiftDtlRt>(_t.wInputJson), ActionType.INSERT, ref _errCode, ref _rtnMsg);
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
        public void SetPickUpPlaceTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetPickUpPlace").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope())
                {
                    List<SetPickUpPlaceResult> _rtnList = __info.SetPickUpPlace(JsonConvert.DeserializeObject<SetPickUpPlaceRt>(_t.wInputJson), ActionType.INSERT, ref _errCode, ref _rtnMsg);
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
        public void SetPierTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetPier").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope())
                {
                    List<SetPierResult> _rtnList = __info.SetPier(JsonConvert.DeserializeObject<SetPierRt>(_t.wInputJson), ActionType.INSERT, ref _errCode, ref _rtnMsg);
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
        public void SetTransportTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetTransport").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope())
                {
                    List<SetTransportResult> _rtnList = __info.SetTransport(JsonConvert.DeserializeObject<SetTransportRt>(_t.wInputJson), ActionType.INSERT, ref _errCode, ref _rtnMsg);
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
        public void SetTicket_GenerateTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetTicket_Generate").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope())
                {
                    List<SetTicket_GenerateResult> _rtnList = __info.SetTicket_Generate(JsonConvert.DeserializeObject<SetTicket_GenerateRt>(_t.wInputJson), ActionType.INSERT, ref _errCode, ref _rtnMsg);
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
        public void SetTicketTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetTicket").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope())
                {
                    List<SetTicketResult> _rtnList = __info.SetTicket(JsonConvert.DeserializeObject<SetTicketRt>(_t.wInputJson), ActionType.INSERT, ref _errCode, ref _rtnMsg);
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

        //Class GetAdditionalExpensesByRowIdResult is gone and function GetAdditionalExpensesByRowId not exists
        //[Test()]
        //public void GetAdditionalExpensesByRowIdTest()
        //{

        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAdditionalExpensesByRowId").ToList();

        //    foreach (TestCaseModel _t in _tcl)
        //    {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetAdditionalExpensesByRowIdResult> _rtnList = __info.GetAdditionalExpensesByRowId(JsonConvert.DeserializeObject<GetAdditionalExpensesByRowIdRt>(_t.wInputJson), out _rtnMsg);

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAdditionalExpensesByRowIdResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAdditionalExpensesByRowId", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

       
        [Test()]
        public void GetAdditionalExpensesByBookingIdTest()
        {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAdditionalExpensesByBookingId").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAdditionalExpenseByBookingRidResult> _rtnList = __info.GetAdditionalExpenseByBookingRid(JsonConvert.DeserializeObject<GetAdditionalExpenseByBookingRidRt>(_t.wInputJson), ref _rtnMsg);
   
                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAdditionalExpenseByBookingRidResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAdditionalExpensesByBookingId", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //Function GetAdditionalExpense does not exist 
        //[Test()]
        //public void GetAdditionalExpenseTest()
        //{

        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAdditionalExpense").ToList();

        //    foreach (TestCaseModel _t in _tcl)
        //    {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetAdditionalExpenseResult> _rtnList = __info.GetAdditionalExpense(JsonConvert.DeserializeObject<GetAdditionalExpenseRt>(_t.wInputJson), ref _rtnMsg);

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAdditionalExpenseResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAdditionalExpense", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        [Test()]
        public void GetAdditionalExpenseLstTest()
        {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAdditionalExpenseLst").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAdditionalExpenseLstResult> _rtnList = __info.GetAdditionalExpenseLst(JsonConvert.DeserializeObject<GetAdditionalExpenseLstRt>(_t.wInputJson), ref _rtnMsg);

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

        [Test()]
        public void GetPassengerDetailsByBookingIdTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPassengerDetailsByBookingId").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPassengerDetailsByBookingId_BookingResult> _rtnList = __info.GetPassengerDetailsByBookingId(JsonConvert.DeserializeObject<GetPassengerDetailsByBookingIdRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
                
                if (_rtnList.Count == 0)
                    Assert.Fail("There is no result output from Stored Procedure [spq].[GetPassengerDetailsByBookingId] by testing input.");

                //Check if key field is NULL. wBookingType wRefNo wPayMethod wDebitAgentCode wDetail  wBookingStatus wExpCategory  wTotalCost
                if (_rtnList[0].wAirlineId == null || _rtnList[0].wAirportTravelClass == null || _rtnList[0].RowID == 0 || _rtnList[0].wStatus == null || _rtnList[0].wType == null)
                    Assert.Fail("There are some key field(s) in the output result from Stored Procedure [spq].[GetPassengerDetailsByBookingId] .");

            }


            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPassengerDetailsByBookingId_BookingResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPassengerDetailsByBookingId", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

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

                if (_rtnList.Count == 0)
                    Assert.Fail("There is no result output from Stored Procedure [spq].[GetAirTicketRouteLst] by testing input..");


                //Check if key field is NULL. wBookingType wRefNo wPayMethod wDebitAgentCode wDetail  wBookingStatus wExpCategory  wTotalCost
                if (_rtnList[0].wAirline == null || _rtnList[0].wDepartFlightNo == null || _rtnList[0].wFlightType == null || _rtnList[0].wDepartureTerminal == null || _rtnList[0].wType == null)
                    Assert.Fail("There are some key field(s) in the output result from Stored Procedure [spq].[GetAirTicketRouteLst].");
            }


            /*
             * Commented by Robbie
             * As there are extended field in GetAirTicketRouteLstRt and not query from stored procedure [spq].[GetAirTicketRouteLst], the following function always find not matched.
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAirTicketRouteLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAirTicketRouteLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
             */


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

                if (_rtnMsg.ToUpper() != "OK")
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));

                if (_rtnList.Count == 0)
                    Assert.Fail("There is no result output from Stored Procedure [spq].[GetBookingAirTicket] by testing input..");


                //Check if key field is NULL. wBookingType wRefNo wPayMethod wDebitAgentCode wDetail  wBookingStatus wExpCategory  wTotalCost
                if (_rtnList[0].wBookingStatus == null || _rtnList[0].wOrderNo == null || _rtnList[0].wFlightType == null || _rtnList[0].wPaymentMethod == null || _rtnList[0].wCurrCode == null )
                    Assert.Fail("There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingAirTicket].");

            }

            /*
             * Commented by Robbie
             * As there are extended field in GetBookingAirTicketResult and not query from stored procedure [spq].[GetBookingAirTicket], the following function always find not matched.
           
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingAirTicketResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingAirTicket", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
                */

            if (_tcl.Count == 0)
                Assert.Fail("No test case");
            else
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

                if (_rtnList.Count == 0)
                    Assert.Fail("There is no result output from Stored Procedure [spq].[GetBookingAirTicketLst] by testing input..");
                if (_rtnList[0].wBookingStatus == null || _rtnList[0].wOrderNo == null || _rtnList[0].wFlightType == null || _rtnList[0].wPaymentMethod == null || _rtnList[0].wAirline == null || _rtnList[0].wAgentCodeIn == null)
                    Assert.Fail("There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingAirTicket].");


            }

            /*
            * Commented by Robbie
            * As there are extended field in GetBookingAirTicketLstResult and not query from stored procedure [spq].[GetBookingAirTicketLst], the following function always find not matched.

           List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingAirTicketLstResult)),
                           RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingAirTicketLst", "CRM"), new List<string>());

           if (_mismatchColList.Count() > 0)
               Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
               */

            if (_tcl.Count == 0)
                Assert.Fail("No test case");
            else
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

                if (_rtnList.Count == 0)
                    Assert.Fail("There is no result output from Stored Procedure [spq].[GetCheckInService] by testing input..");
                if (_rtnList[0].wBookingStatus == null || _rtnList[0].wOrderNo == null || _rtnList[0].wBookingStatus == null || _rtnList[0].wPaymentMethod == null || _rtnList[0].wFlightNo == null || _rtnList[0].wDepartAirport == null)
                    Assert.Fail("There are some key field(s) in the output result from Stored Procedure [spq].[GetCheckInService].");


            }


            /*
             * Commented by Robbie
             * As there are extended field in GetCheckInServiceResult and not query from stored procedure [spq].[GetCheckInService], the following function always find not matched.

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCheckInServiceResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCheckInService", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
            */

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
       }

        [Test()]
        public void GetCheckInServiceLstTest()
        {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCheckInServiceLst").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCheckInServiceLstResult> _rtnList = __info.GetCheckInServiceLst(JsonConvert.DeserializeObject<GetCheckInServiceLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCheckInServiceLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCheckInServiceLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetBookingTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetBooking").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope())
                {
                    List<SetBookingResult> _rtnList = __info.SetBooking(JsonConvert.DeserializeObject<SetBookingRt>(_t.wInputJson), ActionType.INSERT, ref _errCode, ref _rtnMsg);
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

                if (_rtnList.Count == 0)
                    Assert.Fail("There is no result output from Stored Procedure [spq].[GetBookingLeading] by testing input..");
               
                //Check if key field is NULL. wBookingType wRefNo wPayMethod wDebitAgentCode wDetail  wBookingStatus wExpCategory  wTotalCost
                if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBookingRid == 0 || _rtnList[0].RowID == 0 || _rtnList[0].wOrderNo == null || _rtnList[0].wRegion == null )
                    Assert.Fail("There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingLeading].");


            }

            /*
             * Commented by Robbie
             * As there are extended field in GetBookingLeadingResult and not query from stored procedure [spq].[GetBookingLeading], the following function always find not matched.
           
           List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingLeadingResult)),
                           RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingLeading", "CRM"), new List<string>());

           if (_mismatchColList.Count() > 0)
               Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
               */


            if (_tcl.Count == 0)
                Assert.Fail("No test case");
            else
                Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void ActionBookingLeadingTest()
        {


            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingLeading").ToList();
            // To test insert -> update -> delete 
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rt = new ActionBookingLeadingRt();
                _rt = JsonConvert.DeserializeObject<ActionBookingLeadingRt>(_t.wInputJson);

                _rt.pBookingLeadingResult.wCrtDt = DateTime.Now;
                _rt.pBookingLeadingResult.wUpdDt = DateTime.Now;

                long? iBookingRID = 0;
                long? iBookingShowID = 0;
                int? iErrorCode = 0;

                List<ActionBookingLeadingResult> _rtnList = __info.ActionBookingLeading(_rt, ActionType.INSERT, ref iErrorCode, ref _rtnMsg , ref iBookingRID , ref iBookingShowID);
                if (iErrorCode != 0)
                     Assert.Fail("Insert Failed. Message = " + _rtnMsg);
                

                var _rtGetBookingLeading = new GetBookingLeadingRt();
                _rtGetBookingLeading.pBookingRid = iBookingRID ?? 0;

                // To get RowID of newly insert BookingLeading for updating and deleting 
                List<GetBookingLeadingResult> _rtnListBookingLeading = __info.GetBookingLeading(_rtGetBookingLeading, ref _rtnMsg);
                if (_rtnListBookingLeading.Count == 0)
                   Assert.Fail("Booking Leading cannot be found");
                
                _rt.pBookingResult.RowID = iBookingRID ?? 0;
                _rt.pBookingLeadingResult.RowID = _rtnListBookingLeading[0].RowID;

                _rtnList = __info.ActionBookingLeading(_rt, ActionType.UPDATE, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingShowID);
                if (iErrorCode != 0)
                   Assert.Fail("Update Failed. Message = " + _rtnMsg);

                

                _rtnList = __info.ActionBookingLeading(_rt, ActionType.DELETE, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingShowID);
                if (iErrorCode != 0)
                    Assert.Fail("Delete Failed. Message = " + _rtnMsg);

                _rtnListBookingLeading = __info.GetBookingLeading(_rtGetBookingLeading, ref _rtnMsg);
                if (_rtnListBookingLeading[0].wStatus != 'T')
                    Assert.Fail("Delete Failed. Status cannnot be changed to T.");

            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");



            //// Used temp table

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionBookingLeadingResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "ActionBookingLeading", "CRM"), new List<string>());


            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing : " + String.Join(", ", _mismatchColList.ToArray()));

        }

        [Test()]
        public void GetBookingShowTicketTest()
        {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingShowTicket").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingShowTicketResult> _rtnList = __info.GetBookingShowTicket(JsonConvert.DeserializeObject<GetBookingShowTicketRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));


                if (_rtnList.Count == 0)
                    Assert.Fail("There is no result output from Stored Procedure [spq].[GetBookingShowTicket] by testing input..");

                //Check if key field is NULL. wBookingType wRefNo wPayMethod wDebitAgentCode wDetail  wBookingStatus wExpCategory  wTotalCost
                if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBookingRid == 0 || _rtnList[0].RowID == 0 || _rtnList[0].wOrderNo == null || _rtnList[0].wBookingStatus == null || _rtnList[0].wPaymentMethod == null)
                    Assert.Fail("There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingShowTicket].");


            }

            //Commented by Robbie
            //As there are extended field in GetBookingShowTicketResult and not query from stored procedure [spq].[GetBookingShowTicket], the following function always find not matched.
            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingShowTicketResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingShowTicket", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBookingShowTicketLstTest()
        {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingShowTicketLst").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingShowTicketLstResult> _rtnList = __info.GetBookingShowTicketLst(JsonConvert.DeserializeObject<GetBookingShowTicketLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingShowTicketLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingShowTicketLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void ActionBookingShowTicketTest()
        {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingShowTicket").ToList();
            // To test insert -> update -> delete 
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rt = new ActionBookingShowTicketRt();
                _rt = JsonConvert.DeserializeObject<ActionBookingShowTicketRt>(_t.wInputJson);

                _rt.pResult.pBookingShowTicketResult.wCrtDt = DateTime.Now;
                _rt.pResult.pBookingShowTicketResult.wUpdDt = DateTime.Now;
                _rt.pResult.pTicketCollectionResult.wCrtDt = DateTime.Now;
                _rt.pResult.pTicketCollectionResult.wUpdDt = DateTime.Now;


                long? iBookingRID = 0;
                long? iBookingShowRID = 0;
                int? iErrorCode = 0;

                List<ActionBookingShowTicketResult> _rtnList = __info.ActionBookingShowTicket(_rt, ActionType.INSERT, 0, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingShowRID);
                if (iErrorCode != 0)
                    Assert.Fail("Insert Failed. Message = " + _rtnMsg);





                // To get RowID of newly insert eTicketCollection for updating and deleting 
                var _rtGetBookingShowTicket = new GetBookingShowTicketRt();
                _rtGetBookingShowTicket.pBookingRid = iBookingRID ?? 0;

                List<GetBookingShowTicketResult> _rtnBookingShowTicket = __info.GetBookingShowTicket(_rtGetBookingShowTicket, ref _rtnMsg);
                if (_rtnBookingShowTicket.Count == 0)
                    Assert.Fail("Booking Show Ticket entry cannot be found");
                _rt.pResult.pBookingResult.RowID = iBookingRID ?? 0;
                _rt.pResult.pBookingShowTicketResult.RowID = _rtnBookingShowTicket[0].RowID;
                _rt.pResult.pBookingShowTicketResult.wBookingRid = iBookingRID ?? 0;



                // To get RowID of newly insert BookingShowTicket for updating and deleting 
                var _rtGetBookingShowTicketPrice = new GetShowTicketPriceByBookingShowIdRt();
                _rtGetBookingShowTicketPrice.BookingShowId = iBookingShowRID ?? 0;

                List<GetShowTicketPriceByBookingShowIdResult> _rtnListBookingShowTicket = __info.GetShowTicketPriceByBookingShowId(_rtGetBookingShowTicketPrice, ref _rtnMsg);
                if (_rtnListBookingShowTicket.Count == 0)
                    Assert.Fail("Booking Show Ticket Price entry cannot be found");
                
                for(int i = 0; i < _rtnListBookingShowTicket.Count; i++ )
                    for (int j = 0; j < _rt.pResult.pShowTicketPriceLstResult.Count; j++)
                    {
                        _rt.pResult.pShowTicketPriceLstResult[j].wBookingShowRid = iBookingShowRID ?? 0;
                        
                        if (_rt.pResult.pShowTicketPriceLstResult[j].wShowTicketPriceRid == _rtnListBookingShowTicket[i].wShowTicketPriceRid)
                        {
                            _rt.pResult.pShowTicketPriceLstResult[j].RowID = _rtnListBookingShowTicket[i].RowID;
                            break;
                        }
                    }
                
                // To get RowID of newly insert TicketCollection for updating and deleting 
                var _rtGetTicketCollection = new GetTicketCollectionRt();
                _rtGetTicketCollection.pwBookingRid = iBookingRID ?? 0;

                List<GetTicketCollectionResult> _rtnTicketCollection = __info.GetTicketCollection(_rtGetTicketCollection, ref _rtnMsg);
                if (_rtnTicketCollection.Count == 0)
                    Assert.Fail("Ticket collection entry cannot be found");

                _rt.pResult.pTicketCollectionResult.RowID = _rtnTicketCollection[0].RowID;
                _rt.pResult.pTicketCollectionResult.wBookingRid = iBookingRID ?? 0;

                _rt.pResult.pBookingShowTicketResult.wRemark = "After UnitTest update";

                _rtnList = __info.ActionBookingShowTicket(_rt, ActionType.UPDATE, 0, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingShowRID);
                if (iErrorCode != 0)
                    Assert.Fail("Update Failed. Message = " + _rtnMsg);

                _rt.pResult.pShowTicketPriceLstResult = new List<GetShowTicketPriceByBookingShowIdResult>();
                _rt.pResult.pTicketCollectionResult = new SetTicketCollectionResult();
                _rt.pResult.pBookingShowTicketCollectionResult = new List<GetBookingShowTicketResult>();
                _rt.pResult.pVoucherResult = new List<SeteVoucherResult>();


                _rtnList = __info.ActionBookingShowTicket(_rt, ActionType.DELETE, 0, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingShowRID);
                if (iErrorCode != 0)
                    Assert.Fail("Delete Failed. Message = " + _rtnMsg);


                // Check status after deleting 
                _rtnBookingShowTicket = __info.GetBookingShowTicket(_rtGetBookingShowTicket, ref _rtnMsg);
                if (_rtnBookingShowTicket[0].wStatus != 'T')
                    Assert.Fail("Delete Failed. Status cannot be changed to T ");

            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionBookingShowTicketResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "ActionBookingShowTicket", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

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

        [Test()]
        public void ActionBookingPickUpTest()
        {


            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingPickUp").ToList();
            // To test insert -> update -> delete 
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rt = new ActionBookingPickUpRt();
                _rt = JsonConvert.DeserializeObject<ActionBookingPickUpRt>(_t.wInputJson);

                _rt.pBookingPickUpResult.wCrtDt = DateTime.Now;
                _rt.pBookingPickUpResult.wUpdDt = DateTime.Now;

                long? iBookingRID = 0;
                long? iBookingPickupID = 0;
                int? iErrorCode = 0;

                List<ActionBookingPickUpResult> _rtnList = __info.ActionBookingPickUp(_rt, ActionType.INSERT, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingPickupID);
                if (iErrorCode != 0)
                    Assert.Fail("Insert Failed. Message = " + _rtnMsg);
                

                var _rtGetBookingPickUp = new GetBookingPickUpRt();
                _rtGetBookingPickUp.pBookingRid = iBookingRID ?? 0;

                // To get RowID of newly insert BookingLeading for updating and deleting 
                List<GetBookingPickUpResult> _rtnListBookingPickup = __info.GetBookingPickUp(_rtGetBookingPickUp, ref _rtnMsg);
                if (_rtnListBookingPickup.Count == 0)
                    Assert.Fail("Booking PickUp cannot be found");
                
                _rt.pBookingResult.RowID = iBookingRID ?? 0;
                _rt.pBookingPickUpResult.RowID = _rtnListBookingPickup[0].RowID;
                
                _rtnList = __info.ActionBookingPickUp(_rt, ActionType.UPDATE, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingPickupID);
                if (iErrorCode != 0)
                    Assert.Fail("Update Failed. Message = " + _rtnMsg);

                

                _rtnList = __info.ActionBookingPickUp(_rt, ActionType.DELETE, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingPickupID);
                if (iErrorCode != 0)
                    Assert.Fail("Delete Failed. Message = " + _rtnMsg);

                
                // Check status after deleting 
                _rtnListBookingPickup = __info.GetBookingPickUp(_rtGetBookingPickUp, ref _rtnMsg);
                if(_rtnListBookingPickup[0].wStatus != 'T' )
                    Assert.Fail("Delete Failed. Status cannot be changed to T ");
                
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionBookingPickUpResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "ActionBookingPickUp", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
       public void GetBookingPickUpTest() {

           List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingPickUp").ToList();

           foreach (TestCaseModel _t in _tcl) {
               string _rtnMsg = "";
               Stopwatch _sw = Stopwatch.StartNew();
               List<GetBookingPickUpResult> _rtnList = __info.GetBookingPickUp(JsonConvert.DeserializeObject<GetBookingPickUpRt>(_t.wInputJson), ref _rtnMsg);

               if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                   Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));

                if (_rtnList.Count == 0)
                    Assert.Fail("There is no result output from Stored Procedure [spq].[GetBookingPickUp] by testing input..");

                //Check if key field is NULL. wBookingType wRefNo wPayMethod wDebitAgentCode wDetail  wBookingStatus wExpCategory  wTotalCost
                if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBookingRid == 0 || _rtnList[0].RowID == 0 || _rtnList[0].wOrderNo == null || _rtnList[0].wFlightNo == null)
                    Assert.Fail("There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingPickUp].");


            }

            /*
             * Commented by Robbie
             * As there are extended field in GetBookingPickUpResult and not query from stored procedure [spq].[GetBookingPickUp], the following function always find not matched.
           
           List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingPickUpResult)),
                           RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingPickUp", "CRM"), new List<string>());

           if (_mismatchColList.Count() > 0)
               Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
               */

            if (_tcl.Count == 0)
                Assert.Fail("No test case");
            else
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
            long lRowID = 0;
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
                    SetAllotmentsofFerryRecordRt pRt = JsonConvert.DeserializeObject<SetAllotmentsofFerryRecordRt>(_t.wInputJson);
                    if (actiontype != ActionType.INSERT)
                    {
                        pRt.pLst[0].RowID = lRowID ;
                    }
                    List<SetAllotmentsofFerryRecordResult> _rtnList = __info.SetAllotmentsofFerryRecord(pRt, actiontype, ref _errCode, ref _rtnMsg);
                    lRowID = _rtnList[0].RowID;
                }
                
               if (_rtnMsg.ToUpper() != "OK")
                   Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
           }

           //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
           //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

           //if (_mismatchColList.Count() > 0)
           //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

           Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
       }

        [Test()]
        public void GetBookingFerryByBookingRidTest()
        {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingFerryByBookingRid").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingFerryByBookingRidResult> _rtnList = __info.GetBookingFerryByBookingRid(JsonConvert.DeserializeObject<GetBookingFerryByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));

                if (_rtnList.Count == 0)
                    Assert.Fail("There is no result output from Stored Procedure [spq].[GetBookingFerryByBookingRid] by testing input..");

                //Check if key field is NULL. 
                if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBookingRid == 0 || _rtnList[0].RowID == 0 || _rtnList[0].wOrderNo == null || _rtnList[0].wRoute == null)
                    Assert.Fail("There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingFerryByBookingRid].");



            }

            //
            //Commented by Robbie
            // As there are extended field in GetBookingFerryResult and not query from stored procedure [spq].[GetBookingFerryByBookingRid], the following function always find not matched.

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingFerryResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingFerryByBookingRid", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBookingFerryLstTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingFerryLst").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                //1. check time limit exceed
                Stopwatch _sw = Stopwatch.StartNew();
                //2. can run successful?
                List<GetBookingFerryLstResult> _rtnList = __info.GetBookingFerryLst(JsonConvert.DeserializeObject<GetBookingFerryLstRt>(_t.wInputJson), ref _rtnMsg);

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

        [Test()]
        public void ActionBookingHeliTest()
        {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingHeli").ToList();
            // To test insert -> update -> delete 
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rt = new ActionBookingHeliRt();
                _rt = JsonConvert.DeserializeObject<ActionBookingHeliRt>(_t.wInputJson);

                _rt.pBookingHeliResult.wCrtDt = DateTime.Now;
                _rt.pBookingHeliResult.wUpdDt = DateTime.Now;

                long? iBookingID = 0;
                int? iErrorCode = 0;
               
                List<ActionBookingHeliResult> _rtnList = __info.ActionBookingHeli(_rt, ActionType.INSERT,ref iBookingID, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0)
                    Assert.Fail("Insert Failed. Message = " + _rtnMsg);

                var _rtGetBookingHeli = new GetBookingHeliRt();
                _rtGetBookingHeli.pBookingRefRid = iBookingID ?? 0;
                
                // To get RowID of newly insert BookingPrivatePlane for updating and deleting 
                List<GetBookingHeliResult> _rtnListBookingHeli = __info.GetBookingHeli(_rtGetBookingHeli, ref _rtnMsg);
                if (_rtnListBookingHeli.Count == 0)
                    Assert.Fail("Booking Heli cannot be found");
                
                _rt.pBookingResult.RowID = iBookingID ?? 0;
                _rt.pBookingHeliResult.RowID = _rtnListBookingHeli[0].RowID;

                _rtnList = __info.ActionBookingHeli(_rt, ActionType.UPDATE, ref iBookingID, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0)
                    Assert.Fail("Update Failed. Message = " + _rtnMsg);
                
                _rtnList = __info.ActionBookingHeli(_rt, ActionType.DELETE, ref iBookingID, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0)                
                    Assert.Fail("Delete Failed. Message = " + _rtnMsg);
                
                // Check status after deleting 
                _rtnListBookingHeli = __info.GetBookingHeli(_rtGetBookingHeli, ref _rtnMsg);
                if (_rtnListBookingHeli[0].wStatus != 'T')
                    Assert.Fail("Delete Failed. Status cannnot be changed to T.");


            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionBookingHeliResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "ActionBookingHeli", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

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

        [Test()]
        public void SetAllotmentTicketTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetAllotmentTicket").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope())
                {
                    List<SetAllotmentTicketResult> _rtnList = __info.SetAllotmentTicket(JsonConvert.DeserializeObject<SetAllotmentTicketRt>(_t.wInputJson), ActionType.INSERT, ref _errCode, ref _rtnMsg);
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
        public void GetBookingTest()
        {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBooking").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingResult> _rtnList = __info.GetBooking(JsonConvert.DeserializeObject<GetBookingRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));

                if (_rtnList.Count == 0)
                    Assert.Fail("There is no result output from Stored Procedure [spq].[GetBooking] by testing input..");


                //Check if key field is NULL. wBookingType wRefNo wPayMethod wDebitAgentCode wDetail  wBookingStatus wExpCategory  wTotalCost
                if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingType == null || _rtnList[0].wRefNo == null || _rtnList[0].wApprovalAgentCodeIn == null || _rtnList[0].wReqAgentCodeIn == null || _rtnList[0].wDebitAgentCodeIn == null)
                    Assert.Fail("There are some key field(s) in the output result from Stored Procedure [spq].[GetBooking].");

            }
            /*
            * Commented by Robbie
            * As there are extended field in GetBookingResult and not query from stored procedure [spq].[GetBooking], the following function always find not matched.

          List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingResult)),
                          RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBooking", "CRM"), new List<string>());

          if (_mismatchColList.Count() > 0)
              Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
              */

            if (_tcl.Count == 0)
                Assert.Fail("No test case");
            else
                Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

        }
        [Test()]
        public void ActionBookingFerryTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingFerry").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rt = new ActionBookingFerryRt();
                _rt = JsonConvert.DeserializeObject<ActionBookingFerryRt>(_t.wInputJson);
                
                long? iBookingRowID = 0;
                int? iErrorCode = 0;

                List<ActionBookingFerryResult> _rtnList = __info.ActionBookingFerry(_rt, ActionType.INSERT, ref iBookingRowID, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0)
                {
                    Assert.Fail("Insert Failed. Message = " + _rtnMsg);
                }
                _rt.pBookingFerryResult.wBookingRid = iBookingRowID ?? 0;
                _rt.pTicketCollectionResult.wBookingRid = iBookingRowID ?? 0;

                // To get RowID from eBookingFerry
                var _rtGetBookingFerryByBookingRid = new GetBookingFerryByBookingRidRt();
                _rtGetBookingFerryByBookingRid.pBookingRid = iBookingRowID ?? 0;
             
                List<GetBookingFerryByBookingRidResult> _rtnListBookingFerryByBookingRid = __info.GetBookingFerryByBookingRid(_rtGetBookingFerryByBookingRid, ref _rtnMsg);
                if (_rtnListBookingFerryByBookingRid.Count == 0)
                {
                    Assert.Fail("Newly inserted Booking Ferry entry cannot be found");
                }
                _rt.pBookingResult.RowID = iBookingRowID ?? 0;
                _rt.pBookingFerryResult.RowID = _rtnListBookingFerryByBookingRid[0].RowID;

                _rtnList = __info.ActionBookingFerry(_rt, ActionType.UPDATE, ref iBookingRowID, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0)
                {
                    Assert.Fail("Update Failed. Message = " + _rtnMsg);

                }
                _rtnList = __info.ActionBookingFerry(_rt, ActionType.DELETE, ref iBookingRowID, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0)
                {
                    Assert.Fail("Delete Failed. Message = " + _rtnMsg);

                }

            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

            //
            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionBookingFerryResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "ActionBookingFerry", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //Class is gone and no program to call sp GetMaxRecieptNoFerry
        //[Test()]
        //public void GetMaxRecieptNoFerryTest()
        //{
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
            /*
             *  Commented by Robbie
             * As there are extended field in GetBookingResult and not query from stored procedure [spq].[GetBooking], the following function always find not matched.

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GeteVoucherResult)),
                              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GeteVoucher", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
              Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
            */

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
      }

       [Test()]
       public void SeteVoucherTest()
       {
           List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SeteVoucher").ToList();

           foreach (TestCaseModel _t in _tcl)
           {
               string _rtnMsg = "";
               int? _errCode = -1;
               Stopwatch _sw = Stopwatch.StartNew();

               using (TransactionScope scope = new TransactionScope())
               {
                   List<SeteVoucherResult> _rtnList = __info.SeteVoucher(JsonConvert.DeserializeObject<SeteVoucherRt>(_t.wInputJson), ActionType.INSERT, ref _errCode, ref _rtnMsg);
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
      public void GetTicketCollectionTest() {

          List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTicketCollection").ToList();

          foreach (TestCaseModel _t in _tcl) {
              string _rtnMsg = "";
              Stopwatch _sw = Stopwatch.StartNew();
              List<GetTicketCollectionResult> _rtnList = __info.GetTicketCollection(JsonConvert.DeserializeObject<GetTicketCollectionRt>(_t.wInputJson), ref _rtnMsg);

              if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                  Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));

                if (_rtnList.Count == 0)
                    Assert.Fail("There is no result output from Stored Procedure [spq].[GetTicketCollection] by testing input..");


                //Check if key field is NULL. 
                if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 )
                    Assert.Fail("There are some key field(s) in the output result from Stored Procedure [spq].[GetTicketCollection].");


          }

          //  List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTicketCollectionResult)),
          //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTicketCollection", "CRM"), new List<string>());

          //if (_mismatchColList.Count() > 0)
          //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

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


        /// <summary>
        /// Commented by Robbie. Stored Procedure is gone
        /// </summary>
        //[Test()]
        //public void GetRouteWithAvailbleTicketsTest()
        //{

        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRouteWithAvailbleTickets").ToList();

        //    foreach (TestCaseModel _t in _tcl)
        //    {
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

               if (rtnList.Count == 0)
                   Assert.Fail("There is no result output from Stored Procedure [spq].[GetBookingHeli] by testing input..");


               //Check if key field is NULL. wBookingType wRefNo wPayMethod wDebitAgentCode wDetail  wBookingStatus wExpCategory  wTotalCost
               if (rtnList[0].wBookingStatus == null || rtnList[0].wOrderNo == null || rtnList[0].wBookingRid == 0 || rtnList[0].wOrderNo == null || rtnList[0].wTicketNo == null || rtnList[0].wBookingStatus == null )
                   Assert.Fail("There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingHeli].");
           }

            /*
             * Commented by Robbie
             * As there are extended field in GetBookingHeliRt and not query from stored procedure [spq].[GetBookingHeli], the following function always find not matched.

           List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingHeliResult)),
                           RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingHeli", "CRM"), new List<string>());

           if (_mismatchColList.Count() > 0)
               Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
               */


            if (_tcl.Count == 0)
                Assert.Fail("No test case");
            else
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


                if (_rtnList.Count == 0)
                    Assert.Fail("There is no result output from Stored Procedure [spq].[GetAirTicketRouteLst] by testing input..");


                //Check if key field is NULL. wBookingType wRefNo wPayMethod wDebitAgentCode wDetail  wBookingStatus wExpCategory  wTotalCost
                if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wBookingStatus == null || _rtnList[0].wAgentCode_Display == null || _rtnList[0].wRefNo == null)
                    Assert.Fail("There are some key field(s) in the output result from Stored Procedure [spq].[GetAirTicketRouteLst].");

            }

            /*
              * Commented by Robbie
              * As there are extended field in GetBookingRestaurantRt and not query from stored procedure [spq].[GetBookingRestaurant], the following function always find not matched.

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingRestaurantRt)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingRestaurant", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
                */

            if (_tcl.Count == 0)
                Assert.Fail("No test case");
            else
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

        [Test()]
        public void ActionBookingRestaurantTest()
        {


            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingRestaurant").ToList();
            // To test insert -> update -> delete 
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rt = new ActionBookingRestaurantRt();
                _rt = JsonConvert.DeserializeObject<ActionBookingRestaurantRt>(_t.wInputJson);

                _rt.pResult.pSetBookingRestaurantResult.wCrtDt = DateTime.Now;
                _rt.pResult.pSetBookingRestaurantResult.wUpdDt = DateTime.Now;

                long iBookingID = 0;
                long? iBookingRID = 0;
                long? iBookingResturantID = 0;
                string iRefNo = "";
                int? iErrorCode = 0;

                List<ActionBookingRestaurantResult> _rtnList = __info.ActionBookingRestaurant(_rt, ActionType.INSERT, iBookingID, ref iErrorCode, ref _rtnMsg , ref iBookingRID ,ref  iBookingResturantID ,ref  iRefNo);
                if (iErrorCode != 0)
                {
                    Assert.Fail("Insert Failed. Message = " + _rtnMsg);

                }

                var _rtGetBookingRestaurant = new GetBookingRestaurantRt();
                _rtGetBookingRestaurant.pBookingRid = iBookingRID ?? 0;

                // To get RowID of newly insert BookingPrivatePlane for updating and deleting 
                List<GetBookingRestaurantResult> _rtnListBookingRestaurant = __info.GetBookingRestaurant(_rtGetBookingRestaurant, ref _rtnMsg);
                if (_rtnListBookingRestaurant.Count == 0)
                {
                    Assert.Fail("Booking Resturant cannot be found");
                }
                _rt.pResult.pBookingResult.RowID = iBookingRID ?? 0;
                _rt.pResult.pSetBookingRestaurantResult.wBookingRid = iBookingRID ?? 0;
                _rt.pResult.pSetBookingRestaurantResult.RowID = _rtnListBookingRestaurant[0].RowID;

                _rtnList = __info.ActionBookingRestaurant(_rt, ActionType.UPDATE, iBookingID, ref iErrorCode, ref _rtnMsg,ref iBookingRID,ref iBookingResturantID,ref iRefNo);
                if (iErrorCode != 0)
                {
                    Assert.Fail("Update Failed. Message = " + _rtnMsg);

                }

                _rtnList = __info.ActionBookingRestaurant(_rt, ActionType.DELETE, iBookingID, ref iErrorCode, ref _rtnMsg,ref iBookingRID,ref iBookingResturantID , ref iRefNo);
                if (iErrorCode != 0)
                {
                    Assert.Fail("Delete Failed. Message = " + _rtnMsg);

                }

            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");


            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionBookingRestaurantResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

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


                if (_rtnList.Count == 0)
                    Assert.Fail("There is no result output from Stored Procedure [spq].[GetBookingTravelPackage] by testing input..");


                //Check if key field is NULL. wBookingType wRefNo wPayMethod wDebitAgentCode wDetail  wBookingStatus wExpCategory  wTotalCost
                if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wBookingStatus == null || _rtnList[0].wPaymentMethod == null || _rtnList[0].wCurrCode== null)
                    Assert.Fail("There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingTravelPackage].");


            }


            /*
              * Commented by Robbie
              * As there are extended field in GetBookingTravelPackageResult and not query from stored procedure [spq].[GetBookingTravelPackage], the following function always find not matched.

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingTravelPackageResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingTravelPackage", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
              */


            if (_tcl.Count == 0)
                Assert.Fail("No test case");
            else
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


                if (_rtnList.Count == 0)
                    Assert.Fail("There is no result output from Stored Procedure [spq].[GetBookingTravelPackageLst] by testing input..");


                //Check if key field is NULL. wBookingType wRefNo wPayMethod wDebitAgentCode wDetail  wBookingStatus wExpCategory  wTotalCost
                if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wBookingStatus == null || _rtnList[0].wPaymentMethod == null || _rtnList[0].wCurrCode == null)
                    Assert.Fail("There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingTravelPackageLst].");

            }


            /*  
              * Commented by Robbie
              * As there are extended field in GetBookingTravelPackageLstResult and not query from stored procedure [spq].[GetBookingTravelPackageLst], the following function always find not matched.

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingTravelPackageLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingTravelPackageLst", "CRM"), new List<string>());
            
            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
            */

            if (_tcl.Count == 0)
                Assert.Fail("No test case");
            else
                Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBookingFerryByTravelPkgRidTest()
        {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingFerryByTravelPkgRid").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingFerryByTravelPkgRidResult> _rtnList = __info.GetBookingFerryByTravelPkgRid(JsonConvert.DeserializeObject<GetBookingFerryByTravelPkgRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingFerryByTravelPkgRidResult)),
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

        //Sp does not exist and Class type does not exist 
        //[Test()]
        //public void GetAdditionalExpenseDetailsByPackageIdTest()
        //{

        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAddExpDetailsByPackageId").ToList();

        //    foreach (TestCaseModel _t in _tcl)
        //    {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetAddExpDetailsByPackageIdResult> _rtnList = __info.GetAddExpDetailsByPackageId(JsonConvert.DeserializeObject<GetAddExpDetailsByPackageIdRt>(_t.wInputJson), ref _rtnMsg);

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAddExpDetailsByPackageIdResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAddExpDetailsByPackageId", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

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

        [Test()]
        public void ActionBookingTravelPackageTest()
        {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingTravelPackage").ToList();
            // To test insert -> update -> delete 
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rt = new ActionBookingTravelPackageRt();
                _rt = JsonConvert.DeserializeObject<ActionBookingTravelPackageRt>(_t.wInputJson);

                long? iBookingRID = 0;
                long? iTravelPackageRowID = 0;
                int? iErrorCode = 0;

                List<ActionBookingTravelPackageResult> _rtnList = __info.ActionBookingTravelPackage(_rt, ActionType.INSERT, ref iBookingRID, ref iTravelPackageRowID, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0)
                    Assert.Fail("Insert Failed. Message = " + _rtnMsg);

                _rt.pBookingTravelPackageResult.wBookingRid = iBookingRID ?? 0;

                // To get RowID from eBookingTravelPackage for updating and deleting 
                var _rtGetBookingTravelPackage = new GetBookingTravelPackageRt();
                _rtGetBookingTravelPackage.pwBookingId = iBookingRID ?? 0;

                List<GetBookingTravelPackageResult> _rtnListBookingTravelPackage = __info.GetBookingTravelPackage(_rtGetBookingTravelPackage, ref _rtnMsg);
                if (_rtnListBookingTravelPackage.Count == 0)
                    Assert.Fail("Booking Travel Package cannot be found");

                _rt.pBookingResult.RowID = iBookingRID ?? 0;
                _rt.pBookingTravelPackageResult.RowID = _rtnListBookingTravelPackage[0].RowID;
                _rt.pBookingTravelPackageResult.wRemark = "After UnitTest update";

                _rtnList = __info.ActionBookingTravelPackage(_rt, ActionType.UPDATE, ref iBookingRID, ref iTravelPackageRowID, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0)
                    Assert.Fail("Update Failed. Message = " + _rtnMsg);


                _rtnList = __info.ActionBookingTravelPackage(_rt, ActionType.DELETE, ref iBookingRID, ref iTravelPackageRowID, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0)
                    Assert.Fail("Delete Failed. Message = " + _rtnMsg);

            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionBookingTravelPackageResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void ActionBookingAdditionalExpensesTest()
        {
            

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingAdditionalExpenses").ToList();
            // To test insert -> update -> delete 
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rt = new ActionBookingAdditionalExpensesRt();
                _rt = JsonConvert.DeserializeObject<ActionBookingAdditionalExpensesRt>(_t.wInputJson);
                
                long? iBookingRowID = 0;
                int? iErrorCode = 0;

                List<ActionBookingAdditionalExpensesResult> _rtnList = __info.ActionBookingAdditionalExpenses(_rt, ActionType.INSERT, ref iBookingRowID, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0)
                    Assert.Fail("Insert Failed. Message = " + _rtnMsg);
                                
                _rt.pAdditionalExpenseResult.wBookingRid = iBookingRowID ?? 0;

                // To get RowID from eAdditionalExpense for updating and deleting 
                var _rtAdditionalExpenseByBooking = new GetAdditionalExpenseByBookingRidRt();
                _rtAdditionalExpenseByBooking.pBookingRid = iBookingRowID ?? 0;

                List<GetAdditionalExpenseByBookingRidResult> _rtnListAdditionalExpense = __info.GetAdditionalExpenseByBookingRid(_rtAdditionalExpenseByBooking, ref _rtnMsg);
                if (_rtnListAdditionalExpense.Count == 0)
                    Assert.Fail("Additional Expense cannot be found");
                
                _rt.pBookingResult.RowID = iBookingRowID ?? 0;
                _rt.pAdditionalExpenseResult.RowID = _rtnListAdditionalExpense[0].RowID;
                _rt.pAdditionalExpenseResult.wRemark = "After UnitTest update";

                _rtnList = __info.ActionBookingAdditionalExpenses(_rt, ActionType.UPDATE, ref iBookingRowID, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0)
                    Assert.Fail("Update Failed. Message = " + _rtnMsg);

                
                _rtnList = __info.ActionBookingAdditionalExpenses(_rt, ActionType.DELETE, ref iBookingRowID, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0)
                    Assert.Fail("Delete Failed. Message = " + _rtnMsg);

            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
    
        }

        [Test()]
        public void ActionBookingTourTest()
        {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingTour").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rt = new ActionBookingTourRt();
                _rt = JsonConvert.DeserializeObject<ActionBookingTourRt>(_t.wInputJson);

                long iBookingID = 0;
                long? iBookingRID = 0;
                long? iBookingTourID = 0;
                int? iErrorCode = 0;

                List<ActionBookingTourResult> _rtnList = __info.ActionBookingTour(_rt, ActionType.INSERT, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingTourID);
                if (iErrorCode != 0)
                {
                    Assert.Fail("Insert Failed. Message = " + _rtnMsg);
                }
                _rt.pBookingTourResult.wBookingRid = iBookingRID ?? 0;
                _rt.pBookingResult.RowID = iBookingRID ?? 0;
                

                 // To get RowID from eBookingFerry
                 var _rtGetBookingTour = new GetBookingTourGuideRt();
                _rtGetBookingTour.pBookingRid = iBookingRID ?? 0;



                List<GetBookingTourGuideResult> _rtnListBookingTour = __info.GetBookingTour(_rtGetBookingTour, ref _rtnMsg);
                if (_rtnListBookingTour.Count == 0)
                {
                    Assert.Fail("Newly inserted Booking Visa entry cannot be found");
                }

                _rt.pBookingTourResult.RowID = _rtnListBookingTour[0].RowID;
                _rt.pBookingTourResult.wRemark = "After Unit Test update";
                
                _rtnList = __info.ActionBookingTour(_rt, ActionType.UPDATE, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingTourID);
                if (iErrorCode != 0)
                {
                    Assert.Fail("Update Failed. Message = " + _rtnMsg);

                }
                _rtnList = __info.ActionBookingTour(_rt, ActionType.DELETE, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingTourID);
                if (iErrorCode != 0)
                {
                    Assert.Fail("Delete Failed. Message = " + _rtnMsg);

                }

            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");



            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionBookingTourResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "ActionBookingTour", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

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
                
                if (_rtnList.Count == 0)
                    Assert.Fail("There is no result output from Stored Procedure [spq].[GetBookingTourGuide] by testing input..");


                //Check if key field is NULL. wBookingType wRefNo wPayMethod wDebitAgentCode wDetail  wBookingStatus wExpCategory  wTotalCost
                if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wBookingStatus == null || _rtnList[0].wPaymentMethod == null || _rtnList[0].wOrderNo == null || _rtnList[0].wBookingStatus == null)
                    Assert.Fail("There are some key field(s) in the output result from Stored Procedure [spq].[GetBooking].");


            }


            /*
               * Commented by Robbie
               * As there are extended field in GetBookingTourGuideResult and not query from stored procedure [spq].[GetBookingTourGuide], the following function always find not matched.

           List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingTourGuideResult)),
                           RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingTourGuide", "CRM"), new List<string>());

           if (_mismatchColList.Count() > 0)
               Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
               */



            if (_tcl.Count == 0)
                Assert.Fail("No test case");
            else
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

                if (_rtnList.Count == 0)
                    Assert.Fail("There is no result output from Stored Procedure [spq].[GetBookingVisa] by testing input..");


                //Check if key field is NULL. wBookingType wRefNo wPayMethod wDebitAgentCode wDetail  wBookingStatus wExpCategory  wTotalCost
                if (_rtnList[0].wBookingRid == 0 || _rtnList[0].RowId == 0 || _rtnList[0].wBookingStatus == null || _rtnList[0].wPaymentMethod == null || _rtnList[0].wOrderNo == null || _rtnList[0].wBookingStatus == null)
                    Assert.Fail("There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingVisa].");

            }
            /*
             *   Commented by Robbie
             * As there are extended field in GetBookingVisaResult and not query from stored procedure [spq].[GetBookingVisa], the following function always find not matched.

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingVisaResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingVisa", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
            */

            if (_tcl.Count == 0)
                Assert.Fail("No test case");
            else
                Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
       }

        [Test()]
        public void GetBookingVisaLstTest()
        {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingVisaLst").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingVisaLstResult> _rtnList = __info.GetBookingVisaLst(JsonConvert.DeserializeObject<GetBookingVisaLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingVisaLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingVisaLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void ActionBookingVisaTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingVisa").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rt = new ActionBookingVisaRt();
                _rt = JsonConvert.DeserializeObject<ActionBookingVisaRt>(_t.wInputJson);

                long iBookingID = 0;
                long? iBookingRID = 0;
                long? iVisaInfoRID = 0;
                int? iErrorCode = 0;

                List<ActionBookingVisaResult> _rtnList = __info.ActionBookingVisa(_rt, ActionType.INSERT,  iBookingID, ref iErrorCode, ref _rtnMsg ,ref iBookingRID ,ref iVisaInfoRID) ;
                if (iErrorCode != 0)
                {
                    Assert.Fail("Insert Failed. Message = " + _rtnMsg);
                }
                _rt.pBookingVisaResult.wBookingRid = iBookingRID ?? 0;
                _rt.pVisaCollectionResult.wBookingRid = iBookingRID ?? 0;
                _rt.pVisaCollectionResult.RowID = iVisaInfoRID ?? 0;

                // To get RowID from eBookingFerry
                var _rtGetBookingVisa = new GetBookingVisaRt();
                _rtGetBookingVisa.pBookingRid = iBookingRID ?? 0;

       

                List<GetBookingVisaResult> _rtnListBookingVisa = __info.GetBookingVisa(_rtGetBookingVisa, ref _rtnMsg);
                if (_rtnListBookingVisa.Count == 0)
                {
                    Assert.Fail("Newly inserted Booking Visa entry cannot be found");
                }
                
                _rt.pBookingResult.RowID = iBookingRID ?? 0;
                _rt.pBookingVisaResult.RowId = _rtnListBookingVisa[0].RowId;


                var _rtGetVisaCollection = new GetVisaCollectionRt();

                List<GetVisaCollectionResult> _rtnListVisaCollection = __info.GetVisaCollection(_rtGetVisaCollection, ref _rtnMsg);
                if (_rtnListBookingVisa.Count == 0)
                {
                    Assert.Fail("Newly inserted Visa Collection entry cannot be found");
                }
                _rt.pVisaCollectionResult.RowID = _rtnListBookingVisa[0].RowId;
                _rt.pBookingVisaResult.wRemark = "After Unit test update";
                _rtnList = __info.ActionBookingVisa(_rt, ActionType.UPDATE, iBookingID, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iVisaInfoRID);
                if (iErrorCode != 0)
                {
                    Assert.Fail("Update Failed. Message = " + _rtnMsg);

                }
                _rtnList = __info.ActionBookingVisa(_rt, ActionType.DELETE, iBookingID, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iVisaInfoRID);
                if (iErrorCode != 0)
                {
                    Assert.Fail("Delete Failed. Message = " + _rtnMsg);

                }

            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");


            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionBookingVisaResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
       public void GetVisaCollectionTest() {


           List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVisaCollection").ToList();

           foreach (TestCaseModel _t in _tcl) {
               string _rtnMsg = "";
               Stopwatch _sw = Stopwatch.StartNew();
               List<GetVisaCollectionResult> _rtnList = __info.GetVisaCollection(JsonConvert.DeserializeObject<GetVisaCollectionRt>(_t.wInputJson), ref _rtnMsg);

               if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                   Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));

               if (_rtnList.Count == 0)
                   Assert.Fail("There is no result output from Stored Procedure [spq].[GetBookingVisa] by testing input..");


               //Check if key field is NULL. 
               if (_rtnList[0].wBookingRid == 0 || _rtnList[0].RowID == 0 )
                   Assert.Fail("There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingVisa].");

            }
            /*
            *   Commented by Robbie
            * As there are extended field in GetVisaCollectionResult and not query from stored procedure [spq].[GetBookingVisa], the following function always find not matched.

          List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetVisaCollectionResult)),
                          RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetVisaCollection", "CRM"), new List<string>());

           if (_mismatchColList.Count() > 0)
               Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
           */


            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
       }

        [Test()]
        public void SetVisaCollectionTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetVisaCollection").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope())
                {
                    var list = JsonConvert.DeserializeObject<SetVisaCollectionRt>(_t.wInputJson);

                    List<SetVisaCollectionResult> _rtnList = __info.SetVisaCollection(list, ActionType.INSERT, ref _errCode, ref _rtnMsg, list?.pLst?.FirstOrDefault().wBookingRid);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            // As Stored Procuedure SetVisaCollection used temp table, the following function is not work.
            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetVisaCollectionResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetVisaCollection", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }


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
        public void GetBookingPrivatePlaneLstTest()
        {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingPrivatePlaneLst").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingPrivatePlaneLstResult> _rtnList = __info.GetBookingPrivatePlaneLst(JsonConvert.DeserializeObject<GetBookingPrivatePlaneLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));

                if (_rtnList.Count == 0)
                    Assert.Fail("There is no result output from Stored Procedure [spq].[GetBookingPrivatePlaneLst] by testing input..");


                //Check if key field is NULL.
                if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingStatus == null || _rtnList[0].wBookingType == null || _rtnList[0].wCurrCode == null || _rtnList[0].wBookingType == null || _rtnList[0].wAgentCodeIn == null)
                    Assert.Fail("There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingPrivatePlaneLst].");


            }

            //Commented by Robbie
            //As there are extended field in GetBookingPrivatePlaneLstResult and not query from stored procedure [spq].[GetBookingPrivatePlaneLst], the following function always find not matched.

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingPrivatePlaneLstResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingPrivatePlaneLst", "CRM"), new List<string> { "wDepartureAirportAndCity", "wArrivalAirportAndCity" });

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void ActionBookingPrivatePlaneTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingPrivatePlane").ToList();
            // To test insert -> update -> delete 
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rt = new ActionBookingPrivatePlaneRt();
                _rt = JsonConvert.DeserializeObject<ActionBookingPrivatePlaneRt>(_t.wInputJson);

                long iBookingID = 0;
                int? iErrorCode = 0;
                long? iBookingRID = 0;
                long? iBookingPrivatePlaneRID = 0;
                List<ActionBookingPrivatePlaneResult> _rtnList = __info.ActionBookingPrivatePlane(_rt, ActionType.INSERT,  iBookingID, ref iErrorCode, ref _rtnMsg , ref iBookingRID ,ref iBookingPrivatePlaneRID);
                if (iErrorCode != 0)
                    Assert.Fail("Insert Failed. Message = " + _rtnMsg);
                
                var _rtGetBookingPrivatePlane = new GetBookingPrivatePlaneRt();
                _rtGetBookingPrivatePlane.pBookingRid = iBookingRID ?? 0;
                _rtGetBookingPrivatePlane.pBookingPrivatePlaneRid = iBookingPrivatePlaneRID ?? 0;

                // To get RowID of newly insert BookingPrivatePlane for updating and deleting 
                List<GetBookingPrivatePlaneResult> _rtnListBookingPrivatePlane = __info.GetBookingPrivatePlane(_rtGetBookingPrivatePlane, ref _rtnMsg);
                if (_rtnListBookingPrivatePlane.Count == 0)
                   Assert.Fail("Booking Private Plane cannot be found");
                
                _rt.pBookingPrivatePlaneResult.RowID = _rtnListBookingPrivatePlane[0].RowID;

                _rt.pBookingResult.RowID = iBookingRID ?? 0;
                _rt.pSetPrivatePlaneRouteDtlResult[0].wBookingPrivatePlaneRid = iBookingPrivatePlaneRID ?? 0;
                
                _rtnList = __info.ActionBookingPrivatePlane(_rt, ActionType.UPDATE, iBookingID, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingPrivatePlaneRID);
                if (iErrorCode != 0)
                     Assert.Fail("Update Failed. Message = " + _rtnMsg);

                

                _rtnList = __info.ActionBookingPrivatePlane(_rt, ActionType.DELETE, iBookingID, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingPrivatePlaneRID);
                if (iErrorCode != 0)
                     Assert.Fail("Delete Failed. Message = " + _rtnMsg);

                _rtnListBookingPrivatePlane = __info.GetBookingPrivatePlane(_rtGetBookingPrivatePlane, ref _rtnMsg);
                if (_rtnListBookingPrivatePlane[0].wStatus != 'T')
                    Assert.Fail("Delete Failed. Status cannnot be changed to T.");


            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
       public void GetPrivatePlaneRouteDtlLstTest() {
           List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPrivatePlaneRouteDtlLst").ToList();

           foreach (TestCaseModel _t in _tcl) {
               string _rtnMsg = "";
               Stopwatch _sw = Stopwatch.StartNew();
               List<GetPrivatePlaneRouteDtlLstResult> _rtnList = __info.GetPrivatePlaneRouteDtlLst(JsonConvert.DeserializeObject<GetPrivatePlaneRouteDtlLstRt>(_t.wInputJson), ref _rtnMsg);

               if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                   Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));

                if (_rtnList.Count == 0)
                    Assert.Fail("There is no result output from Stored Procedure [spq].[GetPrivatePlaneRouteDtlLst] by testing input..");


                //Check if key field is NULL. wBookingType wRefNo wPayMethod wDebitAgentCode wDetail  wBookingStatus wExpCategory  wTotalCost
                if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingPrivatePlaneRid == 0 )
                    Assert.Fail("There are some key field(s) in the output result from Stored Procedure [spq].[GetPrivatePlaneRouteDtlLst].");

            }
            /*
             * Commented by Robbie
             * As there are extended field in GetPrivatePlaneRouteDtlLstResult and not query from stored procedure [spq].[GetPrivatePlaneRouteDtlLst], the following function always find not matched.

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPrivatePlaneRouteDtlLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPrivatePlaneRouteDtlLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
                */

            if (_tcl.Count == 0)
                Assert.Fail("No test case");
            else
                Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetBookingPrivatePlaneTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetBookingPrivatePlane").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope())
                {
                    List<GetBookingPrivatePlaneResult> _rtnList = __info.SetBookingPrivatePlane(JsonConvert.DeserializeObject<GetBookingPrivatePlaneRt>(_t.wInputJson), ActionType.INSERT, ref _errCode, ref _rtnMsg);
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

        [Test()]
        public void ActionHotelBookingRequestTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionHotelBookingRequest").ToList();
            // To test insert -> update -> delete 
            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rt = new ActionHotelBookingRequestRt();
                _rt = JsonConvert.DeserializeObject<ActionHotelBookingRequestRt>(_t.wInputJson);

                _rt.pResult.pSetHotelBookingRequestResult.wCrtDt = DateTime.Now;
                _rt.pResult.pSetHotelBookingRequestResult.wUpdDt = DateTime.Now;
                _rt.pResult.pSetHotelBookingRequestResult.wRemark = "Unit Test";
                int? iErrorCode = 0;

                List<ActionHotelBookingRequestResult> _rtnList = __info.ActionHotelBookingRequest(_rt, ActionType.INSERT, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0)
                    Assert.Fail("Insert Failed. Message = " + _rtnMsg);
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            
            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionHotelBookingRequestResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "ActionHotelBookingRequest", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void ActionRoomBookingDetailsTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionRoomBookingDetail").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rt = new ActionRoomBookingDetailsRt();
                _rt = JsonConvert.DeserializeObject<ActionRoomBookingDetailsRt>(_t.wInputJson);

                long? pBookingRoomID = 0;
                long? pBookingRID = 0;
                int? seqNo = 0;
                int? iErrorCode = 0;

                List<ActionRoomBookingDetailsResult> _rtnList = __info.ActionRoomBookingDetails(_rt , 0, ActionType.INSERT, ref iErrorCode, ref _rtnMsg, ref pBookingRoomID, ref pBookingRID , ref seqNo);
                if (iErrorCode != 0)
                {
                    Assert.Fail("Insert Failed. Message = " + _rtnMsg);
                }

                //"pSetRoomBookingDetailsResult" get RowID
                //"pBookingResult"
                //"pSetHotelCheckInResult"
                _rt.pBookingResult.RowID = pBookingRID ?? 0;
                _rt.pSetRoomBookingDetailsResult.RowID = pBookingRoomID ?? 0;
                _rt.pSetRoomBookingDetailsResult.wBookingRid = pBookingRID ?? 0;
               

                // To get RowID from eBookingFerry
                var _rtGetHotelCheckIn = new GetHotelDailyCheckInRecordByRoombookingIdRt();
                // _rtGetHotelCheckIn. = iBookingRID ?? 0;
                _rtGetHotelCheckIn.pBookingRoomRId = pBookingRoomID ?? 0;


                List<GetHotelDailyCheckInRecordByRoombookingIdResult> _rtnListHotelCheckIn = __info.GetHotelDailyCheckInRecordByRoombookingId(_rtGetHotelCheckIn, ref _rtnMsg);

                for (int i = 0; i < _rt.pSetHotelCheckInResult.Count; i++)
                {

                    _rt.pSetHotelCheckInResult[i].wRoomBookingRid = pBookingRoomID ?? 0;

                    for (int j = 0; j < _rtnListHotelCheckIn.Count;j++)
                        if ( _rt.pSetHotelCheckInResult[i].wBookingDate == _rtnListHotelCheckIn[i].wBookingDate)
                             _rt.pSetHotelCheckInResult[i].RowID = _rtnListHotelCheckIn[i].RowID;


                }
            

                _rt.pSetRoomBookingDetailsResult.wRemark = "After Unit test update";
                _rtnList = __info.ActionRoomBookingDetails(_rt, pBookingRoomID ?? 0, ActionType.UPDATE, ref iErrorCode, ref _rtnMsg, ref pBookingRoomID, ref pBookingRID, ref seqNo);
                
                if (iErrorCode != 0)
                {
                    Assert.Fail("Update Failed. Message = " + _rtnMsg);

                }
 

            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionRoomBookingDetailsResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "ActionRoomBookingDetails", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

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
        //public void ActionBookingHotelTest()
        //{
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

                if (_rtnList.Count == 0)
                    Assert.Fail("There is no result output from Stored Procedure [spq].[GetBookingHotel] by testing input..");

                if (_rtnList.Count > 1)
                    Assert.Fail("There should be only 1 entry output from Stored Procedure [spq].[GetBookingHotel] by testing input..");

                //Check if key field is NULL. wBookingType wRefNo wPayMethod wDebitAgentCode wDetail  wBookingStatus wExpCategory  wTotalCost
                if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                    Assert.Fail("There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingHotel].");

            }

            /*
             * Commented by Robbie
             * As there are extended field in GetBookingHotelResult and not query from stored procedure [spq].[GetBookingHotel], the following function always find not matched.

           List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingHotelResult)),
                           RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingHotel", "CRM"), new List<string>());

           if (_mismatchColList.Count() > 0)
               Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
               */

            if (_tcl.Count == 0)
                Assert.Fail("No test case");
            else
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

        [Test()]
        public void ActionHotelChangeCheckInTest()
        {

            var rt = new ActionHotelChangeCheckInRt();
          
            //__info.ActionHotelChangeCheckIn() 

            //__info.ActionHotelChangeCheckIn
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionHotelChangeCheckInResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "ActionHotelChangeCheckIn", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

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

               if (_rtnList.Count == 0)
                   Assert.Fail("There is no result output from Stored Procedure [spq].[GetRptBookingHeli] by testing input.");

               //Check if key field is NULL. wBookingType wRefNo wPayMethod wDebitAgentCode wDetail  wBookingStatus wExpCategory  wTotalCost
               if (_rtnList[0].wFlightNo == null || _rtnList[0].wOrderNo == null || _rtnList[0].wAirline == null || _rtnList[0].wDepartureAirportRid == null || _rtnList[0].wArrivalAirportRid == null )
                   Assert.Fail("There are some key field(s) in the output result from Stored Procedure [spq].[GetAirticketDetailsByOrderNo] .");

           }
            /*
             * Commented by Robbie
             * As there are extended field in GetAirticketDetailsByOrderNoResult and not query from stored procedure [spq].[GetAirticketDetailsByOrderNo], the following function always find not matched.
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAirticketDetailsByOrderNoResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAirticketDetailsByOrderNo", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
             */

            if (_tcl.Count == 0)
                Assert.Fail("No test case");
            else
                Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [NUnit.Framework.TearDown]
        public void AfterTest()
        {
            string sOutputResult = "Class Name = " + TestContext.CurrentContext.Test.ClassName + Environment.NewLine;
            sOutputResult += "Test Name = " + TestContext.CurrentContext.Test.MethodName + Environment.NewLine;
            sOutputResult += "Test Message = " + TestContext.CurrentContext.Result.Message + Environment.NewLine;
            sOutputResult += "Pass Count = " + TestContext.CurrentContext.Result.PassCount.ToString() + Environment.NewLine;
            sOutputResult += "Feil Count = " + TestContext.CurrentContext.Result.FailCount.ToString() + Environment.NewLine;

            System.IO.File.AppendAllText("D:\\testlog\\UnitTestTearDownTesting\\Result_" + TestContext.CurrentContext.Test.Name + ".txt", sOutputResult);
       
        }

        [NUnit.Framework.OneTimeTearDown]
        public void AfterAllTest()
        {
            string sOutputResult = "Class Name = " + TestContext.CurrentContext.Test.ClassName + Environment.NewLine;
            sOutputResult += "Test Name = " + TestContext.CurrentContext.Test.MethodName + Environment.NewLine;
            sOutputResult += "Test Message = " + TestContext.CurrentContext.Result.Message + Environment.NewLine;
            sOutputResult += "Pass Count = " + TestContext.CurrentContext.Result.PassCount.ToString() + Environment.NewLine;
            sOutputResult += "Feil Count = " + TestContext.CurrentContext.Result.FailCount.ToString() + Environment.NewLine;

            System.IO.File.AppendAllText("D:\\testlog\\UnitTestTearDownTesting\\AfterAllBookingTest.txt", sOutputResult);

        }


    }

}