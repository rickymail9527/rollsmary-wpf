using NUnit.Framework;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;


namespace RollsMary.Data.Infos.OpCentralDb.Tests {
    [TestFixture()]
    public class OpCentralInfoTests {
        private List<TestCaseModel> __testCaseList = null;
        private OpCentralInfo __info = null;
        private List<TestResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;

        [TestFixtureSetUp]
        public void Setup() {

            try {

                UnitTest.Data.Repository.InitRepository("ROLLSMARY");
                UnitTest.Data.Repository.InitRepository("ROLLSMARY_OPERATE_CENTRAL");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "OpCentral");
                }

                if (__info == null)
                    __info = new OpCentralInfo();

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

            } catch (System.Exception) {

                throw;
            }
        }

        /*
        [Test()]
        public void GetOperateTranDtlByRefNoOutsideBySeqNoTest() {
            DateTime dtStart = DateTime.Now;
            int iTestCaseSeqNo = 1;
            string rtnMsg = "";
            string _rtnMsg = "SP Not Found - Skip";
            TestCaseModel _t = new TestCaseModel();
            Stopwatch _sw = Stopwatch.StartNew();
            string[] _rtnList = new string[1];
            _rtnList[0] = _rtnMsg;
            _t.wInputJson = "";
            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, true, null, __testresultlist);
            //__testresultlist.Add(_testResultDtlModel);
            rtnMsg = _testResultDtlModel.wTestResultMessage;

            //if (__testCaseList.Any(x => x.wFunctionName == "GetOperateTranDtlByRefNoOutsideBySeqNo")) {
            //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTranDtlByRefNoOutsideBySeqNo").ToList();
            //    DateTime dtStart = DateTime.Now;
            //    int iTestCaseSeqNo = 1;
            //    string TestResult = "";
            //    string rtnMsg = "";
            //    foreach (TestCaseModel _t in _tcl) {
            //        string _rtnMsg = "";
            //        Stopwatch _sw = Stopwatch.StartNew();
            //        List<GetOperateTranDtlByRefNoOutsideBySeqNoResult> _rtnList = null;
            //        try {
            //            if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
            //_rtnList = __info.GetOperateTranDtlByRefNoOutsideBySeqNo(JsonConvert.DeserializeObject<GetOperateTranDtlByRefNoOutsideBySeqNoRt>(_t.wInputJson), ref _rtnMsg);

            //            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(xxxxxxx));
            //            //__testresultlist.Add(_testResultDtlModel);
            //            if (_testResultDtlModel.wTestResult == "Fail") {
            //                TestResult = "Fail";
            //                rtnMsg = _testResultDtlModel.wTestResultMessage;
            //            }
            //        }catch (Exception _ex) {
            //            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
            //            //__testresultlist.Add(_testResultDtlModel);
            //            TestResult = "Fail";
            //            rtnMsg = _testResultDtlModel.wTestResultMessage;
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
            //    string msg = "No insert record into util.mUnitTest table for testing.";
            //    __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
            //    Assert.Fail(msg);
            //}
        }*/

        /*
        [Test()]
        public void GetSysTableByItemCodeTest() {
            DateTime dtStart = DateTime.Now;
            int iTestCaseSeqNo = 1;
            string rtnMsg = "";
            string _rtnMsg = "SP Not Found - Skip";
            TestCaseModel _t = new TestCaseModel();
            Stopwatch _sw = Stopwatch.StartNew();
            string[] _rtnList = new string[1];
            _rtnList[0] = _rtnMsg;
            _t.wInputJson = "";
            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, true, null, __testresultlist);
            //__testresultlist.Add(_testResultDtlModel);
            rtnMsg = _testResultDtlModel.wTestResultMessage;

            //if (__testCaseList.Any(x => x.wFunctionName == "GetSysTableByItemCode")) {
            //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSysTableByItemCode").ToList();
            //    DateTime dtStart = DateTime.Now;
            //    int iTestCaseSeqNo = 1;
            //    string TestResult = "";
            //    string rtnMsg = "";
            //    foreach (TestCaseModel _t in _tcl) {
            //        string _rtnMsg = "";
            //        Stopwatch _sw = Stopwatch.StartNew();
            //        List<GetSysTableByItemCodeResult> _rtnList = null;
            //        try {
            //            if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
            ////   _rtnList = __info.GetSysTableByItemCode(JsonConvert.DeserializeObject<GetSysTableByItemCodeRt>(_t.wInputJson), ref _rtnMsg);

            //            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(xxxxxxx));
            //            //__testresultlist.Add(_testResultDtlModel);
            //            if (_testResultDtlModel.wTestResult == "Fail") {
            //                TestResult = "Fail";
            //                rtnMsg = _testResultDtlModel.wTestResultMessage;
            //            }
            //        }catch (Exception _ex) {
            //            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
            //            //__testresultlist.Add(_testResultDtlModel);
            //            TestResult = "Fail";
            //            rtnMsg = _testResultDtlModel.wTestResultMessage;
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
            //    string msg = "No insert record into util.mUnitTest table for testing.";
            //    __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
            //    Assert.Fail(msg);
            //}
        }*/

        /*
        [Test()]
        public void GetOpTranCompListTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "GetOpTranCompList")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOpTranCompList").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<GetSysTableByItemCodeResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetSysTableByItemCode(JsonConvert.DeserializeObject<GetSysTableByItemCodeRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(GetSysTableByItemCodeResult), __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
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
                string msg = "No insert record into util.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }*/


        /* [Test()]
         public void GetOperateTranCustHisTest() {
             if (__testCaseList.Any(x => x.wFunctionName == "GetOperateTranCustHis")) {
                 List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTranCustHis").ToList();
                 DateTime dtStart = DateTime.Now;
                 int iTestCaseSeqNo = 1;
                 string TestResult = "";
                 string rtnMsg = "";
                 foreach (TestCaseModel _t in _tcl) {
                     string _rtnMsg = "";
                     Stopwatch _sw = Stopwatch.StartNew();
                     List<GetOperateTranCustHisResult> _rtnList = null;
                     try {
                         if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.GetOperateTranCustHis(JsonConvert.DeserializeObject<GetOperateTranCustHisRt>(_t.wInputJson), ref _rtnMsg);

                         TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(xxxxxxx));
                         //__testresultlist.Add(_testResultDtlModel);
                         if (_testResultDtlModel.wTestResult == "Fail") {
                             TestResult = "Fail";
                             rtnMsg = _testResultDtlModel.wTestResultMessage;
                         }
                     }catch (Exception _ex) {
                         TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                         //__testresultlist.Add(_testResultDtlModel);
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
                 string msg = "No insert record into util.mUnitTest table for testing.";
                 __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                 Assert.Fail(msg);
             }
         }*/

        /*
        [Test()]
        public void OperateTranInsertUpdateTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "OperateTranInsertUpdate")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "OperateTranInsertUpdate").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    long _rtnList = 0;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                            _rtnList = __info.OperateTranInsertUpdate(JsonConvert.DeserializeObject<OperateTranInsertUpdateRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        //__testresultlist.Add(_testResultDtlModel);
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
                string msg = "No insert record into util.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }*/

        /*
        [Test()]
        public void OperateUpdateAllowTranForBidTest() {
            DateTime dtStart = DateTime.Now;
            int iTestCaseSeqNo = 1;
            string rtnMsg = "";
            string _rtnMsg = "SP Not Found - Skip";
            TestCaseModel _t = new TestCaseModel();
            Stopwatch _sw = Stopwatch.StartNew();
            string[] _rtnList = new string[1];
            _rtnList[0] = _rtnMsg;
            _t.wInputJson = "";
            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, true, null, __testresultlist);
            //__testresultlist.Add(_testResultDtlModel);
            rtnMsg = _testResultDtlModel.wTestResultMessage;

            //if (__testCaseList.Any(x => x.wFunctionName == "OperateUpdateAllowTranForBid")) {
            //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "OperateUpdateAllowTranForBid").ToList();
            //    DateTime dtStart = DateTime.Now;
            //    int iTestCaseSeqNo = 1;
            //    string TestResult = "";
            //    string rtnMsg = "";
            //    foreach (TestCaseModel _t in _tcl) {
            //        string _rtnMsg = "";
            //        Stopwatch _sw = Stopwatch.StartNew();
            //        object _rtnList = null;
            //        try {
            //            __info.OperateUpdateAllowTranForBid(JsonConvert.DeserializeObject<OperateUpdateAllowTranForBidRt>(_t.wInputJson), ref _rtnMsg);

            //            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(xxxxxxx));
            //            //__testresultlist.Add(_testResultDtlModel);
            //            if (_testResultDtlModel.wTestResult == "Fail") {
            //                TestResult = "Fail";
            //                rtnMsg = _testResultDtlModel.wTestResultMessage;
            //            }
            //        }catch (Exception _ex) {
            //            TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
            //            //__testresultlist.Add(_testResultDtlModel);
            //            TestResult = "Fail";
            //            rtnMsg = _testResultDtlModel.wTestResultMessage;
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
            //    string msg = "No insert record into util.mUnitTest table for testing.";
            //    __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
            //    Assert.Fail(msg);
            //}
        }*/


        //[Test()]
        //public void GetOperateTranDtlByRefNoOutsideBySeqNoTest() {
        //    if (__testCaseList.Any(x => x.wFunctionName == "GetOperateTranDtlByRefNoOutsideBySeqNo")) {
        //        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTranDtlByRefNoOutsideBySeqNo").ToList();
        //        DateTime dtStart = DateTime.Now;
        //        int iTestCaseSeqNo = 1;
        //        string TestResult = "";
        //        string rtnMsg = "";
        //        foreach (TestCaseModel _t in _tcl) {
        //            string _rtnMsg = "";
        //            Stopwatch _sw = Stopwatch.StartNew();
        //            List<GetOperateTranDtlByRefNoOutsideBySeqNoResult> _rtnList = null;
        //            try {
        //                if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
        //                    _rtnList = __info.GetOperateTranDtlByRefNoOutsideBySeqNo(JsonConvert.DeserializeObject<GetOperateTranDtlByRefNoOutsideBySeqNoRt>(_t.wInputJson), ref _rtnMsg);

        //                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false);
        //                __testresultlist.Add(_testResultDtlModel);
        //                if (_testResultDtlModel.wTestResult == "Fail") {
        //                    TestResult = "Fail";
        //                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //                }
        //            } catch (Exception _ex) {
        //                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true);
        //                __testresultlist.Add(_testResultDtlModel);
        //                TestResult = "Fail";
        //                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //            }
        //            iTestCaseSeqNo++;
        //        }
        //        if (TestResult == "Fail") {
        //            Assert.Fail(rtnMsg);
        //        } else {
        //            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //        }
        //    } else {
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        string msg = "No insert record into util.mUnitTest table for testing.";
        //        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
        //        Assert.Fail(msg);
        //    }
        //}

        /*
        //[Test()]
        //public void GetSysTableByItemCodeTest() {
        //    if (__testCaseList.Any(x => x.wFunctionName == "GetSysTableByItemCode")) {
        //        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSysTableByItemCode").ToList();
        //        DateTime dtStart = DateTime.Now;
        //        int iTestCaseSeqNo = 1;
        //        string TestResult = "";
        //        string rtnMsg = "";
        //        foreach (TestCaseModel _t in _tcl) {
        //            string _rtnMsg = "";
        //            Stopwatch _sw = Stopwatch.StartNew();
        //            List<GetSysTableByItemCodeResult> _rtnList = null;
        //            try {
        //                _rtnList = __info.GetSysTableByItemCode(JsonConvert.DeserializeObject<GetSysTableByItemCodeRt>(_t.wInputJson), ref _rtnMsg);
        //                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false);
        //                __testresultlist.Add(_testResultDtlModel);
        //                if (_testResultDtlModel.wTestResult == "Fail") {
        //                    TestResult = "Fail";
        //                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //                }
        //            }catch (Exception _ex) {
        //                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true);
        //                __testresultlist.Add(_testResultDtlModel);
        //                TestResult = "Fail";
        //                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //            }
        //            iTestCaseSeqNo++;
        //        }
        //        if (TestResult == "Fail") {
        //            Assert.Fail(rtnMsg);
        //        } else {
        //            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //        }
        //    } else {
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        string msg = "No insert record into util.mUnitTest table for testing.";
        //        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
        //        Assert.Fail(msg);
        //    }
        //}
        //[Test()]
        //public void GetOpTranCompListTest() {
        //    if (__testCaseList.Any(x => x.wFunctionName == "GetOpTranCompList")) {
        //        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOpTranCompList").ToList();
        //        DateTime dtStart = DateTime.Now;
        //        int iTestCaseSeqNo = 1;
        //        string TestResult = "";
        //        string rtnMsg = "";
        //        foreach (TestCaseModel _t in _tcl) {
        //            string _rtnMsg = "";
        //            Stopwatch _sw = Stopwatch.StartNew();
        //            List<GetSysTableByItemCodeResult> _rtnList = null;
        //            try {
        //                _rtnList = __info.GetSysTableByItemCode(JsonConvert.DeserializeObject<GetSysTableByItemCodeRt>(_t.wInputJson), ref _rtnMsg);
        //                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false);
        //                __testresultlist.Add(_testResultDtlModel);
        //                if (_testResultDtlModel.wTestResult == "Fail") {
        //                    TestResult = "Fail";
        //                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //                }
        //            }catch (Exception _ex) {
        //                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true);
        //                __testresultlist.Add(_testResultDtlModel);
        //                TestResult = "Fail";
        //                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //            }
        //            iTestCaseSeqNo++;
        //        }
        //        if (TestResult == "Fail") {
        //            Assert.Fail(rtnMsg);
        //        } else {
        //            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //        }
        //    } else {
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        string msg = "No insert record into util.mUnitTest table for testing.";
        //        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
        //        Assert.Fail(msg);
        //    }
        //}
       /* [Test()]
         public void GetOperateTranCustHisTest() {
             if (__testCaseList.Any(x => x.wFunctionName == "GetOperateTranCustHis")) {
                 List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTranCustHis").ToList();
                 DateTime dtStart = DateTime.Now;
                 int iTestCaseSeqNo = 1;
                 string TestResult = "";
                 string rtnMsg = "";
                 foreach (TestCaseModel _t in _tcl) {
                     string _rtnMsg = "";
                     Stopwatch _sw = Stopwatch.StartNew();
                     List<GetOperateTranCustHisResult> _rtnList = null;
                     try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
                        _rtnList = __info.GetOperateTranCustHis(JsonConvert.DeserializeObject<GetOperateTranCustHisRt>(_t.wInputJson), ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false);
                        __testresultlist.Add(_testResultDtlModel);
                         if (_testResultDtlModel.wTestResult == "Fail") {
                             TestResult = "Fail";
                             rtnMsg = _testResultDtlModel.wTestResultMessage;
                         }
                    }catch (Exception _ex) {
                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true);
                        __testresultlist.Add(_testResultDtlModel);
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
                 string msg = "No insert record into util.mUnitTest table for testing.";
                 __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                 Assert.Fail(msg);
             }
         }*/
        //[Test()]
        //public void OperateTranInsertUpdateTest() {
        //    if (__testCaseList.Any(x => x.wFunctionName == "OperateTranInsertUpdate")) {
        //        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "OperateTranInsertUpdate").ToList();
        //        DateTime dtStart = DateTime.Now;
        //        int iTestCaseSeqNo = 1;
        //        string TestResult = "";
        //        string rtnMsg = "";
        //        foreach (TestCaseModel _t in _tcl) {
        //            string _rtnMsg = "";
        //            Stopwatch _sw = Stopwatch.StartNew();
        //            long _rtnList = 0;
        //            try {
        //                _rtnList = __info.OperateTranInsertUpdate(JsonConvert.DeserializeObject<OperateTranInsertUpdateRt>(_t.wInputJson), ref _rtnMsg);
        //                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false);
        //                __testresultlist.Add(_testResultDtlModel);
        //                if (_testResultDtlModel.wTestResult == "Fail") {
        //                    TestResult = "Fail";
        //                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //                }
        //            }catch (Exception _ex) {
        //                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true);
        //                __testresultlist.Add(_testResultDtlModel);
        //                TestResult = "Fail";
        //                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //            }
        //            iTestCaseSeqNo++;
        //        }
        //        if (TestResult == "Fail") {
        //            Assert.Fail(rtnMsg);
        //        } else {
        //            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //        }
        //    } else {
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        string msg = "No insert record into util.mUnitTest table for testing.";
        //        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
        //        Assert.Fail(msg);
        //    }
        //}
        //[Test()]
        //public void OperateUpdateAllowTranForBidTest() {
        //    if (__testCaseList.Any(x => x.wFunctionName == "OperateUpdateAllowTranForBid")) {
        //        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "OperateUpdateAllowTranForBid").ToList();
        //        DateTime dtStart = DateTime.Now;
        //        int iTestCaseSeqNo = 1;
        //        string TestResult = "";
        //        string rtnMsg = "";
        //        foreach (TestCaseModel _t in _tcl) {
        //            string _rtnMsg = "";
        //            Stopwatch _sw = Stopwatch.StartNew();
        //            object _rtnList = null;
        //            try {
        //                __info.OperateUpdateAllowTranForBid(JsonConvert.DeserializeObject<OperateUpdateAllowTranForBidRt>(_t.wInputJson), ref _rtnMsg);
        //                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false);
        //                __testresultlist.Add(_testResultDtlModel);
        //                if (_testResultDtlModel.wTestResult == "Fail") {
        //                    TestResult = "Fail";
        //                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //                }
        //            }catch (Exception _ex) {
        //                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true);
        //                __testresultlist.Add(_testResultDtlModel);
        //                TestResult = "Fail";
        //                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //            }
        //            iTestCaseSeqNo++;
        //        }
        //        if (TestResult == "Fail") {
        //            Assert.Fail(rtnMsg);
        //        } else {
        //            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //        }
        //    } else {
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        string msg = "No insert record into util.mUnitTest table for testing.";
        //        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
        //        Assert.Fail(msg);
        //    }
        //}
        //[Test()]
        //public void GetAppsRegistrationInfoByAppsIDTest() {
        //    if (__testCaseList.Any(x => x.wFunctionName == "GetAppsRegistrationInfoByAppsID")) {
        //        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAppsRegistrationInfoByAppsID").ToList();
        //        DateTime dtStart = DateTime.Now;
        //        int iTestCaseSeqNo = 1;
        //        string TestResult = "";
        //        string rtnMsg = "";
        //        foreach (TestCaseModel _t in _tcl) {
        //            string _rtnMsg = "";
        //            Stopwatch _sw = Stopwatch.StartNew();
        //            List<GetAppsRegistrationInfoByAppsIDResult> _rtnList = null;
        //            try {
        //                _rtnList = __info.GetAppsRegistrationInfoByAppsID(JsonConvert.DeserializeObject<GetAppsRegistrationInfoByAppsIDRt>(_t.wInputJson), ref _rtnMsg);
        //                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false);
        //                __testresultlist.Add(_testResultDtlModel);
        //                if (_testResultDtlModel.wTestResult == "Fail") {
        //                    TestResult = "Fail";
        //                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //                }
        //            }catch (Exception _ex) {
        //                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true);
        //                __testresultlist.Add(_testResultDtlModel);
        //                TestResult = "Fail";
        //                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //            }
        //            iTestCaseSeqNo++;
        //        }
        //        if (TestResult == "Fail") {
        //            Assert.Fail(rtnMsg);
        //        } else {
        //            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //        }
        //    } else {
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        string msg = "No insert record into util.mUnitTest table for testing.";
        //        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
        //        Assert.Fail(msg);
        //    }
        //}



        /// <summary>
        /// This function will run after all selected test in this class is finished.
        /// </summary>
        [NUnit.Framework.OneTimeTearDown]
        public void AfterAllTest() {
            //Save result to DB.
            Func.SaveTestResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount, System.Configuration.ConfigurationManager.ConnectionStrings["RollsMary.Data.Properties.Settings.RollsMaryRptConnectionString"].ConnectionString, __testProcessID);

        }

    }
}