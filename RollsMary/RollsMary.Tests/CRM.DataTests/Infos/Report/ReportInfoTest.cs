using CRM.Data.DataContext.ReportDataContext;
using CRM.Data.Infos.Report;
using CRM.Data.RequestModels.Report;
using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;

namespace CRM.DataTests.Infos.Report {
    [TestFixture()]
    public class ReportInfoTest {
        private List<TestCaseModel> __testCaseList = null;
        //private ReportInfo __info = null;
        private Data.Infos.Report.ExcelReport.ExcelReportInfo __excelInfo = new Data.Infos.Report.ExcelReport.ExcelReportInfo();
        private Data.Infos.Report.ReportInfo __info = new ReportInfo();
        // Store test result and save to DB after all tests finished
        private List<TestResultDtlModel> __testresultlist = null;
        // Store test start time
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;


        [OneTimeSetUp]
        public void Setup() {
            RollsMary.UnitTest.Data.Repository.InitRepository("CRM");

            if (__testCaseList == null)
                __testCaseList = RollsMary.UnitTest.Data.Repository.GetUnitTestQueryList("", "Report", "CRM");

            if (__excelInfo == null)
                __excelInfo = new Data.Infos.Report.ExcelReport.ExcelReportInfo();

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


        [Test()]
        public void GetAccessTokenTest() {
            // Skip: It has set function 
        }


        [Test()]
        public void GetRptAdviceTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRptAdvice")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRptAdvice").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptAdviceResult> _rtnList = null;

                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.InputJson);
                            _rtnList = __excelInfo.GetRptAdvice(_rt.pXMLFilterStr, _rt.pLang, ref _rtnMsg).ToList();
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptAdviceResult), __testresultlist);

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
        public void GetRptAdditionalExpensesTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRptAdditionalExpenses")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRptAdditionalExpenses").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptAdditionalExpensesResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))
                            _rtnList = __excelInfo.GetRptAdditionalExpenses(JsonConvert.DeserializeObject<GetRptAdditionalExpensesRt>(_t.InputJson), ref _rtnMsg).ToList();

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptAdditionalExpensesResult), __testresultlist);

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
        public void GetRptBookingAirTicketTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRptBookingAirTicket")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRptBookingAirTicket").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptBookingAirTicketResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))
                            _rtnList = __excelInfo.GetRptBookingAirTicket(JsonConvert.DeserializeObject<GetRptBookingAirTicketRt>(_t.InputJson), ref _rtnMsg).ToList();

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptBookingAirTicketResult), __testresultlist);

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
        public void GetRptBookingFerryTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRptBookingFerry")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRptBookingFerry").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptBookingFerryResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))
                            _rtnList = __excelInfo.GetRptBookingFerry(JsonConvert.DeserializeObject<GetRptBookingFerryRt>(_t.InputJson), ref _rtnMsg).ToList();

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptBookingFerryResult), __testresultlist);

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
        public void GetRptBookingHeliTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRptBookingHeli")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRptBookingHeli").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptBookingHeliResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))
                            _rtnList = __excelInfo.GetRptBookingHeli(JsonConvert.DeserializeObject<GetRptBookingHeliRt>(_t.InputJson), ref _rtnMsg).ToList();

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptBookingHeliResult), __testresultlist);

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
        public void GetRptBookingPickupTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRptBookingPickup")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRptBookingPickup").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptBookingPickupResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))
                            _rtnList = __excelInfo.GetRptBookingPickup(JsonConvert.DeserializeObject<GetRptBookingPickupRt>(_t.InputJson), ref _rtnMsg).ToList();

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptBookingPickupResult), __testresultlist);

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
        public void GetRptBookingPrivatePlaneTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRptBookingPrivatePlane")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRptBookingPrivatePlane").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptBookingPrivatePlaneResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))
                            _rtnList = __excelInfo.GetRptBookingPrivatePlane(JsonConvert.DeserializeObject<GetRptBookingPrivatePlaneRt>(_t.InputJson), ref _rtnMsg).ToList();

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptBookingPrivatePlaneResult), __testresultlist);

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
        public void GetRptBookingShowTicketTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRptBookingShowTicket")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRptBookingShowTicket").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptBookingShowTicketResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))
                            _rtnList = __excelInfo.GetRptBookingShowTicket(JsonConvert.DeserializeObject<GetRptBookingShowTicketRt>(_t.InputJson), ref _rtnMsg).ToList();

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptBookingShowTicketResult), __testresultlist);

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
        public void GetRptComplaintTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRptComplaint")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRptComplaint").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptComplaintResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.InputJson);
                            _rtnList = __excelInfo.GetRptComplaint(_rt.pXMLFilterStr, _rt.pLang, ref _rtnMsg).ToList();
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptComplaintResult), __testresultlist);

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
        public void GetCRMReportLstTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetCRMReportLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetCRMReportLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetCRMReportLstResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))
                            _rtnList = __info.GetCRMReportLst(JsonConvert.DeserializeObject<GetCRMReportLstRt>(_t.InputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCRMReportLstResult), __testresultlist);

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
        public void GetEventLstTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetEventLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetEventLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetEventLst_ReportResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            _rtnList = __info.GetEventLst(JsonConvert.DeserializeObject<GetEventLstRt>(_t.InputJson), ref _rtnMsg);

                            if (_rtnList == null && _rtnMsg.ToUpper() == "OK")
                                _rtnList = new List<GetEventLst_ReportResult>();
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetEventLst_ReportResult), __testresultlist);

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
        public void GetExpenseTypeTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetExpenseType")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetExpenseType").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetExpenseType_ReportResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            _rtnList = __info.GetExpenseType(JsonConvert.DeserializeObject<GetExpenseType_ReportRt>(_t.InputJson), ref _rtnMsg);

                            if (_rtnList == null && _rtnMsg.ToUpper() == "OK")
                                _rtnList = new List<GetExpenseType_ReportResult>();
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetExpenseType_ReportResult), __testresultlist);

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
        public void GetFilterParamListTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetFilterParamList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetFilterParamList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetParamListResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            _rtnList = __info.GetFilterParamList(JsonConvert.DeserializeObject<GetFilterParamLstRt>(_t.InputJson), ref _rtnMsg);

                            if (_rtnList == null && _rtnMsg.ToUpper() == "OK")
                                _rtnList = new List<GetParamListResult>();
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetParamListResult), __testresultlist);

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
        public void GetHotelTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetHotel")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetHotel").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetHotel_ReportResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            _rtnList = __info.GetHotel(JsonConvert.DeserializeObject<GetHotel_ReportRt>(_t.InputJson), ref _rtnMsg);

                            if (_rtnList == null && _rtnMsg.ToUpper() == "OK")
                                _rtnList = new List<GetHotel_ReportResult>();
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetHotel_ReportResult), __testresultlist);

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
        public void GetRouteTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRoute")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRoute").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRoute_ReportResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            _rtnList = __info.GetRoute(JsonConvert.DeserializeObject<GetRoute_ReportRt>(_t.InputJson), ref _rtnMsg);

                            if (_rtnList == null && _rtnMsg.ToUpper() == "OK")
                                _rtnList = new List<GetRoute_ReportResult>();
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRoute_ReportResult), __testresultlist);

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
        public void GetRptBookingCheckInServiceTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRptBookingCheckInService")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRptBookingCheckInService").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptBookingCheckInServiceResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            _rtnList = __excelInfo.GetRptBookingCheckInService(JsonConvert.DeserializeObject<GetRptBookingCheckInServiceRt>(_t.InputJson), ref _rtnMsg).ToList();

                            if (_rtnList == null && _rtnMsg.ToUpper() == "OK")
                                _rtnList = new List<GetRptBookingCheckInServiceResult>();
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptBookingCheckInServiceResult), __testresultlist);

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
        public void GetRptChecFlightkBookingExpenseTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRptChecFlightkBookingExpense")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRptChecFlightkBookingExpense").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptCheckFlightBookingExpenseResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            _rtnList = __excelInfo.GetRptChecFlightkBookingExpense(JsonConvert.DeserializeObject<GetRptCheckFlightBookingExpenseRt>(_t.InputJson), ref _rtnMsg).ToList();

                            if (_rtnList == null && _rtnMsg.ToUpper() == "OK")
                                _rtnList = new List<GetRptCheckFlightBookingExpenseResult>();
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptCheckFlightBookingExpenseResult), __testresultlist);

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
        public void GetRptCheckBookingExpenseTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRptCheckBookingExpense")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRptCheckBookingExpense").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptCheckBookingExpenseResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            _rtnList = __excelInfo.GetRptCheckBookingExpense(JsonConvert.DeserializeObject<GetRptCheckBookingExpenseRt>(_t.InputJson), ref _rtnMsg).ToList();

                            if (_rtnList == null && _rtnMsg.ToUpper() == "OK")
                                _rtnList = new List<GetRptCheckBookingExpenseResult>();
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptCheckBookingExpenseResult), __testresultlist);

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
        public void GetRptDeptRequestRoomTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRptDeptRequestRoom")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRptDeptRequestRoom").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptDeptRequestRoomResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.InputJson);
                            _rtnList = __excelInfo.GetRptDeptRequestRoom(_rt.pXMLFilterStr, _rt.pLang, ref _rtnMsg).ToList();

                            if (_rtnList == null && _rtnMsg.ToUpper() == "OK")
                                _rtnList = new List<GetRptDeptRequestRoomResult>();
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptDeptRequestRoomResult), __testresultlist);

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
        public void GetRptDeptRequestRoomSummaryTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRptDeptRequestRoomSummary")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRptDeptRequestRoomSummary").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptDeptRequestRoomSummaryResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.InputJson);
                            _rtnList = __excelInfo.GetRptDeptRequestRoomSummary(_rt.pEventRid, _rt.pLangCd, ref _rtnMsg).ToList();

                            if (_rtnList == null && _rtnMsg.ToUpper() == "OK")
                                _rtnList = new List<GetRptDeptRequestRoomSummaryResult>();
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptDeptRequestRoomSummaryResult), __testresultlist);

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
        public void GetRptDeptResponseRoomTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRptDeptResponseRoom")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRptDeptResponseRoom").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptDeptResponseRoomResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.InputJson);
                            _rtnList = __excelInfo.GetRptDeptResponseRoom(_rt.pXMLDeptReqRoom, _rt.pLangCd, ref _rtnMsg).ToList();

                            if (_rtnList == null && _rtnMsg.ToUpper() == "OK")
                                _rtnList = new List<GetRptDeptResponseRoomResult>();
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptDeptResponseRoomResult), __testresultlist);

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
        public void GetRpteCounterLogTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRpteCounterLog")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRpteCounterLog").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptCounterLogResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            _rtnList = __excelInfo.GetRpteCounterLog(JsonConvert.DeserializeObject<GetRptCounterLogRt>(_t.InputJson), ref _rtnMsg).ToList();

                            if (_rtnList == null && _rtnMsg.ToUpper() == "OK")
                                _rtnList = new List<GetRptCounterLogResult>();
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptCounterLogResult), __testresultlist);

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
        public void GetRptFerryAllotmentTicketTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRptFerryAllotmentTicket")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRptFerryAllotmentTicket").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptFerryAllotmentTicketResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            _rtnList = __excelInfo.GetRptFerryAllotmentTicket(JsonConvert.DeserializeObject<GetRptFerryAllotmentTicketRt>(_t.InputJson), ref _rtnMsg).ToList();

                            if (_rtnList == null && _rtnMsg.ToUpper() == "OK")
                                _rtnList = new List<GetRptFerryAllotmentTicketResult>();
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptFerryAllotmentTicketResult), __testresultlist);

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
        public void GetRptGiftTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRptGift")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRptGift").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptGiftResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.InputJson);
                            _rtnList = __excelInfo.GetRptGift(_rt.pXMLFilterStr, _rt.pLangCd, ref _rtnMsg).ToList();

                            if (_rtnList == null && _rtnMsg.ToUpper() == "OK")
                                _rtnList = new List<GetRptGiftResult>();
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptGiftResult), __testresultlist);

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
        public void GetRptHotelCheckInTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRptHotelCheckIn")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRptHotelCheckIn").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptHotelCheckInResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            _rtnList = __excelInfo.GetRptHotelCheckIn(JsonConvert.DeserializeObject<GetRptHotelCheckInRt>(_t.InputJson), ref _rtnMsg).ToList();

                            if (_rtnList == null && _rtnMsg.ToUpper() == "OK")
                                _rtnList = new List<GetRptHotelCheckInResult>();
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptHotelCheckInResult), __testresultlist);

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
        public void GetRptPointsTradingTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRptPointsTrading")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRptPointsTrading").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptPointsTradingResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.InputJson);
                            _rtnList = __excelInfo.GetRptPointsTrading(_rt.pXMLFilterStr, _rt.pLangCd, ref _rtnMsg).ToList();

                            if (_rtnList == null && _rtnMsg.ToUpper() == "OK")
                                _rtnList = new List<GetRptPointsTradingResult>();
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptPointsTradingResult), __testresultlist);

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
        public void GetRptPointsTradingHistoryTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRptPointsTradingHistory")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRptPointsTradingHistory").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptPointsTradingHistoryResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.InputJson);
                            _rtnList = __excelInfo.GetRptPointsTradingHistory(_rt.pXMLFilterStr, _rt.pLangCd, ref _rtnMsg).ToList();

                            if (_rtnList == null && _rtnMsg.ToUpper() == "OK")
                                _rtnList = new List<GetRptPointsTradingHistoryResult>();
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptPointsTradingHistoryResult), __testresultlist);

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
        public void GetRptPurchaseTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRptPurchase")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRptPurchase").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptPurchaseResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.InputJson);
                            _rtnList = __excelInfo.GetRptPurchase(_rt.pXMLFilterStr, _rt.pLangCd, ref _rtnMsg).ToList();

                            if (_rtnList == null && _rtnMsg.ToUpper() == "OK")
                                _rtnList = new List<GetRptPurchaseResult>();
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptPurchaseResult), __testresultlist);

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
        public void GetRptStockAdjustmentTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRptStockAdjustment")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRptStockAdjustment").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptStockAdjustmentResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.InputJson);
                            _rtnList = __excelInfo.GetRptStockAdjustment(_rt.pXMLFilterStr, _rt.pLangCd, ref _rtnMsg).ToList();

                            if (_rtnList == null && _rtnMsg.ToUpper() == "OK")
                                _rtnList = new List<GetRptStockAdjustmentResult>();
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptStockAdjustmentResult), __testresultlist);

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
        public void GetRptStockMovementTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRptStockMovement")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRptStockMovement").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptStockMovementResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.InputJson);
                            _rtnList = __excelInfo.GetRptStockMovement(_rt.pXMLFilterStr, _rt.pLangCd, ref _rtnMsg).ToList();

                            if (_rtnList == null && _rtnMsg.ToUpper() == "OK")
                                _rtnList = new List<GetRptStockMovementResult>();
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptStockMovementResult), __testresultlist);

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
        public void GetRptStockSalesTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRptStockSales")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRptStockSales").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptStockSalesResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.InputJson);
                            _rtnList = __excelInfo.GetRptStockSales(_rt.pXMLFilterStr, _rt.pLangCd, ref _rtnMsg).ToList();

                            if (_rtnList == null && _rtnMsg.ToUpper() == "OK")
                                _rtnList = new List<GetRptStockSalesResult>();
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptStockSalesResult), __testresultlist);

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
        public void GetRptVoucherTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRptVoucher")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRptVoucher").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptVoucherResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            _rtnList = __excelInfo.GetRptVoucher(JsonConvert.DeserializeObject<GetRptVoucherRt>(_t.InputJson), ref _rtnMsg).ToList();

                            if (_rtnList == null && _rtnMsg.ToUpper() == "OK")
                                _rtnList = new List<GetRptVoucherResult>();
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptVoucherResult), __testresultlist);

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
            if (__testCaseList.Any(x => x.FunctionName == "GetServiceCounter")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetServiceCounter").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetServiceCounterResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            _rtnList = __info.GetServiceCounter(JsonConvert.DeserializeObject<GetServiceCounterRt>(_t.InputJson), ref _rtnMsg);

                            if (_rtnList == null && _rtnMsg.ToUpper() == "OK")
                                _rtnList = new List<GetServiceCounterResult>();
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetServiceCounterResult), __testresultlist);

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
        public void GetTravelAgencyListTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetTravelAgencyList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetTravelAgencyList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetTravelAgencyList_ReportResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            _rtnList = __info.GetTravelAgencyList(JsonConvert.DeserializeObject<GetTravelAgencyList_ReportRt>(_t.InputJson), ref _rtnMsg);

                            if (_rtnList == null && _rtnMsg.ToUpper() == "OK")
                                _rtnList = new List<GetTravelAgencyList_ReportResult>();
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetTravelAgencyList_ReportResult), __testresultlist);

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
        public void GetRptTaskSheetTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRptTaskSheet")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRptTaskSheet").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptTaskSheetResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.InputJson);
                            _rtnList = __excelInfo.GetRptTaskSheet(_rt.pXMLFilterStr, _rt.pLangCd, ref _rtnMsg).ToList();

                            if (_rtnList == null && _rtnMsg.ToUpper() == "OK")
                                _rtnList = new List<GetRptTaskSheetResult>();
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptTaskSheetResult), __testresultlist);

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
        public void GetRptCorpEventTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRptCorpEvent")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRptCorpEvent").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetRptCorpEventResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.InputJson);
                            _rtnList = __excelInfo.GetRptCorpEvent(_rt.pXMLFilterStr, _rt.pLangCd, ref _rtnMsg).ToList();

                            if (_rtnList == null && _rtnMsg.ToUpper() == "OK")
                                _rtnList = new List<GetRptCorpEventResult>();
                        }
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptCorpEventResult), __testresultlist);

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
        public void GetCompanyLstTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetCompanyLst")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetCompanyLst").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetCompanyLstForReportResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type))
                            _rtnList = __info.GetCompanyLst(JsonConvert.DeserializeObject<GetCompanyLstRt>(_t.InputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetCompanyLstForReportResult), __testresultlist);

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
        public void GetRptDeptRequestRoomRollingTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRptDeptRequestRoomRolling")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRptDeptRequestRoomRolling").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    GetRptDeptRequestRoomRollingResult[] _result = null;
                    List<GetRptDeptRequestRoomRollingResult[]> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.InputJson);
                            _result = __excelInfo.GetRptDeptRequestRoomRolling(_rt.pFilterXML, _rt.pLangCd, ref _rtnMsg);
                            if (_result != null || (_rtnMsg.ToUpper() == "OK" && _result == null)) {
                                _rtnList = new List<GetRptDeptRequestRoomRollingResult[]>();
                                _rtnList.Add(_result);
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptDeptRequestRoomRollingResult), __testresultlist);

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
        public void GetRptHotelRoomPriceTest() {
            if (__testCaseList.Any(x => x.FunctionName == "GetRptHotelRoomPrice")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRptHotelRoomPrice").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    GetRptHotelRoomPriceResult[] _result = null;
                    List<GetRptHotelRoomPriceResult[]> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.InputJson);
                            _result = __excelInfo.GetRptHotelRoomPrice(_rt.pFilterXML, _rt.pLangCd, ref _rtnMsg);
                            if (_result != null || (_rtnMsg.ToUpper() == "OK" && _result == null)) {
                                _rtnList = new List<GetRptHotelRoomPriceResult[]>();
                                _rtnList.Add(_result);
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptHotelRoomPriceResult), __testresultlist);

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
        public void GetRptDeptRequestRoomProgressTest() {
            /*
             // SP Not Found
             *if (__testCaseList.Any(x => x.FunctionName == "GetRptDeptRequestRoomProgress")) {
                 List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "GetRptDeptRequestRoomProgress").ToList();
                 DateTime dtStart = DateTime.Now;
                 int iTestCaseSeqNo = 1;
                 string TestResult = "";
                 string rtnMsg = "";
                 foreach (TestCaseModel _t in _tcl) {
                     string _rtnMsg = "";
                     Stopwatch _sw = Stopwatch.StartNew();
                     GetRptDeptRequestRoomProgressResult[] _result = null;
                     List<GetRptDeptRequestRoomProgressResult[]> _rtnList = null;
                     try {
                         if (Func.IsUnitTestCase(_t.Type)) {
                             TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.InputJson);
                             _result = __excelInfo.GetRptDeptRequestRoomProgress(_rt.pFilterXML, _rt.pLangCd, ref _rtnMsg);
                             if (_result != null || (_rtnMsg.ToUpper() == "OK" && _result == null)) {
                                 _rtnList = new List<GetRptDeptRequestRoomProgressResult[]>();
                                 _rtnList.Add(_result);
                             }
                         }

                         TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetRptDeptRequestRoomProgressResult), __testresultlist);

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
        public void SUNCRM_GetRptDeptRoomSummaryTest() {
            if (__testCaseList.Any(x => x.FunctionName == "SUNCRM_GetRptDeptRoomSummary")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.FunctionName == "SUNCRM_GetRptDeptRoomSummary").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SUNCRM_GetRptDeptRoomSummaryResult[] _result = null;
                    List<SUNCRM_GetRptDeptRoomSummaryResult[]> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.Type)) {
                            TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.InputJson);
                            _result = __excelInfo.SUNCRM_GetRptDeptRoomSummary(_rt.pFilterXML, _rt.pLangCd, ref _rtnMsg);
                            if (_result != null || (_rtnMsg.ToUpper() == "OK" && _result == null)) {
                                _rtnList = new List<SUNCRM_GetRptDeptRoomSummaryResult[]>();
                                _rtnList.Add(_result);
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetRptDeptRoomSummaryResult), __testresultlist);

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
    }
}
