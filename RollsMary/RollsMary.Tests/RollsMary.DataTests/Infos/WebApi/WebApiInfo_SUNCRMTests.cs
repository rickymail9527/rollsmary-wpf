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
        public void SUNCRM_GetUsrTest() {
            if (__testCaseList.Any(x => x.wFunctionName == "SUNCRM_GetUsr")) {
                List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetUsr").ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                foreach (TestCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    List<SUNCRM_GetUsrResult> _rtnList = null;
                    try {
                        if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this
                            _rtnList = __info.SUNCRM_GetUsr(JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson).wActionCode, ref _rtnMsg);

                        TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(SUNCRM_GetUsrResult), __testresultlist);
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
        public void SUNCRM_GetUsrTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetUsr").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetUsrResult> _rtnList = __info.SUNCRM_GetUsr(rt.wActionCode, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentCodeInTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentCodeIn").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentCodeInResult> _rtnList = __info.SUNCRM_GetAgentCodeIn(rt.pAgentCode, rt.pUsrId, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentProfileTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentProfile").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentProfileResult> _rtnList = __info.SUNCRM_GetAgentProfile(rt.pAgentCode, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentFollowTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentFollow").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentFollowResult> _rtnList = __info.SUNCRM_GetAgentFollow(rt.pAgentCode, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentImageTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentImage").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentImageResult> _rtnList = __info.SUNCRM_GetAgentImage(rt.pAgentCode, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentPerformanceTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentPerformance").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentPerformanceResult> _rtnList = __info.SUNCRM_GetAgentPerformance(rt.pAgentCode, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentPerformance_RollingTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentPerformance_Rolling").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentPerformance_RollingResult> _rtnList = __info.SUNCRM_GetAgentPerformance_Rolling(rt.pAgentCode, rt.pAgentTypeAP, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentCreditTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentCredit").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentCreditResult> _rtnList = __info.SUNCRM_GetAgentCredit(rt.pAgentCodeIn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentCredit_tagsTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentCredit_tags").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentCredit_tagsResult> _rtnList = __info.SUNCRM_GetAgentCredit_tags(rt.pAgentCodeIn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentCheckInTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentCheckIn").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentCheckInResult> _rtnList = __info.SUNCRM_GetAgentCheckIn(rt.pAgentCodeIn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentCheckIn_tagsTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentCheckIn_tags").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentCheckIn_tagsResult> _rtnList = __info.SUNCRM_GetAgentCheckIn_tags(rt.pAgentCodeIn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentGamingProductsTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentGamingProducts").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentGamingProductsResult> _rtnList = __info.SUNCRM_GetAgentGamingProducts(rt.pAgentCodeIn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentRollingDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentRollingDtl").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentRollingDtlResult> _rtnList = __info.SUNCRM_GetAgentRollingDtl(rt.pAgentCodeIn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentWinLossDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentWinLossDtl").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentWinLossDtlResult> _rtnList = __info.SUNCRM_GetAgentWinLossDtl(rt.pAgentCodeIn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentType_tagsTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentType_tags").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentType_tagsResult> _rtnList = __info.SUNCRM_GetAgentType_tags(rt.pAgentCodeIn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentExpensesTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentExpenses").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentExpensesResult> _rtnList = __info.SUNCRM_GetAgentExpenses(rt.pAgentCodeIn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentLastActivityTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentLastActivity").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentLastActivityResult> _rtnList = __info.SUNCRM_GetAgentLastActivity(rt.pAgentCodeIn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentCheckinActivitiesTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentCheckinActivities").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentCheckinActivitiesResult> _rtnList = __info.SUNCRM_GetAgentCheckinActivities(rt.pAgentCodeIn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentCheckinActivitiesDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentCheckinActivitiesDtl").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentCheckinActivitiesDtlResult> _rtnList = __info.SUNCRM_GetAgentCheckinActivitiesDtl(rt.pAgentCodeIn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentFavoriteVIPHotelTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentFavoriteVIPHotel").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentFavoriteVIPHotelResult> _rtnList = __info.SUNCRM_GetAgentFavoriteVIPHotel(rt.pAgentCodeIn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentTreeViewTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentTreeView").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentTreeViewResult> _rtnList = __info.SUNCRM_GetAgentTreeView(rt.pAgentCodeIn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentPreferenceAndInterestTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentPreferenceAndInterest").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentPreferenceAndInterestResult> _rtnList = __info.SUNCRM_GetAgentPreferenceAndInterest(rt.pAgentCodeIn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentScheduleTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentSchedule").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentScheduleResult> _rtnList = __info.SUNCRM_GetAgentSchedule(rt.pAgentCodeIn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentCommentTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentComment").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentCommentResult> _rtnList = __info.SUNCRM_GetAgentComment(rt.pAgentCodeIn, rt.pType, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentMeetUpTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentMeetUp").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentMeetUpResult> _rtnList = __info.SUNCRM_GetAgentMeetUp(rt.pAgentCodeIn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentMeetUpDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentMeetUpDtl").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentMeetUpDtlResult> _rtnList = __info.SUNCRM_GetAgentMeetUpDtl(rt.pAgentCodeIn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentMeetUpV2Test() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentMeetUpV2").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentMeetUpV2Result> _rtnList = __info.SUNCRM_GetAgentMeetUpV2(rt.pAgentCodeIn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetCRMContactTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetCRMContact").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetCRMContactResult> _rtnList = __info.SUNCRM_GetCRMContact(rt.pAgentCodeIn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentShoppingRecordTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentShoppingRecord").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentShoppingRecordResult> _rtnList = __info.SUNCRM_GetAgentShoppingRecord(rt.pAgentCodeIn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }




        //[Test()]
        //public void SetUserEnquiryLog() {
        //    Assert.Fail();
        //}

        [Test()]
        public void SUNCRM_GetAgentPreferenceAndInterestV2_MasterTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentPreferenceAndInterestV2_Master").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult> _rtnList = __info.SUNCRM_GetAgentPreferenceAndInterestV2_Master(ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentPreferenceAndInterestV2_DetailsTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentPreferenceAndInterestV2_Details").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentPreferenceAndInterestV2_DetailsResult> _rtnList = __info.SUNCRM_GetAgentPreferenceAndInterestV2_Details(rt.pAgentCodeIn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentScheduleByDateTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentScheduleByDate").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? pErrCode = 0;
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentScheduleByDateResult> _rtnList = __info.SUNCRM_GetAgentScheduleByDate(rt.pAgentCodeIn, rt.pFmDate.GetValueOrDefault(), rt.pToDate.GetValueOrDefault(), ref pErrCode, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentActivityDateTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentActivityDate").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? pErrCode = 0;
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentActivityDateResult> _rtnList = __info.SUNCRM_GetAgentActivityDate(rt.pAgentCodeIn, rt.pDate.GetValueOrDefault(), ref pErrCode, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetIsAgentFollowTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetIsAgentFollow").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? pErrCode = 0;
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                SUNCRM_GetIsAgentFollowResult _rtnList = __info.SUNCRM_GetIsAgentFollow(rt.pADAccount, rt.pAgentCodeIn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentCreditHistoryTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentCreditHistory").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? pErrCode = 0;
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentCreditHistoryResult> _rtnList = __info.SUNCRM_GetAgentCreditHistory(rt.pAgentCodeIn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentCreditHistoryPresetTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentCreditHistoryPreset").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? pErrCode = 0;
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentCreditHistoryPresetResult> _rtnList = __info.SUNCRM_GetAgentCreditHistoryPreset(rt.pAgentCodeIn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentListForSMSTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentListForSMS").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? pErrCode = 0;
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentListForSMSResult> _rtnList = __info.SUNCRM_GetAgentListForSMS(rt.pAgentCodeIn, rt.pUsrId, rt.pIsAllowWildcardSearch, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentListForSMS_FollowTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentListForSMS_Follow").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? pErrCode = 0;
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentListForSMS_FollowResult> _rtnList = __info.SUNCRM_GetAgentListForSMS_Follow(rt.pAgentCodeIn, rt.pUsrId, rt.pIsAllowWildcardSearch, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentListForSMS_LabelTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentListForSMS_Label").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? pErrCode = 0;
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentListForSMS_LabelResult> _rtnList = __info.SUNCRM_GetAgentListForSMS_Label(rt.pAgentCodeIn, rt.pUsrId, rt.pIsAllowWildcardSearch, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentListForSMS_CreditTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentListForSMS_Credit").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? pErrCode = 0;
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentListForSMS_CreditResult> _rtnList = __info.SUNCRM_GetAgentListForSMS_Credit(rt.pAgentCodeIn, rt.pSearchKeyword, rt.pUsrId, rt.pIsAllowWildcardSearch, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentCreditV2Test() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentCreditV2").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? pErrCode = 0;
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                SUNCRM_GetAgentCreditV2Result _rtnList = __info.SUNCRM_GetAgentCreditV2(rt.pAgentCodeIn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentCreditV2MthDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentCreditV2MthDtl").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? pErrCode = 0;
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentCreditV2MthDtlResult> _rtnList = __info.SUNCRM_GetAgentCreditV2MthDtl(rt.pAgentCodeIn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SUNCRM_GetAgentPerformanceV2Test() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentPerformanceV2").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? pErrCode = 0;
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentPerformanceV2Result> _rtnList = __info.SUNCRM_GetAgentPerformanceV2(rt.pAgentCodeIn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }


        [Test()]
        public void SUNCRM_GetAgentSavingHistoryTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentSavingHistory").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? pErrCode = 0;
                WebAPITestModel rt = JsonConvert.DeserializeObject<WebAPITestModel>(_t.wInputJson);

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentSavingHistoryResult> _rtnList = __info.SUNCRM_GetAgentSavingHistory(rt.pAgentCodeIn, rt.pTop, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
        */
    }
}