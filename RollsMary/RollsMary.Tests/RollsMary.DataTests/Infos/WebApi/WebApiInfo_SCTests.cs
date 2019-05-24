using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Data.DataContext.CRMWebApiContext;
using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Data.RequestModels;
using RollsMary.Data.RequestModels.Report;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;


namespace RollsMary.Data.Infos.WebApi.Tests {
    [TestFixture()]
    public partial class WebApiInfoTests {

        [Test()]
        public void SC_GetAgentIVRTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SC_GetAgentIVR")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SC_GetAgentIVR").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    SC_GetAgentIVRResult _result = null;
                    List<SC_GetAgentIVRResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType)) { // when wType = [STRUCTURE] skip this
                            _result = __info.SC_GetAgentIVR(JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson).pAgentCodeIn);
                            if (_result != null) {
                                _rtnList = new List<SC_GetAgentIVRResult>();
                                _rtnList.Add(_result);
                            } else if (_rtnMsg.ToUpper() == "OK" && _result == null) {
                                _result = new SC_GetAgentIVRResult();
                                _rtnList = new List<SC_GetAgentIVRResult>();
                                _rtnList.Add(_result);
                            }
                        }

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SC_GetAgentIVRResult), __testresultlist);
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
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }

        /*
        [Test()]
        public void SC_GetAgentIVRTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SC_GetAgentIVR").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                SC_GetAgentIVRResult _rtnList = __info.SC_GetAgentIVR(rt.pAgentCodeIn);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SC_SetRequestID() {
        //    Assert.Fail();
        //}

        [Test()]
        public void SC_GetRequestTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SC_GetRequest").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                SC_GetRequestResult _rtnList = __info.SC_GetRequest(rt.pRequestID);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SC_SetVerifyAllPass() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SC_SetGrpAdviceAndReq() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SC_SetComplaintAndFollow() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetApiAuthDone() {
        //    Assert.Fail();
        //}

        [Test()]
        public void SC_GetCreditLimitInfoTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SC_GetCreditLimitInfo").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                //WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SC_GetCreditLimitInfoResult> _rtnList = __info.SC_GetCreditLimitInfo(JsonConvert.DeserializeObject<SC_GetCreditLimitRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SUN_SetTransferCentre() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SUN_SetIVR() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void TG_SetExpTransfer() {
        //    Assert.Fail();
        //}


        [Test()]
        public void SC_GetTelRequestTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SC_GetTelRequest").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? pErrCode = -1;
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                SC_GetTelRequestResult _rtnList = __info.SC_GetTelRequest(rt.pGuid, ref pErrCode, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SC_SetAppIVRStatus() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SC_SetResetOTP() {
        //    Assert.Fail();
        //}
        [Test()]
        public void SC_GetRequestIDRemainTimeTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SC_GetRequestIDRemainTime").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? pErrCode = -1;


                Stopwatch _sw = Stopwatch.StartNew();
                SC_GetRequestIDRemainTimeResult _rtnList = __info.SC_GetRequestIDRemainTime(JsonConvert.DeserializeObject<SC_GetRequestIDRemainTimeRt>(_t.wInputJson), ref pErrCode, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }


        [Test()]
        public void SC_GetServiceCounterTset() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SC_GetServiceCounter").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? pErrCode = -1;


                Stopwatch _sw = Stopwatch.StartNew();
                List<SC_GetServiceCounterResult> _rtnList = __info.SC_GetServiceCounter(JsonConvert.DeserializeObject<SC_GetServiceCounterRt>(_t.wInputJson), ref pErrCode, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SC_GetDepartmentTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SC_GetRequestIDRemainTimeRt").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? pErrCode = -1;


                Stopwatch _sw = Stopwatch.StartNew();
                List<SC_GetDepartmentResult> _rtnList = __info.SC_GetDepartment(JsonConvert.DeserializeObject<SC_GetDepartmentRt>(_t.wInputJson), ref pErrCode, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SC_GetUserListTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SC_GetUserList").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? pErrCode = -1;


                Stopwatch _sw = Stopwatch.StartNew();
                List<SC_GetUserListResult> _rtnList = __info.SC_GetUserList(JsonConvert.DeserializeObject<SC_GetUserListRt>(_t.wInputJson), ref pErrCode, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SC_GetLookUpByTypeListTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SC_GetLookUpByTypeList").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? pErrCode = -1;


                Stopwatch _sw = Stopwatch.StartNew();
                List<SC_GetLookUpByTypeListResult> _rtnList = __info.SC_GetLookUpByTypeList(JsonConvert.DeserializeObject<SC_GetLookUpByTypeListRt>(_t.wInputJson), ref pErrCode, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SC_GetTaskSheetTypeListTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SC_GetTaskSheetTypeList").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? pErrCode = -1;


                Stopwatch _sw = Stopwatch.StartNew();
                List<SC_GetTaskSheetTypeListResult> _rtnList = __info.SC_GetTaskSheetTypeList(JsonConvert.DeserializeObject<SC_GetTaskSheetTypeRt>(_t.wInputJson), ref pErrCode, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SC_GetCompanyListTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SC_GetCompanyList").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? pErrCode = -1;


                Stopwatch _sw = Stopwatch.StartNew();
                List<SC_GetCompanyListResult> _rtnList = __info.SC_GetCompanyList(JsonConvert.DeserializeObject<SC_GetCompanyListRt>(_t.wInputJson), ref pErrCode, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SC_GetAdviceAndReqTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SC_GetAdviceAndReq").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? pErrCode = -1;


                Stopwatch _sw = Stopwatch.StartNew();
                List<SC_GetAdviceAndReqResult> _rtnList = __info.SC_GetAdviceAndReq(JsonConvert.DeserializeObject<SC_GetAdviceAndReqRt>(_t.wInputJson), ref pErrCode, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SC_GetTaskSheetByRelatedRidTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SC_GetTaskSheetByRelatedRid").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? pErrCode = -1;


                Stopwatch _sw = Stopwatch.StartNew();
                List<SC_GetTaskSheetByRelatedRidResult> _rtnList = __info.SC_GetTaskSheetByRelatedRid(JsonConvert.DeserializeObject<SC_GetTaskSheetByRelatedRidRt>(_t.wInputJson), ref pErrCode, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SC_GetComplaintFollowByComplaintRidTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SC_GetComplaintFollowByComplaintRid").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? pErrCode = -1;


                Stopwatch _sw = Stopwatch.StartNew();
                List<SC_GetComplaintFollowByComplaintRidResult> _rtnList = __info.SC_GetComplaintFollowByComplaintRid(JsonConvert.DeserializeObject<SC_GetComplaintFollowByComplaintRidRt>(_t.wInputJson), ref pErrCode, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SC_GetCallerInfoTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SC_GetCallerInfo").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? pErrCode = -1;


                Stopwatch _sw = Stopwatch.StartNew();
                List<SC_GetCallerInfoResult> _rtnList = __info.SC_GetCallerInfo(JsonConvert.DeserializeObject<SC_GetCallerInfoRt>(_t.wInputJson), ref pErrCode, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }


        //[Test()]
        //public void SC_SetResetAgentLock() {
        //    Assert.Fail();
        //}
        */
    }
}