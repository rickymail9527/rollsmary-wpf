using NUnit.Framework;
using Newtonsoft.Json;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Diagnostics;
using RollsMarySCMWebApiInfo = RollsMary.WebAPI.SCM.Info.DataAccessObject;
using RollsMary.WebAPI.SCM.Models.RequestModels.V3;
using RollsMary.WebAPI.SCM.Models.ResponseModels.V3;

namespace RollsMary.Data.FlowTests {
    [TestFixture()]
    public class SCMv3FlowTests {
        private List<TestFlowCaseModel> __testCaseList = null;
        //  private DataAccessObject __webapiInfo = null;
        private RollsMarySCMWebApiInfo __scmWebApiInfo = null;
        private string __testLogConnection = "";

        private List<TestFlowResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;

        [OneTimeSetUp]
        public void Setup() {
            try {
                __testLogConnection = System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString;
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");
                UnitTest.Data.Repository.InitRepository("ROLLSMARYRPT");
                UnitTest.Data.Repository.InitRepository("SUNERP");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetFlowTestQueryList("ROLLSMARY");
                }

                if (__scmWebApiInfo == null)
                    __scmWebApiInfo = new RollsMarySCMWebApiInfo();



                if (__testresultlist == null)
                    __testresultlist = new List<TestFlowResultDtlModel>();

                RollsMary.UnitTest.Global.TestInfo.Init(ref __testProcessID, ref __sGUIDForTestBatchNo, ref __dtTestStartTime, "Rollsmary");

            } catch (System.Exception ex) {

                throw;
            }
        }

        [Test()]
        public void SetAgentLoginPwTest() {
            if (__testCaseList.Any(x => x.wProcessGrp == "SetAgentLoginPw")) {
                List<TestFlowCaseModel> _tcl = __testCaseList.Where(w => w.wProcessGrp == "SetAndGetProcessPokerTran" && w.wStep > 0).OrderBy(s => s.wStep).ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                long _refTestRID = 0;

                foreach (TestFlowCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = 0;
                    int _rtnErrorCode = 0;
                    string _rtnErrMsg = null;
                    //string _sGUID = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    SetAgentLoginPwRp _rtnList = null;

                    try {
                        if (_t.wAction == "Set" && _t.wMethod == "SetProcessPokerTran") {
                            _rtnList = __scmWebApiInfo.SetAgentLoginPw(JsonConvert.DeserializeObject<SetAgentLoginPwRt>(_t.wParams));

                            if (_rtnList != null) {
                                _rtnErrCode = 0;
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            }

                        } 
                        /*else if (_t.wAction == "Set" && _t.wMethod == "SetKeyAndCompareTran") {
                            string _rtn = "";
                            bool _status = false;
                            long _rid = 0;
                            TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.wParams);
                            _status = Func.SetKeyAndCompareTran(__sGUIDForTestBatchNo, _t, _rt.pRefKey, __testLogConnection, ref _rtn, ref _rtnErrorCode, ref _rtnErrMsg);
                            _refTestRID = _t.RowID;
                            if (_status) {
                                //_refTestRID = _rt.pRowID;
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTestFlowTranDel" && _refTestRID > 0) {
                            bool _status = false;
                            _rtnErrCode = 0;
                            _rtnErrMsg = "";
                            _status = Func.SetTestFlowTranDel(__sGUIDForTestBatchNo, _refTestRID, _t, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);

                            if (_status) {
                                _rtnList = new SetAgentLoginPwRp();
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _rtnList = null;
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }
                        }*/

                        TestFlowResultDtlModel _testResultDtlModel = Func.AddToTestFlowResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestFlowResultDtlModel _testResultDtlModel = Func.AddToTestFlowResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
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
                string msg = "No insert record into RollsMary_TestFlow table for testing.";
                __testresultlist.Add(Func.AddToTestFlowResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        /*
        [Test()]
        public void SetAndGetDepartmentTest() {
            if (__testCaseList.Any(x => x.wProcessGrp == "SetAndGetDepartment")) {
                List<TestFlowCaseModel> _tcl = __testCaseList.Where(w => w.wProcessGrp == "SetAndGetDepartment").OrderBy(s => s.wStep).ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                long rtnRowID = 0;
                long _refTestRID = 0;

                foreach (TestFlowCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = 0;
                    int _rtnErrorCode = 0;
                    string _rtnErrMsg = null;
                    //string _sGUID = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnList = null;

                    try {
                        if (_t.wAction == "Set" && _t.wMethod == "SetDepartment") {
                            _rtnList = __masterInfo.SetDepartment(JsonConvert.DeserializeObject<SetDepartmentRt>(_t.wParams), ref _rtnErrCode, ref _rtnMsg);

                            if (_rtnList != null) {
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            }

                        } else if (_t.wAction == "Get" && _t.wMethod == "GetDepartmentLst") {
                            rtnRowID = 0;
                            List<GetDepartmentLstResult> _rtnDeptLst = new List<GetDepartmentLstResult>();
                            _rtnDeptLst = __masterInfo.GetDepartmentLst(JsonConvert.DeserializeObject<GetDepartmentLstRt>(_t.wParams), ref _rtnMsg);

                            if (_rtnDeptLst != null) {
                                rtnRowID = _rtnDeptLst.Select(s => s.RowID).FirstOrDefault();
                                _rtnList = _rtnDeptLst;
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "UnitTest_SetTestFlowTran" && rtnRowID > 0) {
                            bool _status = false;
                            _rtnErrCode = 0;
                            _rtnErrMsg = "";
                            _refTestRID = _t.RowID;
                            TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.wParams);
                            TestFlowTranModel _testFlowRt = new TestFlowTranModel {
                                RowID = rtnRowID,
                                wDBName = _rt.pDBName,
                                wTableName = _rt.pTableName
                            };

                            _status = Func.SaveTestFlowTran(__sGUIDForTestBatchNo, _t.RowID, _testFlowRt, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);

                            if (_status) {
                                _rtnList = "true";
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _rtnList = "false";
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }
                            rtnRowID = 0;
                        } else if (_t.wAction == "Get" && _t.wMethod == "CompareTran" && _refTestRID > 0) {
                            bool _status = false;
                            _rtnErrCode = 0;
                            _rtnErrMsg = "";
                            TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.wParams);
                            string _test = _rt.pDataStr.ToString();

                            _status = Func.CompareTestTran(__sGUIDForTestBatchNo, _refTestRID, _rt.pFieldLst, _rt.pDataStr.ToString(), __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);

                            if (_status) {
                                _rtnList = "true";
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _rtnList = "false";
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }
                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTestFlowTran_Del" && _refTestRID > 0) {
                            bool _status = false;
                            _rtnErrCode = 0;
                            _rtnErrMsg = "";
                            //_refRID = _t.RowID;
                            //TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.wParams);

                            _status = Func.SetTestFlowTran_Del(__sGUIDForTestBatchNo, _refTestRID, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);

                            if (_status) {
                                _rtnList = "true";
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _rtnList = "false";
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }
                            rtnRowID = 0;
                        }
                        TestFlowResultDtlModel _testResultDtlModel = Func.AddToTestFlowResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestFlowResultDtlModel _testResultDtlModel = Func.AddToTestFlowResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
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
                __testresultlist.Add(Func.AddToTestFlowResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }
        */
        [OneTimeTearDown]
        public void AfterAllTest() {
            //Save result to DB.
            Func.SaveTestFlowResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount, __testLogConnection, __testProcessID);

        }
    }

}
