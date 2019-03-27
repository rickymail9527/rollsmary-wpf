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
        // Store test result and save to DB after all tests finished
        private List<TestResultDtlModel> __testresultlist = null;
        // Store test start time
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;

        #region unit test base
        [OneTimeSetUp]
        public void Setup() {
            RollsMary.UnitTest.Data.Repository.InitRepository("CRM");

            if (__testCaseList == null)
                __testCaseList = RollsMary.UnitTest.Data.Repository.GetUnitTestQueryList("", "Booking", "CRM");

            if (__info == null)
                __info = new BookingInfo();

            if (__testresultlist == null)
                __testresultlist = new List<TestResultDtlModel>();
            if (__sGUIDForTestBatchNo == null)
                __sGUIDForTestBatchNo = Guid.NewGuid().ToString();

            if (RollsMary.UnitTest.Global.Func.TestProcessID == "") {
                RollsMary.UnitTest.Global.Func.TestProcessID = Guid.NewGuid().ToString();
                __testProcessID = RollsMary.UnitTest.Global.Func.TestProcessID;
            } else {
                __testProcessID = RollsMary.UnitTest.Global.Func.TestProcessID;
            }

            __dtTestStartTime = DateTime.Now;
        }

        /// <summary>
        /// This function will run after a test is finished. One test one call.
        /// </summary>
        [NUnit.Framework.TearDown]
        public void AfterEachTest() {
            // Some tests may not have test case. Insert to  __testresultlist if no test case           
            if (TestContext.CurrentContext.Result.Message == "Passed: 0Test(s)")
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, DateTime.Now, DateTime.Now, 0, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, 1, "", "", "Fail",
                       "No test case"));

        }

        /// <summary>
        /// This function will run after all selected test in this class is finished.
        /// </summary>
        [NUnit.Framework.OneTimeTearDown]
        public void AfterAllTest() {
            //Save result to DB.
            Func.SaveTestResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount, System.Configuration.ConfigurationManager.ConnectionStrings["CRM.Data.Properties.Settings.RollsMaryRptConnectionString"].ConnectionString, __testProcessID);
        }
        #endregion

        [Test]
        public void GetBookingTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBooking").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingResult> _rtnList = __info.GetBooking(JsonConvert.DeserializeObject<GetBookingRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBooking] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }



                //Check if key field is NULL. 
                if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingType == null || _rtnList[0].wRefNo == null || _rtnList[0].wApprovalAgentCodeIn == null || _rtnList[0].wReqAgentCodeIn == null || _rtnList[0].wDebitAgentCodeIn == null) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBooking] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }
            /*
            * Commented by Robbie
            * As there are extended field in GetBookingResult and not query from stored procedure [spq].[GetBooking], the following function always find not matched.

          List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingResult)),
                          RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBooking", "CRM"), new List<string>());

          if (_mismatchColList.Count() > 0)
              Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
              */

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

        }

        [Test]
        public void GetVoucherByBookingRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVoucherByBookingRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetVoucherByBookingRidResult> _rtnList = __info.GetVoucherByBookingRid(JsonConvert.DeserializeObject<GetVoucherByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetVoucherByBookingRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                //if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wVoucherRid == 0 || _rtnList[0].wCurrCode == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetVoucherByBookingRid] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName,iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }
            /*
             *  Commented by Robbie
             * As there are extended field in GetBookingResult and not query from stored procedure [spq].[GetVoucherByBookingRid], the following function always find not matched.

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetVoucherByBookingRidResult)),
                              RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetVoucherByBookingRid", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
              Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
            */

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetTicketCollectionByBookingRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTicketCollectionByBookingRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTicketCollectionByBookingRidResult> _rtnList = __info.GetTicketCollectionByBookingRid(JsonConvert.DeserializeObject<GetTicketCollectionByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetTicketCollectionByBookingRid] by testing input.";
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                        TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL. 
                if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetTicketCollectionByBookingRid].";
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                        TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //  List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTicketCollectionResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTicketCollectionByBookingRid", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //新加的test 需要往CRM.util.mUnitTest表添加相應的記錄測試
        [Test]
        public void GetTicketCollectionPointTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTicketCollectionPoint").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTicketCollectionPoint_BookingResult> _rtnList = __info.GetTicketCollectionPoint(JsonConvert.DeserializeObject<GetTicketCollectionPointRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetTicketCollectionPoint] by testing input.";
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                        TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL. 
                if (_rtnList[0].RowID == 0) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetTicketCollectionPoint].";
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                        TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //新加的test 需要往CRM.util.mUnitTest表添加相應的記錄測試
        [Test]
        public void GetRouteTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoute").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRoute_BookingResult> _rtnList = __info.GetRoute(JsonConvert.DeserializeObject<GetRouteRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetRoute] by testing input.";
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                        TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL. 
                if (_rtnList[0].RowID == 0) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetRoute].";
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                        TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetAgentAuthList_ByAgentCodeInForPassengerTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentAuthList_ByAgentCodeInForPassenger").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentAuthList_ByAgentCodeInForPassenger_BookingResult> _rtnList = __info.GetAgentAuthList_ByAgentCodeInForPassenger(JsonConvert.DeserializeObject<GetAgentAuthList_ByAgentCodeInForPassengerRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetAgentAuthList_ByAgentCodeInForPassenger] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetAgentAuthList_ByAgentCodeInForPassenger] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAgentAuthList_ByAgentCodeInForPassenger_BookingResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAgentAuthList_ByAgentCodeInForPassenger", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetMUsr_ByIdTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMUsr_ById").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMUsr_ById_BookingResult> _rtnList = __info.GetMUsr_ById(JsonConvert.DeserializeObject<GetMUsr_ByIdRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetMUsr_ById] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetMUsr_ById] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetMUsr_ById_BookingResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetMUsr_ById", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        #region 其他消費
        [Test]
        public void ActionBookingAdditionalExpensesTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingAdditionalExpenses").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            // To test insert -> update -> delete 
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rt = new ActionBookingAdditionalExpensesRt();
                _rt = JsonConvert.DeserializeObject<ActionBookingAdditionalExpensesRt>(_t.wInputJson);

                long? iBookingRowID = 0;
                int? iErrorCode = 0;

                List<ActionBookingAdditionalExpensesResult> _rtnList = __info.ActionBookingAdditionalExpenses(_rt, ActionType.INSERT, ref iBookingRowID, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0) {
                    sMessage = "Insert Failed. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                _rt.pAdditionalExpenseResult.wBookingRid = iBookingRowID ?? 0;

                // To get RowID from eAdditionalExpense for updating and deleting 
                var _rtAdditionalExpenseByBooking = new GetAdditionalExpenseByBookingRefRidRt();
                _rtAdditionalExpenseByBooking.pBookingRefRid = iBookingRowID ?? 0;

                List<GetAdditionalExpenseByBookingRefRidResult> _rtnListAdditionalExpense = __info.GetAdditionalExpenseByBookingRefRid(_rtAdditionalExpenseByBooking, ref _rtnMsg);
                if (_rtnListAdditionalExpense.Count == 0) {

                    sMessage = "Additional Expense cannot be found";
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                _rt.pBookingResult.RowID = iBookingRowID ?? 0;
                _rt.pAdditionalExpenseResult.RowID = _rtnListAdditionalExpense[0].RowID;
                _rt.pAdditionalExpenseResult.wRemark = "After UnitTest update";

                _rtnList = __info.ActionBookingAdditionalExpenses(_rt, ActionType.UPDATE, ref iBookingRowID, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0) {

                    sMessage = "Update Failed. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                _rtnList = __info.ActionBookingAdditionalExpenses(_rt, ActionType.DELETE, ref iBookingRowID, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0) {

                    sMessage = "Delete Failed. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

        }

        //新加的test 需要往CRM.util.mUnitTest表添加相應的記錄測試
        [Test]
        public void GetAdditionalExpenseByBookingRefRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAdditionalExpenseByBookingRefRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                string sMessage = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAdditionalExpenseByBookingRefRidResult> _rtnList = __info.GetAdditionalExpenseByBookingRefRid(JsonConvert.DeserializeObject<GetAdditionalExpenseByBookingRefRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetAdditionalExpenseByBookingRefRid] by testing input.";
                    Assert.Fail(sMessage);
                }
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAdditionalExpenseByBookingRefRidResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAdditionalExpenseByBookingRefRid", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //新加的test 需要往CRM.util.mUnitTest表添加相應的記錄測試
        [Test]
        public void GetAdditionalExpenseByBookingRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAdditionalExpenseByBookingRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAdditionalExpenseByBookingRidResult> _rtnList = __info.GetAdditionalExpenseByBookingRid(JsonConvert.DeserializeObject<GetAdditionalExpenseByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetAdditionalExpenseByBookingRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetAdditionalExpenseByBookingRid] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAdditionalExpenseByBookingRidResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAdditionalExpenseByBookingRid", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //新加的test 需要往CRM.util.mUnitTest表添加相應的記錄測試
        [Test]
        public void GetAdditionalExpenseByTravelPkgRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAdditionalExpenseByTravelPkgRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAdditionalExpenseByTravelPkgRidResult> _rtnList = __info.GetAdditionalExpenseByTravelPkgRid(JsonConvert.DeserializeObject<GetAdditionalExpenseByTravelPkgRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAdditionalExpenseByTravelPkgRidResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAdditionalExpenseByTravelPkgRid", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetAdditionalExpenseLstTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAdditionalExpenseLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAdditionalExpenseLstResult> _rtnList = __info.GetAdditionalExpenseLst(JsonConvert.DeserializeObject<GetAdditionalExpenseLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetAdditionalExpenseLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetAdditionalExpenseLst] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAdditionalExpenseLstResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAdditionalExpenseLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //新加的test 需要往CRM.util.mUnitTest表添加相應的記錄測試
        [Test]
        public void GetExpenseTypeTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetExpenseType").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetExpenseType_BookingResult> _rtnList = __info.GetExpenseType(JsonConvert.DeserializeObject<GetExpenseTypeRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetExpenseType] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //新加的test 需要往CRM.util.mUnitTest表添加相應的記錄測試
        [Test]
        public void GetExpenseSubtypeTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetExpenseSubtype").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetExpenseSubtype_BookingResult> _rtnList = __info.GetExpenseSubtype(JsonConvert.DeserializeObject<GetExpenseSubtypeRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetExpenseSubtype] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //新加的test 需要往CRM.util.mUnitTest表添加相應的記錄測試
        [Test]
        public void GetSpaListTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSpaList").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSpaListResult> _rtnList = __info.GetSpaList(JsonConvert.DeserializeObject<GetSpaListRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetSpaList] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
        #endregion

        #region 門票
        [Test]
        public void ActionBookingShowTicketTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingShowTicket").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            // To test insert -> update -> delete 
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rt = new ActionBookingShowTicketRt();
                _rt = JsonConvert.DeserializeObject<ActionBookingShowTicketRt>(_t.wInputJson);

                _rt.pBookingShowResult.wCrtDt = DateTime.Now;
                _rt.pBookingShowResult.wUpdDt = DateTime.Now;
                _rt.pTicketCollectionResult.wCrtDt = DateTime.Now;
                _rt.pTicketCollectionResult.wUpdDt = DateTime.Now;


                long? iBookingRID = 0;
                long? iBookingShowRID = 0;
                int? iErrorCode = 0;

                List<ActionBookingShowTicketResult> _rtnList = __info.ActionBookingShowTicket(_rt, ActionType.INSERT, 0, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingShowRID);
                if (iErrorCode != 0) {
                    sMessage = "Insert Failed. Message = " + _rtnMsg;

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                // To get RowID of newly insert eTicketCollection for updating and deleting 
                var _rtGetBookingShowTicket = new GetBookingShowByBookingRidRt();
                _rtGetBookingShowTicket.pBookingRid = iBookingRID ?? 0;

                List<GetBookingShowByBookingRidResult> _rtnBookingShowTicket = __info.GetBookingShowByBookingRid(_rtGetBookingShowTicket, ref _rtnMsg);
                if (_rtnBookingShowTicket.Count == 0) {
                    sMessage = "Booking Show Ticket entry cannot be found";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                _rt.pBookingResult.RowID = iBookingRID ?? 0;
                _rt.pBookingShowResult.RowID = _rtnBookingShowTicket[0].RowID;
                _rt.pBookingShowResult.wBookingRid = iBookingRID ?? 0;


                // To get RowID of newly insert BookingShowTicket for updating and deleting 
                var _rtGetBookingShowTicketPrice = new GetShowTicketPriceByBookingShowIdRt();
                _rtGetBookingShowTicketPrice.pBookingShowRid = iBookingShowRID ?? 0;

                List<GetShowTicketPriceByBookingShowIdResult> _rtnListBookingShowTicket = __info.GetShowTicketPriceByBookingShowId(_rtGetBookingShowTicketPrice, ref _rtnMsg);
                if (_rtnListBookingShowTicket.Count == 0) {
                    sMessage = "Booking Show Ticket Price entry cannot be found";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                for (int i = 0; i < _rtnListBookingShowTicket.Count; i++)
                    for (int j = 0; j < _rt.pShowTicketPriceLst.Count; j++) {
                        _rt.pShowTicketPriceLst[j].wBookingShowRid = iBookingShowRID ?? 0;

                        if (_rt.pShowTicketPriceLst[j].wShowTicketPriceRid == _rtnListBookingShowTicket[i].wShowTicketPriceRid) {
                            _rt.pShowTicketPriceLst[j].RowID = _rtnListBookingShowTicket[i].RowID;
                            break;
                        }
                    }

                // To get RowID of newly insert TicketCollection for updating and deleting 
                var _rtGetTicketCollection = new GetTicketCollectionByBookingRidRt();
                _rtGetTicketCollection.pBookingRid = iBookingRID ?? 0;

                List<GetTicketCollectionByBookingRidResult> _rtnTicketCollection = __info.GetTicketCollectionByBookingRid(_rtGetTicketCollection, ref _rtnMsg);
                if (_rtnTicketCollection.Count == 0) {
                    sMessage = "Ticket collection entry cannot be found";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                _rt.pTicketCollectionResult.RowID = _rtnTicketCollection[0].RowID;
                _rt.pTicketCollectionResult.wBookingRid = iBookingRID ?? 0;
                _rt.pBookingShowResult.wOldBookingStatus = _rt.pBookingShowResult.wBookingStatus;

                _rt.pBookingShowResult.wRemark = "After UnitTest update";

                _rtnList = __info.ActionBookingShowTicket(_rt, ActionType.UPDATE, 0, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingShowRID);
                if (iErrorCode != 0) {
                    sMessage = "Update Failed. Message = " + _rtnMsg;

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                _rt.pBookingResult.wBookingStatus = "DL";
                _rt.pShowTicketPriceLst = new List<GetShowTicketPriceByBookingShowIdResult>();
                _rt.pTicketCollectionResult = new SetTicketCollectionResult();
                _rt.pVoucherLst = new List<SeteVoucherResult>();


                _rtnList = __info.ActionBookingShowTicket(_rt, ActionType.DELETE, 0, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingShowRID);
                if (iErrorCode != 0) {
                    sMessage = "Delete Failed. Message = " + _rtnMsg;

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                // Check status after deleting 
                _rtnBookingShowTicket = __info.GetBookingShowByBookingRid(_rtGetBookingShowTicket, ref _rtnMsg);
                if (_rtnBookingShowTicket[0].wStatus != 'T') {
                    sMessage = "Delete Failed. Status cannot be changed to T. Message = " + _rtnMsg;

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionBookingShowTicketResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "ActionBookingShowTicket", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test]
        public void GetBookingShowByBookingRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingShowByBookingRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingShowByBookingRidResult> _rtnList = __info.GetBookingShowByBookingRid(JsonConvert.DeserializeObject<GetBookingShowByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingShowByBookingRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL. 
                if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBookingRid == 0 || _rtnList[0].RowID == 0 || _rtnList[0].wOrderNo == null || _rtnList[0].wBookingStatus == null || _rtnList[0].wPaymentMethod == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingShowByBookingRid] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //Commented by Robbie
            //As there are extended field in GetBookingShowTicketResult and not query from stored procedure [spq].[GetBookingShowTicket], the following function always find not matched.
            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingShowTicketResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingShowTicket", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetBookingShowByTravelPkgRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingShowByTravelPkgRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingShowByTravelPkgRidResult> _rtnList = __info.GetBookingShowByTravelPkgRid(JsonConvert.DeserializeObject<GetBookingShowByTravelPkgRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingShowByTravelPkgRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL. 
                if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBookingRid == 0 || _rtnList[0].RowID == 0 || _rtnList[0].wOrderNo == null || _rtnList[0].wBookingStatus == null || _rtnList[0].wPaymentMethod == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingShowByTravelPkgRid] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //Commented by Robbie
            //As there are extended field in GetBookingShowTicketResult and not query from stored procedure [spq].[GetBookingShowTicket], the following function always find not matched.
            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingShowTicketResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingShowTicket", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetBookingShowLstTest() {
            //GetBookingShowLst  GetBookingShowTicketLst
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingShowLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingShowLstResult> _rtnList = __info.GetBookingShowLst(JsonConvert.DeserializeObject<GetBookingShowLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingShowLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                if (_rtnList[0].wBookingStatus == null || _rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingShowLst] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingShowTicketLstResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingShowTicketLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetShowTicketPriceByBookingShowIdTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetShowTicketPriceByBookingShowId").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetShowTicketPriceByBookingShowIdResult> _rtnList = __info.GetShowTicketPriceByBookingShowId(JsonConvert.DeserializeObject<GetShowTicketPriceByBookingShowIdRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetShowTicketPriceByBookingShowId] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingShowTicketRid == 0 || _rtnList[0].RowID == 0 || _rtnList[0].wBookingShowTicketRid == 0 || _rtnList[0].wShowRid == 0)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetShowTicketPriceByBookingShowId] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetShowTicketPriceByBookingShowIdResult)),
                           RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetShowTicketPriceByBookingShowId", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //新加的test 需要往CRM.util.mUnitTest表添加相應的記錄測試
        [Test]
        public void GetShowTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetShow").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetShow_BookingResult> _rtnList = __info.GetShow(JsonConvert.DeserializeObject<GetShowRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetShow] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingShowTicketRid == 0 || _rtnList[0].RowID == 0 || _rtnList[0].wBookingShowTicketRid == 0 || _rtnList[0].wShowRid == 0)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetShow] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetShow_BookingResult)),
                           RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetShow", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
        #endregion

        #region 警察開路
        [Test]
        public void ActionBookingLeadingTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingLeading").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            // To test insert -> update -> delete 
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rt = new ActionBookingLeadingRt();
                _rt = JsonConvert.DeserializeObject<ActionBookingLeadingRt>(_t.wInputJson);

                _rt.pBookingLeadingResult.wCrtDt = DateTime.Now;
                _rt.pBookingLeadingResult.wUpdDt = DateTime.Now;

                long? iBookingRID = 0;
                long? iBookingShowID = 0;
                int? iErrorCode = 0;

                List<ActionBookingLeadingResult> _rtnList = __info.ActionBookingLeading(_rt, ActionType.INSERT, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingShowID);
                if (iErrorCode != 0) {
                    sMessage = "Insert Failed. Message = " + _rtnMsg;

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                var _rtGetBookingLeading = new GetBookingLeadingByBookingRidRt();
                _rtGetBookingLeading.pBookingRid = iBookingRID ?? 0;

                // To get RowID of newly insert BookingLeading for updating and deleting 
                List<GetBookingLeadingByBookingRidResult> _rtnListBookingLeading = __info.GetBookingLeadingByBookingRid(_rtGetBookingLeading, ref _rtnMsg);
                if (_rtnListBookingLeading.Count == 0) {
                    sMessage = "Booking Leading cannot be found";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                _rt.pBookingResult.RowID = iBookingRID ?? 0;
                _rt.pBookingLeadingResult.RowID = _rtnListBookingLeading[0].RowID;

                _rtnList = __info.ActionBookingLeading(_rt, ActionType.UPDATE, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingShowID);
                if (iErrorCode != 0) {
                    sMessage = "Update Failed. Message = " + _rtnMsg;

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                _rtnList = __info.ActionBookingLeading(_rt, ActionType.DELETE, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingShowID);
                if (iErrorCode != 0) {
                    sMessage = "Delete Failed. Message = " + _rtnMsg;

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                _rtnListBookingLeading = __info.GetBookingLeadingByBookingRid(_rtGetBookingLeading, ref _rtnMsg);
                if (_rtnListBookingLeading[0].wStatus != 'T') {
                    sMessage = "Delete Failed. Status cannnot be changed to T. Message = " + _rtnMsg;

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");



            //// Used temp table

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionBookingLeadingResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "ActionBookingLeading", "CRM"), new List<string>());


            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing : " + String.Join(", ", _mismatchColList.ToArray()));

        }

        [Test]
        public void GetBookingLeadingByBookingRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingLeadingByBookingRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingLeadingByBookingRidResult> _rtnList = __info.GetBookingLeadingByBookingRid(JsonConvert.DeserializeObject<GetBookingLeadingByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingLeadingByBookingRid] by testing input..";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL. 
                if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBookingRid == 0 || _rtnList[0].RowID == 0 || _rtnList[0].wOrderNo == null || _rtnList[0].wRegion == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingLeadingByBookingRid] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            /*
             * Commented by Robbie
             * As there are extended field in GetBookingLeadingResult and not query from stored procedure [spq].[GetBookingLeading], the following function always find not matched.
           
           List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingLeadingResult)),
                           RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingLeading", "CRM"), new List<string>());

           if (_mismatchColList.Count() > 0)
               Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
               */

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetBookingLeadingByTravelPkgRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingLeadingByTravelPkgRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingLeadingByTravelPkgRidResult> _rtnList = __info.GetBookingLeadingByTravelPkgRid(JsonConvert.DeserializeObject<GetBookingLeadingByTravelPkgRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingLeadingByTravelPkgRid] by testing input..";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL. 
                if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBookingRid == 0 || _rtnList[0].RowID == 0 || _rtnList[0].wOrderNo == null || _rtnList[0].wRegion == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingLeadingByTravelPkgRid] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            /*
             * Commented by Robbie
             * As there are extended field in GetBookingLeadingResult and not query from stored procedure [spq].[GetBookingLeading], the following function always find not matched.
           
           List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingLeadingResult)),
                           RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingLeading", "CRM"), new List<string>());

           if (_mismatchColList.Count() > 0)
               Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
               */

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetBookingLeadingLstTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingLeadingLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingLeadingLstResult> _rtnList = __info.GetBookingLeadingLst(JsonConvert.DeserializeObject<GetBookingLeadingLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingLeadingLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBookingRid == 0 || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingLeadingLst] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            // List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingLeadingLstResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingLeadingLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
        #endregion

        #region 導遊
        [Test]
        public void ActionBookingTourTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingTour").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rt = new ActionBookingTourRt();
                _rt = JsonConvert.DeserializeObject<ActionBookingTourRt>(_t.wInputJson);

                long? iBookingRID = 0;
                long? iBookingTourID = 0;
                int? iErrorCode = 0;

                List<ActionBookingTourResult> _rtnList = __info.ActionBookingTour(_rt, ActionType.INSERT, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingTourID);
                if (iErrorCode != 0) {

                    sMessage = "Insert Failed. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }
                _rt.pBookingTourResult.wBookingRid = iBookingRID ?? 0;
                _rt.pBookingResult.RowID = iBookingRID ?? 0;


                // To get RowID from eBookingFerry
                var _rtGetBookingTour = new GetBookingTourGuideByBookingRidRt();
                _rtGetBookingTour.pBookingRid = iBookingRID ?? 0;

                var _rtnListBookingTour = __info.GetBookingTourGuideByBookingRid(_rtGetBookingTour, ref _rtnMsg);
                if (_rtnListBookingTour.Count == 0) {

                    sMessage = "Newly inserted Booking TourGuide entry cannot be found";
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                _rt.pBookingTourResult.RowID = _rtnListBookingTour[0].RowID;
                _rt.pBookingTourResult.wRemark = "After Unit Test update";

                _rtnList = __info.ActionBookingTour(_rt, ActionType.UPDATE, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingTourID);
                if (iErrorCode != 0) {

                    sMessage = "Update Failed. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }
                _rtnList = __info.ActionBookingTour(_rt, ActionType.DELETE, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingTourID);
                if (iErrorCode != 0) {
                    sMessage = "Delete Failed. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);

                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");



            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionBookingTourResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "ActionBookingTour", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test]
        public void GetBookingTourGuideByBookingRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingTourGuideByBookingRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rtnList = __info.GetBookingTourGuideByBookingRid(JsonConvert.DeserializeObject<GetBookingTourGuideByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingTourGuideByBookingRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                if (_rtnList[0].wBookingRid == 0 || _rtnList[0].wBookingStatus == null || _rtnList[0].wPaymentMethod == null || _rtnList[0].wOrderNo == null || _rtnList[0].wBookingStatus == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingTourGuideByBookingRid] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }


            /*
               * Commented by Robbie
               * As there are extended field in GetBookingTourGuideResult and not query from stored procedure [spq].[GetBookingTourGuideByBookingRid], the following function always find not matched.

           List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingTourGuideResult)),
                           RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingTourGuideByBookingRid", "CRM"), new List<string>());

           if (_mismatchColList.Count() > 0)
               Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
               */


            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetBookingTourGuideByTravelPkgRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingTourGuideByTravelPkgRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rtnList = __info.GetBookingTourGuideByTravelPkgRid(JsonConvert.DeserializeObject<GetBookingTourGuideByTravelPkgRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingTourGuideByTravelPkgRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                //if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wTravePkgRid == 0 || _rtnList[0].wCurrCode == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingTourDetailsByPackageId] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName,iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingTourDetailsByPackageIdResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingTourDetailsByPackageId", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetBookingTourGuideLstTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingTourGuideLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingTourGuideLstResult> _rtnList = __info.GetBookingTourGuideLst(JsonConvert.DeserializeObject<GetBookingTourGuideLstRt>(_t.wInputJson), ref _rtnMsg);
                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingTourGuideLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingRid == 0 || _rtnList[0].RowId == 0 || _rtnList[0].wBookingStatus == null || _rtnList[0].wPaymentMethod == null || _rtnList[0].wOrderNo == null || _rtnList[0].wBookingStatus == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingTourGuideLst] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName,iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingTourGuideLstResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingTourGuideLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
        #endregion

        #region 機票
        //新加的test 需要往CRM.util.mUnitTest表添加相應的記錄測試
        [Test]
        public void ActionBookingAirTicketTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingAirTicket").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            // To test insert -> update -> delete 
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rt = new ActionBookingAirTicketRt();
                _rt = JsonConvert.DeserializeObject<ActionBookingAirTicketRt>(_t.wInputJson);

                _rt.pBookingAirTicketResult.wCrtDt = DateTime.Now;
                _rt.pBookingAirTicketResult.wUpdDt = DateTime.Now;

                long? iBookingID = 0;
                int? iErrorCode = 0;

                List<ActionBookingAirTicketResult> _rtnList = __info.ActionBookingAirTicket(_rt, ActionType.INSERT, ref iBookingID, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0) {
                    sMessage = "Insert Failed. Message = " + _rtnMsg;

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                var _rtGetBookingAirTicket = new GetBookingAirTicketByBookingRidRt();
                _rtGetBookingAirTicket.pBookingRid = iBookingID ?? 0;

                // To get RowID of newly insert BookingPrivatePlane for updating and deleting 
                List<GetBookingAirTicketByBookingRidResult> _rtnListBookingAirTicket = __info.GetBookingAirTicketByBookingRid(_rtGetBookingAirTicket, ref _rtnMsg);
                if (_rtnListBookingAirTicket.Count == 0) {
                    sMessage = "Booking AirTicket cannot be found";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                _rt.pBookingResult.RowID = iBookingID ?? 0;
                _rt.pBookingAirTicketResult.RowID = _rtnListBookingAirTicket[0].RowID;
                _rt.pBookingAirTicketResult.wBookingRid = _rtnListBookingAirTicket[0].wBookingRid;
                _rt.pBookingAirTicketResult.wOldBookingStatus = _rt.pBookingAirTicketResult.wOldBookingStatus ?? _rt.pBookingAirTicketResult.wBookingStatus;

                _rtnList = __info.ActionBookingAirTicket(_rt, ActionType.UPDATE, ref iBookingID, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0) {
                    sMessage = "Update Failed. Message = " + _rtnMsg;

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                _rtnList = __info.ActionBookingAirTicket(_rt, ActionType.DELETE, ref iBookingID, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0) {
                    sMessage = "Delete Failed. Message = " + _rtnMsg;

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                // Check status after deleting 
                _rtnListBookingAirTicket = __info.GetBookingAirTicketByBookingRid(_rtGetBookingAirTicket, ref _rtnMsg);
                if (_rtnListBookingAirTicket[0].wStatus != 'T') {
                    sMessage = "Delete Failed. Status cannnot be changed to T.. Message = " + _rtnMsg;

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetBookingAirTicketByBookingRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingAirTicketByBookingRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingAirTicketByBookingRidResult> _rtnList = __info.GetBookingAirTicketByBookingRid(JsonConvert.DeserializeObject<GetBookingAirTicketByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingAirTicketByBookingRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL. 
                if (_rtnList[0].wBookingStatus == null || _rtnList[0].wOrderNo == null || _rtnList[0].wFlightType == null || _rtnList[0].wPaymentMethod == null || _rtnList[0].wCurrCode == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingAirTicketByBookingRid] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            /*
             * Commented by Robbie
             * As there are extended field in GetBookingAirTicketResult and not query from stored procedure [spq].[GetBookingAirTicket], the following function always find not matched.
           
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingAirTicketResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingAirTicket", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
                */

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetBookingAirTicketByTravelPkgRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingAirTicketByTravelPkgRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingAirTicketByTravelPkgRidResult> _rtnList = __info.GetBookingAirTicketByTravelPkgRid(JsonConvert.DeserializeObject<GetBookingAirTicketByTravelPkgRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingAirTicketByTravelPkgRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL. 
                if (_rtnList[0].wBookingStatus == null || _rtnList[0].wOrderNo == null || _rtnList[0].wFlightType == null || _rtnList[0].wPaymentMethod == null || _rtnList[0].wCurrCode == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingAirTicketByTravelPkgRid] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            /*
             * Commented by Robbie
             * As there are extended field in GetBookingAirTicketResult and not query from stored procedure [spq].[GetBookingAirTicket], the following function always find not matched.
           
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingAirTicketResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingAirTicket", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
                */

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetBookingAirTicketLstTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingAirTicketLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingAirTicketLstResult> _rtnList = __info.GetBookingAirTicketLst(JsonConvert.DeserializeObject<GetBookingAirTicketLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }
                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingAirTicketLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                if (_rtnList[0].wBookingStatus == null || ((_rtnList[0].wOrderNo == null || _rtnList[0].wFlightType == null || _rtnList[0].wPaymentMethod == null) && _rtnList[0].wBookingStatus == "C") || _rtnList[0].wAgentCodeIn == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingAirTicketLst] is null";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            /*
            * Commented by Robbie
            * As there are extended field in GetBookingAirTicketLstResult and not query from stored procedure [spq].[GetBookingAirTicketLst], the following function always find not matched.

           List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingAirTicketLstResult)),
                           RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingAirTicketLst", "CRM"), new List<string>());

           if (_mismatchColList.Count() > 0)
               Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
               */

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetAirTicketPassengerLstTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAirTicketPassengerLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAirTicketPassengerLstResult> _rtnList = __info.GetAirTicketPassengerLst(JsonConvert.DeserializeObject<GetAirTicketPassengerLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetAirTicketPassengerLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetAirTicketPassengerLst] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAirTicketPassengerLstResult)),
                           RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAirTicketPassengerLst", "CRM"), new List<string> { "wDepartureAirportAndCity", "wArrivalAirportAndCity", "wFirstDepartureAirportAndCity", "wLastAirportAndCity", "wRefNoAndSeqNo" });

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetAirTicketRouteLstTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAirTicketRouteLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAirTicketRouteLstResult> _rtnList = __info.GetAirTicketRouteLst(JsonConvert.DeserializeObject<GetAirTicketRouteLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetAirTicketRouteLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }
                //Check if key field is NULL. 
                if (_rtnList[0].wAirline == null || _rtnList[0].wDepartFlightNo == null || _rtnList[0].wFlightType == null || _rtnList[0].wDepartureTerminal == null || _rtnList[0].wType == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetAirTicketRouteLst] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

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
        #endregion

        #region 流動登機
        //新加的test 需要往CRM.util.mUnitTest表添加相應的記錄測試
        [Test]
        public void ActionCheckInServiceTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionCheckInService").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rt = new ActionCheckInServiceRt();
                _rt = JsonConvert.DeserializeObject<ActionCheckInServiceRt>(_t.wInputJson);

                long? iBookingRowID = 0;
                long? iTicketCollRid = 0;
                long? iCheckinServiceRid = 0;
                int? iErrorCode = 0;

                List<ActionCheckInServiceResult> _rtnList = __info.ActionCheckInService(_rt, ActionType.INSERT, _rt.pBookingCheckInServiceResult.wBookingRid, ref iErrorCode, ref _rtnMsg, ref iBookingRowID, ref iTicketCollRid, ref iCheckinServiceRid);
                if (iErrorCode != 0) {
                    sMessage = "Insert Failed. Message = " + _rtnMsg;

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);

                }
                _rt.pBookingCheckInServiceResult.wBookingRid = iBookingRowID ?? 0;


                var _rtGetBookingCheckInServiceByBookingRid = new GetBookingCheckInServiceByBookingRidRt();
                _rtGetBookingCheckInServiceByBookingRid.pBookingRid = iBookingRowID ?? 0;

                List<GetBookingCheckInServiceByBookingRidResult> _rtnListBookingCheckInServiceByBookingRid = __info.GetBookingCheckInServiceByBookingRid(_rtGetBookingCheckInServiceByBookingRid, ref _rtnMsg);
                if (_rtnListBookingCheckInServiceByBookingRid.Count == 0) {
                    sMessage = "Newly inserted Booking CheckInService  cannot be found";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);

                }
                _rt.pBookingResult.RowID = iBookingRowID ?? 0;
                _rt.pBookingCheckInServiceResult.RowID = _rtnListBookingCheckInServiceByBookingRid[0].RowID;

                _rtnList = __info.ActionCheckInService(_rt, ActionType.UPDATE, _rt.pBookingCheckInServiceResult.wBookingRid, ref iErrorCode, ref _rtnMsg, ref iBookingRowID, ref iTicketCollRid, ref iCheckinServiceRid);
                if (iErrorCode != 0) {

                    sMessage = "Update Failed. Message = " + _rtnMsg;

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);

                }
                _rtnList = __info.ActionCheckInService(_rt, ActionType.DELETE, _rt.pBookingCheckInServiceResult.wBookingRid, ref iErrorCode, ref _rtnMsg, ref iBookingRowID, ref iTicketCollRid, ref iCheckinServiceRid);
                if (iErrorCode != 0) {

                    sMessage = "Delete Failed. Message = " + _rtnMsg;

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionCheckInServiceResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "ActionCheckInService", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test]
        public void GetBookingCheckInServiceByBookingRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingCheckInServiceByBookingRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingCheckInServiceByBookingRidResult> _rtnList = __info.GetBookingCheckInServiceByBookingRid(JsonConvert.DeserializeObject<GetBookingCheckInServiceByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingCheckInServiceByBookingRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                if (_rtnList[0].wFlightNo == null || _rtnList[0].wBookingRid == 0 || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingCheckInServiceByBookingRid] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }


            /*
             * Commented by Robbie
             * As there are extended field in GetBookingCheckInServiceByBookingRidResult and not query from stored procedure [spq].[GetBookingCheckInServiceByBookingRid], the following function always find not matched.

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingCheckInServiceByBookingRidResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingCheckInServiceByBookingRid", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
            */

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetBookingCheckInServiceByTravelPkgRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingCheckInServiceByTravelPkgRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingCheckInServiceByTravelPkgRidResult> _rtnList = __info.GetBookingCheckInServiceByTravelPkgRid(JsonConvert.DeserializeObject<GetBookingCheckInServiceByTravelPkgRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingCheckInServiceByTravelPkgRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                if (_rtnList[0].wFlightNo == null || _rtnList[0].wBookingRid == 0 || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingCheckInServiceByTravelPkgRid] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }


            /*
             * Commented by Robbie
             * As there are extended field in GetBookingCheckInServiceByTravelPkgRidResult and not query from stored procedure [spq].[GetBookingCheckInServiceByTravelPkgRid], the following function always find not matched.

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingCheckInServiceByTravelPkgRidResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingCheckInServiceByTravelPkgRid", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
            */

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetBookingCheckInServiceLstTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingCheckInServiceLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingCheckInServiceLstResult> _rtnList = __info.GetBookingCheckInServiceLst(JsonConvert.DeserializeObject<GetBookingCheckInServiceLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingCheckInServiceLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingCheckInServiceLst] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingCheckInServiceLstResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingCheckInServiceLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetCheckInPassengerLstTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCheckInPassengerLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCheckInPassengerLstResult> _rtnList = __info.GetCheckInPassengerLst(JsonConvert.DeserializeObject<GetCheckInPassengerLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetCheckInPassengerLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                if (_rtnList[0].wBookingRid == 0 || _rtnList[0].RowID == 0 || _rtnList[0].wDestination == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetCheckInPassengerLst] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            // List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCheckInPassengerLstResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCheckInPassengerLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetAirticketDetailsByOrderNoTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAirticketDetailsByOrderNo").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                string sMessage = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAirticketDetailsByOrderNoResult> _rtnList = __info.GetAirticketDetailsByOrderNo(JsonConvert.DeserializeObject<GetAirTicketDetailsByOrderNoRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                    TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, null, "Fail",
                    _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "")
                ));
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));

                }


                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetAirticketDetailsByOrderNo] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL.
                if (_rtnList[0].wFlightNo == null || _rtnList[0].wOrderNo == null || _rtnList[0].wAirline == null || _rtnList[0].wDepartureAirportRid == null || _rtnList[0].wArrivalAirportRid == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetAirticketDetailsByOrderNo] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                   TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList)
                   , "Pass",
                   sMessage));
            }
            /*
             * Commented by Robbie
             * As there are extended field in GetAirticketDetailsByOrderNoResult and not query from stored procedure [spq].[GetAirticketDetailsByOrderNo], the following function always find not matched.
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAirticketDetailsByOrderNoResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAirticketDetailsByOrderNo", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
             */

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
        #endregion

        #region 機場服務
        [Test]
        public void ActionBookingPickUpTest() {


            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingPickUp").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            // To test insert -> update -> delete 
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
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
                if (iErrorCode != 0) {
                    sMessage = "Insert Failed. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                var _rtGetBookingPickUp = new GetBookingPickUpByBookingRidRt();
                _rtGetBookingPickUp.pBookingRid = iBookingRID ?? 0;

                // To get RowID of newly insert BookingLeading for updating and deleting 
                List<GetBookingPickUpByBookingRidResult> _rtnListBookingPickup = __info.GetBookingPickUpByBookingRid(_rtGetBookingPickUp, ref _rtnMsg);
                if (_rtnListBookingPickup.Count == 0) {
                    sMessage = "Booking PickUp cannot be found";
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                _rt.pBookingResult.RowID = iBookingRID ?? 0;
                _rt.pBookingPickUpResult.RowID = _rtnListBookingPickup[0].RowID;

                _rtnList = __info.ActionBookingPickUp(_rt, ActionType.UPDATE, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingPickupID);
                if (iErrorCode != 0) {
                    sMessage = "Update Failed. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                _rtnList = __info.ActionBookingPickUp(_rt, ActionType.DELETE, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingPickupID);
                if (iErrorCode != 0) {
                    sMessage = "Delete Failed. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                // Check status after deleting 
                _rtnListBookingPickup = __info.GetBookingPickUpByBookingRid(_rtGetBookingPickUp, ref _rtnMsg);
                if (_rtnListBookingPickup[0].wStatus != 'T') {
                    sMessage = "Delete Failed. Status cannot be changed to T. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionBookingPickUpResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "ActionBookingPickUp", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test]
        public void GetBookingPickUpByBookingRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingPickUpByBookingRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingPickUpByBookingRidResult> _rtnList = __info.GetBookingPickUpByBookingRid(JsonConvert.DeserializeObject<GetBookingPickUpByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }


                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingPickUpByBookingRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBookingRid == 0 || _rtnList[0].RowID == 0 || _rtnList[0].wOrderNo == null || _rtnList[0].wFlightNo == null) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingPickUpByBookingRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));



            }

            /*
             * Commented by Robbie
             * As there are extended field in GetBookingPickUpResult and not query from stored procedure [spq].[GetBookingPickUp], the following function always find not matched.
           
           List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingPickUpResult)),
                           RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingPickUp", "CRM"), new List<string>());

           if (_mismatchColList.Count() > 0)
               Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
               */
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetBookingPickUpByTravelPkgRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingPickUpByTravelPkgRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingPickUpByTravelPkgRidResult> _rtnList = __info.GetBookingPickUpByTravelPkgRid(JsonConvert.DeserializeObject<GetBookingPickUpByTravelPkgRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }


                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingPickUpByTravelPkgRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBookingRid == 0 || _rtnList[0].RowID == 0 || _rtnList[0].wOrderNo == null || _rtnList[0].wFlightNo == null) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingPickUpByTravelPkgRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));



            }

            /*
             * Commented by Robbie
             * As there are extended field in GetBookingPickUpResult and not query from stored procedure [spq].[GetBookingPickUp], the following function always find not matched.
           
           List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingPickUpResult)),
                           RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingPickUp", "CRM"), new List<string>());

           if (_mismatchColList.Count() > 0)
               Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
               */
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetBookingPickUpLstTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingPickUpLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingPickUpLstResult> _rtnList = __info.GetBookingPickUpLst(JsonConvert.DeserializeObject<GetBookingPickUpLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingPickUpLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBookingRid == 0 || _rtnList[0].RowID == 0 || _rtnList[0].wDepartDt == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingPickUpLst] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            // List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingPickUpLstResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingPickUpLst", "CRM"), new List<string> { "wDepartAirportByCodeAndNameAndCity", "wDestinationByCodeAndNameAndCity" });

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
        #endregion

        #region 直升機
        [Test]
        public void ActionBookingHeliTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingHeli").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            // To test insert -> update -> delete 
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rt = new ActionBookingHeliRt();
                _rt = JsonConvert.DeserializeObject<ActionBookingHeliRt>(_t.wInputJson);

                _rt.pBookingHeliResult.wCrtDt = DateTime.Now;
                _rt.pBookingHeliResult.wUpdDt = DateTime.Now;

                long? iBookingID = 0;
                int? iErrorCode = 0;

                List<ActionBookingHeliResult> _rtnList = __info.ActionBookingHeli(_rt, ActionType.INSERT, ref iBookingID, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0) {
                    sMessage = "Insert Failed. Message = " + _rtnMsg;

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                var _rtGetBookingHeli = new GetBookingHeliByBookingRidRt();
                _rtGetBookingHeli.pBookingRid = iBookingID ?? 0;

                // To get RowID of newly insert BookingPrivatePlane for updating and deleting 
                List<GetBookingHeliByBookingRidResult> _rtnListBookingHeli = __info.GetBookingHeliByBookingRid(_rtGetBookingHeli, ref _rtnMsg);
                if (_rtnListBookingHeli.Count == 0) {
                    sMessage = "Booking Heli cannot be found";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                _rt.pBookingResult.RowID = iBookingID ?? 0;
                _rt.pBookingHeliResult.RowID = _rtnListBookingHeli[0].RowID;

                _rtnList = __info.ActionBookingHeli(_rt, ActionType.UPDATE, ref iBookingID, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0) {
                    sMessage = "Update Failed. Message = " + _rtnMsg;

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                _rtnList = __info.ActionBookingHeli(_rt, ActionType.DELETE, ref iBookingID, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0) {
                    sMessage = "Delete Failed. Message = " + _rtnMsg;

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                // Check status after deleting 
                _rtnListBookingHeli = __info.GetBookingHeliByBookingRid(_rtGetBookingHeli, ref _rtnMsg);
                if (_rtnListBookingHeli[0].wStatus != 'T') {
                    sMessage = "Delete Failed. Status cannnot be changed to T.. Message = " + _rtnMsg;

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionBookingHeliResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "ActionBookingHeli", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //CRM.util.mUnitTest裡面對應記錄的wInputJson沒有給pBookingRid賦值，故查詢不到結果記錄。更改了對應的wInputJson
        [Test]
        public void GetBookingHeliByBookingRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingHeliByBookingRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingHeliByBookingRidResult> rtnList = __info.GetBookingHeliByBookingRid(JsonConvert.DeserializeObject<GetBookingHeliByBookingRidRt[]>(_t.wInputJson).FirstOrDefault(), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingHeliByBookingRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }



                //Check if key field is NULL. 
                if (rtnList[0].wBookingStatus == null || rtnList[0].wOrderNo == null || rtnList[0].wBookingRid == 0 || rtnList[0].wOrderNo == null || rtnList[0].wBookingStatus == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingHeliByBookingRid] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(rtnList), "Pass", sMessage));


            }

            /*
             * Commented by Robbie
             * As there are extended field in GetBookingHeliByBookingRidRt and not query from stored procedure [spq].[GetBookingHeliByBookingRid], the following function always find not matched.

           List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingHeliByBookingRidResult)),
                           RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingHeliByBookingRid", "CRM"), new List<string>());

           if (_mismatchColList.Count() > 0)
               Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
               */


            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetBookingHeliByTravelPkgRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingHeliByTravelPkgRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingHeliByTravelPkgRidResult> _rtnList = __info.GetBookingHeliByTravelPkgRid(JsonConvert.DeserializeObject<GetBookingHeliByTravelPkgRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingHeliByTravelPkgRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                //if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wTravePkgRid == 0 || _rtnList[0].wCurrCode == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingHeliByTravelPkgRid] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName,iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingHeliByTravelPkgRidResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingHeliByTravelPkgRid", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetBookingHeliLstTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingHeliLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingHeliLstResult> _rtnList = __info.GetBookingHeliLst(JsonConvert.DeserializeObject<GetBookingHeliLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingHeliLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wBookingStatus == null || _rtnList[0].wCurrCode == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingHeliLst] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            // List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingHeliLstResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingHeliLst", "CRM"), new List<string> { "wRouteFromAndTo" });

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
        #endregion

        #region 船票
        //eBookingFerry表新加字段：wURLType 、wURLAddress，需修改wInputJson中pBookingFerryResult的參數
        [Test]
        public void ActionBookingFerryTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingFerry").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rt = new ActionBookingFerryRt();
                _rt = JsonConvert.DeserializeObject<ActionBookingFerryRt>(_t.wInputJson);

                long? iBookingRowID = 0;
                int? iErrorCode = 0;

                List<ActionBookingFerryResult> _rtnList = __info.ActionBookingFerry(_rt, ActionType.INSERT, ref iBookingRowID, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0) {
                    sMessage = "Insert Failed. Message = " + _rtnMsg;

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);

                }
                _rt.pBookingFerryResult.wBookingRid = iBookingRowID ?? 0;
                _rt.pTicketCollectionResult.wBookingRid = iBookingRowID ?? 0;

                // To get RowID from eBookingFerry
                var _rtGetBookingFerryByBookingRid = new GetBookingFerryByBookingRidRt();
                _rtGetBookingFerryByBookingRid.pBookingRid = iBookingRowID ?? 0;

                List<GetBookingFerryByBookingRidResult> _rtnListBookingFerryByBookingRid = __info.GetBookingFerryByBookingRid(_rtGetBookingFerryByBookingRid, ref _rtnMsg);
                if (_rtnListBookingFerryByBookingRid.Count == 0) {
                    sMessage = "Newly inserted Booking Ferry entry cannot be found";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);

                }
                _rt.pBookingResult.RowID = iBookingRowID ?? 0;
                _rt.pBookingFerryResult.RowID = _rtnListBookingFerryByBookingRid[0].RowID;

                _rtnList = __info.ActionBookingFerry(_rt, ActionType.UPDATE, ref iBookingRowID, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0) {

                    sMessage = "Update Failed. Message = " + _rtnMsg;

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);

                }
                _rtnList = __info.ActionBookingFerry(_rt, ActionType.DELETE, ref iBookingRowID, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0) {

                    sMessage = "Delete Failed. Message = " + _rtnMsg;

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

            //
            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionBookingFerryResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "ActionBookingFerry", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test]
        public void GetBookingFerryByBookingRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingFerryByBookingRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingFerryByBookingRidResult> _rtnList = __info.GetBookingFerryByBookingRid(JsonConvert.DeserializeObject<GetBookingFerryByBookingRidRt>(_t.wInputJson), ref _rtnMsg);


                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingFerryByBookingRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBookingRid == 0 || _rtnList[0].RowID == 0 || _rtnList[0].wOrderNo == null || _rtnList[0].wRoute == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingFerryByBookingRid] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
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

        [Test]
        public void GetBookingFerryByTravelPkgRidTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingFerryByTravelPkgRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingFerryByTravelPkgRidResult> _rtnList = __info.GetBookingFerryByTravelPkgRid(JsonConvert.DeserializeObject<GetBookingFerryByTravelPkgRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetFerryDetailsByPackageId] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                //if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wRoomBookingRid == 0 || _rtnList[0].wCurrCode == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetFerryDetailsByPackageId] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName,iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingFerryByTravelPkgRidResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetFerryDetailsByPackageId", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetBookingFerryLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingFerryLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                //1. check time limit exceed
                Stopwatch _sw = Stopwatch.StartNew();
                //2. can run successful?
                List<GetBookingFerryLstResult> _rtnList = __info.GetBookingFerryLst(JsonConvert.DeserializeObject<GetBookingFerryLstRt>(_t.wInputJson), ref _rtnMsg);

                //4. result return data exactly the same or not (optional)
                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingFerryLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wBookingStatus == null || _rtnList[0].wCurrCode == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingFerryLst] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));



            }

            //3. result set match with current database structure
            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingFerryLstResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingFerryLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetTicketPricingTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTicketPricing").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTicketPricingResult> _rtnList = __info.GetTicketPricing(JsonConvert.DeserializeObject<GetTicketPricingRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetHotelChangeCheckInList] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                //if (_rtnList[0].RowID == 0 || _rtnList[0].wRouteFrom == null || _rtnList[0].wCurrCode == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetHotelChangeCheckInList] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName,iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));



            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTicketPricingResult)),
                          RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTicketPricing", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void SetTicketPricingTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetTicketPricing").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                List<SetTicketPricingResult> _rtnList;
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                var pRt = JsonConvert.DeserializeObject<SetTicketPricingRt>(_t.wInputJson);
                long? pRowId = pRt.pLst.FirstOrDefault().RowID;

                _rtnList = __info.SetTicketPricing(pRt, ActionType.INSERT, ref _errCode, ref _rtnMsg, ref pRowId);
                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                pRt.pLst.FirstOrDefault().RowID = (long)pRowId;

                _rtnList = __info.SetTicketPricing(pRt, ActionType.UPDATE, ref _errCode, ref _rtnMsg, ref pRowId);
                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }
                _rtnList = __info.SetTicketPricing(pRt, ActionType.DELETE, ref _errCode, ref _rtnMsg, ref pRowId);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetAllotmentsofFerryRecordTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAllotmentsofFerryRecord").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAllotmentsofFerryRecordResult> _rtnList = __info.GetAllotmentsofFerryRecord(JsonConvert.DeserializeObject<GetAllotmentsofFerryRecordRt>(_t.wInputJson), ref _rtnMsg);
                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetAllotmentsofFerryRecord] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wCurrCode == null || _rtnList[0].wValidDate == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetAllotmentsofFerryRecord] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            // List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAllotmentsofFerryRecordResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAllotmentsofFerryRecord", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //這個test：SetAllotmentsofFerryRecordTest，在CRM.util.mUnitTest應該要有對應3種操作類型的記錄供測試，包括新增、更新、刪除操作
        [Test]
        public void SetAllotmentsofFerryRecordTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetAllotmentsofFerryRecord").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");

            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                List<SetAllotmentsofFerryRecordResult> _rtnList;
                DateTime dtStart = DateTime.Now;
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

                SetAllotmentsofFerryRecordRt pRt = JsonConvert.DeserializeObject<SetAllotmentsofFerryRecordRt>(_t.wInputJson);

                _rtnList = __info.SetAllotmentsofFerryRecord(pRt, actiontype, ref _errCode, ref _rtnMsg);
                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetUpdateFerryHelicopterTicketsCostTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetUpdateFerryHelicopterTicketsCost").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetUpdateFerryHelicopterTicketsCostResult> _rtnList = __info.GetUpdateFerryHelicopterTicketsCost(JsonConvert.DeserializeObject<GetUpdateFerryHelicopterTicketsCostRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetUpdateFerryHelicopterTicketsCost] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                if (_rtnList[0].RowID == 0 || _rtnList[0].wStartDate == null || _rtnList[0].wStartDate == null || _rtnList[0].wCurrCode == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetUpdateFerryHelicopterTicketsCost] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //  List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetUpdateFerryHelicopterTicketsCostResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetUpdateFerryHelicopterTicketsCost", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //這個test在CRM.util.mUnitTest應該要有對應3種操作類型的記錄供測試，包括新增、更新、刪除操作
        //CRM.dbo.eUpdateFerryAndHeliCost表加多了字段wCalculateCostWay，字段不能為空，在wInputJson要為其賦值
        [Test]
        public void SetUpdateFerryHelicopterTicketsCostTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetUpdateFerryHelicopterTicketsCost").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                List<SetUpdateFerryHelicopterTicketsCostResult> _rtnList;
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

                _rtnList = __info.SetUpdateFerryHelicopterTicketsCost(JsonConvert.DeserializeObject<SetUpdateFerryHelicopterTicketsCostRt>(_t.wInputJson), actiontype, ref _errCode, ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetAllotmentTicketTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAllotmentTicket").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAllotmentTicketResult> _rtnList = __info.GetAllotmentTicket(JsonConvert.DeserializeObject<GetAllotmentTicketRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetAllotmentTicket] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                //if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].TicketTypeCode == null || _rtnList[0].wBookingClassCd == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetAllotmentTicket] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName,iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));



            }

            // List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAllotmentTicketResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAllotmentTicket", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //這個test在CRM.util.mUnitTest應該要有對應3種操作類型的記錄供測試，包括新增、更新、刪除操作
        [Test]
        public void SetUnitPriceAndCostByRowIdTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetUnitPriceAndCostByRowId").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                List<SetUnitPriceAndCostByRowIdResult> _rtnList;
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

                _rtnList = __info.SetUnitPriceAndCostByRowId(JsonConvert.DeserializeObject<SetUnitPriceAndCostByRowIdRt>(_t.wInputJson), actiontype, ref _errCode, ref _rtnMsg);


                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //新增的test ,需往 CRM.util.mUnitTest添加記錄供測試
        [Test]
        public void GetBookingFerryTicketsAllotmentLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingFerryTicketsAllotmentLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingFerryTicketsAllotmentLstResult> _rtnList = __info.GetBookingFerryTicketsAllotmentLst(JsonConvert.DeserializeObject<GetBookingFerryTicketsAllotmentLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingFerryTicketsAllotmentLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));



            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
        #endregion

        #region 私人飛機
        [Test]
        public void ActionBookingPrivatePlaneTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingPrivatePlane").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            // To test insert -> update -> delete 
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rt = new ActionBookingPrivatePlaneRt();
                _rt = JsonConvert.DeserializeObject<ActionBookingPrivatePlaneRt>(_t.wInputJson);

                long iBookingID = 0;
                int? iErrorCode = 0;
                long? iBookingRID = 0;
                long? iBookingPrivatePlaneRID = 0;
                List<ActionBookingPrivatePlaneResult> _rtnList = __info.ActionBookingPrivatePlane(_rt, ActionType.INSERT, iBookingID, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingPrivatePlaneRID);
                if (iErrorCode != 0) {
                    sMessage = "Insert Failed. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);

                }

                var _rtGetBookingPrivatePlane = new GetBookingPrivatePlaneByBookingRidRt();
                _rtGetBookingPrivatePlane.pBookingRid = iBookingRID ?? 0;

                // To get RowID of newly insert BookingPrivatePlane for updating and deleting 
                List<GetBookingPrivatePlaneByBookingRidResult> _rtnListBookingPrivatePlane = __info.GetBookingPrivatePlaneByBookingRid(_rtGetBookingPrivatePlane, ref _rtnMsg);
                if (_rtnListBookingPrivatePlane.Count == 0) {
                    sMessage = "Booking Private Plane cannot be found";
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);

                }

                _rt.pBookingPrivatePlaneResult.RowID = _rtnListBookingPrivatePlane[0].RowID;

                _rt.pBookingResult.RowID = iBookingRID ?? 0;
                _rt.pBookingPrivatePlaneResult.RowID = iBookingPrivatePlaneRID ?? 0;

                _rtnList = __info.ActionBookingPrivatePlane(_rt, ActionType.UPDATE, iBookingID, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingPrivatePlaneRID);
                if (iErrorCode != 0) {
                    sMessage = "Update Failed. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);

                }

                _rtnList = __info.ActionBookingPrivatePlane(_rt, ActionType.DELETE, iBookingID, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingPrivatePlaneRID);
                if (iErrorCode != 0) {
                    sMessage = "Delete Failed. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                _rtnListBookingPrivatePlane = __info.GetBookingPrivatePlaneByBookingRid(_rtGetBookingPrivatePlane, ref _rtnMsg);
                if (_rtnListBookingPrivatePlane[0].wStatus != 'T') {
                    sMessage = "Delete Failed. Status cannnot be changed to T. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetBookingPrivatePlaneByBookingRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingPrivatePlaneByBookingRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingPrivatePlaneByBookingRidResult> _rtnList = __info.GetBookingPrivatePlaneByBookingRid(JsonConvert.DeserializeObject<GetBookingPrivatePlaneByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingPrivatePlaneByBookingRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wBookingType == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingPrivatePlaneByBookingRid] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            // List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingPrivatePlaneResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingPrivatePlaneByBookingRid", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetBookingPrivatePlaneByTravelPkgRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingPrivatePlaneByTravelPkgRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingPrivatePlaneByTravelPkgRidResult> _rtnList = __info.GetBookingPrivatePlaneByTravelPkgRid(JsonConvert.DeserializeObject<GetBookingPrivatePlaneByTravelPkgRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingPrivatePlaneByTravelPkgRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wBookingType == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingPrivatePlaneByTravelPkgRid] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            // List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingPrivatePlaneResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingPrivatePlaneByTravelPkgRid", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetBookingPrivatePlaneLstTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingPrivatePlaneLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingPrivatePlaneLstResult> _rtnList = __info.GetBookingPrivatePlaneLst(JsonConvert.DeserializeObject<GetBookingPrivatePlaneLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingPrivatePlaneLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wBookingType == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingPrivatePlaneLst] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //Commented by Robbie
            //As there are extended field in GetBookingPrivatePlaneLstResult and not query from stored procedure [spq].[GetBookingPrivatePlaneLst], the following function always find not matched.

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingPrivatePlaneLstResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingPrivatePlaneLst", "CRM"), new List<string> { "wDepartureAirportAndCity", "wArrivalAirportAndCity" });

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetPrivatePlaneRouteDtlLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPrivatePlaneRouteDtlLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPrivatePlaneRouteDtlLstResult> _rtnList = __info.GetPrivatePlaneRouteDtlLst(JsonConvert.DeserializeObject<GetPrivatePlaneRouteDtlLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetPrivatePlaneRouteDtlLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                //if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wRoomBookingRid == 0 || _rtnList[0].wCurrCode == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetPrivatePlaneRouteDtlLst] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName,iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }
            /*
             * Commented by Robbie
             * As there are extended field in GetPrivatePlaneRouteDtlLstResult and not query from stored procedure [spq].[GetPrivatePlaneRouteDtlLst], the following function always find not matched.

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPrivatePlaneRouteDtlLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPrivatePlaneRouteDtlLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
                */

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
        #endregion

        #region 簽證
        [Test]
        public void ActionBookingVisaTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingVisa").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rt = new ActionBookingVisaRt();
                _rt = JsonConvert.DeserializeObject<ActionBookingVisaRt>(_t.wInputJson);

                //long iBookingID = 0;
                long? iBookingRID = 0;
                long? iVisaInfoRID = 0;
                int? iErrorCode = 0;

                List<ActionBookingVisaResult> _rtnList = __info.ActionBookingVisa(_rt, ActionType.INSERT, iBookingRID.Value, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iVisaInfoRID);
                if (iErrorCode != 0) {
                    sMessage = "Insert Failed. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                      TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }
                _rt.pBookingVisaResult.wBookingRid = iBookingRID ?? 0;
                _rt.pVisaCollectionResult.wBookingRid = iBookingRID ?? 0;
                _rt.pVisaCollectionResult.RowID = iVisaInfoRID ?? 0;

                // To get RowID from eBookingFerry
                var _rtGetBookingVisa = new GetBookingVisaByBookingRidRt();
                _rtGetBookingVisa.pBookingRid = iBookingRID ?? 0;



                var _rtnListBookingVisa = __info.GetBookingVisaByBookingRid(_rtGetBookingVisa, ref _rtnMsg);
                if (_rtnListBookingVisa.Count == 0) {

                    sMessage = "Newly inserted Booking Visa entry cannot be found";
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                      TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                _rt.pBookingResult.RowID = iBookingRID ?? 0;
                _rt.pBookingVisaResult.RowId = _rtnListBookingVisa[0].RowId;


                var _rtGetVisaCollection = new GetVisaCollectionRt();

                List<GetVisaCollectionResult> _rtnListVisaCollection = __info.GetVisaCollection(_rtGetVisaCollection, ref _rtnMsg);
                if (_rtnListBookingVisa.Count == 0) {

                    sMessage = "Newly inserted Visa Collection entry cannot be found";
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                      TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }
                _rt.pVisaCollectionResult.RowID = _rtnListBookingVisa[0].RowId;
                _rt.pBookingVisaResult.wRemark = "After Unit test update";
                _rtnList = __info.ActionBookingVisa(_rt, ActionType.UPDATE, iBookingRID.Value, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iVisaInfoRID);
                if (iErrorCode != 0) {
                    sMessage = "Update Failed. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                      TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }
                _rtnList = __info.ActionBookingVisa(_rt, ActionType.DELETE, iBookingRID.Value, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iVisaInfoRID);
                if (iErrorCode != 0) {
                    sMessage = "Delete Failed. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                      TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);

                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");


            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionBookingVisaResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test]
        public void GetBookingVisaByBookingRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingVisaByBookingRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rtnList = __info.GetBookingVisaByBookingRid(JsonConvert.DeserializeObject<GetBookingVisaByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingVisaByBookingRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL. 
                if (_rtnList[0].wBookingRid == 0 || _rtnList[0].RowId == 0 || _rtnList[0].wBookingStatus == null || _rtnList[0].wPaymentMethod == null || _rtnList[0].wOrderNo == null || _rtnList[0].wBookingStatus == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingVisaByBookingRid] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }
            /*
             *   Commented by Robbie
             * As there are extended field in GetBookingVisaResult and not query from stored procedure [spq].[GetBookingVisaByBookingRid], the following function always find not matched.

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingVisaResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingVisaByBookingRid", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
            */

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetBookingVisaByTravelPkgRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingVisaByTravelPkgRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rtnList = __info.GetBookingVisaByTravelPkgRid(JsonConvert.DeserializeObject<GetBookingVisaByTravelPkgRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingVisaByTravelPkgRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL. 
                if (_rtnList[0].wBookingRid == 0 || _rtnList[0].RowId == 0 || _rtnList[0].wBookingStatus == null || _rtnList[0].wPaymentMethod == null || _rtnList[0].wOrderNo == null || _rtnList[0].wBookingStatus == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingVisaByTravelPkgRid] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }
            /*
             *   Commented by Robbie
             * As there are extended field in GetBookingVisaResult and not query from stored procedure [spq].[GetBookingVisaByTravelPkgRid], the following function always find not matched.

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingVisaResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingVisaByTravelPkgRid", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
            */

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetBookingVisaLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingVisaLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingVisaLstResult> _rtnList = __info.GetBookingVisaLst(JsonConvert.DeserializeObject<GetBookingVisaLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingVisaLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                if (_rtnList[0].RowId == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wCurrCode == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingVisaLst] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingVisaLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingVisaLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetVisaCollectionTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVisaCollection").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetVisaCollectionResult> _rtnList = __info.GetVisaCollection(JsonConvert.DeserializeObject<GetVisaCollectionRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingVisa] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL. 
                if (_rtnList[0].wBookingRid == 0 || _rtnList[0].RowID == 0) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingVisa] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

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

        [Test]
        public void SetVisaCollectionTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetVisaCollection").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                List<SetVisaCollectionResult> _rtnList;
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope()) {
                    var list = JsonConvert.DeserializeObject<SetVisaCollectionRt>(_t.wInputJson);

                    _rtnList = __info.SetVisaCollection(list, ActionType.INSERT, ref _errCode, ref _rtnMsg, list?.pLst?.FirstOrDefault().wBookingRid);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            // As Stored Procuedure SetVisaCollection used temp table, the following function is not work.
            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetVisaCollectionResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetVisaCollection", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
        #endregion

        #region 旅遊套票
        [Test]
        public void ActionBookingTravelPackageTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingTravelPackage").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            // To test insert -> update -> delete 
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rt = new ActionBookingTravelPkgRt();
                _rt = JsonConvert.DeserializeObject<ActionBookingTravelPkgRt>(_t.wInputJson);

                long? iBookingRID = 0;
                long? iTravelPackageRowID = 0;
                int? iErrorCode = 0;

                List<ActionBookingTravelPackageResult> _rtnList = __info.ActionBookingTravelPackage(_rt, ActionType.INSERT, ref iBookingRID, ref iTravelPackageRowID, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0) {

                    sMessage = "Insert Failed. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                               TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

                    Assert.Fail(sMessage);
                }

                _rt.pBookingTravelPkgResult.wBookingRid = iBookingRID ?? 0;

                // To get RowID from eBookingTravelPackage for updating and deleting 
                var _rtGetBookingTravelPackage = new GetBookingTravelPkgByBookingRidRt();
                _rtGetBookingTravelPackage.pBookingRid = iBookingRID ?? 0;

                List<GetBookingTravelPackageByBookingRidResult> _rtnListBookingTravelPackage = __info.GetBookingTravelPackageByBookingRid(_rtGetBookingTravelPackage, ref _rtnMsg);
                if (_rtnListBookingTravelPackage.Count == 0) {
                    sMessage = "Booking Travel Package cannot be found";
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                               TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
                    Assert.Fail(sMessage);
                }

                _rt.pBookingResult.RowID = iBookingRID ?? 0;
                _rt.pBookingTravelPkgResult.RowID = _rtnListBookingTravelPackage[0].RowID;
                _rt.pBookingTravelPkgResult.wRemark = "After UnitTest update";
                _rt.pBookingTravelPkgResult.wOldBookingStatus = _rt.pBookingTravelPkgResult.wOldBookingStatus == null ? _rt.pBookingTravelPkgResult.wBookingStatus : _rt.pBookingTravelPkgResult.wOldBookingStatus;

                _rtnList = __info.ActionBookingTravelPackage(_rt, ActionType.UPDATE, ref iBookingRID, ref iTravelPackageRowID, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0) {
                    sMessage = "Update Failed. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                               TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
                    Assert.Fail(sMessage);
                }

                _rtnList = __info.ActionBookingTravelPackage(_rt, ActionType.DELETE, ref iBookingRID, ref iTravelPackageRowID, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0) {
                    sMessage = "Delete Failed. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                               TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionBookingTravelPackageResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test]
        public void GetBookingTravelPackageByBookingRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingTravelPackageByBookingRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingTravelPackageByBookingRidResult> _rtnList = __info.GetBookingTravelPackageByBookingRid(JsonConvert.DeserializeObject<GetBookingTravelPkgByBookingRidRt>(_t.wInputJson), ref _rtnMsg);


                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingTravelPackageByBookingRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wBookingStatus == null || _rtnList[0].wPaymentMethod == null || _rtnList[0].wCurrCode == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingTravelPackageByBookingRid] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }


            /*
              * Commented by Robbie
              * As there are extended field in GetBookingTravelPackageResult and not query from stored procedure [spq].[GetBookingTravelPackage], the following function always find not matched.

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingTravelPackageResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingTravelPackage", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
              */

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetBookingTravelPackageLstTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingTravelPackageLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingTravelPackageLstResult> _rtnList = __info.GetBookingTravelPackageLst(JsonConvert.DeserializeObject<GetBookingTravelPkgLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingTravelPackageLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wBookingStatus == null || _rtnList[0].wPaymentMethod == null || _rtnList[0].wCurrCode == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingTravelPackageLst] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            /*  
              * Commented by Robbie
              * As there are extended field in GetBookingTravelPackageLstResult and not query from stored procedure [spq].[GetBookingTravelPackageLst], the following function always find not matched.

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingTravelPackageLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingTravelPackageLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
            */

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //新加的test 需往 CRM.util.mUnitTest表添加記錄供測試
        [Test]
        public void GetTravelPackageTypeLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTravelPackageTypeLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTravelPackageTypeLstResult> _rtnList = __info.GetTravelPackageTypeLst(JsonConvert.DeserializeObject<GetTravelPackageTypeLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetTravelPackageTypeLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
        #endregion

        #region 餐廳
        //表eBookingRestaurant 新加字段wCurrCode，需修改wInputJson中對應pBookingRestaurantResult的參數
        [Test]
        public void ActionBookingRestaurantTest() {

            int iTestCaseSeqNo = 0;
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingRestaurant").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            // To test insert -> update -> delete 
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rt = new ActionBookingRestaurantRt();
                _rt = JsonConvert.DeserializeObject<ActionBookingRestaurantRt>(_t.wInputJson);

                _rt.pBookingRestaurantResult.wCrtDt = DateTime.Now;
                _rt.pBookingRestaurantResult.wUpdDt = DateTime.Now;

                long iBookingID = 0;
                long? iBookingRID = 0;
                long? iBookingResturantID = 0;
                string iRefNo = "";
                int? iErrorCode = 0;

                List<ActionBookingRestaurantResult> _rtnList = __info.ActionBookingRestaurant(_rt, ActionType.INSERT, iBookingID, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingResturantID, ref iRefNo);
                if (iErrorCode != 0) {

                    sMessage = "Insert Failed. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                var _rtGetBookingRestaurant = new GetBookingRestaurantByBookingRidRt();
                _rtGetBookingRestaurant.pBookingRid = iBookingRID ?? 0;

                // To get RowID of newly insert BookingPrivatePlane for updating and deleting 
                List<GetBookingRestaurantByBookingRidResult> _rtnListBookingRestaurant = __info.GetBookingRestaurantByBookingRid(_rtGetBookingRestaurant, ref _rtnMsg);
                if (_rtnListBookingRestaurant.Count == 0) {
                    sMessage = "Booking Resturant cannot be found";
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);

                }
                _rt.pBookingResult.RowID = iBookingRID ?? 0;
                _rt.pBookingRestaurantResult.wBookingRid = iBookingRID ?? 0;
                _rt.pBookingRestaurantResult.RowID = _rtnListBookingRestaurant[0].RowID;
                _rt.pBookingRestaurantResult.wOldBookingStatus = _rt.pBookingRestaurantResult.wOldBookingStatus ?? _rt.pBookingRestaurantResult.wBookingStatus;

                _rtnList = __info.ActionBookingRestaurant(_rt, ActionType.UPDATE, iBookingID, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingResturantID, ref iRefNo);
                if (iErrorCode != 0) {

                    sMessage = "Update Failed. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                _rtnList = __info.ActionBookingRestaurant(_rt, ActionType.DELETE, iBookingID, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingResturantID, ref iRefNo);
                if (iErrorCode != 0) {
                    sMessage = "Delete Failed. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");


            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionBookingRestaurantResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //新加的test。需往CRM.util.mUnitTest添加記錄供測試
        [Test]
        public void GetBookingRestaurantByBookingRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingRestaurantByBookingRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingRestaurantByBookingRidResult> _rtnList = __info.GetBookingRestaurantByBookingRid(JsonConvert.DeserializeObject<GetBookingRestaurantByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingRestaurantByBookingRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL. 
                if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wBookingStatus == null || _rtnList[0].wAgentCode_Display == null || _rtnList[0].wRefNo == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingRestaurantByBookingRid] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            /*
              * Commented by Robbie
              * As there are extended field in GetBookingRestaurantByBookingRidRt and not query from stored procedure [spq].[GetBookingRestaurantByBookingRid], the following function always find not matched.

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingRestaurantByBookingRidRt)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingRestaurantByBookingRid", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
                */
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //新加的test。需往CRM.util.mUnitTest添加記錄供測試
        [Test]
        public void GetBookingRestaurantByTravelPkgRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingRestaurantByTravelPkgRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingRestaurantByTravelPkgRidResult> _rtnList = __info.GetBookingRestaurantByTravelPkgRid(JsonConvert.DeserializeObject<GetBookingRestaurantByTravelPkgRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingRestaurantByTravelPkgRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL. 
                if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wBookingStatus == null || _rtnList[0].wAgentCode_Display == null || _rtnList[0].wRefNo == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingRestaurantByTravelPkgRid] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            /*
              * Commented by Robbie
              * As there are extended field in GetBookingRestaurantByTravelPkgRidRt and not query from stored procedure [spq].[GetBookingRestaurantByTravelPkgRid], the following function always find not matched.

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingRestaurantByTravelPkgRidRt)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingRestaurantByTravelPkgRid", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
                */
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetBookingRestaurantLstTest() {
            int iTestCaseSeqNo = 0;
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingRestaurantLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingRestaurantLstResult> _rtnList = __info.GetBookingRestaurantLst(JsonConvert.DeserializeObject<GetBookingRestaurantLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingRestaurantLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || (_rtnList[0].wRestaurantRid == 0 && (_rtnList[0].wBookingStatus == "C" || _rtnList[0].wBookingStatus == "RF")) || _rtnList[0].wBookingStatus == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingRestaurantLst] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingRestaurantLstResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingRestaurantLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetRestaurantSettingsTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRestaurantSettings_Booking").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRestaurantSettings_BookingResult> _rtnList = __info.GetRestaurantSettings(JsonConvert.DeserializeObject<GetRestaurantSettingsRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetRestaurantSettings_Booking] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                //if (_rtnList[0].RowID == 0 || _rtnList[0].wHotelRid == 0 || _rtnList[0].wRoomBookingRid == 0 || _rtnList[0].wCurrCode == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetRestaurantSettings_Booking] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName,iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            // List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetRestaurantSettings_BookingResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetRestaurantSettings_Booking", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetRestaurantSettingByNameTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRestaurantSettingByName_Booking").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRestaurantSettingByName_BookingResult> _rtnList = __info.GetRestaurantSettingByName(JsonConvert.DeserializeObject<GetRestaurantSettingByNameRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetHotelChangeCheckInList] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                //if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wRoomBookingRid == 0 || _rtnList[0].wCurrCode == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetHotelChangeCheckInList] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName,iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetRestaurantSettingByName_BookingResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetRestaurantSettingByName_Booking", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
        #endregion

        #region 酒店查詢
        //數據結構改變了，新加了字段，重新更新wInputJson的值
        [Test]
        public void ActionHotelBookingRequestTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionHotelBookingRequest").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            // To test insert -> update -> delete 
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rt = new ActionHotelBookingRequestRt();
                _rt = JsonConvert.DeserializeObject<ActionHotelBookingRequestRt>(_t.wInputJson);

                _rt.pHotelRequestResult.wCrtDt = DateTime.Now;
                _rt.pHotelRequestResult.wUpdDt = DateTime.Now;
                _rt.pHotelRequestResult.wRemark = "Unit Test";
                int? iErrorCode = 0;

                List<ActionHotelBookingRequestResult> _rtnList = __info.ActionHotelBookingRequest(_rt, ActionType.INSERT, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0) {
                    sMessage = "Insert Failed. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                        TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                        sMessage));
                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionHotelBookingRequestResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "ActionHotelBookingRequest", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }


        [Test]
        public void GetHotelBookingRequestTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelBookingRequest").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string _rtnMsg = "";
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHotelBookingRequestResult> _rtnList = __info.GetHotelBookingRequest(JsonConvert.DeserializeObject<GetHotelBookingRequestRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage
                         ));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetHotelBookingRequest] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                //if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wRoomBookingRid == 0 || _rtnList[0].wCurrCode == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetHotelBookingRequest] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName,iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                //       sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelBookingRequestResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelBookingRequest", "CRM"), new List<string> { "wBookingRowID" });

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //GetAssignedRoomBookingDetailsRt 中由原來 pHotelRequestId--》pHotelRequestRid，返回結果無記錄，更改wInputJson中的參數為相應pHotelRequestRid
        [Test]
        public void GetAssignedRoomBookingDetailsTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAssignedRoomBookingDetails").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                DateTime dtStart = DateTime.Now;
                string sMessage = "";
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAssignedRoomBookingDetailsResult> _rtnList = __info.GetAssignedRoomBookingDetails(JsonConvert.DeserializeObject<GetAssignedRoomBookingDetailsRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage
                         ));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetAssignedRoomBookingDetails] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                if (_rtnList[0].RowID == 0 || _rtnList[0].wStatus == null || _rtnList[0].HotelRid == 0) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetAssignedRoomBookingDetails] is null .";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }



            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //GetAssignedHotelBookingDetailsRt 中由原來 pHotelRequestId--》pHotelRequestRid，返回結果無記錄，更改wInputJson中的參數為相應pHotelRequestRid
        [Test]
        public void GetAssignedHotelBookingDetailsTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAssignedHotelBookingDetails").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                DateTime dtStart = DateTime.Now;
                string sMessage = "";
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAssignedHotelBookingDetailsResult> _rtnList = __info.GetAssignedHotelBookingDetails(JsonConvert.DeserializeObject<GetAssignedHotelBookingDetailsRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetAssignedHotelBookingDetails] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL. 
                if (_rtnList[0].RowID == 0) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetAssignedHotelBookingDetails] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAssignedHotelBookingDetailsResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAssignedHotelBookingDetails", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetServiceCoutnerListByHotelTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetServiceCoutnerListByHotel").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetServiceCoutnerListByHotelResult> _rtnList = __info.GetServiceCoutnerListByHotel(JsonConvert.DeserializeObject<GetServiceCoutnerListByHotelRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage
                         ));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetServiceCoutnerListByHotel] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                //if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wRoomBookingRid == 0 || _rtnList[0].wCurrCode == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetServiceCoutnerListByHotel] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName,iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                //       sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetServiceCoutnerListByHotelResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetServiceCoutnerListByHotel", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetHotelRequestPriorityHotelsTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelRequestPriorityHotels").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                DateTime dtStart = DateTime.Now;
                string sMessage = "";
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHotelRequestPriorityHotelsResult> _rtnList = __info.GetHotelRequestPriorityHotels(JsonConvert.DeserializeObject<GetHotelRequestPriorityHotelsRt>(_t.wInputJson), ref _rtnMsg);


                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetHotelRequestPriorityHotels] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL. 
                if (_rtnList[0].RowID == 0) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetHotelRequestPriorityHotels] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelRequestPriorityHotelsResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelRequestPriorityHotels", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //wInputJson中的參數將pwHotelRequestID——》pHotelRequestRid、pwCodes——》pCodes、pwLangCd——》pLangCd
        [Test]
        public void GetHotelRequestDtlTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelRequestDtl").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                DateTime dtStart = DateTime.Now;
                string sMessage = "";
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHotelRequestDtlResult> _rtnList = __info.GetHotelRequestDtl(JsonConvert.DeserializeObject<GetHotelRequestDtlRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetHotelRequestDtl] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL. 
                if (_rtnList[0].RowID == 0 || _rtnList[0].wHotelRid == 0 || _rtnList[0].wHotelCode == null || _rtnList[0].wHotelCode == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetTravelInvoiceByBookingId] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelRequestDtlResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelRequestDtl", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //新test，需往表CRM.util.mUnitTest添加記錄供測試
        [Test]
        public void GetHotelRequestDtlLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelRequestDtlLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                DateTime dtStart = DateTime.Now;
                string sMessage = "";
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHotelRequestDtlLstResult> _rtnList = __info.GetHotelRequestDtlLst(JsonConvert.DeserializeObject<GetHotelRequestDtlLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetHotelRequestDtlLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelRequestDtlResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelRequestDtl", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //CRM.util.mUnitTest表相應的記錄應提供3種操作類型（新增、更新、刪除）供測試
        [Test]
        public void SetHotelRequestDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetHotelRequestDtl").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                List<SetHotelRequestDtlResult> _rtnList;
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
                    _rtnList = __info.SetHotelRequestDtl(JsonConvert.DeserializeObject<SetHotelRequestDtlRt>(_t.wInputJson), actiontype, ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage
                         ));

                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void SetHotelRequestTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetHotelRequest").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                List<SetHotelRequestResult> _rtnList;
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
                    _rtnList = __info.SetHotelRequest(JsonConvert.DeserializeObject<SetHotelRequestRt>(_t.wInputJson), actiontype, ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage
                         ));

                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetAssignedRoomTaskSheetLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAssignedRoomTaskSheetLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                DateTime dtStart = DateTime.Now;
                string sMessage = "";
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAssignedRoomTaskSheetLstResult> _rtnList = __info.GetAssignedRoomTaskSheetLst(JsonConvert.DeserializeObject<GetAssignedRoomTaskSheetLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage
                         ));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetAssignedRoomTaskSheetLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAssignedRoomTaskSheetLstResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAssignedRoomTaskSheetLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //GetLockServiceCounterForHotelRequestRt 中由原來 wHotelRequestRid--》pHotelRequestRid，返回結果無記錄，更改wInputJson中的參數為相應pHotelRequestRid
        [Test]
        public void GetLockServiceCounterForHotelRequestTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetLockServiceCounterForHotelRequest").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                DateTime dtStart = DateTime.Now;
                string sMessage = "";
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetLockServiceCounterForHotelRequestResult> _rtnList = __info.GetLockServiceCounterForHotelRequest(JsonConvert.DeserializeObject<GetLockServiceCounterForHotelRequestRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage
                         ));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetLockServiceCounterForHotelRequest] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetLockServiceCounterForHotelRequestResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetLockServiceCounterForHotelRequest", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void SetLockServiceCounterForHotelRequestTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetLockServiceCounterForHotelRequest").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                List<SetLockServiceCounterForHotelRequestResult> _rtnList;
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
                    _rtnList = __info.SetLockServiceCounterForHotelRequest(JsonConvert.DeserializeObject<SetLockServiceCounterForHotelRequestRt>(_t.wInputJson), actiontype, ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage
                         ));

                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
        #endregion

        #region 酒店
        [Test]
        public void ActionBookingHotelTest() {
            int iTestCaseSeqNo = 0;
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingHotel").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            // To test insert -> update -> delete 
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rt = new ActionBookingHotelRt();
                _rt = JsonConvert.DeserializeObject<ActionBookingHotelRt>(_t.wInputJson);

                _rt.pBookingHotelResult.wCrtDt = DateTime.Now;
                _rt.pBookingHotelResult.wUpdDt = DateTime.Now;

                long? iBookingRID = 0;
                long? iBookingHotelID = 0;
                int? iErrorCode = 0;

                List<ActionBookingHotelResult> _rtnList = __info.ActionBookingHotel(_rt, ActionType.INSERT, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingHotelID);
                if (iErrorCode != 0) {

                    sMessage = "Insert Failed. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                var _rtGetBookingHotel = new GetBookingHotelByBookingRidRt();
                _rtGetBookingHotel.pBookingHotelRid = iBookingHotelID ?? 0;


                List<GetBookingHotelByBookingRidResult> _rtnListBookingHotel = __info.GetBookingHotelByBookingRid(_rtGetBookingHotel, ref _rtnMsg);
                if (_rtnListBookingHotel.Count == 0) {
                    sMessage = "Booking Hotel cannot be found";
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);

                }
                iBookingRID = _rtnListBookingHotel[0].wBookingRid;
                _rt.pBookingResult.RowID = iBookingRID ?? 0;
                _rt.pBookingHotelResult.wBookingRid = iBookingRID ?? 0;
                _rt.pBookingHotelResult.RowID = iBookingHotelID ?? 0;

                _rtnList = __info.ActionBookingHotel(_rt, ActionType.UPDATE, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingHotelID);
                if (iErrorCode != 0) {

                    sMessage = "Update Failed. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                _rtnList = __info.ActionBookingHotel(_rt, ActionType.DELETE, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingHotelID);
                if (iErrorCode != 0) {
                    sMessage = "Delete Failed. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

        }

        [Test]
        public void GetBookingHotelByBookingRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingHotelByBookingRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingHotelByBookingRidResult> _rtnList = __info.GetBookingHotelByBookingRid(JsonConvert.DeserializeObject<GetBookingHotelByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage
                         ));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingHotelByBookingRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                //if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wRoomBookingRid == 0 || _rtnList[0].wCurrCode == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingHotelByBookingRid] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName,iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                //       sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingHotelByBookingRidResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingHotelByBookingRid", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetBookingRoomByBookingHotelRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoomBookingLstByHotelRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingRoomByBookingHotelRidResult> _rtnList = __info.GetBookingRoomByBookingHotelRid(JsonConvert.DeserializeObject<GetBookingRoomByBookingHotelRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage
                         ));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingRoomByBookingHotelRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingRoomByBookingHotelRidResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingRoomByBookingHotelRid", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetHotelBookingsByRequestRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelBookingsByRequestRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHotelBookingsByRequestRidResult> _rtnList = __info.GetHotelBookingsByRequestRid(JsonConvert.DeserializeObject<GetHotelBookingsByRequestRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetHotelBookingsByRequestRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                //if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wRoomBookingRid == 0 || _rtnList[0].wCurrCode == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetHotelBookingsByRequestRid] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName,iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelBookingsByRequestRidResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelBookingsByRequestRid", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetBookingHotelLstTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingHotelLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingHotelLstResult> _rtnList = __info.GetBookingHotelLst(JsonConvert.DeserializeObject<GetBookingHotelLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingHotelLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].wBookingStatus == null || _rtnList[0].wPaymentMethod == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingHotelLst] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingHotelLstResult)),
                           RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingHotelLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
        #endregion

        #region 房間
        //數據結構發生改變，需改變wInputJson的參數結構
        [Test]
        public void ActionRoomBookingDetailsTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionRoomBookingDetail").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string _rtnMsg = "";
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                Stopwatch _sw = Stopwatch.StartNew();
                var _rt = new ActionRoomBookingDetailsRt();
                _rt = JsonConvert.DeserializeObject<ActionRoomBookingDetailsRt>(_t.wInputJson);

                long? pBookingRoomID = 0;
                long? pBookingRID = 0;
                int? seqNo = 0;
                int? iErrorCode = 0;

                List<ActionRoomBookingDetailsResult> _rtnList = __info.ActionRoomBookingDetails(_rt, 0, ActionType.INSERT, ref iErrorCode, ref _rtnMsg, ref pBookingRoomID, ref pBookingRID, ref seqNo);
                if (iErrorCode != 0) {
                    sMessage = "Insert Failed. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                      TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                //"pSetRoomBookingDetailsResult" get RowID
                //"pBookingResult"
                //"pSetHotelCheckInResult"
                _rt.pBookingResult.RowID = pBookingRID ?? 0;
                _rt.pRoomBookingResult.RowID = pBookingRoomID ?? 0;
                _rt.pRoomBookingResult.wBookingRid = pBookingRID ?? 0;


                // To get RowID from eBookingFerry
                var _rtGetHotelCheckIn = new GetHotelDailyCheckInRecordByRoombookingIdRt();
                _rtGetHotelCheckIn.pBookingRoomRid = pBookingRoomID ?? 0;


                List<GetHotelDailyCheckInRecordByRoombookingIdResult> _rtnListHotelCheckIn = __info.GetHotelDailyCheckInRecordByRoombookingId(_rtGetHotelCheckIn, ref _rtnMsg);

                for (int i = 0; i < _rt.pHotelDailyCheckInLst.Count; i++) {

                    _rt.pHotelDailyCheckInLst[i].wRoomBookingRid = pBookingRoomID ?? 0;

                    for (int j = 0; j < _rtnListHotelCheckIn.Count; j++)
                        if (_rt.pHotelDailyCheckInLst[i].wBookingDate == _rtnListHotelCheckIn[i].wBookingDate)
                            _rt.pHotelDailyCheckInLst[i].RowID = _rtnListHotelCheckIn[i].RowID;
                }


                _rt.pRoomBookingResult.wRemark = "After Unit test update";
                _rtnList = __info.ActionRoomBookingDetails(_rt, pBookingRoomID ?? 0, ActionType.UPDATE, ref iErrorCode, ref _rtnMsg, ref pBookingRoomID, ref pBookingRID, ref seqNo);

                if (iErrorCode != 0) {
                    sMessage = "Update Failed. Message " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                      TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);

                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionRoomBookingDetailsResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "ActionRoomBookingDetails", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test]
        public void GetBookingRoomByBookingRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoomBookingDetails").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                DateTime dtStart = DateTime.Now;
                string sMessage = "";
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingRoomByBookingRidResult> _rtnList = __info.GetBookingRoomByBookingRid(JsonConvert.DeserializeObject<GetBookingRoomByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage
                         ));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingRoomByBookingRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wBookingStatus == null || _rtnList[0].wHotelRoomRid == 0 || _rtnList[0].wStartDate == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingRoomByBookingRid] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingRoomByBookingRidResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingRoomByBookingRid", "CRM"), new List<string> { "wHints", "wHotelRoomCodeAndName" });

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetBookingRoomLstTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoomBookingLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                DateTime dtStart = DateTime.Now;
                string sMessage = "";
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingRoomLstResult> _rtnList = __info.GetBookingRoomLst(JsonConvert.DeserializeObject<GetBookingRoomLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage
                         ));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingRoomLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingRoomLstResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingRoomLst", "CRM"), new List<string> { "wHints", "wHotelRoomCodeAndName" });

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //GetRoomExpensesByRoomBookingIdRt 參數由pwBookingId--》pBookingRid，需更改wInputJson傳入的參數名
        [Test]
        public void GetRoomExpensesByRoomBookingIdTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoomExpensesByRoomBookingId").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRoomExpensesByRoomBookingIdResult> _rtnList = __info.GetRoomExpensesByRoomBookingId(JsonConvert.DeserializeObject<GetRoomExpensesByRoomBookingIdRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetRoomExpensesByRoomBookingId] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetRoomExpensesByRoomBookingId] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetRoomExpensesByRoomBookingIdResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetRoomExpensesByRoomBookingId", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //將CRM.util.mUnitTest 中 wFunctionName=GetHotelChangeCheckInListByRoomBookingRId 改為wFunctionName=N'GetHotelChangeCheckInListByRoomBookingRid'
        [Test]
        public void GetHotelChangeCheckInListByRoomBookingRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelChangeCheckInListByRoomBookingRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                DateTime dtStart = DateTime.Now;
                string sMessage = "";
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHotelChangeCheckInListByRoomBookingRIdResult> _rtnList = __info.GetHotelChangeCheckInListByRoomBookingRid(JsonConvert.DeserializeObject<GetHotelChangeCheckInListByRoomBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage
                         ));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetHotelChangeCheckInListByRoomBookingRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                if (_rtnList[0].RowID == 0 || _rtnList[0].wRoomBookingRid == 0 || _rtnList[0].wAction == null || _rtnList[0].wAllotmentName == null || _rtnList[0].wCheckInDate == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetHotelChangeCheckInListByRoomBookingRid] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelChangeCheckInListByRoomBookingRidResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelChangeCheckInListByRoomBookingRid", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetRoomAllotmentDailyRecordTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoomAllotmentDailyRecord").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRoomAllotmentDailyRecordResult> _rtnList = __info.GetRoomAllotmentDailyRecord(JsonConvert.DeserializeObject<GetRoomAllotmentDailyRecordRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage
                         ));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetRoomAllotmentDailyRecord] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                //if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wRoomBookingRid == 0 || _rtnList[0].wCurrCode == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetRoomAllotmentDailyRecord] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName,iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                //       sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetRoomAllotmentDailyRecordResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetRoomAllotmentDailyRecord", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void SetRoomAllotmentDailyRecordTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetRoomAllotmentDailyRecord").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                List<SetRoomAllotmentDailyRecordResult> _rtnList;
                DateTime dtStart = DateTime.Now;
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
                    _rtnList = __info.SetRoomAllotmentDailyRecord(JsonConvert.DeserializeObject<SetRoomAllotmentDailyRecordRt>(_t.wInputJson), actiontype, ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage
                         ));

                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetHotelAllotmentDailyRecordTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelAllotmentDailyRecord").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHotelAllotmentDailyRecordResult> _rtnList = __info.GetHotelAllotmentDailyRecord(JsonConvert.DeserializeObject<GetHotelAllotmentDailyRecordRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage
                         ));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetHotelAllotmentDailyRecord] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                //if (_rtnList[0].RowID == 0 || _rtnList[0].wDate == null || _rtnList[0].wCreatedByCName == null || _rtnList[0].wName == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetHotelAllotmentDailyRecord] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName,iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                //       sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelAllotmentDailyRecordResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelAllotmentDailyRecord", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //參數名發生變化，修改CRM.util.mUnitTest對應記錄，將wInputJson中的類型 pwRoomRid--》pRoomRid、pwAllotmentGroupId--》pAllotmentGroupId、pwStartDate--》pStartDate、pwEndDate--》pEndDate
        [Test]
        public void GetRoomPricingDetailsByRoomIdAllotmentIdTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoomPricingDetailsByRoomIdAllotmentId").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                DateTime dtStart = DateTime.Now;
                string sMessage = "";
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRoomPricingDetailsByRoomIdAllotmentIdResult> _rtnList = __info.GetRoomPricingDetailsByRoomIdAllotmentId(JsonConvert.DeserializeObject<GetRoomPricingDetailsByRoomIdAllotmentIdRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage
                         ));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetRoomPricingDetailsByRoomIdAllotmentId] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL.
                if (_rtnList[0].wRoomRid == 0 || _rtnList[0].wAllotmentGroupRid == 0) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetRoomPricingDetailsByRoomIdAllotmentId] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetRoomPricingDetailsByRoomIdAllotmentIdResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetRoomPricingDetailsByRoomIdAllotmentId", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetHotelDailyCheckInRecordByRoombookingIdTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelDailyCheckInRecordByRoombookingId").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                DateTime dtStart = DateTime.Now;
                string sMessage = "";
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHotelDailyCheckInRecordByRoombookingIdResult> _rtnList = __info.GetHotelDailyCheckInRecordByRoombookingId(JsonConvert.DeserializeObject<GetHotelDailyCheckInRecordByRoombookingIdRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage
                         ));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetHotelDailyCheckInRecordByRoombookingId] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                if (_rtnList[0].RowID == 0 || _rtnList[0].wRoomBookingRid == 0 || _rtnList[0].wAllotmentGroupRid == 0 || _rtnList[0].wRoomBookingRid == 0 || _rtnList[0].wBookingDate == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetHotelDailyCheckInRecordByRoombookingId] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelDailyCheckInRecordByRoombookingIdResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelDailyCheckInRecordByRoombookingId", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetRoomAllotmentNoServiceCounterTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoomAllotmentNoServiceCounter").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                DateTime dtStart = DateTime.Now;
                string sMessage = "";
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRoomAllotmentNotServiceCounter_BookingResult> _rtnList = __info.GetRoomAllotmentNoServiceCounter(JsonConvert.DeserializeObject<GetRoomAllotmentRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage
                         ));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetRoomAllotmentNoServiceCounter] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetRoomAllotmentNoServiceCounterResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetRoomAllotmentNoServiceCounter", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetHotelRoomTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelRoom").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                DateTime dtStart = DateTime.Now;
                string sMessage = "";
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHotelRoom_BookingResult> _rtnList = __info.GetHotelRoom(JsonConvert.DeserializeObject<GetHotelRoomRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage
                         ));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetHotelRoom] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelRoomResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelRoom", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetRoomAllotmentTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoomAllotment").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                DateTime dtStart = DateTime.Now;
                string sMessage = "";
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRoomAllotment_BookingResult> _rtnList = __info.GetRoomAllotment(JsonConvert.DeserializeObject<GetRoomAllotmentRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage
                         ));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetRoomAllotment] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetRoomAllotmentResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetRoomAllotment", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetServiceCounterTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetServiceCounter").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                DateTime dtStart = DateTime.Now;
                string sMessage = "";
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetServiceCounter_BookingResult> _rtnList = __info.GetServiceCounter(JsonConvert.DeserializeObject<GetServiceCounterRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage
                         ));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetServiceCounter] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetServiceCounterResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetServiceCounter", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void CheckRoomNoTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "CheckRoomNo").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                DateTime dtStart = DateTime.Now;
                string sMessage = "";
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRoomNoResult> _rtnList = __info.CheckRoomNo(JsonConvert.DeserializeObject<GetRoomNoRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage
                         ));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[CheckRoomNo] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetRoomNoResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "CheckRoomNo", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetRoomKeyPasscodeTest() {

            int iTestCaseSeqNo = 0;
            DateTime dtStart = DateTime.Now;
            string sMessage = "";
            Stopwatch _sw = Stopwatch.StartNew();

            var _rtnList = __info.GetRoomKeyPasscode();
            if (string.IsNullOrEmpty(_rtnList.ToString())) {
                sMessage = "There is no result output from Stored Procedure [spq].[GetRoomKeyPasscode] by testing input.";

                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                   TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, "", JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                Assert.Fail(sMessage);
            }

            sMessage = "Test case is passed";
            __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, "", JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            Assert.Pass("Passed ");
        }

        [Test]
        public void GetHotelDailyCheckInLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelDailyCheckInLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                DateTime dtStart = DateTime.Now;
                string sMessage = "";
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHotelDailyCheckInRecordResult> _rtnList = __info.GetHotelDailyCheckInLst(JsonConvert.DeserializeObject<GetHotelDailyCheckInRecordListRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetHotelDailyCheckInLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL. 
                if (_rtnList[0].RowID == 0 || _rtnList[0].wHotelRid == 0 || _rtnList[0].wBookingDate == null || _rtnList[0].wRoomBookingRid == 0) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetHotelDailyCheckInLst] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelDailyCheckInRecordResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelDailyCheckInRecord", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void SetHotelDailyCheckInTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetHotelDailyCheckIn").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                List<SetHotelDailyCheckInRecordResult> _rtnList;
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
                    _rtnList = __info.SetHotelDailyCheckIn(JsonConvert.DeserializeObject<SetHotelDailyCheckInRecordRt>(_t.wInputJson), actiontype, ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
        #endregion

        #region 更改入住日期
        [Test]
        public void ActionHotelChangeCheckInTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionHotelChangeCheckIn").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                ActionHotelChangeCheckInResult _rtn;
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                long? pRoomBookingRid = 0;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope()) {
                    ActionHotelChangeCheckInRt pRt = JsonConvert.DeserializeObject<ActionHotelChangeCheckInRt>(_t.wInputJson);

                    _rtn = __info.ActionHotelChangeCheckIn(pRt, ref _errCode, ref _rtnMsg, ref pRoomBookingRid);
                    //lRowID = _rtnList[0].RowID;
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtn), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtn), "Pass", sMessage));

            }

            //__info.ActionHotelChangeCheckIn() 

            //__info.ActionHotelChangeCheckIn
            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(ActionHotelChangeCheckInResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "ActionHotelChangeCheckIn", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

        }

        [Test]
        public void GetHotelChangeByBookingRoomRidTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelChangeByBookingRoomRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                DateTime dtStart = DateTime.Now;
                string sMessage = "";
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHotelChangeDateCheckInByBookingRoomIdResult> _rtnList = __info.GetHotelChangeByBookingRoomRid(JsonConvert.DeserializeObject<GetHotelChangeByBookingRoomRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage
                         ));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetHotelChangeByBookingRoomRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wCurrCode == null || _rtnList[0].wAllotmentRid == 0 || _rtnList[0].wStartDate == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetHotelChangeByBookingRoomRid] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelChangeDateCheckInByBookingRoomIdResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelChangeByBookingRoomRid", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetHotelCheckInLstByHotelChangeRidTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelCheckInLstByHotelChangeRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                DateTime dtStart = DateTime.Now;
                string sMessage = "";
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHotelCheckInLstByHotelChangeRidResult> _rtnList = __info.GetHotelCheckInLstByHotelChangeRid(JsonConvert.DeserializeObject<GetHotelCheckInLstByHotelChangeRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage
                         ));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetHotelCheckInLstByHotelChangeRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelCheckInLstByHotelChangeRidResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelCheckInLstByHotelChangeRid", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetHotelChangeCheckInListTest() {
            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelChangeCheckInListResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelChangeCheckInList", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelChangeCheckInList").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                DateTime dtStart = DateTime.Now;
                string sMessage = "";
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHotelChangeCheckInListResult> _rtnList = __info.GetHotelChangeCheckInList(JsonConvert.DeserializeObject<GetHotelChangeCheckInListRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage
                         ));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetHotelChangeCheckInList] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wRoomBookingRid == 0 || _rtnList[0].wCurrCode == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetHotelChangeCheckInList] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelChangeCheckInListResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelChangeCheckInList", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
        #endregion

        #region 乘客
        [Test]
        public void ActionPassengerDetailsTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionPassengerDetails").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                List<ActionPassengerDetailsResult> _rtnList;
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                long? _iBookingRid = 0;
                Stopwatch _sw = Stopwatch.StartNew();

                ActionType actiontype;
                switch (JsonConvert.DeserializeObject<ActionPassengerDetailsRt>(_t.wInputJson).bActionType) {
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
                    _rtnList = __info.ActionPassengerDetails(JsonConvert.DeserializeObject<ActionPassengerDetailsRt>(_t.wInputJson), actiontype, _iBookingRid, ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage
                         ));

                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetPassengerByBookingRidTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPassengerByBookingRid").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPassengerByBookingRidResult> _rtnList = __info.GetPassengerByBookingRid(JsonConvert.DeserializeObject<GetPassengerByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetPassengerByBookingRid] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }
                //Check if key field is NULL.
                if (_rtnList[0].wAirportTravelClass == null || _rtnList[0].RowID == 0 || _rtnList[0].wStatus == null || _rtnList[0].wType == null)
                    Assert.Fail("There are some key field(s) in the output result from Stored Procedure [spq].[GetPassengerByBookingRid] .");

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }


            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPassengerDetailsByBookingId_BookingResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPassengerByBookingRid", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetPassengerDuplicateValuesTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPassengerDuplicateValues").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string _rtnMsg = "";
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPassengerDuplicateValuesResult> _rtnList = __info.GetPassengerDuplicateValues(JsonConvert.DeserializeObject<GetPassengerDuplicateValuesRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetPassengerDuplicateValues] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetPassengerDuplicateValues] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPassengerDuplicateValuesResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPassengerDuplicateValues", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //參數名發生變化，修改CRM.util.mUnitTest對應記錄，將wInputJson中的類型 pwStatus--》pStatus、TicketNo--》pTicketNo
        [Test]
        public void GetPassengerDetailsByAirTicketNoTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPassengerDetailsByAirTicketNo").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPassengerDetailsByAirTicketNoResult> _rtnList = __info.GetPassengerDetailsByAirTicketNo(JsonConvert.DeserializeObject<GetPassengerDetailsByAirTicketNoRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetPassengerDetailsByAirTicketNo] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetPassengerDetailsByAirTicketNo] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPassengerDetailsByAirTicketNoResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPassengerDetailsByAirTicketNo", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //參數名發生變化，修改CRM.util.mUnitTest對應記錄，將wInputJson中的類型 pwStatus--》pStatus、pwType--》pType
        [Test]
        public void GetPassengerDetailListByTypeTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPassengerDetailListByType_Booking").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPassengerDetailListByType_BookingResult> _rtnList = __info.GetPassengerDetailListByType(JsonConvert.DeserializeObject<GetPassengerDetailListByTypeRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetPassengerDetailListByType_Booking] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetPassengerDetailListByType_Booking] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPassengerDetailListByType_BookingResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPassengerDetailListByType_Booking", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void SetPassengerDetailsTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetPassengerDetails").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                List<SetPassengerDetailsResult> _rtnList;
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope()) {
                    _rtnList = __info.SetPassengerDetails(JsonConvert.DeserializeObject<SetPassengerDetailsRt>(_t.wInputJson), ActionType.DELETE, ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetPassengerTravelDocsTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPassengerTravelDocs").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPassengerTravelDocsResult> _rtnList = __info.GetPassengerTravelDocs(JsonConvert.DeserializeObject<GetPassengerTravelDocRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetPassengerTravelDocs] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetPassengerTravelDocs] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPassengerTravelDocsResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPassengerTravelDocs", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetPersonTravelDocListTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPersonTravelDocList").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPersonTravelDocListResult> _rtnList = __info.GetPersonTravelDocList(JsonConvert.DeserializeObject<GetPersonTravelDocListRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetPersonTravelDocList] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                ////Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetPersonTravelDocList] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPersonTravelDocListResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPersonTravelDocList", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void SetPersonTravelDocTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetPersonTravelDoc").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                List<SetPersonTravelDocResult> _rtnList;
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
                    _rtnList = __info.SetPersonTravelDoc(JsonConvert.DeserializeObject<RequestModels.Booking.SetPersonTravelDocRt>(_t.wInputJson), actiontype, ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }


            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetDocumentByRowIdTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDocumentByRowId").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetDocumentByRowIDResult> _rtnList = __info.GetDocumentByRowId(JsonConvert.DeserializeObject<GetDocumentByRowIdRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetDocumentByRowId] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetDocumentByRowIDResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetDocumentByRowId", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //傳入參數，大於nvarchar(MAX)範圍，
        //解決：在SetDocumentRt中pDocumentModel 中的“wFileData”字段值實際無用，用了pByteFile，他們值是一樣的，可以去掉wFileData的字段值，使傳入的參數不會超過最大範圍
        [Test]
        public void SetDocumentTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetDocument").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                List<SetDocumentResult> _rtnList;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope()) {
                    _rtnList = __info.SetDocument(JsonConvert.DeserializeObject<SetDocumentRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetPersonTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPerson").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPerson_BookingResult> _rtnList = __info.GetPerson(JsonConvert.DeserializeObject<GetPersonRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetPerson] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPerson_BookingResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPerson", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetPersonAuthTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPersonAuth").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPersonAuth_BookingResult> _rtnList = __info.GetPersonAuth(JsonConvert.DeserializeObject<GetPersonAuthRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetPersonAuth] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPersonAuth_BookingResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPersonAuth", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetCasinoByPersonTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCasinoByPerson").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCasinoByPersonResult> _rtnList = __info.GetCasinoByPerson(JsonConvert.DeserializeObject<GetCasinoByPersonRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetCasinoByPerson] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetCasinoByPerson] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCasinoByPersonResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCasinoByPerson", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetPriceCostAndHandlingFeeTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPriceCostAndHandlingFee").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPriceCostAndHandlingFeeResult> _rtnList = __info.GetPriceCostAndHandlingFee(JsonConvert.DeserializeObject<GetPriceCostAndHandlingFeeRt[]>(_t.wInputJson).FirstOrDefault(), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetPriceCostAndHandlingFee] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                if (_rtnList[0].wAmount == 0 || _rtnList[0].wCharteredAmount == 0 || _rtnList[0].wCharteredCost == 0 || _rtnList[0].wCharteredHandlingFee == 0 || _rtnList[0].wCost == 0 || _rtnList[0].wHandlingFee == 0) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetPriceCostAndHandlingFee] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPriceCostAndHandlingFeeResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPriceCostAndHandlingFee", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
        #endregion

        #region 部門酒店訂房
        [Test]
        public void GetDeptRoomRequestHotelLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDeptRoomRequestHotelLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetDeptRoomRequestHotelLstResult> _rtnList = __info.GetDeptRoomRequestHotelLst(JsonConvert.DeserializeObject<GetDeptRoomRequestHotelLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetDeptRoomRequestHotelLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetDeptRoomRequestHotelLstResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetDeptRoomRequestHotelLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetDeptRoomRequestSummaryLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDeptRoomRequestSummaryLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetDeptRoomRequestSummaryLstResult> _rtnList = __info.GetDeptRoomRequestSummaryLst(JsonConvert.DeserializeObject<GetDeptRoomRequestSummaryLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetDeptRoomRequestSummaryLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetDeptRoomRequestSummaryLstResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetDeptRoomRequestSummaryLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //往CRM.util.mUnitTest添加記錄測試時，需添加增、刪、改的3種類型記錄以供測試
        //SetDeptRequsetRoomRt參數加多了wIsCancel、wIsNewReqRoom，在wInputJson要為這兩值賦值
        [Test]
        public void SetDeptRequsetRoomTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetDeptRequsetRoom").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                List<SetDeptRequsetRoomResult> _rtnList;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope()) {
                    _rtnList = __info.SetDeptRequsetRoom(JsonConvert.DeserializeObject<RequestModels.Booking.SetDeptRequsetRoomRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }


            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //往CRM.util.mUnitTest添加記錄測試時，需添加增、刪、改的3種類型記錄以供測試
        [Test]
        public void SetDeptResponseRoomTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetDeptResponseRoom").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                List<SetDeptResponseRoomResult> _rtnList;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope()) {
                    _rtnList = __info.SetDeptResponseRoom(JsonConvert.DeserializeObject<RequestModels.Booking.SetDeptResponseRoomRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }


            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //GetDeptRequestRoomLstRt參數改變了名字，需改變表CRM.util.mUnitTest對應pFilterXML--》pXMLFilter
        [Test]
        public void GetDeptRequestRoomLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDeptRequestRoomLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetDeptRequestRoomLstResult> _rtnList = __info.GetDeptRequestRoomLst(JsonConvert.DeserializeObject<GetDeptRequestRoomLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetDeptRequestRoomLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetDeptRequestRoomLstResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetDeptRequestRoomLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetDeptResponseRoomLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDeptResponseRoomLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetDeptResponseRoomLstResult> _rtnList = __info.GetDeptResponseRoomLst(JsonConvert.DeserializeObject<GetDeptResponseRoomLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetDeptResponseRoomLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetDeptResponseRoomLstResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetDeptResponseRoomLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetDeptRoomCalendarSummaryTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDeptRoomCalendarSummary").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetDeptRoomCalendarSummaryResult> _rtnList = __info.GetDeptRoomCalendarSummary(JsonConvert.DeserializeObject<GetDeptRoomCalendarSummaryRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetDeptRoomCalendarSummary] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetDeptRoomCalendarSummaryResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetDeptRoomCalendarSummary", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetEventCalendarSummaryTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetEventCalendarSummary").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetEventCalendarSummaryResult> _rtnList = __info.GetEventCalendarSummary(JsonConvert.DeserializeObject<GetEventCalendarSummaryRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetEventCalendarSummary] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetEventCalendarSummaryResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetEventCalendarSummary", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetRollingAndWinLossForThreeMonthTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRollingAndWinLossForThreeMonth").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRollingAndWinLossForThreeMonthResult> _rtnList = __info.GetRollingAndWinLossForThreeMonth(JsonConvert.DeserializeObject<GetRollingAndWinLossForThreeMonthRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetRollingAndWinLossForThreeMonth] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetRollingAndWinLossForThreeMonthResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetRollingAndWinLossForThreeMonth", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetAgentIdentityTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentIdentity").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentIdentityResult> _rtnList = __info.GetAgentIdentity(JsonConvert.DeserializeObject<GetAgentIdentityRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetAgentIdentity] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAgentIdentityResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAgentIdentity", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test]
        //public void GetDeptRequestRoomByRowIdTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDeptRequestRoomByRowId").ToList();
        //    if (_tcl.Count == 0)
        //        Assert.Fail("There is no corresponding record");
        //    int iTestCaseSeqNo = 0;
        //    foreach (TestCaseModel _t in _tcl) {
        //        iTestCaseSeqNo++;
        //        string sMessage = "";
        //        DateTime dtStart = DateTime.Now;
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetDeptRequestRoomByRowIdResult> _rtnList = __info.GetDeptRequestRoomByRowId(JsonConvert.DeserializeObject<GetDeptRequestRoomByRowIdRt>(_t.wInputJson), ref _rtnMsg);

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
        //            // Create a test result object to list  
        //            sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
        //            __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
        //                 TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

        //            Assert.Fail(sMessage);
        //        }

        //        if (_rtnList.Count == 0) {
        //            sMessage = "There is no result output from Stored Procedure [spq].[GetDeptRequestRoomByRowId] by testing input.";

        //            __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
        //               TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
        //            Assert.Fail(sMessage);
        //        }

        //        sMessage = "Test case is passed";
        //        __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
        //                   TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


        //    }

        //    //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetDeptRequestRoomByRowIdResult)),
        //    //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetDeptRequestRoomByRowId", "CRM"), new List<string>());

        //    //if (_mismatchColList.Count() > 0)
        //    //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        [Test]
        public void GetDeptReqRoomHotelDailyLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDeptReqRoomHotelDailyLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetDeptReqRoomHotelDailyLstResult> _rtnList = __info.GetDeptReqRoomHotelDailyLst(JsonConvert.DeserializeObject<GetDeptReqRoomHotelDailyLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetDeptReqRoomHotelDailyLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetDeptReqRoomHotelDailyLstResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetDeptReqRoomHotelDailyLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
        #endregion

        #region Cash Transfer
        [Test]
        public void ActionCashTransferTest() {
            int iTestCaseSeqNo = 0;
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionCashTransfer").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            // To test insert -> update -> delete 
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                var _rt = new ActionCashTransferRt();
                _rt = JsonConvert.DeserializeObject<ActionCashTransferRt>(_t.wInputJson);

                _rt.pCashTransferResult.wCrtDt = DateTime.Now;
                _rt.pCashTransferResult.wUpdDt = DateTime.Now;

                long? iCashTransferRid = 0;
                string iTransferGUID = string.Empty;
                int? iErrorCode = 0;

                _rt.pCashTransferResult.RecordState = "I";
                _rt.pCashTransferDtlLst?.ForEach(obj => obj.RecordState = "I");


                List<ActionCashTransferResult> _rtnList = __info.ActionCashTransfer(_rt, ref iCashTransferRid, ref iTransferGUID, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0) {

                    sMessage = "Insert Failed. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                var _rtGetCashTransfer = new GetCashTransferRt();
                _rtGetCashTransfer.pRowID = iCashTransferRid ?? 0;


                List<GetCashTransferResult> _rtnListCashTransfer = __info.GetCashTransfer(_rtGetCashTransfer, ref _rtnMsg);
                if (_rtnListCashTransfer.Count == 0) {
                    sMessage = "CashTransfer cannot be found";
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);

                }

                _rt.pCashTransferResult.RowID = iCashTransferRid ?? 0;
                _rt.pCashTransferResult.wRefNo = _rtnListCashTransfer[0].wRefNo;
                _rt.pCashTransferResult.RecordState = "U";
                if (_rt.pCashTransferDtlLst != null) {
                    _rt.pCashTransferDtlLst.ForEach(obj => obj.wCashTransferRid = iCashTransferRid ?? 0);
                    _rt.pCashTransferDtlLst.ForEach(obj => obj.RecordState = "U");
                }

                _rtnList = __info.ActionCashTransfer(_rt, ref iCashTransferRid, ref iTransferGUID, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0) {

                    sMessage = "Update Failed. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                _rt.pCashTransferResult.RecordState = "D";
                _rt.pCashTransferDtlLst?.ForEach(obj => obj.RecordState = "D");

                _rtnList = __info.ActionCashTransfer(_rt, ref iCashTransferRid, ref iTransferGUID, ref iErrorCode, ref _rtnMsg);
                if (iErrorCode != 0) {
                    sMessage = "Delete Failed. Message = " + _rtnMsg;
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void SetCashTransferTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetCashTransfer").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                List<SetCashTransferResult> _rtnList;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope()) {
                    _rtnList = __info.SetCashTransfer(JsonConvert.DeserializeObject<RequestModels.Booking.SetCashTransferRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }


            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetCashTransferTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCashTransfer").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCashTransferResult> _rtnList = __info.GetCashTransfer(JsonConvert.DeserializeObject<GetCashTransferRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetCashTransfer] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCashTransferResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCashTransfer", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetCashTransferDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCashTransferDtl").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCashTransferDtlResult> _rtnList = __info.GetCashTransferDtl(JsonConvert.DeserializeObject<GetCashTransferDtlRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetCashTransferDtl] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCashTransferDtlResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCashTransferDtl", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetCashTransferLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCashTransferLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCashTransferLstResult> _rtnList = __info.GetCashTransferLst(JsonConvert.DeserializeObject<GetCashTransferLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetCashTransferLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCashTransferLstResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCashTransferLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetCashTransferDtlLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCashTransferDtlLst").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCashTransferDtlLstResult> _rtnList = __info.GetCashTransferDtlLst(JsonConvert.DeserializeObject<GetCashTransferDtlLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetCashTransferDtlLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCashTransferDtlLstResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCashTransferDtlLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void SetCashTransferDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetCashTransferDtl").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                List<SetCashTransferDtlResult> _rtnList;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope()) {
                    _rtnList = __info.SetCashTransferDtl(JsonConvert.DeserializeObject<RequestModels.Booking.SetCashTransferDtlRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }


            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetBookingByCashTransferTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingByCashTransfer").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBookingByCashTransferResult> _rtnList = __info.GetBookingByCashTransfer(JsonConvert.DeserializeObject<GetBookingByCashTransferRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingByCashTransfer] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetBookingByCashTransferResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetBookingByCashTransfer", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetCashTransferCageDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCashTransferCageDtl").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCashTransferCageDtlResult> _rtnList = __info.GetCashTransferCageDtl(JsonConvert.DeserializeObject<GetCashTransferCageDtlRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetCashTransferCageDtl] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCashTransferCageDtlResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCashTransferCageDtl", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetCashTransferInAgentLstTest() {

            string sMessage = "";
            DateTime dtStart = DateTime.Now;
            string _rtnMsg = "";
            Stopwatch _sw = Stopwatch.StartNew();
            List<GetCashTransferInAgentLstResult> _rtnList = __info.GetCashTransferInAgentLst(ref _rtnMsg);

            if (_rtnMsg.ToUpper() != "OK") {
                // Create a test result object to list  
                sMessage = _rtnMsg;
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                     TestContext.CurrentContext.Test.MethodName, 1, "", JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                Assert.Fail(sMessage);
            }

            if (_rtnList.Count == 0) {
                sMessage = "There is no result output from Stored Procedure [spq].[GetCashTransferInAgentLst] by testing input.";

                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                   TestContext.CurrentContext.Test.MethodName, 1, "", JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                Assert.Fail(sMessage);
            }

            sMessage = "Test case is passed";
            __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, 1, "", JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));




            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCashTransferInAgentLstResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCashTransferInAgentLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: ");
        }

        [Test]
        public void GetCashTransferLst_UserControlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCashTransferLst_UserControl").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCashTransferLst_UserControlResult> _rtnList = __info.GetCashTransferLst_UserControl(JsonConvert.DeserializeObject<GetCashTransferLst_UserControlRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetCashTransferLst_UserControl] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCashTransferLst_UserControlResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCashTransferLst_UserControl", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetAgentChipsByCage_CRMTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentChipsByCage_CRM").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _rtnErrCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentChipsByCage_CRMResult> _rtnList = __info.GetAgentChipsByCage_CRM(JsonConvert.DeserializeObject<GetAgentChipsByCage_CRMRt>(_t.wInputJson), ref _rtnErrCode, ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetAgentChipsByCage_CRM] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAgentChipsByCage_CRMResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAgentChipsByCage_CRM", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetCashTransferByBookingTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCashTransferByBooking").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCashTransferByBookingResult> _rtnList = __info.GetCashTransferByBooking(JsonConvert.DeserializeObject<GetCashTransferByBookingRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetCashTransferByBooking] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCashTransferByBookingResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCashTransferByBooking", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetAgentHoldAmount_ByCurrCode_CRMTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentHoldAmount_ByCurrCode_CRM").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _rtnErrCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentHoldAmount_ByCurrCode_CRMResult> _rtnList = __info.GetAgentHoldAmount_ByCurrCode_CRM(JsonConvert.DeserializeObject<GetAgentHoldAmount_ByCurrCode_CRMRt>(_t.wInputJson), ref _rtnErrCode, ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetAgentHoldAmount_ByCurrCode_CRM] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAgentHoldAmount_ByCurrCode_CRMResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAgentHoldAmount_ByCurrCode_CRM", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        public void GetCashTransferRefNoTest() {

            int iTestCaseSeqNo = 0;
            DateTime dtStart = DateTime.Now;
            string sMessage = "";
            Stopwatch _sw = Stopwatch.StartNew();

            var _rtnList = __info.GetCashTransferRefNo();
            if (string.IsNullOrEmpty(_rtnList.ToString())) {
                sMessage = "There is no result output from Stored Procedure [spq].[GetCashTransferRefNo] by testing input.";

                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                   TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, "", JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                Assert.Fail(sMessage);
            }

            sMessage = "Test case is passed";
            __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, "", JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            Assert.Pass("Passed ");
        }
        #endregion

        [Test]
        public void GetTravelAgencyInvoiceTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTravelAgencyInvoice").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                DateTime dtStart = DateTime.Now;
                string sMessage = "";
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTravelAgencyInvoiceResult> _rtnList = __info.GetTravelAgencyInvoice(JsonConvert.DeserializeObject<GetTravelAgencyInvoiceRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage
                         ));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetTravelAgencyInvoice] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wHotelBookingRid == 0 || _rtnList[0].wTravelAgencyRid == 0 || _rtnList[0].wStartDate == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetTravelAgencyInvoice] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTravelAgencyInvoiceResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTravelAgencyInvoice", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void SetTravelAgencyInvoiceTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetTravelAgencyInvoice").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                List<SetTravelAgencyInvoiceResult> _rtnList;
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

                    _rtnList = __info.SetTravelAgencyInvoice(pRt, actiontype, ref pTravelAgencyRid, ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    //Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage
                         ));

                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetTravelAgencyInvoiceResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetTravelAgencyInvoice", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetTravelAgencyListTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTravelAgencyList_Booking").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTravelAgencyList_BookingResult> _rtnList = __info.GetTravelAgencyList(JsonConvert.DeserializeObject<GetTravelAgencyListRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetTravelAgencyList_Booking] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetTravelAgencyList_Booking] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTravelAgencyList_BookingResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTravelAgencyList_Booking", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetAirportListForBookingTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAirportListForBooking").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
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

        [Test]
        public void GetHotelListTest() {

            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelList").ToList();
            if (_tcl.Count == 0)
                Assert.Fail("There is no corresponding record");
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHotelListResult> _rtnList = __info.GetHotelList(JsonConvert.DeserializeObject<GetHotelListRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage
                         ));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetHotelChangeCheckInList] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                       sMessage));
                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL. 
                //if (_rtnList[0].RowID == 0 || _rtnList[0].wBookingRid == 0 || _rtnList[0].wRoomBookingRid == 0 || _rtnList[0].wCurrCode == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetHotelChangeCheckInList] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName,iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail",
                //       sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelListResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelList", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
    }

}