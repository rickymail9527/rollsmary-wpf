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
            RollsMary.UnitTest.Data.Repository.InitRepository("CRM_DOC");

            if (__testCaseList == null)
                __testCaseList = RollsMary.UnitTest.Data.Repository.GetUnitTestQueryList("", "Booking", "CRM");

            if (__info == null)
                __info = new BookingInfo();

            if (__testresultlist == null)
                __testresultlist = new List<TestResultDtlModel>();
            //if (__sGUIDForTestBatchNo == null)
            //    __sGUIDForTestBatchNo = Guid.NewGuid().ToString();

            //if (RollsMary.UnitTest.Global.Func.TestProcessID == "") {
            //    RollsMary.UnitTest.Global.Func.TestProcessID = Guid.NewGuid().ToString();
            //    __testProcessID = RollsMary.UnitTest.Global.Func.TestProcessID;
            //} else {
            //    __testProcessID = RollsMary.UnitTest.Global.Func.TestProcessID;
            //}
            //__dtTestStartTime = DateTime.Now;

            RollsMary.UnitTest.Global.TestInfo.Init(ref __testProcessID, ref __sGUIDForTestBatchNo, ref __dtTestStartTime, "CRM");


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
            Func.SaveTestResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount, System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString, __testProcessID);
        }
        #endregion

        [Test]
        public void GetBookingTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBooking")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBooking").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBooking(JsonConvert.DeserializeObject<GetBookingRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetVoucherByBookingRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetVoucherByBookingRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVoucherByBookingRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetVoucherByBookingRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetVoucherByBookingRid(JsonConvert.DeserializeObject<GetVoucherByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetVoucherByBookingRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetTicketCollectionByBookingRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetTicketCollectionByBookingRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTicketCollectionByBookingRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetTicketCollectionByBookingRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetTicketCollectionByBookingRid(JsonConvert.DeserializeObject<GetTicketCollectionByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetTicketCollectionByBookingRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        //新加的test 需要往CRM.util.mUnitTest表添加相應的記錄測試
        [Test]
        public void GetTicketCollectionPointTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetTicketCollectionPoint")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTicketCollectionPoint").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetTicketCollectionPoint_BookingResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetTicketCollectionPoint(JsonConvert.DeserializeObject<GetTicketCollectionPointRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetTicketCollectionPoint_BookingResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        //新加的test 需要往CRM.util.mUnitTest表添加相應的記錄測試
        [Test]
        public void GetRouteTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetRoute")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoute").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRoute_BookingResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetRoute(JsonConvert.DeserializeObject<GetRouteRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRoute_BookingResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetAgentAuthList_ByAgentCodeInForPassengerTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentAuthList_ByAgentCodeInForPassenger")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentAuthList_ByAgentCodeInForPassenger").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetAgentAuthList_ByAgentCodeInForPassenger_BookingResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetAgentAuthList_ByAgentCodeInForPassenger(JsonConvert.DeserializeObject<GetAgentAuthList_ByAgentCodeInForPassengerRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAgentAuthList_ByAgentCodeInForPassenger_BookingResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetMUsr_ByIdTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetMUsr_ById")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMUsr_ById").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetMUsr_ById_BookingResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetMUsr_ById(JsonConvert.DeserializeObject<GetMUsr_ByIdRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetMUsr_ById_BookingResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        #region 其他消費
        [Test()]
        public void ActionBookingAdditionalExpensesTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "ActionBookingAdditionalExpenses")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingAdditionalExpenses").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                //    To test insert -> update -> delete 
                //    so no need to add TransactionScope()
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<ActionBookingAdditionalExpensesResult> _rtnList = null;
                    List<GetAdditionalExpenseByBookingRefRidResult> _rtnListAdditionalExpense = null;
                    var _rt = new ActionBookingAdditionalExpensesRt();
                    _rt = JsonConvert.DeserializeObject<ActionBookingAdditionalExpensesRt>(_t.wInputJson);
                    long? iBookingRowID = 0;
                    int? iErrorCode = 0;
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingAdditionalExpenses(_rt, ActionType.INSERT, ref iBookingRowID, ref iErrorCode, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }

                        // To get RowID from eAdditionalExpense for updating and deleting
                        // Get
                        iTestCaseSeqNo++;
                        var _rtAdditionalExpenseByBooking = new GetAdditionalExpenseByBookingRefRidRt();
                        _rtAdditionalExpenseByBooking.pBookingRefRid = iBookingRowID ?? 0;

                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnListAdditionalExpense = __info.GetAdditionalExpenseByBookingRefRid(_rtAdditionalExpenseByBooking, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        _testResultDtlModel = Func.AddToTestResult(_rtnListAdditionalExpense, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }

                        // Update
                        iTestCaseSeqNo++;
                        _rt.pBookingResult.RowID = iBookingRowID ?? 0;
                        _rt.pAdditionalExpenseResult.wBookingRid = iBookingRowID ?? 0;
                        _rt.pAdditionalExpenseResult.RowID = _rtnListAdditionalExpense[0].RowID;
                        _rt.pAdditionalExpenseResult.wRemark = "After UnitTest update";

                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingAdditionalExpenses(_rt, ActionType.UPDATE, ref iBookingRowID, ref iErrorCode, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;

                        }
                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }

                        // Delete
                        iTestCaseSeqNo++;
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingAdditionalExpenses(_rt, ActionType.DELETE, ref iBookingRowID, ref iErrorCode, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }

                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rt, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }


        //新加的test 需要往CRM.util.mUnitTest表添加相應的記錄測試
        [Test]
        public void GetAdditionalExpenseByBookingRefRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAdditionalExpenseByBookingRefRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAdditionalExpenseByBookingRefRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetAdditionalExpenseByBookingRefRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetAdditionalExpenseByBookingRefRid(JsonConvert.DeserializeObject<GetAdditionalExpenseByBookingRefRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAdditionalExpenseByBookingRefRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
            //List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAdditionalExpenseByBookingRefRid").ToList();
            //if (_tcl.Count == 0)
            //    Assert.Fail("There is no corresponding record");
            //foreach (TestCaseModel _t in _tcl) {
            //    string _rtnMsg = "";
            //    string sMessage = "";
            //    Stopwatch _sw = Stopwatch.StartNew();
            //    List<GetAdditionalExpenseByBookingRefRidResult> _rtnList = __info.GetAdditionalExpenseByBookingRefRid(JsonConvert.DeserializeObject<GetAdditionalExpenseByBookingRefRidRt>(_t.wInputJson), ref _rtnMsg);

            //    if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
            //        Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));

            //    if (_rtnList.Count == 0) {
            //        sMessage = "There is no result output from Stored Procedure [spq].[GetAdditionalExpenseByBookingRefRid] by testing input.";
            //        Assert.Fail(sMessage);
            //    }
            //}

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAdditionalExpenseByBookingRefRidResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAdditionalExpenseByBookingRefRid", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            //Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //新加的test 需要往CRM.util.mUnitTest表添加相應的記錄測試
        [Test]
        public void GetAdditionalExpenseByBookingRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAdditionalExpenseByBookingRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAdditionalExpenseByBookingRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetAdditionalExpenseByBookingRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetAdditionalExpenseByBookingRid(JsonConvert.DeserializeObject<GetAdditionalExpenseByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAdditionalExpenseByBookingRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        //新加的test 需要往CRM.util.mUnitTest表添加相應的記錄測試
        [Test]
        public void GetAdditionalExpenseByTravelPkgRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAdditionalExpenseByTravelPkgRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAdditionalExpenseByTravelPkgRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetAdditionalExpenseByTravelPkgRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetAdditionalExpenseByTravelPkgRid(JsonConvert.DeserializeObject<GetAdditionalExpenseByTravelPkgRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAdditionalExpenseByTravelPkgRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetAdditionalExpenseLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAdditionalExpenseLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAdditionalExpenseLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetAdditionalExpenseLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetAdditionalExpenseLst(JsonConvert.DeserializeObject<GetAdditionalExpenseLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAdditionalExpenseLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        //新加的test 需要往CRM.util.mUnitTest表添加相應的記錄測試
        [Test]
        public void GetExpenseTypeTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetExpenseType")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetExpenseType").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetExpenseType_BookingResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetExpenseType(JsonConvert.DeserializeObject<GetExpenseTypeRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetExpenseType_BookingResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        //新加的test 需要往CRM.util.mUnitTest表添加相應的記錄測試
        [Test]
        public void GetExpenseSubtypeTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetExpenseSubtype")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetExpenseSubtype").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetExpenseSubtype_BookingResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetExpenseSubtype(JsonConvert.DeserializeObject<GetExpenseSubtypeRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetExpenseSubtype_BookingResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        //新加的test 需要往CRM.util.mUnitTest表添加相應的記錄測試
        [Test]
        public void GetSpaListTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetSpaList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSpaList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetSpaListResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetSpaList(JsonConvert.DeserializeObject<GetSpaListRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetSpaListResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }
        #endregion

        #region 門票
        [Test()]
        public void ActionBookingShowTicketTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "ActionBookingShowTicket")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingShowTicket").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                //    To test insert -> update -> delete 
                //    so no need to add TransactionScope()
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<ActionBookingShowTicketResult> _rtnList = null;
                    List<GetBookingShowByBookingRidResult> _rtnBookingShowTicket = null;
                    List<GetShowTicketPriceByBookingShowIdResult> _rtnShowTicketPrice = null;
                    var _rt = new ActionBookingShowTicketRt();
                    _rt = JsonConvert.DeserializeObject<ActionBookingShowTicketRt>(_t.wInputJson);

                    _rt.pBookingShowResult.wCrtDt = DateTime.Now;
                    _rt.pBookingShowResult.wUpdDt = DateTime.Now;
                    _rt.pTicketCollectionResult.wCrtDt = DateTime.Now;
                    _rt.pTicketCollectionResult.wUpdDt = DateTime.Now;


                    long? iBookingRID = 0;
                    long? iBookingShowRID = 0;
                    int? iErrorCode = 0;
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingShowTicket(_rt, ActionType.INSERT, 0, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingShowRID);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // To get RowID of newly insert BookingShowTicket for updating and deleting
                        // Get
                        iTestCaseSeqNo++;
                        var _rtGetBookingShowTicket = new GetBookingShowByBookingRidRt();
                        _rtGetBookingShowTicket.pBookingRid = iBookingRID ?? 0;

                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnBookingShowTicket = __info.GetBookingShowByBookingRid(_rtGetBookingShowTicket, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        _testResultDtlModel = Func.AddToTestResult(_rtnBookingShowTicket, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // Update
                        iTestCaseSeqNo++;
                        _rt.pBookingResult.RowID = iBookingRID ?? 0;
                        _rt.pBookingShowResult.RowID = _rtnBookingShowTicket[0].RowID;
                        _rt.pBookingShowResult.wBookingRid = iBookingRID ?? 0;

                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingShowTicket(_rt, ActionType.UPDATE, 0, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingShowRID);
                            _t.wRtnMsg = _rtnMsg;
                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // Get
                        iTestCaseSeqNo++;
                        var _rtGetShowTicketPrice = new GetShowTicketPriceByBookingShowIdRt();
                        _rtGetShowTicketPrice.pBookingShowRid = _rtnBookingShowTicket[0].RowID;

                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnShowTicketPrice = __info.GetShowTicketPriceByBookingShowId(_rtGetShowTicketPrice, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        _testResultDtlModel = Func.AddToTestResult(_rtnShowTicketPrice, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // Delete
                        iTestCaseSeqNo++;
                        foreach (GetShowTicketPriceByBookingShowIdResult _rec in _rt.pShowTicketPriceLst) {
                            _rec.RowID = (_rtnShowTicketPrice.Count() == 0) ? 0 : _rtnShowTicketPrice.FirstOrDefault().RowID;
                        }
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingShowTicket(_rt, ActionType.DELETE, 0, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingShowRID);
                            _t.wRtnMsg = _rtnMsg;
                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rt, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingShowByBookingRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingShowByBookingRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingShowByBookingRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingShowByBookingRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingShowByBookingRid(JsonConvert.DeserializeObject<GetBookingShowByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingShowByBookingRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingShowByTravelPkgRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingShowByTravelPkgRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingShowByTravelPkgRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingShowByTravelPkgRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingShowByTravelPkgRid(JsonConvert.DeserializeObject<GetBookingShowByTravelPkgRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingShowByTravelPkgRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingShowLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingShowLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingShowLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingShowLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingShowLst(JsonConvert.DeserializeObject<GetBookingShowLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingShowLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetShowTicketPriceByBookingShowIdTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetShowTicketPriceByBookingShowId")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetShowTicketPriceByBookingShowId").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetShowTicketPriceByBookingShowIdResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetShowTicketPriceByBookingShowId(JsonConvert.DeserializeObject<GetShowTicketPriceByBookingShowIdRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetShowTicketPriceByBookingShowIdResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        //新加的test 需要往CRM.util.mUnitTest表添加相應的記錄測試
        [Test]
        public void GetShowTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetShow")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetShow").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetShow_BookingResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetShow(JsonConvert.DeserializeObject<GetShowRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetShow_BookingResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }
        #endregion

        #region 警察開路
        [Test()]
        public void ActionBookingLeadingTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "ActionBookingLeading")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingLeading").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                //    To test insert -> update -> delete 
                //    so no need to add TransactionScope()
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<ActionBookingLeadingResult> _rtnList = null;
                    List<GetBookingLeadingByBookingRidResult> _rtnListBookingLeading = null;
                    var _rt = new ActionBookingLeadingRt();
                    _rt = JsonConvert.DeserializeObject<ActionBookingLeadingRt>(_t.wInputJson);
                    _rt.pBookingLeadingResult.wCrtDt = DateTime.Now;
                    _rt.pBookingLeadingResult.wUpdDt = DateTime.Now;
                    long? iBookingRID = 0;
                    long? iBookingShowID = 0;
                    int? iErrorCode = 0;
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingLeading(_rt, ActionType.INSERT, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingShowID);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // To get RowID of newly insert BookingLeading for updating and deleting 
                        // Get
                        iTestCaseSeqNo++;
                        var _rtGetBookingLeading = new GetBookingLeadingByBookingRidRt();
                        _rtGetBookingLeading.pBookingRid = iBookingRID ?? 0;

                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnListBookingLeading = __info.GetBookingLeadingByBookingRid(_rtGetBookingLeading, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        _testResultDtlModel = Func.AddToTestResult(_rtnListBookingLeading, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // Update
                        iTestCaseSeqNo++;
                        _rt.pBookingResult.RowID = iBookingRID ?? 0;
                        _rt.pBookingLeadingResult.RowID = _rtnListBookingLeading[0].RowID;
                        _rt.pBookingLeadingResult.wOldBookingStatus = _rtnListBookingLeading[0].wBookingStatus;

                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingLeading(_rt, ActionType.UPDATE, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingShowID);
                            _t.wRtnMsg = _rtnMsg;
                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // Delete
                        iTestCaseSeqNo++;
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingLeading(_rt, ActionType.DELETE, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingShowID);
                            _t.wRtnMsg = _rtnMsg;
                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rt, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingLeadingByBookingRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingLeadingByBookingRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingLeadingByBookingRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingLeadingByBookingRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingLeadingByBookingRid(JsonConvert.DeserializeObject<GetBookingLeadingByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingLeadingByBookingRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingLeadingByTravelPkgRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingLeadingByTravelPkgRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingLeadingByTravelPkgRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingLeadingByTravelPkgRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingLeadingByTravelPkgRid(JsonConvert.DeserializeObject<GetBookingLeadingByTravelPkgRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingLeadingByTravelPkgRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingLeadingLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingLeadingLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingLeadingLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingLeadingLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingLeadingLst(JsonConvert.DeserializeObject<GetBookingLeadingLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingLeadingLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }
        #endregion

        #region 導遊
        [Test()]
        public void ActionBookingTourTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "ActionBookingTour")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingTour").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                //    To test insert -> update -> delete 
                //    so no need to add TransactionScope()
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<ActionBookingTourResult> _rtnList = null;
                    var _rt = new ActionBookingTourRt();
                    _rt = JsonConvert.DeserializeObject<ActionBookingTourRt>(_t.wInputJson);

                    long? iBookingRID = 0;
                    long? iBookingTourID = 0;
                    int? iErrorCode = 0;
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingTour(_rt, ActionType.INSERT, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingTourID);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // To get RowID of newly insert for updating and deleting 
                        // Get
                        iTestCaseSeqNo++;
                        var _rtGetBookingTour = new GetBookingTourGuideByBookingRidRt();
                        List<GetBookingTourGuideByBookingRidResult> _rtnListBookingTour = null;
                        _rtGetBookingTour.pBookingRid = iBookingRID ?? 0;

                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnListBookingTour = __info.GetBookingTourGuideByBookingRid(_rtGetBookingTour, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        _testResultDtlModel = Func.AddToTestResult(_rtnListBookingTour, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // Update
                        iTestCaseSeqNo++;
                        _rt.pBookingResult.RowID = iBookingRID ?? 0;
                        _rt.pBookingTourResult.wBookingRid = iBookingRID ?? 0;
                        _rt.pBookingTourResult.RowID = _rtnListBookingTour[0].RowID;
                        _rt.pBookingTourResult.wOldBookingStatus = _rtnListBookingTour[0].wBookingStatus;
                        _rt.pBookingTourResult.wRemark = "After Unit Test update";

                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingTour(_rt, ActionType.UPDATE, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingTourID);
                            _t.wRtnMsg = _rtnMsg;
                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // Delete
                        iTestCaseSeqNo++;
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingTour(_rt, ActionType.DELETE, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingTourID);
                            _t.wRtnMsg = _rtnMsg;
                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rt, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingTourGuideByBookingRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingTourGuideByBookingRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingTourGuideByBookingRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingTourGuideByBookingRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingTourGuideByBookingRid(JsonConvert.DeserializeObject<GetBookingTourGuideByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingTourGuideByBookingRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingTourGuideByTravelPkgRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingTourGuideByTravelPkgRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingTourGuideByTravelPkgRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingTourGuideByTravelPkgRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingTourGuideByTravelPkgRid(JsonConvert.DeserializeObject<GetBookingTourGuideByTravelPkgRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingTourGuideByTravelPkgRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingTourGuideLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingTourGuideLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingTourGuideLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingTourGuideLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingTourGuideLst(JsonConvert.DeserializeObject<GetBookingTourGuideLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingTourGuideLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }
        #endregion

        #region 機票
        //新加的test 需要往CRM.util.mUnitTest表添加相應的記錄測試
        [Test()]
        public void ActionBookingAirTicketTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "ActionBookingAirTicket")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingAirTicket").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                //    To test insert -> update -> delete 
                //    so no need to add TransactionScope()
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<ActionBookingAirTicketResult> _rtnList = null;
                    List<GetBookingAirTicketByBookingRidResult> _rtnListBookingAirTicket = null;
                    var _rt = new ActionBookingAirTicketRt();
                    _rt = JsonConvert.DeserializeObject<ActionBookingAirTicketRt>(_t.wInputJson);

                    _rt.pBookingAirTicketResult.wCrtDt = DateTime.Now;
                    _rt.pBookingAirTicketResult.wUpdDt = DateTime.Now;
                    long? iBookingID = 0;
                    int? iErrorCode = 0;
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingAirTicket(_rt, ActionType.INSERT, ref iBookingID, ref iErrorCode, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }

                        // To get RowID of newly insert BookingPrivatePlane for updating and deleting 
                        // Get
                        iTestCaseSeqNo++;
                        var _rtGetBookingAirTicket = new GetBookingAirTicketByBookingRidRt();
                        _rtGetBookingAirTicket.pBookingRid = iBookingID ?? 0;
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnListBookingAirTicket = __info.GetBookingAirTicketByBookingRid(_rtGetBookingAirTicket, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        _testResultDtlModel = Func.AddToTestResult(_rtnListBookingAirTicket, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }

                        // Update
                        iTestCaseSeqNo++;
                        _rt.pBookingResult.RowID = iBookingID ?? 0;
                        _rt.pBookingAirTicketResult.RowID = _rtnListBookingAirTicket[0].RowID;
                        _rt.pBookingAirTicketResult.wBookingRid = _rtnListBookingAirTicket[0].wBookingRid;
                        _rt.pBookingAirTicketResult.wOldBookingStatus = _rt.pBookingAirTicketResult.wOldBookingStatus ?? _rt.pBookingAirTicketResult.wBookingStatus;

                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingAirTicket(_rt, ActionType.UPDATE, ref iBookingID, ref iErrorCode, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }

                        // Delete
                        iTestCaseSeqNo++;
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingAirTicket(_rt, ActionType.DELETE, ref iBookingID, ref iErrorCode, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;

                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }

                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rt, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }


        [Test]
        public void GetBookingAirTicketByBookingRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingAirTicketByBookingRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingAirTicketByBookingRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingAirTicketByBookingRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingAirTicketByBookingRid(JsonConvert.DeserializeObject<GetBookingAirTicketByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingAirTicketByBookingRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingAirTicketByTravelPkgRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingAirTicketByTravelPkgRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingAirTicketByTravelPkgRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingAirTicketByTravelPkgRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingAirTicketByTravelPkgRid(JsonConvert.DeserializeObject<GetBookingAirTicketByTravelPkgRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingAirTicketByTravelPkgRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingAirTicketLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingAirTicketLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingAirTicketLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingAirTicketLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingAirTicketLst(JsonConvert.DeserializeObject<GetBookingAirTicketLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingAirTicketLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetAirTicketPassengerLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAirTicketPassengerLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAirTicketPassengerLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetAirTicketPassengerLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetAirTicketPassengerLst(JsonConvert.DeserializeObject<GetAirTicketPassengerLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAirTicketPassengerLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetAirTicketRouteLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAirTicketRouteLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAirTicketRouteLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetAirTicketRouteLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetAirTicketRouteLst(JsonConvert.DeserializeObject<GetAirTicketRouteLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAirTicketRouteLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }
        #endregion

        #region 流動登機
        //新加的test 需要往CRM.util.mUnitTest表添加相應的記錄測試
        [Test()]
        public void ActionCheckInServiceTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "ActionCheckInService")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionCheckInService").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                //    To test insert -> update -> delete 
                //    so no need to add TransactionScope()
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<ActionCheckInServiceResult> _rtnList = null;
                    List<GetBookingCheckInServiceByBookingRidResult> _rtnListBookingCheckInServiceByBookingRid = null;
                    var _rt = new ActionCheckInServiceRt();
                    _rt = JsonConvert.DeserializeObject<ActionCheckInServiceRt>(_t.wInputJson);

                    long? iBookingRowID = 0;
                    long? iTicketCollRid = 0;
                    long? iCheckinServiceRid = 0;
                    int? iErrorCode = 0;

                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionCheckInService(_rt, ActionType.INSERT, _rt.pBookingCheckInServiceResult.wBookingRid, ref iErrorCode, ref _rtnMsg, ref iBookingRowID, ref iTicketCollRid, ref iCheckinServiceRid);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // To get RowID of newly insert for updating and deleting 
                        // Get
                        iTestCaseSeqNo++;
                        var _rtGetBookingCheckInServiceByBookingRid = new GetBookingCheckInServiceByBookingRidRt();
                        _rtGetBookingCheckInServiceByBookingRid.pBookingRid = iBookingRowID ?? 0;

                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnListBookingCheckInServiceByBookingRid = __info.GetBookingCheckInServiceByBookingRid(_rtGetBookingCheckInServiceByBookingRid, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        _testResultDtlModel = Func.AddToTestResult(_rtnListBookingCheckInServiceByBookingRid, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // Update
                        iTestCaseSeqNo++;
                        _rt.pBookingResult.RowID = iBookingRowID ?? 0;
                        _rt.pBookingCheckInServiceResult.wBookingRid = iBookingRowID ?? 0;
                        _rt.pBookingCheckInServiceResult.RowID = _rtnListBookingCheckInServiceByBookingRid[0].RowID;
                        _rt.pBookingCheckInServiceResult.wOldBookingStatus = _rtnListBookingCheckInServiceByBookingRid[0].wBookingStatus;

                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionCheckInService(_rt, ActionType.UPDATE, _rt.pBookingCheckInServiceResult.wBookingRid, ref iErrorCode, ref _rtnMsg, ref iBookingRowID, ref iTicketCollRid, ref iCheckinServiceRid);
                            _t.wRtnMsg = _rtnMsg;
                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // Delete
                        iTestCaseSeqNo++;
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionCheckInService(_rt, ActionType.DELETE, _rt.pBookingCheckInServiceResult.wBookingRid, ref iErrorCode, ref _rtnMsg, ref iBookingRowID, ref iTicketCollRid, ref iCheckinServiceRid);
                            _t.wRtnMsg = _rtnMsg;
                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rt, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingCheckInServiceByBookingRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingCheckInServiceByBookingRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingCheckInServiceByBookingRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingCheckInServiceByBookingRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingCheckInServiceByBookingRid(JsonConvert.DeserializeObject<GetBookingCheckInServiceByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingCheckInServiceByBookingRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingCheckInServiceByTravelPkgRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingCheckInServiceByTravelPkgRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingCheckInServiceByTravelPkgRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingCheckInServiceByTravelPkgRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingCheckInServiceByTravelPkgRid(JsonConvert.DeserializeObject<GetBookingCheckInServiceByTravelPkgRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingCheckInServiceByTravelPkgRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingCheckInServiceLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingCheckInServiceLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingCheckInServiceLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingCheckInServiceLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingCheckInServiceLst(JsonConvert.DeserializeObject<GetBookingCheckInServiceLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingCheckInServiceLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetCheckInPassengerLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCheckInPassengerLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCheckInPassengerLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetCheckInPassengerLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetCheckInPassengerLst(JsonConvert.DeserializeObject<GetCheckInPassengerLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCheckInPassengerLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetAirticketDetailsByOrderNoTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAirticketDetailsByOrderNo")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAirticketDetailsByOrderNo").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetAirticketDetailsByOrderNoResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetAirticketDetailsByOrderNo(JsonConvert.DeserializeObject<GetAirTicketDetailsByOrderNoRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAirticketDetailsByOrderNoResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }
        #endregion

        #region 機場服務
        [Test()]
        public void ActionBookingPickUpTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "ActionBookingPickUp")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingPickUp").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                //    To test insert -> update -> delete 
                //    so no need to add TransactionScope()
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<ActionBookingPickUpResult> _rtnList = null;
                    List<GetBookingPickUpByBookingRidResult> _rtnListBookingPickup = null;
                    var _rt = new ActionBookingPickUpRt();
                    _rt = JsonConvert.DeserializeObject<ActionBookingPickUpRt>(_t.wInputJson);
                    _rt.pBookingPickUpResult.wCrtDt = DateTime.Now;
                    _rt.pBookingPickUpResult.wUpdDt = DateTime.Now;
                    long? iBookingRID = 0;
                    long? iBookingShowID = 0;
                    int? iErrorCode = 0;
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingPickUp(_rt, ActionType.INSERT, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingShowID);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // To get RowID of newly insert for updating and deleting 
                        // Get
                        iTestCaseSeqNo++;
                        var _rtGetBookingPickUp = new GetBookingPickUpByBookingRidRt();
                        _rtGetBookingPickUp.pBookingRid = iBookingRID ?? 0;

                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnListBookingPickup = __info.GetBookingPickUpByBookingRid(_rtGetBookingPickUp, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        _testResultDtlModel = Func.AddToTestResult(_rtnListBookingPickup, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // Update
                        iTestCaseSeqNo++;
                        _rt.pBookingResult.RowID = iBookingRID ?? 0;
                        _rt.pBookingPickUpResult.RowID = _rtnListBookingPickup[0].RowID;
                        _rt.pBookingPickUpResult.wOldBookingStatus = _rtnListBookingPickup[0].wBookingStatus;

                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingPickUp(_rt, ActionType.UPDATE, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingShowID);
                            _t.wRtnMsg = _rtnMsg;
                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // Delete
                        iTestCaseSeqNo++;
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingPickUp(_rt, ActionType.DELETE, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingShowID);
                            _t.wRtnMsg = _rtnMsg;
                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rt, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingPickUpByBookingRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingPickUpByBookingRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingPickUpByBookingRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingPickUpByBookingRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingPickUpByBookingRid(JsonConvert.DeserializeObject<GetBookingPickUpByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingPickUpByBookingRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingPickUpByTravelPkgRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingPickUpByTravelPkgRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingPickUpByTravelPkgRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingPickUpByTravelPkgRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingPickUpByTravelPkgRid(JsonConvert.DeserializeObject<GetBookingPickUpByTravelPkgRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingPickUpByTravelPkgRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingPickUpLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingPickUpLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingPickUpLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingPickUpLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingPickUpLst(JsonConvert.DeserializeObject<GetBookingPickUpLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingPickUpLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }
        #endregion

        #region 直升機
        [Test()]
        public void ActionBookingHeliTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "ActionBookingHeli")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingHeli").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                //    To test insert -> update -> delete 
                //    so no need to add TransactionScope()
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<ActionBookingHeliResult> _rtnList = null;
                    List<GetBookingHeliByBookingRidResult> _rtnListBookingHeli = null;
                    var _rt = new ActionBookingHeliRt();
                    _rt = JsonConvert.DeserializeObject<ActionBookingHeliRt>(_t.wInputJson);
                    _rt.pBookingHeliResult.wCrtDt = DateTime.Now;
                    _rt.pBookingHeliResult.wUpdDt = DateTime.Now;
                    long? iBookingID = 0;
                    int? iErrorCode = 0;
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingHeli(_rt, ActionType.INSERT, ref iBookingID, ref iErrorCode, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // To get RowID of newly insert BookingPrivatePlane for updating and deleting 
                        // Get
                        iTestCaseSeqNo++;
                        var _rtGetBookingHeli = new GetBookingHeliByBookingRidRt();
                        _rtGetBookingHeli.pBookingRid = iBookingID ?? 0;
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnListBookingHeli = __info.GetBookingHeliByBookingRid(_rtGetBookingHeli, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        _testResultDtlModel = Func.AddToTestResult(_rtnListBookingHeli, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // Update
                        iTestCaseSeqNo++;
                        _rt.pBookingResult.RowID = iBookingID ?? 0;
                        _rt.pBookingHeliResult.RowID = _rtnListBookingHeli[0].RowID;
                        _rt.pBookingHeliResult.wOldBookingStatus = _rtnListBookingHeli[0].wBookingStatus;
                        _rt.pBookingHeliResult.wBookingRid = iBookingID ?? 0;

                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingHeli(_rt, ActionType.UPDATE, ref iBookingID, ref iErrorCode, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // Delete
                        iTestCaseSeqNo++;
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingHeli(_rt, ActionType.DELETE, ref iBookingID, ref iErrorCode, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rt, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        //CRM.util.mUnitTest裡面對應記錄的wInputJson沒有給pBookingRid賦值，故查詢不到結果記錄。更改了對應的wInputJson
        [Test]
        public void GetBookingHeliByBookingRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingHeliByBookingRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingHeliByBookingRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingHeliByBookingRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingHeliByBookingRid(JsonConvert.DeserializeObject<GetBookingHeliByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingHeliByBookingRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingHeliByTravelPkgRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingHeliByTravelPkgRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingHeliByTravelPkgRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingHeliByTravelPkgRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingHeliByTravelPkgRid(JsonConvert.DeserializeObject<GetBookingHeliByTravelPkgRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingHeliByTravelPkgRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingHeliLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingHeliLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingHeliLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingHeliLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingHeliLst(JsonConvert.DeserializeObject<GetBookingHeliLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingHeliLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }
        #endregion

        #region 船票
        //eBookingFerry表新加字段：wURLType 、wURLAddress，需修改wInputJson中pBookingFerryResult的參數
        [Test()]
        public void ActionBookingFerryTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "ActionBookingFerry")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingFerry").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                //    To test insert -> update -> delete 
                //    so no need to add TransactionScope()
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<ActionBookingFerryResult> _rtnList = null;
                    List<GetBookingFerryByBookingRidResult> _rtnListBookingFerryByBookingRid = null;
                    var _rt = new ActionBookingFerryRt();
                    _rt = JsonConvert.DeserializeObject<ActionBookingFerryRt>(_t.wInputJson);
                    long? iBookingRowID = 0;
                    int? iErrorCode = 0;
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingFerry(_rt, ActionType.INSERT, ref iBookingRowID, ref iErrorCode, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // To get RowID from eBookingFerry
                        // Get
                        iTestCaseSeqNo++;
                        var _rtGetBookingFerryByBookingRid = new GetBookingFerryByBookingRidRt();
                        _rtGetBookingFerryByBookingRid.pBookingRid = iBookingRowID ?? 0;

                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnListBookingFerryByBookingRid = __info.GetBookingFerryByBookingRid(_rtGetBookingFerryByBookingRid, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        _testResultDtlModel = Func.AddToTestResult(_rtnListBookingFerryByBookingRid, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // Update
                        iTestCaseSeqNo++;
                        _rt.pBookingResult.RowID = iBookingRowID ?? 0;
                        _rt.pTicketCollectionResult.wBookingRid = iBookingRowID ?? 0;
                        _rt.pBookingFerryResult.wBookingRid = iBookingRowID ?? 0;
                        _rt.pBookingFerryResult.RowID = _rtnListBookingFerryByBookingRid[0].RowID;

                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingFerry(_rt, ActionType.UPDATE, ref iBookingRowID, ref iErrorCode, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // Update
                        iTestCaseSeqNo++;
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingFerry(_rt, ActionType.DELETE, ref iBookingRowID, ref iErrorCode, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rt, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingFerryByBookingRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingFerryByBookingRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingFerryByBookingRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingFerryByBookingRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingFerryByBookingRid(JsonConvert.DeserializeObject<GetBookingFerryByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingFerryByBookingRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingFerryByTravelPkgRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingFerryByTravelPkgRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingFerryByTravelPkgRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingFerryByTravelPkgRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingFerryByTravelPkgRid(JsonConvert.DeserializeObject<GetBookingFerryByTravelPkgRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingFerryByTravelPkgRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingFerryLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingFerryLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingFerryLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingFerryLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingFerryLst(JsonConvert.DeserializeObject<GetBookingFerryLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingFerryLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetTicketPricingTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetTicketPricing")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTicketPricing").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetTicketPricingResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetTicketPricing(JsonConvert.DeserializeObject<GetTicketPricingRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetTicketPricingResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetHotelAllotmentDailyLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetHotelAllotmentDailyLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelAllotmentDailyLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetHotelAllotmentDailyLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetHotelAllotmentDailyLst(JsonConvert.DeserializeObject<GetHotelAllotmentDailyLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetHotelAllotmentDailyLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetDeptReqRoomFollowSummaryTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetDeptReqRoomFollowSummary")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDeptReqRoomFollowSummary").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetDeptReqRoomFollowSummaryResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetDeptReqRoomFollowSummary(JsonConvert.DeserializeObject<GetDeptReqRoomFollowSummaryRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetDeptReqRoomFollowSummaryResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetDeptRoomFollowQueryTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetDeptRoomFollowQuery")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDeptRoomFollowQuery").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetDeptRoomFollowQueryResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetDeptRoomFollowQuery(JsonConvert.DeserializeObject<GetDeptRoomFollowQueryRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetDeptRoomFollowQueryResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SetTicketPricingTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SetTicketPricing")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetTicketPricing").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                //    To test insert -> update -> delete 
                //    so no need to add TransactionScope()
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _errCode = -1;
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SetTicketPricingResult> _rtnList = null;
                    var pRt = JsonConvert.DeserializeObject<SetTicketPricingRt>(_t.wInputJson);
                    long? pRowId = pRt.pLst.FirstOrDefault().RowID;
                    try {
                        // Insert
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.SetTicketPricing(pRt, ActionType.INSERT, ref _errCode, ref _rtnMsg, ref pRowId);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // Update
                        iTestCaseSeqNo++;
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.SetTicketPricing(pRt, ActionType.UPDATE, ref _errCode, ref _rtnMsg, ref pRowId);
                            _t.wRtnMsg = _rtnMsg;
                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // Delete
                        iTestCaseSeqNo++;
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.SetTicketPricing(pRt, ActionType.DELETE, ref _errCode, ref _rtnMsg, ref pRowId);
                            _t.wRtnMsg = _rtnMsg;
                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SetCashTransferRefundTest() {
            // No need to test Set_check
            //if (__testCaseList.Any(x => x.wFunctionName == "SetCashTransferRefund")) {
            //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetCashTransferRefund").ToList();
            //    DateTime dtStart = DateTime.Now;
            //    int iTestCaseSeqNo = 1;
            //    string TestResult = "";
            //    string rtnMsg = "";

            //    foreach (TestCaseModel _t in _tcl) {
            //        string _rtnMsg = "";
            //        int? _errCode = -1;
            //        Stopwatch _sw = Stopwatch.StartNew();
            //        List<SetCashTransferRefundResult> _rtnList = null;
            //        var pRt = JsonConvert.DeserializeObject<SetCashTransferRefundRt>(_t.wInputJson);
            //        long? pRowId = pRt.pLst.FirstOrDefault().RowID;
            //        try {
            //            // Insert
            //            if (Func.IsSetUnitTestCase(_t.wType)) {
            //                _rtnList = __info.SetCashTransferRefund(pRt, ref _errCode, ref _rtnMsg);
            //                _t.wRtnMsg = _rtnMsg;
            //            }
            //            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

            //            if (_testResultDtlModel.wTestResult == "Fail") {
            //                TestResult = "Fail";
            //                rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
            //            }                      

            //            _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

            //            if (_testResultDtlModel.wTestResult == "Fail") {
            //                TestResult = "Fail";
            //                rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
            //            }

            //        } catch (Exception _ex) {
            //            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

            //            if (_testResultDtlModel.wTestResult == "Fail") {
            //                TestResult = "Fail";
            //                rtnMsg += _testResultDtlModel.wTestResultMessage;
            //            }
            //        }
            //        iTestCaseSeqNo++;
            //    }
            //    if (TestResult == "Fail") {
            //        Assert.Fail(rtnMsg);
            //    } else {
            //        Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            //    }
            //} else {
            //    Stopwatch _sw = Stopwatch.StartNew();
            //    string msg = "No insert record into qa.mUnitTest table for testing.";
            //    __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
            //    Assert.Fail(msg);
            //}
        }

        [Test()]
        public void SetCashTransferRefundExchangeTest() {
            // No need to test Set_check
            //if (__testCaseList.Any(x => x.wFunctionName == "SetCashTransferRefundExchange")) {
            //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetCashTransferRefundExchange").ToList();
            //    DateTime dtStart = DateTime.Now;
            //    int iTestCaseSeqNo = 1;
            //    string TestResult = "";
            //    string rtnMsg = "";

            //    foreach (TestCaseModel _t in _tcl) {
            //        string _rtnMsg = "";
            //        int? _errCode = -1;
            //        Stopwatch _sw = Stopwatch.StartNew();
            //        List<SetCashTransferRefundExchangeResult> _rtnList = null;
            //        var pRt = JsonConvert.DeserializeObject<SetCashTransferRefundExchangeRt>(_t.wInputJson);
            //        long? pRowId = pRt.pRowID;
            //        try {
            //            // Insert
            //            if (Func.IsSetUnitTestCase(_t.wType)) {
            //                _rtnList = __info.SetCashTransferRefundExchange(pRt, ref _errCode, ref _rtnMsg);
            //                _t.wRtnMsg = _rtnMsg;
            //            }
            //            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

            //            if (_testResultDtlModel.wTestResult == "Fail") {
            //                TestResult = "Fail";
            //                rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
            //            }

            //            _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

            //            if (_testResultDtlModel.wTestResult == "Fail") {
            //                TestResult = "Fail";
            //                rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
            //            }

            //        } catch (Exception _ex) {
            //            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

            //            if (_testResultDtlModel.wTestResult == "Fail") {
            //                TestResult = "Fail";
            //                rtnMsg += _testResultDtlModel.wTestResultMessage;
            //            }
            //        }
            //        iTestCaseSeqNo++;
            //    }
            //    if (TestResult == "Fail") {
            //        Assert.Fail(rtnMsg);
            //    } else {
            //        Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            //    }
            //} else {
            //    Stopwatch _sw = Stopwatch.StartNew();
            //    string msg = "No insert record into qa.mUnitTest table for testing.";
            //    __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
            //    Assert.Fail(msg);
            //}
        }

        [Test()]
        public void SetDeptRoomFollowQueryTest() {
            // No Need to test Set_Check
            //if (__testCaseList.Any(x => x.wFunctionName == "SetDeptRoomFollowQuery")) {
            //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetDeptRoomFollowQuery").ToList();
            //    DateTime dtStart = DateTime.Now;
            //    int iTestCaseSeqNo = 1;
            //    string TestResult = "";
            //    string rtnMsg = "";

            //    foreach (TestCaseModel _t in _tcl) {
            //        string _rtnMsg = "";
            //        int? _errCode = -1;
            //        Stopwatch _sw = Stopwatch.StartNew();
            //        List<SetDeptRoomFollowQueryResult> _rtnList = null;
            //        var pRt = JsonConvert.DeserializeObject<SetDeptRoomFollowQueryRt>(_t.wInputJson);
                  
            //        try {
            //            // Insert
            //            if (Func.IsSetUnitTestCase(_t.wType)) {
            //                _rtnList = __info.SetDeptRoomFollowQuery(pRt, ref _errCode, ref _rtnMsg);
            //                _t.wRtnMsg = _rtnMsg;
            //            }
            //            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

            //            if (_testResultDtlModel.wTestResult == "Fail") {
            //                TestResult = "Fail";
            //                rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
            //            }

            //            _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

            //            if (_testResultDtlModel.wTestResult == "Fail") {
            //                TestResult = "Fail";
            //                rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
            //            }

            //        } catch (Exception _ex) {
            //            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

            //            if (_testResultDtlModel.wTestResult == "Fail") {
            //                TestResult = "Fail";
            //                rtnMsg += _testResultDtlModel.wTestResultMessage;
            //            }
            //        }
            //        iTestCaseSeqNo++;
            //    }
            //    if (TestResult == "Fail") {
            //        Assert.Fail(rtnMsg);
            //    } else {
            //        Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            //    }
            //} else {
            //    Stopwatch _sw = Stopwatch.StartNew();
            //    string msg = "No insert record into qa.mUnitTest table for testing.";
            //    __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
            //    Assert.Fail(msg);
            //}
        }

        [Test()]
        public void SetProcessCashTransferRefundTest() {
            // No Need to test Set_Check
            //if (__testCaseList.Any(x => x.wFunctionName == "SetProcessCashTransferRefund")) {
            //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetProcessCashTransferRefund").ToList();
            //    DateTime dtStart = DateTime.Now;
            //    int iTestCaseSeqNo = 1;
            //    string TestResult = "";
            //    string rtnMsg = "";

            //    foreach (TestCaseModel _t in _tcl) {
            //        string _rtnMsg = "";
            //        int? _errCode = -1;
            //        Stopwatch _sw = Stopwatch.StartNew();
            //        List<SetProcessCashTransferRefundResult> _rtnList = null;
            //        var pRt = JsonConvert.DeserializeObject<SetProcessCashTransferRefundRt>(_t.wInputJson);
                   
            //        try {
            //            // Insert
            //            if (Func.IsSetUnitTestCase(_t.wType)) {
            //                _rtnList = __info.SetProcessCashTransferRefund(pRt, ref _errCode, ref _rtnMsg);
            //                _t.wRtnMsg = _rtnMsg;
            //            }
            //            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

            //            if (_testResultDtlModel.wTestResult == "Fail") {
            //                TestResult = "Fail";
            //                rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
            //            }

            //            _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

            //            if (_testResultDtlModel.wTestResult == "Fail") {
            //                TestResult = "Fail";
            //                rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
            //            }

            //        } catch (Exception _ex) {
            //            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

            //            if (_testResultDtlModel.wTestResult == "Fail") {
            //                TestResult = "Fail";
            //                rtnMsg += _testResultDtlModel.wTestResultMessage;
            //            }
            //        }
            //        iTestCaseSeqNo++;
            //    }
            //    if (TestResult == "Fail") {
            //        Assert.Fail(rtnMsg);
            //    } else {
            //        Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            //    }
            //} else {
            //    Stopwatch _sw = Stopwatch.StartNew();
            //    string msg = "No insert record into qa.mUnitTest table for testing.";
            //    __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
            //    Assert.Fail(msg);
            //}
        }

        [Test]
        public void GetAllotmentsofFerryRecordTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAllotmentsofFerryRecord")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAllotmentsofFerryRecord").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetAllotmentsofFerryRecordResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetAllotmentsofFerryRecord(JsonConvert.DeserializeObject<GetAllotmentsofFerryRecordRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAllotmentsofFerryRecordResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        //這個test：SetAllotmentsofFerryRecordTest，在CRM.util.mUnitTest應該要有對應3種操作類型的記錄供測試，包括新增、更新、刪除操作
        [Test()]
        public void SetAllotmentsofFerryRecordTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SetAllotmentsofFerryRecord")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetAllotmentsofFerryRecord").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SetAllotmentsofFerryRecordResult> _rtnList = null;
                    int? _errCode = -1;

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
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetAllotmentsofFerryRecord(JsonConvert.DeserializeObject<SetAllotmentsofFerryRecordRt>(_t.wInputJson), actiontype, ref _errCode, ref _rtnMsg);
                                _t.wRtnErrCode = _rtnErrCode;
                                _t.wRtnMsg = _rtnMsg;
                            }
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetUpdateFerryHelicopterTicketsCostTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetUpdateFerryHelicopterTicketsCost")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetUpdateFerryHelicopterTicketsCost").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetUpdateFerryHelicopterTicketsCostResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetUpdateFerryHelicopterTicketsCost(JsonConvert.DeserializeObject<GetUpdateFerryHelicopterTicketsCostRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetUpdateFerryHelicopterTicketsCostResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        //這個test在CRM.util.mUnitTest應該要有對應3種操作類型的記錄供測試，包括新增、更新、刪除操作
        //CRM.dbo.eUpdateFerryAndHeliCost表加多了字段wCalculateCostWay，字段不能為空，在wInputJson要為其賦值
        [Test()]
        public void SetUpdateFerryHelicopterTicketsCostTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SetUpdateFerryHelicopterTicketsCost")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetUpdateFerryHelicopterTicketsCost").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SetUpdateFerryHelicopterTicketsCostResult> _rtnList = null;
                    int? _errCode = -1;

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
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetUpdateFerryHelicopterTicketsCost(JsonConvert.DeserializeObject<SetUpdateFerryHelicopterTicketsCostRt>(_t.wInputJson), actiontype, ref _errCode, ref _rtnMsg);
                                _t.wRtnErrCode = _rtnErrCode;
                                _t.wRtnMsg = _rtnMsg;
                            }
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetAllotmentTicketTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAllotmentTicket")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAllotmentTicket").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetAllotmentTicketResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetAllotmentTicket(JsonConvert.DeserializeObject<GetAllotmentTicketRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAllotmentTicketResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetAllotmentRoomLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAllotmentRoomLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAllotmentRoomLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetAllotmentRoomLstForBookingResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetAllotmentRoomLst(JsonConvert.DeserializeObject<GetAllotmentRoomLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAllotmentRoomLstForBookingResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingHotelOfSunTripTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingHotelOfSunTrip")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingHotelOfSunTrip").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingHotelOfSunTripResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingHotelOfSunTrip(JsonConvert.DeserializeObject<GetBookingHotelOfSunTripRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingHotelOfSunTripResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetDeptRoomOptionsTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetDeptRoomOptions")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDeptRoomOptions").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    GetDeptRoomOptionsResult _result = null;
                    List<GetDeptRoomOptionsResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType)) {
                            _result = __info.GetDeptRoomOptions(JsonConvert.DeserializeObject<GetDeptRoomOptionsRt>(_t.wInputJson), ref _rtnMsg);

                            if (_result != null) {
                                _rtnList = new List<GetDeptRoomOptionsResult>();
                                _rtnList.Add(_result);
                            } else if (_rtnMsg.ToUpper() == "OK" && _result == null) {
                                _result = new GetDeptRoomOptionsResult();
                                _rtnList = new List<GetDeptRoomOptionsResult>();
                                _rtnList.Add(_result);
                            }
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetDeptRoomOptionsResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetRollingWinLossForDeptRoomTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetRollingWinLossForDeptRoom")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRollingWinLossForDeptRoom").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRollingWinLossForDeptRoomResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetRollingWinLossForDeptRoom(JsonConvert.DeserializeObject<GetRollingWinLossForDeptRoomRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRollingWinLossForDeptRoomResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        //這個test在CRM.util.mUnitTest應該要有對應3種操作類型的記錄供測試，包括新增、更新、刪除操作
        [Test()]
        public void SetUnitPriceAndCostByRowIdTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SetUnitPriceAndCostByRowId")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetUnitPriceAndCostByRowId").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SetUnitPriceAndCostByRowIdResult> _rtnList = null;
                    int? _errCode = -1;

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
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetUnitPriceAndCostByRowId(JsonConvert.DeserializeObject<SetUnitPriceAndCostByRowIdRt>(_t.wInputJson), actiontype, ref _errCode, ref _rtnMsg);
                                _t.wRtnErrCode = _rtnErrCode;
                                _t.wRtnMsg = _rtnMsg;
                            }
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        //新增的test ,需往 CRM.util.mUnitTest添加記錄供測試
        [Test]
        public void GetBookingFerryTicketsAllotmentLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingFerryTicketsAllotmentLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingFerryTicketsAllotmentLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingFerryTicketsAllotmentLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingFerryTicketsAllotmentLst(JsonConvert.DeserializeObject<GetBookingFerryTicketsAllotmentLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingFerryTicketsAllotmentLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }
        #endregion

        #region 私人飛機
        [Test()]
        public void ActionBookingPrivatePlaneTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "ActionBookingPrivatePlane")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingPrivatePlane").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                //    To test insert -> update -> delete 
                //    so no need to add TransactionScope()
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<ActionBookingPrivatePlaneResult> _rtnList = null;
                    List<GetBookingPrivatePlaneByBookingRidResult> _rtnListBookingPrivatePlane = null;
                    var _rt = new ActionBookingPrivatePlaneRt();
                    _rt = JsonConvert.DeserializeObject<ActionBookingPrivatePlaneRt>(_t.wInputJson);
                    long iBookingID = 0;
                    int? iErrorCode = 0;
                    long? iBookingRID = 0;
                    long? iBookingPrivatePlaneRID = 0;
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingPrivatePlane(_rt, ActionType.INSERT, iBookingID, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingPrivatePlaneRID);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // To get RowID of newly insert for updating and deleting 
                        // Get
                        iTestCaseSeqNo++;
                        var _rtGetBookingPrivatePlane = new GetBookingPrivatePlaneByBookingRidRt();
                        _rtGetBookingPrivatePlane.pBookingRid = iBookingRID ?? 0;

                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnListBookingPrivatePlane = __info.GetBookingPrivatePlaneByBookingRid(_rtGetBookingPrivatePlane, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        _testResultDtlModel = Func.AddToTestResult(_rtnListBookingPrivatePlane, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // Update
                        iTestCaseSeqNo++;
                        _rt.pBookingPrivatePlaneResult.RowID = _rtnListBookingPrivatePlane[0].RowID;
                        _rt.pBookingResult.RowID = _rtnListBookingPrivatePlane[0].wBookingRid;
                        _rt.pBookingPrivatePlaneResult.RowID = _rtnListBookingPrivatePlane[0].RowID;
                        _rt.pBookingPrivatePlaneResult.wBookingRid = _rtnListBookingPrivatePlane[0].wBookingRid;
                        _rt.pBookingPrivatePlaneResult.wOldBookingStatus = _rtnListBookingPrivatePlane[0].wBookingStatus;

                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingPrivatePlane(_rt, ActionType.UPDATE, iBookingID, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingPrivatePlaneRID);
                            _t.wRtnMsg = _rtnMsg;
                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // Delete
                        iTestCaseSeqNo++;
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingPrivatePlane(_rt, ActionType.DELETE, iBookingID, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingPrivatePlaneRID);
                            _t.wRtnMsg = _rtnMsg;
                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rt, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingPrivatePlaneByBookingRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingPrivatePlaneByBookingRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingPrivatePlaneByBookingRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingPrivatePlaneByBookingRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingPrivatePlaneByBookingRid(JsonConvert.DeserializeObject<GetBookingPrivatePlaneByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingPrivatePlaneByBookingRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingPrivatePlaneByTravelPkgRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingPrivatePlaneByTravelPkgRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingPrivatePlaneByTravelPkgRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingPrivatePlaneByTravelPkgRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingPrivatePlaneByTravelPkgRid(JsonConvert.DeserializeObject<GetBookingPrivatePlaneByTravelPkgRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingPrivatePlaneByTravelPkgRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingPrivatePlaneLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingPrivatePlaneLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingPrivatePlaneLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingPrivatePlaneLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingPrivatePlaneLst(JsonConvert.DeserializeObject<GetBookingPrivatePlaneLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingPrivatePlaneLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetPrivatePlaneRouteDtlLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetPrivatePlaneRouteDtlLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPrivatePlaneRouteDtlLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetPrivatePlaneRouteDtlLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetPrivatePlaneRouteDtlLst(JsonConvert.DeserializeObject<GetPrivatePlaneRouteDtlLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetPrivatePlaneRouteDtlLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }
        #endregion

        #region 簽證
        [Test()]
        public void ActionBookingVisaTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "ActionBookingVisa")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingVisa").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                //    To test insert -> update -> delete 
                //    so no need to add TransactionScope()
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<ActionBookingVisaResult> _rtnList = null;
                    List<GetBookingVisaByBookingRidResult> _rtnListBookingVisa = null;
                    var _rt = new ActionBookingVisaRt();
                    _rt = JsonConvert.DeserializeObject<ActionBookingVisaRt>(_t.wInputJson);

                    //long iBookingID = 0;
                    long? iBookingRID = 0;
                    long? iVisaInfoRID = 0;
                    int? iErrorCode = 0;

                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingVisa(_rt, ActionType.INSERT, iBookingRID.Value, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iVisaInfoRID);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }


                        // To get RowID from eBookingFerry
                        // Get
                        iTestCaseSeqNo++;
                        var _rtGetBookingVisa = new GetBookingVisaByBookingRidRt();
                        _rtGetBookingVisa.pBookingRid = iBookingRID ?? 0;

                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnListBookingVisa = __info.GetBookingVisaByBookingRid(_rtGetBookingVisa, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        _testResultDtlModel = Func.AddToTestResult(_rtnListBookingVisa, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // Update
                        iTestCaseSeqNo++;
                        _rt.pBookingResult.RowID = iBookingRID ?? 0;
                        _rt.pVisaCollectionResult.wBookingRid = iBookingRID ?? 0;
                        _rt.pVisaCollectionResult.RowID = iVisaInfoRID ?? 0;
                        _rt.pBookingVisaResult.wBookingRid = iBookingRID ?? 0;
                        _rt.pBookingVisaResult.RowId = _rtnListBookingVisa[0].RowId;
                        _rt.pBookingVisaResult.wOldBookingStatus = _rtnListBookingVisa[0].wBookingStatus;

                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingVisa(_rt, ActionType.UPDATE, iBookingRID.Value, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iVisaInfoRID);
                            _t.wRtnMsg = _rtnMsg;
                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // Delete
                        iTestCaseSeqNo++;
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingVisa(_rt, ActionType.DELETE, iBookingRID.Value, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iVisaInfoRID);
                            _t.wRtnMsg = _rtnMsg;
                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rt, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingVisaByBookingRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingVisaByBookingRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingVisaByBookingRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingVisaByBookingRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingVisaByBookingRid(JsonConvert.DeserializeObject<GetBookingVisaByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingVisaByBookingRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingVisaByTravelPkgRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingVisaByTravelPkgRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingVisaByTravelPkgRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingVisaByTravelPkgRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingVisaByTravelPkgRid(JsonConvert.DeserializeObject<GetBookingVisaByTravelPkgRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingVisaByTravelPkgRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingVisaLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingVisaLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingVisaLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingVisaLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingVisaLst(JsonConvert.DeserializeObject<GetBookingVisaLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingVisaLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetVisaCollectionTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetVisaCollection")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVisaCollection").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetVisaCollectionResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetVisaCollection(JsonConvert.DeserializeObject<GetVisaCollectionRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetVisaCollectionResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }
        #endregion

        #region 旅遊套票
        [Test()]
        public void ActionBookingTravelPackageTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "ActionBookingTravelPackage")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingTravelPackage").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                //    To test insert -> update -> delete 
                //    so no need to add TransactionScope()
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<ActionBookingTravelPackageResult> _rtnList = null;
                    List<GetBookingTravelPackageByBookingRidResult> _rtnListBookingTravelPackage = null;
                    var _rt = new ActionBookingTravelPkgRt();
                    _rt = JsonConvert.DeserializeObject<ActionBookingTravelPkgRt>(_t.wInputJson);

                    long? iBookingRID = 0;
                    long? iTravelPackageRowID = 0;
                    int? iErrorCode = 0;
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingTravelPackage(_rt, ActionType.INSERT, ref iBookingRID, ref iTravelPackageRowID, ref iErrorCode, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // To get RowID from eBookingTravelPackage for updating and deleting 
                        // Get
                        iTestCaseSeqNo++;
                        var _rtGetBookingTravelPackage = new GetBookingTravelPkgByBookingRidRt();
                        _rtGetBookingTravelPackage.pBookingRid = iBookingRID ?? 0;

                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnListBookingTravelPackage = __info.GetBookingTravelPackageByBookingRid(_rtGetBookingTravelPackage, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        _testResultDtlModel = Func.AddToTestResult(_rtnListBookingTravelPackage, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // Update
                        iTestCaseSeqNo++;
                        _rt.pBookingResult.RowID = iBookingRID ?? 0;
                        _rt.pBookingTravelPkgResult.wBookingRid = iBookingRID ?? 0;
                        _rt.pBookingTravelPkgResult.RowID = _rtnListBookingTravelPackage[0].RowID;
                        _rt.pBookingTravelPkgResult.wRemark = "After UnitTest update";
                        _rt.pBookingTravelPkgResult.wOldBookingStatus = _rtnListBookingTravelPackage[0].wBookingStatus;

                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingTravelPackage(_rt, ActionType.UPDATE, ref iBookingRID, ref iTravelPackageRowID, ref iErrorCode, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // Delete
                        iTestCaseSeqNo++;
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingTravelPackage(_rt, ActionType.DELETE, ref iBookingRID, ref iTravelPackageRowID, ref iErrorCode, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rt, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingTravelPackageByBookingRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingTravelPackageByBookingRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingTravelPackageByBookingRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingTravelPackageByBookingRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingTravelPackageByBookingRid(JsonConvert.DeserializeObject<GetBookingTravelPkgByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingTravelPackageByBookingRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingTravelPackageLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingTravelPackageLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingTravelPackageLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingTravelPackageLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingTravelPackageLst(JsonConvert.DeserializeObject<GetBookingTravelPkgLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingTravelPackageLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        //新加的test 需往 CRM.util.mUnitTest表添加記錄供測試
        [Test]
        public void GetTravelPackageTypeLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetTravelPackageTypeLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTravelPackageTypeLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetTravelPackageTypeLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetTravelPackageTypeLst(JsonConvert.DeserializeObject<GetTravelPackageTypeLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetTravelPackageTypeLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }
        #endregion

        #region 餐廳
        //表eBookingRestaurant 新加字段wCurrCode，需修改wInputJson中對應pBookingRestaurantResult的參數
        [Test()]
        public void ActionBookingRestaurantTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "ActionBookingRestaurant")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingRestaurant").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                //    To test insert -> update -> delete 
                //    so no need to add TransactionScope()
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<ActionBookingRestaurantResult> _rtnList = null;
                    List<GetBookingRestaurantByBookingRidResult> _rtnListBookingRestaurant = null;
                    var _rt = new ActionBookingRestaurantRt();


                    _rt = JsonConvert.DeserializeObject<ActionBookingRestaurantRt>(_t.wInputJson);
                    _rt.pBookingRestaurantResult.wCrtDt = DateTime.Now;
                    _rt.pBookingRestaurantResult.wUpdDt = DateTime.Now;

                    long iBookingID = 0;
                    long? iBookingRID = 0;
                    long? iBookingResturantID = 0;
                    string iRefNo = "";
                    int? iErrorCode = 0;
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingRestaurant(_rt, ActionType.INSERT, iBookingID, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingResturantID, ref iRefNo);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // To get RowID of newly insert BookingPrivatePlane for updating and deleting 
                        // Get
                        iTestCaseSeqNo++;
                        var _rtGetBookingRestaurant = new GetBookingRestaurantByBookingRidRt();
                        _rtGetBookingRestaurant.pBookingRid = iBookingRID ?? 0;

                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnListBookingRestaurant = __info.GetBookingRestaurantByBookingRid(_rtGetBookingRestaurant, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        _testResultDtlModel = Func.AddToTestResult(_rtnListBookingRestaurant, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // Update
                        iTestCaseSeqNo++;
                        _rt.pBookingResult.RowID = iBookingRID ?? 0;
                        _rt.pBookingRestaurantResult.wBookingRid = iBookingRID ?? 0;
                        _rt.pBookingRestaurantResult.RowID = _rtnListBookingRestaurant[0].RowID;
                        _rt.pBookingRestaurantResult.wOldBookingStatus = _rt.pBookingRestaurantResult.wOldBookingStatus ?? _rt.pBookingRestaurantResult.wBookingStatus;

                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingRestaurant(_rt, ActionType.UPDATE, iBookingID, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingResturantID, ref iRefNo);
                            _t.wRtnMsg = _rtnMsg;
                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // Delete
                        iTestCaseSeqNo++;
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingRestaurant(_rt, ActionType.DELETE, iBookingID, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingResturantID, ref iRefNo);
                            _t.wRtnMsg = _rtnMsg;
                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rt, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        //新加的test。需往CRM.util.mUnitTest添加記錄供測試
        [Test]
        public void GetBookingRestaurantByBookingRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingRestaurantByBookingRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingRestaurantByBookingRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingRestaurantByBookingRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingRestaurantByBookingRid(JsonConvert.DeserializeObject<GetBookingRestaurantByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingRestaurantByBookingRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        //新加的test。需往CRM.util.mUnitTest添加記錄供測試
        [Test]
        public void GetBookingRestaurantByTravelPkgRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingRestaurantByTravelPkgRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingRestaurantByTravelPkgRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingRestaurantByTravelPkgRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingRestaurantByTravelPkgRid(JsonConvert.DeserializeObject<GetBookingRestaurantByTravelPkgRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingRestaurantByTravelPkgRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingRestaurantLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingRestaurantLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingRestaurantLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingRestaurantLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingRestaurantLst(JsonConvert.DeserializeObject<GetBookingRestaurantLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingRestaurantLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetRestaurantSettingsTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetRestaurantSettings")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRestaurantSettings").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRestaurantSettings_BookingResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetRestaurantSettings(JsonConvert.DeserializeObject<GetRestaurantSettingsRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRestaurantSettings_BookingResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetRestaurantSettingByNameTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetRestaurantSettingByName")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRestaurantSettingByName").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRestaurantSettingByName_BookingResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetRestaurantSettingByName(JsonConvert.DeserializeObject<GetRestaurantSettingByNameRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRestaurantSettingByName_BookingResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }
        #endregion

        #region 酒店查詢
        //數據結構改變了，新加了字段，重新更新wInputJson的值
        [Test()]
        public void ActionHotelBookingRequestTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "ActionHotelBookingRequest")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionHotelBookingRequest").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<ActionHotelBookingRequestResult> _rtnList = null;
                    var _rt = new ActionHotelBookingRequestRt();
                    _rt = JsonConvert.DeserializeObject<ActionHotelBookingRequestRt>(_t.wInputJson);

                    _rt.pHotelRequestResult.wCrtDt = DateTime.Now;
                    _rt.pHotelRequestResult.wUpdDt = DateTime.Now;
                    _rt.pHotelRequestResult.wRemark = "Unit Test";
                    int? iErrorCode = 0;

                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.ActionHotelBookingRequest(_rt, ActionType.INSERT, ref iErrorCode, ref _rtnMsg);
                                _t.wRtnMsg = _rtnMsg;
                            }
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rt, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetHotelBookingRequestTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetHotelBookingRequest")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelBookingRequest").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetHotelBookingRequestResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetHotelBookingRequest(JsonConvert.DeserializeObject<GetHotelBookingRequestRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetHotelBookingRequestResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        //GetAssignedRoomBookingDetailsRt 中由原來 pHotelRequestId--》pHotelRequestRid，返回結果無記錄，更改wInputJson中的參數為相應pHotelRequestRid
        [Test]
        public void GetAssignedRoomBookingDetailsTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAssignedRoomBookingDetails")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAssignedRoomBookingDetails").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetAssignedRoomBookingDetailsResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetAssignedRoomBookingDetails(JsonConvert.DeserializeObject<GetAssignedRoomBookingDetailsRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAssignedRoomBookingDetailsResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        //GetAssignedHotelBookingDetailsRt 中由原來 pHotelRequestId--》pHotelRequestRid，返回結果無記錄，更改wInputJson中的參數為相應pHotelRequestRid
        [Test]
        public void GetAssignedHotelBookingDetailsTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAssignedHotelBookingDetails")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAssignedHotelBookingDetails").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetAssignedHotelBookingDetailsResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetAssignedHotelBookingDetails(JsonConvert.DeserializeObject<GetAssignedHotelBookingDetailsRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAssignedHotelBookingDetailsResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetServiceCoutnerListByHotelTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetServiceCoutnerListByHotel")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetServiceCoutnerListByHotel").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetServiceCoutnerListByHotelResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetServiceCoutnerListByHotel(JsonConvert.DeserializeObject<GetServiceCoutnerListByHotelRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetServiceCoutnerListByHotelResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetHotelRequestPriorityHotelsTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetHotelRequestPriorityHotels")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelRequestPriorityHotels").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetHotelRequestPriorityHotelsResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetHotelRequestPriorityHotels(JsonConvert.DeserializeObject<GetHotelRequestPriorityHotelsRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetHotelRequestPriorityHotelsResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        //wInputJson中的參數將pwHotelRequestID——》pHotelRequestRid、pwCodes——》pCodes、pwLangCd——》pLangCd
        [Test]
        public void GetHotelRequestDtlTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetHotelRequestDtl")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelRequestDtl").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetHotelRequestDtlResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetHotelRequestDtl(JsonConvert.DeserializeObject<GetHotelRequestDtlRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetHotelRequestDtlResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        //新test，需往表CRM.util.mUnitTest添加記錄供測試
        [Test]
        public void GetHotelRequestDtlLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetHotelRequestDtlLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelRequestDtlLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetHotelRequestDtlLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetHotelRequestDtlLst(JsonConvert.DeserializeObject<GetHotelRequestDtlLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetHotelRequestDtlLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        //CRM.util.mUnitTest表相應的記錄應提供3種操作類型（新增、更新、刪除）供測試
        [Test()]
        public void SetHotelRequestDtlTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SetHotelRequestDtl")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetHotelRequestDtl").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SetHotelRequestDtlResult> _rtnList = null;
                    int? _errCode = -1;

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
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetHotelRequestDtl(JsonConvert.DeserializeObject<SetHotelRequestDtlRt>(_t.wInputJson), actiontype, ref _errCode, ref _rtnMsg);
                                _t.wRtnErrCode = _rtnErrCode;
                                _t.wRtnMsg = _rtnMsg;
                            }
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SetHotelRequestTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SetHotelRequest")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetHotelRequest").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SetHotelRequestResult> _rtnList = null;
                    int? _errCode = -1;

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
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetHotelRequest(JsonConvert.DeserializeObject<SetHotelRequestRt>(_t.wInputJson), actiontype, ref _errCode, ref _rtnMsg);
                                _t.wRtnErrCode = _rtnErrCode;
                                _t.wRtnMsg = _rtnMsg;
                            }
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetAssignedRoomTaskSheetLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAssignedRoomTaskSheetLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAssignedRoomTaskSheetLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetAssignedRoomTaskSheetLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetAssignedRoomTaskSheetLst(JsonConvert.DeserializeObject<GetAssignedRoomTaskSheetLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAssignedRoomTaskSheetLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        //GetLockServiceCounterForHotelRequestRt 中由原來 wHotelRequestRid--》pHotelRequestRid，返回結果無記錄，更改wInputJson中的參數為相應pHotelRequestRid
        [Test]
        public void GetLockServiceCounterForHotelRequestTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetLockServiceCounterForHotelRequest")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetLockServiceCounterForHotelRequest").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetLockServiceCounterForHotelRequestResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetLockServiceCounterForHotelRequest(JsonConvert.DeserializeObject<GetLockServiceCounterForHotelRequestRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetLockServiceCounterForHotelRequestResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SetLockServiceCounterForHotelRequestTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SetLockServiceCounterForHotelRequest")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetLockServiceCounterForHotelRequest").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SetLockServiceCounterForHotelRequestResult> _rtnList = null;
                    int? _errCode = -1;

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
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetLockServiceCounterForHotelRequest(JsonConvert.DeserializeObject<SetLockServiceCounterForHotelRequestRt>(_t.wInputJson), actiontype, ref _errCode, ref _rtnMsg);
                                _t.wRtnErrCode = _rtnErrCode;
                                _t.wRtnMsg = _rtnMsg;
                            }
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }
        #endregion

        #region 酒店
        [Test()]
        public void ActionBookingHotelTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "ActionBookingHotel")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionBookingHotel").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                //    To test insert -> update -> delete 
                //    so no need to add TransactionScope()
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<ActionBookingHotelResult> _rtnList = null;
                    List<GetBookingHotelByBookingRidResult> _rtnListBookingHotel = null;
                    var _rt = new ActionBookingHotelRt();
                    _rt = JsonConvert.DeserializeObject<ActionBookingHotelRt>(_t.wInputJson);
                    _rt.pBookingHotelResult.wCrtDt = DateTime.Now;
                    _rt.pBookingHotelResult.wUpdDt = DateTime.Now;
                    long? iBookingRID = 0;
                    long? iBookingHotelID = 0;
                    int? iErrorCode = 0;
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingHotel(_rt, ActionType.INSERT, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingHotelID);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // Get
                        iTestCaseSeqNo++;
                        var _rtGetBookingHotel = new GetBookingHotelByBookingRidRt();
                        _rtGetBookingHotel.pBookingHotelRid = iBookingHotelID ?? 0;

                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnListBookingHotel = __info.GetBookingHotelByBookingRid(_rtGetBookingHotel, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        _testResultDtlModel = Func.AddToTestResult(_rtnListBookingHotel, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // Update
                        iTestCaseSeqNo++;
                        iBookingRID = _rtnListBookingHotel[0].wBookingRid;
                        _rt.pBookingResult.RowID = iBookingRID ?? 0;
                        _rt.pBookingHotelResult.wBookingRid = iBookingRID ?? 0;
                        _rt.pBookingHotelResult.RowID = iBookingHotelID ?? 0;

                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingHotel(_rt, ActionType.UPDATE, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingHotelID);
                            _t.wRtnMsg = _rtnMsg;
                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // Delete
                        iTestCaseSeqNo++;
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionBookingHotel(_rt, ActionType.DELETE, ref iErrorCode, ref _rtnMsg, ref iBookingRID, ref iBookingHotelID);
                            _t.wRtnMsg = _rtnMsg;
                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rt, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingHotelByBookingRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingHotelByBookingRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingHotelByBookingRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingHotelByBookingRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingHotelByBookingRid(JsonConvert.DeserializeObject<GetBookingHotelByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingHotelByBookingRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingRoomByBookingHotelRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingRoomByBookingHotelRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingRoomByBookingHotelRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingRoomByBookingHotelRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingRoomByBookingHotelRid(JsonConvert.DeserializeObject<GetBookingRoomByBookingHotelRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingRoomByBookingHotelRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetHotelBookingsByRequestRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetHotelBookingsByRequestRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelBookingsByRequestRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetHotelBookingsByRequestRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetHotelBookingsByRequestRid(JsonConvert.DeserializeObject<GetHotelBookingsByRequestRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetHotelBookingsByRequestRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingHotelLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingHotelLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingHotelLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingHotelLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingHotelLst(JsonConvert.DeserializeObject<GetBookingHotelLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingHotelLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }
        #endregion

        #region 房間
        //數據結構發生改變，需改變wInputJson的參數結構
        [Test()]
        public void ActionRoomBookingDetailsTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "ActionRoomBookingDetail")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionRoomBookingDetail").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<ActionRoomBookingDetailsResult> _rtnList = null;

                    long? pBookingRID = 0;
                    long? pBookingRoomID = 0;
                    int? seqNo = 0;
                    int? iErrorCode = 0;

                    try {
                        if (Func.IsSetUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.ActionRoomBookingDetails(JsonConvert.DeserializeObject<ActionRoomBookingDetailsRt>(_t.wInputJson), 0, ActionType.INSERT, ref iErrorCode, ref _rtnMsg, ref pBookingRID, ref pBookingRoomID, ref seqNo);
                            }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(errMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingRoomByBookingRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingRoomByBookingRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingRoomByBookingRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingRoomByBookingRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingRoomByBookingRid(JsonConvert.DeserializeObject<GetBookingRoomByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingRoomByBookingRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingRoomLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingRoomLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingRoomLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingRoomLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingRoomLst(JsonConvert.DeserializeObject<GetBookingRoomLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingRoomLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        //GetRoomExpensesByRoomBookingIdRt 參數由pwBookingId--》pBookingRid，需更改wInputJson傳入的參數名
        [Test]
        public void GetRoomExpensesByRoomBookingIdTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetRoomExpensesByRoomBookingId")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoomExpensesByRoomBookingId").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRoomExpensesByRoomBookingIdResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetRoomExpensesByRoomBookingId(JsonConvert.DeserializeObject<GetRoomExpensesByRoomBookingIdRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRoomExpensesByRoomBookingIdResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        //將CRM.util.mUnitTest 中 wFunctionName=GetHotelChangeCheckInListByRoomBookingRId 改為wFunctionName=N'GetHotelChangeCheckInListByRoomBookingRid'
        [Test]
        public void GetHotelChangeCheckInListByRoomBookingRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetHotelChangeCheckInListByRoomBookingRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelChangeCheckInListByRoomBookingRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetHotelChangeCheckInListByRoomBookingRIdResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetHotelChangeCheckInListByRoomBookingRid(JsonConvert.DeserializeObject<GetHotelChangeCheckInListByRoomBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetHotelChangeCheckInListByRoomBookingRIdResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetRoomAllotmentDailyRecordTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetRoomAllotmentDailyRecord")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoomAllotmentDailyRecord").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetHotelAllotmentDailyLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetHotelAllotmentDailyLst(JsonConvert.DeserializeObject<GetHotelAllotmentDailyLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetHotelAllotmentDailyLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SetRoomAllotmentDailyRecordTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SetRoomAllotmentDailyRecord")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetRoomAllotmentDailyRecord").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SetRoomAllotmentDailyRecordResult> _rtnList = null;
                    int? _errCode = -1;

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
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetRoomAllotmentDailyRecord(JsonConvert.DeserializeObject<SetRoomAllotmentDailyRecordRt>(_t.wInputJson), actiontype, ref _errCode, ref _rtnMsg);
                                _t.wRtnErrCode = _rtnErrCode;
                                _t.wRtnMsg = _rtnMsg;
                            }
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        //參數名發生變化，修改CRM.util.mUnitTest對應記錄，將wInputJson中的類型 pwRoomRid--》pRoomRid、pwAllotmentGroupId--》pAllotmentGroupId、pwStartDate--》pStartDate、pwEndDate--》pEndDate
        [Test]
        public void GetRoomPricingDetailsByRoomIdAllotmentIdTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetRoomPricingDetailsByRoomIdAllotmentId")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoomPricingDetailsByRoomIdAllotmentId").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRoomPricingDetailsByRoomIdAllotmentIdResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetRoomPricingDetailsByRoomIdAllotmentId(JsonConvert.DeserializeObject<GetRoomPricingDetailsByRoomIdAllotmentIdRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRoomPricingDetailsByRoomIdAllotmentIdResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetHotelDailyCheckInRecordByRoombookingIdTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetHotelDailyCheckInRecordByRoombookingId")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelDailyCheckInRecordByRoombookingId").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetHotelDailyCheckInRecordByRoombookingIdResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetHotelDailyCheckInRecordByRoombookingId(JsonConvert.DeserializeObject<GetHotelDailyCheckInRecordByRoombookingIdRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetHotelDailyCheckInRecordByRoombookingIdResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetRoomAllotmentNoServiceCounterTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetRoomAllotmentNoServiceCounter")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoomAllotmentNoServiceCounter").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRoomAllotmentNotServiceCounter_BookingResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetRoomAllotmentNoServiceCounter(JsonConvert.DeserializeObject<GetRoomAllotmentNoServiceCounterRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRoomAllotmentNotServiceCounter_BookingResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetHotelRoomTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetHotelRoom")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelRoom").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetHotelRoom_BookingResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetHotelRoom(JsonConvert.DeserializeObject<GetHotelRoomRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetHotelRoom_BookingResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetRoomAllotmentTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetRoomAllotment")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoomAllotment").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRoomAllotment_BookingResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetRoomAllotment(JsonConvert.DeserializeObject<GetRoomAllotmentRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRoomAllotment_BookingResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetServiceCounterTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetServiceCounter")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetServiceCounter").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetServiceCounter_BookingResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetServiceCounter(JsonConvert.DeserializeObject<GetServiceCounterRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetServiceCounter_BookingResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void CheckRoomNoTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "CheckRoomNo")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "CheckRoomNo").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRoomNoResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.CheckRoomNo(JsonConvert.DeserializeObject<GetRoomNoRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRoomNoResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
            /*List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "CheckRoomNo").ToList();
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
            }*/

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetRoomNoResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "CheckRoomNo", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            //Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test]
        public void GetRoomKeyPasscodeTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetRoomKeyPasscode")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoomKeyPasscode").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    string _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetRoomKeyPasscode();

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetHotelDailyCheckInLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetHotelDailyCheckInLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelDailyCheckInLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetHotelDailyCheckInRecordResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetHotelDailyCheckInLst(JsonConvert.DeserializeObject<GetHotelDailyCheckInRecordListRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetHotelDailyCheckInRecordResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SetHotelDailyCheckInTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SetHotelDailyCheckIn")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetHotelDailyCheckIn").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SetHotelDailyCheckInRecordResult> _rtnList = null;
                    int? _errCode = -1;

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
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetHotelDailyCheckIn(JsonConvert.DeserializeObject<SetHotelDailyCheckInRecordRt>(_t.wInputJson), actiontype, ref _errCode, ref _rtnMsg);
                                _t.wRtnErrCode = _rtnErrCode;
                                _t.wRtnMsg = _rtnMsg;
                            }
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }
        #endregion

        #region 更改入住日期
        [Test()]
        public void ActionHotelChangeCheckInTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "ActionHotelChangeCheckIn")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionHotelChangeCheckIn").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string errMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _errCode = -1;
                    long? pRoomBookingRid = 0;
                    Stopwatch _sw = Stopwatch.StartNew();
                    ActionHotelChangeCheckInResult _result = null;
                    List<ActionHotelChangeCheckInResult> _rtnList = null;
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) { // when wType = [STRUCTURE] skip this 
                            using (TransactionScope scope = new TransactionScope()) {
                                _result = __info.ActionHotelChangeCheckIn(JsonConvert.DeserializeObject<ActionHotelChangeCheckInRt>(_t.wInputJson), ref _errCode, ref _rtnMsg, ref pRoomBookingRid);
                            }
                            if (_result != null) {
                                _rtnList = new List<ActionHotelChangeCheckInResult>();
                                _rtnList.Add(_result);
                            } else if (_rtnMsg.ToUpper() == "OK" && _result == null) {
                                _result = new ActionHotelChangeCheckInResult();
                                _rtnList = new List<ActionHotelChangeCheckInResult>();
                                _rtnList.Add(_result);
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            errMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        TestResult = "Fail";
                        errMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(errMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetHotelChangeByBookingRoomRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetHotelChangeByBookingRoomRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelChangeByBookingRoomRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetHotelChangeDateCheckInByBookingRoomIdResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetHotelChangeByBookingRoomRid(JsonConvert.DeserializeObject<GetHotelChangeByBookingRoomRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetHotelChangeDateCheckInByBookingRoomIdResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetHotelCheckInLstByHotelChangeRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetHotelCheckInLstByHotelChangeRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelCheckInLstByHotelChangeRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetHotelCheckInLstByHotelChangeRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetHotelCheckInLstByHotelChangeRid(JsonConvert.DeserializeObject<GetHotelCheckInLstByHotelChangeRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetHotelCheckInLstByHotelChangeRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetHotelChangeCheckInListTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetHotelChangeCheckInList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelChangeCheckInList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetHotelChangeCheckInListResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetHotelChangeCheckInList(JsonConvert.DeserializeObject<GetHotelChangeCheckInListRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetHotelChangeCheckInListResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }
        #endregion

        #region 乘客
        [Test()]
        public void ActionPassengerDetailsTest() {
            /* how to add record at ui ? */
            if (__testCaseList.Any(x => x.wFunctionName == "ActionPassengerDetails")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionPassengerDetails").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<ActionPassengerDetailsResult> _rtnList = null;
                    int? _errCode = -1;
                    long? _iBookingRid = 0;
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
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.ActionPassengerDetails(JsonConvert.DeserializeObject<ActionPassengerDetailsRt>(_t.wInputJson), actiontype, _iBookingRid, ref _errCode, ref _rtnMsg);
                                _t.wRtnErrCode = _rtnErrCode;
                                _t.wRtnMsg = _rtnMsg;
                            }
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetPassengerByBookingRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetPassengerByBookingRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPassengerByBookingRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetPassengerByBookingRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetPassengerByBookingRid(JsonConvert.DeserializeObject<GetPassengerByBookingRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetPassengerByBookingRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetPassengerDuplicateValuesTest() {
            /* removed
            if (__testCaseList.Any(x => x.wFunctionName == "GetPassengerDuplicateValues")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPassengerDuplicateValues").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetPassengerDuplicateValuesResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetPassengerDuplicateValues(JsonConvert.DeserializeObject<GetPassengerDuplicateValuesRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetPassengerDuplicateValuesResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
            */
        }

        //參數名發生變化，修改CRM.util.mUnitTest對應記錄，將wInputJson中的類型 pwStatus--》pStatus、TicketNo--》pTicketNo
        [Test]
        public void GetPassengerDetailsByAirTicketNoTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetPassengerDetailsByAirTicketNo")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPassengerDetailsByAirTicketNo").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetPassengerDetailsByAirTicketNoResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetPassengerDetailsByAirTicketNo(JsonConvert.DeserializeObject<GetPassengerDetailsByAirTicketNoRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetPassengerDetailsByAirTicketNoResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        //參數名發生變化，修改CRM.util.mUnitTest對應記錄，將wInputJson中的類型 pwStatus--》pStatus、pwType--》pType
        [Test]
        public void GetPassengerDetailListByTypeTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetPassengerDetailListByType")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPassengerDetailListByType").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetPassengerDetailListByType_BookingResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetPassengerDetailListByType(JsonConvert.DeserializeObject<GetPassengerDetailListByTypeRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetPassengerDetailListByType_BookingResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SetPassengerDetailsTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SetPassengerDetails")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetPassengerDetails").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SetPassengerDetailsResult> _rtnList = null;
                    int? _errCode = -1;

                    ActionType actiontype;
                    switch (JsonConvert.DeserializeObject<SetPassengerDetailsRt>(_t.wInputJson).bActionType) {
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
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetPassengerDetails(JsonConvert.DeserializeObject<SetPassengerDetailsRt>(_t.wInputJson), actiontype, ref _errCode, ref _rtnMsg);
                                _t.wRtnErrCode = _rtnErrCode;
                                _t.wRtnMsg = _rtnMsg;
                            }
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetPassengerTravelDocsTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetPassengerTravelDocs")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPassengerTravelDocs").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetPassengerTravelDocsResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetPassengerTravelDocs(JsonConvert.DeserializeObject<GetPassengerTravelDocRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetPassengerTravelDocsResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetPersonTravelDocListTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetPersonTravelDocList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPersonTravelDocList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    var _sw = Stopwatch.StartNew();
                    List<GetPersonTravelDocListResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetPersonTravelDocList(JsonConvert.DeserializeObject<GetPersonTravelDocListRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetPersonTravelDocListResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SetPersonTravelDocTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SetPersonTravelDoc")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetPersonTravelDoc").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SetPersonTravelDocResult> _rtnList = null;
                    int? _errCode = -1;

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
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetPersonTravelDoc(JsonConvert.DeserializeObject<SetPersonTravelDocRt>(_t.wInputJson), actiontype, ref _errCode, ref _rtnMsg);
                                _t.wRtnErrCode = _rtnErrCode;
                                _t.wRtnMsg = _rtnMsg;
                            }
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetDocumentByRowIdTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetDocumentByRowId")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDocumentByRowId").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetDocumentByRowIDResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetDocumentByRowId(JsonConvert.DeserializeObject<GetDocumentByRowIdRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetDocumentByRowIDResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        //傳入參數，大於nvarchar(MAX)範圍，
        //解決：在SetDocumentRt中pDocumentModel 中的“wFileData”字段值實際無用，用了pByteFile，他們值是一樣的，可以去掉wFileData的字段值，使傳入的參數不會超過最大範圍
        [Test()]
        public void SetDocumentTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SetDocument")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetDocument").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SetDocumentResult> _rtnList = null;
                    int? _errCode = -1;

                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetDocument(JsonConvert.DeserializeObject<RequestModels.Booking.SetDocumentRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);
                                _t.wRtnErrCode = _rtnErrCode;
                                _t.wRtnMsg = _rtnMsg;
                            }
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetPersonTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetPerson")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPerson").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetPerson_BookingResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetPerson(JsonConvert.DeserializeObject<GetPersonRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetPerson_BookingResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetPersonAuthTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetPersonAuth")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPersonAuth").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetPersonAuth_BookingResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetPersonAuth(JsonConvert.DeserializeObject<GetPersonAuthRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetPersonAuth_BookingResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetCasinoByPersonTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCasinoByPerson")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCasinoByPerson").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetCasinoByPersonResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetCasinoByPerson(JsonConvert.DeserializeObject<GetCasinoByPersonRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCasinoByPersonResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetPriceCostAndHandlingFeeTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetPriceCostAndHandlingFee")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPriceCostAndHandlingFee").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetPriceCostAndHandlingFeeResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetPriceCostAndHandlingFee(JsonConvert.DeserializeObject<GetPriceCostAndHandlingFeeRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetPriceCostAndHandlingFeeResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }
        #endregion

        #region 部門酒店訂房
        [Test]
        public void GetDeptRoomRequestHotelLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetDeptRoomRequestHotelLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDeptRoomRequestHotelLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetDeptRoomRequestHotelLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetDeptRoomRequestHotelLst(JsonConvert.DeserializeObject<GetDeptRoomRequestHotelLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetDeptRoomRequestHotelLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetDeptRoomRequestSummaryLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetDeptRoomRequestSummaryLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDeptRoomRequestSummaryLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetDeptRoomRequestSummaryLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetDeptRoomRequestSummaryLst(JsonConvert.DeserializeObject<GetDeptRoomRequestSummaryLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetDeptRoomRequestSummaryLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        //往CRM.util.mUnitTest添加記錄測試時，需添加增、刪、改的3種類型記錄以供測試
        //SetDeptRequsetRoomRt參數加多了wIsCancel、wIsNewReqRoom，在wInputJson要為這兩值賦值
        [Test()]
        public void SetDeptRequsetRoomTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SetDeptRequsetRoom")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetDeptRequsetRoom").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SetDeptRequsetRoomResult> _rtnList = null;
                    int? _errCode = -1;

                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetDeptRequsetRoom(JsonConvert.DeserializeObject<RequestModels.Booking.SetDeptRequsetRoomRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);
                                _t.wRtnErrCode = _rtnErrCode;
                                _t.wRtnMsg = _rtnMsg;
                            }
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        //往CRM.util.mUnitTest添加記錄測試時，需添加增、刪、改的3種類型記錄以供測試
        [Test()]
        public void SetDeptResponseRoomTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SetDeptResponseRoom")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetDeptResponseRoom").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SetDeptResponseRoomResult> _rtnList = null;
                    int? _errCode = -1;

                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetDeptResponseRoom(JsonConvert.DeserializeObject<RequestModels.Booking.SetDeptResponseRoomRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);
                                _t.wRtnErrCode = _rtnErrCode;
                                _t.wRtnMsg = _rtnMsg;
                            }
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        //GetDeptRequestRoomLstRt參數改變了名字，需改變表CRM.util.mUnitTest對應pFilterXML--》pXMLFilter
        [Test]
        public void GetDeptRequestRoomLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetDeptRequestRoomLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDeptRequestRoomLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetDeptRequestRoomLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetDeptRequestRoomLst(JsonConvert.DeserializeObject<GetDeptRequestRoomLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetDeptRequestRoomLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetDeptResponseRoomLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetDeptResponseRoomLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDeptResponseRoomLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetDeptResponseRoomLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetDeptResponseRoomLst(JsonConvert.DeserializeObject<GetDeptResponseRoomLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetDeptResponseRoomLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetDeptRoomCalendarSummaryTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetDeptRoomCalendarSummary")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDeptRoomCalendarSummary").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetDeptRoomCalendarSummaryResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetDeptRoomCalendarSummary(JsonConvert.DeserializeObject<GetDeptRoomCalendarSummaryRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetDeptRoomCalendarSummaryResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetDeptRoomEventLstTest() {
            // No SP
            /*if (__testCaseList.Any(x => x.wFunctionName == "GetDeptRoomEventLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDeptRoomEventLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetDeptRoomEventLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetDeptRoomEventLst(JsonConvert.DeserializeObject<GetDeptRoomEventLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetDeptRoomEventLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }*/
        }

        [Test]
        public void GetRollingAndWinLossForThreeMonthTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetRollingAndWinLossForThreeMonth")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRollingAndWinLossForThreeMonth").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRollingWinLossForDeptRoomResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetRollingWinLossForDeptRoom(JsonConvert.DeserializeObject<GetRollingWinLossForDeptRoomRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRollingWinLossForDeptRoomResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetAgentIdentityTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentIdentity")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentIdentity").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetAgentIdentityResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetAgentIdentity(JsonConvert.DeserializeObject<GetAgentIdentityRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAgentIdentityResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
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
            if (__testCaseList.Any(x => x.wFunctionName == "GetDeptReqRoomHotelDailyLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDeptReqRoomHotelDailyLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetDeptReqRoomHotelDailyLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetDeptReqRoomHotelDailyLst(JsonConvert.DeserializeObject<GetDeptReqRoomHotelDailyLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetDeptReqRoomHotelDailyLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }
        #endregion

        #region Cash Transfer
        [Test()]
        public void ActionCashTransferTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "ActionCashTransfer")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionCashTransfer").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                //    To test insert -> update -> delete 
                //    so no need to add TransactionScope()
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<ActionCashTransferResult> _rtnList = null;
                    List<GetCashTransferResult> _rtnListCashTransfer = null;
                    string _transferRefNo = "";
                    var _rt = new ActionCashTransferRt();
                    _rt = JsonConvert.DeserializeObject<ActionCashTransferRt>(_t.wInputJson);

                    _rt.pCashTransferResult.wCrtDt = DateTime.Now;
                    _rt.pCashTransferResult.wUpdDt = DateTime.Now;

                    long? iCashTransferRid = 0;
                    string iTransferGUID = string.Empty;
                    int? iErrorCode = 0;

                    _rt.pCashTransferResult.RecordState = "I";
                    _rt.pCashTransferDtlLst?.ForEach(obj => obj.RecordState = "I");

                    try {
                        _transferRefNo = __info.GetCashTransferRefNo();
                        _rt.pCashTransferResult.wRefNo = _transferRefNo;
                        _rt.pCashTransferResult.wRemark = _transferRefNo;
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionCashTransfer(_rt, ref iCashTransferRid, ref iTransferGUID, ref iErrorCode, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // To get RowID of newly insert for updating and deleting 
                        // Get
                        iTestCaseSeqNo++;
                        var _rtGetCashTransfer = new GetCashTransferRt();
                        _rtGetCashTransfer.pRowID = iCashTransferRid ?? 0;

                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnListCashTransfer = __info.GetCashTransfer(_rtGetCashTransfer, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }
                        _testResultDtlModel = Func.AddToTestResult(_rtnListCashTransfer, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // Update
                        iTestCaseSeqNo++;
                        _rt.pCashTransferResult.RowID = iCashTransferRid ?? 0;
                        _rt.pCashTransferResult.wRefNo = _rtnListCashTransfer[0].wRefNo;
                        _rt.pCashTransferResult.RecordState = "U";
                        if (_rt.pCashTransferDtlLst != null) {
                            _rt.pCashTransferDtlLst.ForEach(obj => obj.wCashTransferRid = iCashTransferRid ?? 0);
                            _rt.pCashTransferDtlLst.ForEach(obj => obj.RecordState = "U");
                        }

                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionCashTransfer(_rt, ref iCashTransferRid, ref iTransferGUID, ref iErrorCode, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                        // Delete
                        iTestCaseSeqNo++;
                        _rt.pCashTransferResult.wCashTransferStatus = "DL";
                        _rt.pCashTransferResult.RecordState = "D";
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            _rtnList = __info.ActionCashTransfer(_rt, ref iCashTransferRid, ref iTransferGUID, ref iErrorCode, ref _rtnMsg);
                            _t.wRtnMsg = _rtnMsg;
                        }

                        _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage + "\n";
                        }

                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rt, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg += _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SetCashTransferTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SetCashTransfer")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetCashTransfer").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SetCashTransferResult> _rtnList = null;
                    int? _errCode = -1;

                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetCashTransfer(JsonConvert.DeserializeObject<RequestModels.Booking.SetCashTransferRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);
                                _t.wRtnErrCode = _rtnErrCode;
                                _t.wRtnMsg = _rtnMsg;
                            }
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetCashTransferTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCashTransfer")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCashTransfer").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetCashTransferResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetCashTransfer(JsonConvert.DeserializeObject<GetCashTransferRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCashTransferResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetCashTransferDtlTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCashTransferDtl")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCashTransferDtl").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetCashTransferDtlResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetCashTransferDtl(JsonConvert.DeserializeObject<GetCashTransferDtlRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCashTransferDtlResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetCashTransferLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCashTransferLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCashTransferLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetCashTransferLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetCashTransferLst(JsonConvert.DeserializeObject<GetCashTransferLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCashTransferLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetCashTransferDtlLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCashTransferDtlLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCashTransferDtlLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetCashTransferDtlLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetCashTransferDtlLst(JsonConvert.DeserializeObject<GetCashTransferDtlLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCashTransferDtlLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SetCashTransferDtlTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SetCashTransferDtl")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetCashTransferDtl").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SetCashTransferDtlResult> _rtnList = null;
                    int? _errCode = -1;

                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                _rtnList = __info.SetCashTransferDtl(JsonConvert.DeserializeObject<RequestModels.Booking.SetCashTransferDtlRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);
                                _t.wRtnErrCode = _rtnErrCode;
                                _t.wRtnMsg = _rtnMsg;
                            }
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetBookingByCashTransferTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetBookingByCashTransfer")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBookingByCashTransfer").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetBookingByCashTransferResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetBookingByCashTransfer(JsonConvert.DeserializeObject<GetBookingByCashTransferRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetBookingByCashTransferResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetCashTransferCageDtlTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCashTransferCageDtl")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCashTransferCageDtl").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetCashTransferCageDtlResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetCashTransferCageDtl(JsonConvert.DeserializeObject<GetCashTransferCageDtlRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCashTransferCageDtlResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetCashTransferInAgentLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCashTransferInAgentLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCashTransferInAgentLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetCashTransferInAgentLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetCashTransferInAgentLst(ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCashTransferInAgentLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetCashTransferLst_UserControlTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCashTransferLst_UserControl")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCashTransferLst_UserControl").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetCashTransferLst_UserControlResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetCashTransferLst_UserControl(JsonConvert.DeserializeObject<GetCashTransferLst_UserControlRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCashTransferLst_UserControlResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetAgentChipsByCage_CRMTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentChipsByCage_CRM")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentChipsByCage_CRM").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";

                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = 0;
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetAgentChipsByCage_CRMResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetAgentChipsByCage_CRM(JsonConvert.DeserializeObject<GetAgentChipsByCage_CRMRt>(_t.wInputJson), ref _rtnErrCode, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAgentChipsByCage_CRMResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetCashTransferByBookingTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCashTransferByBooking")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCashTransferByBooking").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetCashTransferByBookingResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetCashTransferByBooking(JsonConvert.DeserializeObject<GetCashTransferByBookingRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCashTransferByBookingResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetAgentHoldAmount_ByCurrCode_CRMTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentHoldAmount_ByCurrCode_CRM")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentHoldAmount_ByCurrCode_CRM").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = 0;
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetAgentHoldAmount_ByCurrCode_CRMResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetAgentHoldAmount_ByCurrCode_CRM(JsonConvert.DeserializeObject<GetAgentHoldAmount_ByCurrCode_CRMRt>(_t.wInputJson), ref _rtnErrCode, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAgentHoldAmount_ByCurrCode_CRMResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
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
            if (__testCaseList.Any(x => x.wFunctionName == "GetTravelAgencyInvoice")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTravelAgencyInvoice").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetTravelAgencyInvoiceResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetTravelAgencyInvoice(JsonConvert.DeserializeObject<GetTravelAgencyInvoiceRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetTravelAgencyInvoiceResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test()]
        public void SetTravelAgencyInvoiceTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SetTravelAgencyInvoice")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetTravelAgencyInvoice").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";

                    int? _rtnErrCode = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SetTravelAgencyInvoiceResult> _rtnList = null;
                    int? _errCode = -1;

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
                    try {
                        if (Func.IsSetUnitTestCase(_t.wType)) {
                            using (TransactionScope scope = new TransactionScope()) {
                                var pRt = JsonConvert.DeserializeObject<SetTravelAgencyInvoiceRt>(_t.wInputJson);
                                long? pTravelAgencyRid = pRt.pLst.FirstOrDefault().wTravelAgencyRid;
                                _rtnList = __info.SetTravelAgencyInvoice(pRt, actiontype, ref pTravelAgencyRid, ref _errCode, ref _rtnMsg);
                                _t.wRtnErrCode = _rtnErrCode;
                                _t.wRtnMsg = _rtnMsg;
                            }
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    }
                    iTestCaseSeqNo++;
                }
                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }
            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetTravelAgencyListTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetTravelAgencyList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTravelAgencyList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetTravelAgencyList_BookingResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetTravelAgencyList(JsonConvert.DeserializeObject<GetTravelAgencyListRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetTravelAgencyList_BookingResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetAirportListForBookingTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAirportListForBooking")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAirportListForBooking").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetAirportListForBookingResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetAirportListForBooking(JsonConvert.DeserializeObject<GetAirportListForBookingRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAirportListForBookingResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetHotelListTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetHotelList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetHotelListResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetHotelList(JsonConvert.DeserializeObject<GetHotelListRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetHotelListResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetAgentPortraitForDeptRoomTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetAgentPortraitForDeptRoom")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentPortraitForDeptRoom").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetAgentPortraitForDeptRoomResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetAgentPortraitForDeptRoom(JsonConvert.DeserializeObject<GetAgentPortraitForDeptRoomRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetAgentPortraitForDeptRoomResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetDeptReqRoomLogByRowIdTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetDeptReqRoomLogByRowId")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDeptReqRoomLogByRowId").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetDeptReqRoomLogByRowIdResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetDeptReqRoomLogByRowId(JsonConvert.DeserializeObject<GetDeptReqRoomLogByRowIdRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetDeptReqRoomLogByRowIdResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetDeptReqRoomLogLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetDeptReqRoomLogLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDeptReqRoomLogLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetDeptReqRoomLogLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetDeptReqRoomLogLst(JsonConvert.DeserializeObject<GetDeptReqRoomLogLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetDeptReqRoomLogLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetDeptReqRoomSummaryTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetDeptReqRoomSummary")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDeptReqRoomSummary").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetDeptReqRoomSummaryResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetDeptReqRoomSummary(JsonConvert.DeserializeObject<GetDeptReqRoomSummaryRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetDeptReqRoomSummaryResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetDeptRequestRoomLstByAgentCodeTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetDeptRequestRoomLstByAgentCode")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDeptRequestRoomLstByAgentCode").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetDeptRequestRoomLstByAgentCodeResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetDeptRequestRoomLstByAgentCode(JsonConvert.DeserializeObject<GetDeptRequestRoomLstByAgentCodeRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetDeptRequestRoomLstByAgentCodeResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetDeptRoomWeekCalendarSummaryTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetDeptRoomWeekCalendarSummary")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDeptRoomWeekCalendarSummary").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetDeptRoomWeekCalendarSummaryResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetDeptRoomWeekCalendarSummary(JsonConvert.DeserializeObject<GetDeptRoomWeekCalendarSummaryRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetDeptRoomWeekCalendarSummaryResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetPersonListTest() {
            /* removed
            if (__testCaseList.Any(x => x.wFunctionName == "GetPersonList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPersonList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetPersonList_BookingResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetPersonList(ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetPersonList_BookingResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
            */
        }

        [Test]
        public void GetDeptRoomActionLogByDeptRespRoomRidTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetDeptRoomActionLogByDeptRespRoomRid")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDeptRoomActionLogByDeptRespRoomRid").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetDeptRoomActionLogByDeptRespRoomRidResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetDeptRoomActionLogByDeptRespRoomRid(JsonConvert.DeserializeObject<GetDeptRoomActionLogByDeptRespRoomRidRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetDeptRoomActionLogByDeptRespRoomRidResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void HealthCheckTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "HealthCheck")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "HealthCheck").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<TestReturnModel> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType)) {
                            string _rtn = "";
                            _rtn = __info.HealthCheck();
                            if (_rtn == "SUCCESS" || _rtn == "UNDER_MAINTENANCE") {
                                _rtnMsg = "OK";
                                _t.wRtnMsg = _rtnMsg;
                            }
                            _rtnList = new List<TestReturnModel>();
                            _rtnList.Add(new TestReturnModel { wType = "Result", wStatus = _rtn });
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(TestReturnModel), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetProgramLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetProgramLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetProgramLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetProgramLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetProgramLst(JsonConvert.DeserializeObject<GetProgramLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetProgramLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetProgramAgentLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetProgramAgentLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetProgramAgentLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetProgramAgentLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetProgramAgentLst(JsonConvert.DeserializeObject<GetProgramAgentLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetProgramAgentLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetCashTransferRefund_RefNoTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCashTransferRefund_RefNo")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCashTransferRefund_RefNo").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetCashTransferRefund_RefNoResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetCashTransferRefund_RefNo(JsonConvert.DeserializeObject<GetCashTransferRefund_RefNoRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCashTransferRefund_RefNoResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }

        [Test]
        public void GetCashTransferRefundLstTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetCashTransferRefundLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCashTransferRefundLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetCashTransferRefundLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))
                            _rtnList = __info.GetCashTransferRefundLst(JsonConvert.DeserializeObject<GetCashTransferRefundLstRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCashTransferRefundLstResult), __testresultlist);

                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
                Assert.Fail(msg);
            }
        }    

    }

}