using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Data.DataContext.CreditControlContext;
using RollsMary.Data.RequestModels.CreditControl;
using RollsMary.UnitTest.Models;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;


namespace RollsMary.Data.Infos.CreditControl.Tests
{
    [TestFixture()]

    public class CreditControlInfoTests
    {
        private List<TestCaseModel> __testCaseList = null;
        private CreditControlInfo __info = null;

        [TestFixtureSetUp]
        public void Setup()
        {
            UnitTest.Data.Repository.InitRepository("ROLLSMARY");

            if (__testCaseList == null)
            {
                __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "CreditControl");
            }

            if (__info == null)
                __info = new CreditControlInfo();
        }

        [Test()]
        public void GetCreditControlAgentListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAgentList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlAgentListResult> _rtnList = __info.GetCreditControlAgentList(JsonConvert.DeserializeObject<GetCreditControlAgentListRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlAgentListV2Test()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAgentListV2").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlAgentListV2Result> _rtnList = __info.GetCreditControlAgentListV2(JsonConvert.DeserializeObject<GetCreditControlAgentListV2Rt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlAgentContactHistoryTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAgentContactHistory").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlAgentContactHistoryResult> _rtnList = __info.GetCreditControlAgentContactHistory(JsonConvert.DeserializeObject<GetCreditControlAgentContactHistoryRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlAgentContactHistoryV2Test()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAgentContactHistoryV2").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlAgentContactHistoryV2Result> _rtnList = __info.GetCreditControlAgentContactHistoryV2(JsonConvert.DeserializeObject<GetCreditControlAgentContactHistoryV2Rt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlAgentContactPersonTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAgentContactPerson").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlAgentContactPersonResult> _rtnList = __info.GetCreditControlAgentContactPerson(JsonConvert.DeserializeObject<GetCreditControlAgentContactPersonRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlAgentIOUOutstandingTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAgentIOUOutstanding").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlAgentIOUOutstandingResult> _rtnList = __info.GetCreditControlAgentIOUOutstanding(JsonConvert.DeserializeObject<GetCreditControlAgentIOUOutstandingRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlAgentDocumentTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAgentDocument").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlAgentDocumentResult> _rtnList = __info.GetCreditControlAgentDocument(JsonConvert.DeserializeObject<GetCreditControlAgentDocumentRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlContact_ByRowIDTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlContact_ByRowID").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetCreditControlContact_ByRowIDResult _rtnList = __info.GetCreditControlContact_ByRowID(JsonConvert.DeserializeObject<RollsMary.Data.RequestModels.GetByRowIdRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlContact_ByAgentCodeInTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlContact_ByAgentCodeIn").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetCreditControlContact_ByAgentCodeInResult _rtnList = __info.GetCreditControlContact_ByAgentCodeIn(JsonConvert.DeserializeObject<GetCreditControlContact_ByAgentCodeInRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControl_AgentCreditTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControl_AgentCredit").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControl_AgentCreditResult> _rtnList = __info.GetCreditControl_AgentCredit(JsonConvert.DeserializeObject<GetCreditControl_AgentCreditRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlAgentIOUReturnTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAgentIOUReturn").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlAgentIOUReturnResult> _rtnList = __info.GetCreditControlAgentIOUReturn(JsonConvert.DeserializeObject<GetCreditControlAgentIOUOutstandingRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlBookmarkTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlBookmark").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlBookmarkResult> _rtnList = __info.GetCreditControlBookmark(JsonConvert.DeserializeObject<GetCreditControlBookmarkRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlAgentStoreTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAgentStore").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlAgentStoreResult> _rtnList = __info.GetCreditControlAgentStore(JsonConvert.DeserializeObject<GetCreditControlAgentIOUOutstandingRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlAgent_PenaltyTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAgent_Penalty").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlAgent_PenaltyResult> _rtnList = __info.GetCreditControlAgent_Penalty(JsonConvert.DeserializeObject<GetCreditControlAgent_PenaltyRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControl_FreezeTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControl_Freeze").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControl_FreezeResult> _rtnList = __info.GetCreditControl_Freeze(JsonConvert.DeserializeObject<GetCreditControl_FreezeRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControl_FreezeV2Test()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControl_FreezeV2").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControl_FreezeV2Result> _rtnList = __info.GetCreditControl_FreezeV2(JsonConvert.DeserializeObject<GetCreditControl_FreezeRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControl_FreezeDtlTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControl_FreezeDtl").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControl_FreezeDtlResult> _rtnList = __info.GetCreditControl_FreezeDtl(JsonConvert.DeserializeObject<GetCreditControl_FreezeDtlRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlAssessTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAssess").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlAssessResult> _rtnList = __info.GetCreditControlAssess(JsonConvert.DeserializeObject<GetCreditControlAssessRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlAssessV2Test()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAssessV2").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlAssessV2Result> _rtnList = __info.GetCreditControlAssessV2(JsonConvert.DeserializeObject<GetCreditControlAssessV2Rt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlAssess_ByRowIDTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAssess_ByRowID").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetCreditControlAssess_ByRowIDResult _rtnList = __info.GetCreditControlAssess_ByRowID(JsonConvert.DeserializeObject<RollsMary.Data.RequestModels.GetByRowIdRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlAgentTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAgent").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlAgentResult> _rtnList = __info.GetCreditControlAgent(JsonConvert.DeserializeObject<GetCreditControlAgentRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControl_AgentAuthTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControl_AgentAuth").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControl_AgentAuthResult> _rtnList = __info.GetCreditControl_AgentAuth(JsonConvert.DeserializeObject<GetCreditControl_AgentAuthRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControl_BAmountByCurrCodeTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControl_BAmountByCurrCode").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControl_BAmountByCurrCodeResult> _rtnList = __info.GetCreditControl_BAmountByCurrCode(JsonConvert.DeserializeObject<GetCreditControl_BAmountByCurrCodeRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControl_AmountByCurrCodeTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControl_AmountByCurrCode").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControl_AmountByCurrCodeResult> _rtnList = __info.GetCreditControl_AmountByCurrCode(JsonConvert.DeserializeObject<GetCreditControl_AmountByCurrCodeRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControl_HoldChipAmtByCurrCodeTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControl_HoldChipAmtByCurrCode").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControl_HoldChipAmtByCurrCodeResult> _rtnList = __info.GetCreditControl_HoldChipAmtByCurrCode(JsonConvert.DeserializeObject<GetCreditControl_HoldChipAmtByCurrCodeRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControl_ChipTran_DtlTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControl_ChipTran_Dtl").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControl_ChipTran_DtlResult> _rtnList = __info.GetCreditControl_ChipTran_Dtl(JsonConvert.DeserializeObject<GetCreditControl_ChipTran_DtlRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControl_CapitalTran_DtlTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControl_CapitalTran_Dtl").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControl_CapitalTran_DtlResult> _rtnList = __info.GetCreditControl_CapitalTran_Dtl(JsonConvert.DeserializeObject<GetCreditControl_CapitalTran_DtlRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControl_CommDtlTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControl_CommDtl").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControl_CommDtlResult> _rtnList = __info.GetCreditControl_CommDtl(JsonConvert.DeserializeObject<GetCreditControl_CommDtlRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetChipTranTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetChipTran").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetChipTranResult> _rtnList = __info.GetChipTran(JsonConvert.DeserializeObject<GetChipTranRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlAgent_UpLvlTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAgent_UpLvl").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlAgent_UpLvlResult> _rtnList = __info.GetCreditControlAgent_UpLvl(JsonConvert.DeserializeObject<GetCreditControlAgent_UpLvlRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlAgent_UpLvl_AgentLevelTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAgent_UpLvl_AgentLevel").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlAgent_UpLvl_AgentLevelResult> _rtnList = __info.GetCreditControlAgent_UpLvl_AgentLevel(JsonConvert.DeserializeObject<GetCreditControlAgent_UpLvl_AgentLevelRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlAgent_UpLvl_DtlTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAgent_UpLvl_Dtl").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlAgent_UpLvl_DtlResult> _rtnList = __info.GetCreditControlAgent_UpLvl_Dtl(JsonConvert.DeserializeObject<GetCreditControlAgent_UpLvl_DtlRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetMonthlyInterestTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMonthlyInterest").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMonthlyInterestResult> _rtnList = __info.GetMonthlyInterest(JsonConvert.DeserializeObject<GetMonthlyInterestRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlAgentRollingTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAgentRolling").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlAgentRollingResult> _rtnList = __info.GetCreditControlAgentRolling(JsonConvert.DeserializeObject<GetCreditControlAgentRollingRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlMarkerDtlTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlMarkerDtl").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlMarkerDtlResult> _rtnList = __info.GetCreditControlMarkerDtl(JsonConvert.DeserializeObject<GetCreditControlMarkerDtlRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlMarkerSummaryTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlMarkerSummary").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlMarkerSummaryResult> _rtnList = __info.GetCreditControlMarkerSummary(JsonConvert.DeserializeObject<GetCreditControlMarkerSummaryRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlMarkerSummaryDtlTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlMarkerSummaryDtl").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlMarkerSummaryDtlResult> _rtnList = __info.GetCreditControlMarkerSummaryDtl(JsonConvert.DeserializeObject<GetCreditControlMarkerSummaryDtlRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlMarkerReturnProportionChartTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlMarkerReturnProportionChart").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlMarkerReturnProportionChartResult> _rtnList = __info.GetCreditControlMarkerReturnProportionChart(JsonConvert.DeserializeObject<GetCreditControlMarkerReturnProportionChartRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlMarkerReturnExpireDtlProportionChartTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlMarkerReturnExpireDtlProportionChart").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlMarkerReturnExpireDtlProportionChartResult> _rtnList = __info.GetCreditControlMarkerReturnExpireDtlProportionChart(JsonConvert.DeserializeObject<GetCreditControlMarkerReturnExpireDtlProportionChartRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlMarkerReturnChartTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlMarkerReturnChart").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlMarkerReturnChartResult> _rtnList = __info.GetCreditControlMarkerReturnChart(JsonConvert.DeserializeObject<GetCreditControlMarkerReturnChartRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControl_AllIOUTraceTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControl_AllIOUTrace").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetCreditControl_AllIOUTraceRt _rt = JsonConvert.DeserializeObject<GetCreditControl_AllIOUTraceRt>(_t.wInputJson);
                List<GetCreditControl_AllIOUTraceResult> _rtnList = __info.GetCreditControl_AllIOUTrace(_rt.pAgentCodeIn, _rt.pDnAgentCodeIn, _rt.pShow2ndShareIOU, _rt.pStartDateTime, _rt.pIncludeTraceType, _rt.bSort, _rt.bPageSize, _rt.bPageNum, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlCustWinLossTranListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlCustWinLossTranList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetCreditControlCustWinLossTranListRt _rt = JsonConvert.DeserializeObject<GetCreditControlCustWinLossTranListRt>(_t.wInputJson);
                List<GetCreditControlCustWinLossTranListResult> _rtnList = __info.GetCreditControlCustWinLossTranList(_rt.pAgentCodeIn, _rt.pLineGrp, _rt.pStartDate, _rt.pEndDate, _rt.pPlayType, _rt.pChipType, _rt.pIncludeDownLine, _rt.bSort, _rt.bPageSize, _rt.bPageNum, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlNotice_ByAgentCodeInTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlNotice_ByAgentCodeIn").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlNotice_ByAgentCodeInResult> _rtnList = __info.GetCreditControlNotice_ByAgentCodeIn(JsonConvert.DeserializeObject<GetCreditControlNotice_ByAgentCodeInRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlTmpCredit_ByAgentCodeInTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlTmpCredit_ByAgentCodeIn").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlTmpCredit_ByAgentCodeInResult> _rtnList = __info.GetCreditControlTmpCredit_ByAgentCodeIn(JsonConvert.DeserializeObject<GetCreditControlTmpCredit_ByAgentCodeInRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlPenaltyProblem_ByAgentCodeInTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlPenaltyProblem_ByAgentCodeIn").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlPenaltyProblem_ByAgentCodeInResult> _rtnList = __info.GetCreditControlPenaltyProblem_ByAgentCodeIn(JsonConvert.DeserializeObject<GetCreditControlPenaltyProblem_ByAgentCodeInRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlTmpCredit_ByRowIDTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlTmpCredit_ByRowID").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetCreditControlTmpCredit_ByRowIDResult _rtnList = __info.GetCreditControlTmpCredit_ByRowID(JsonConvert.DeserializeObject<RollsMary.Data.RequestModels.GetByRowIdRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlNotice_ByRowIDTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlNotice_ByRowID").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetCreditControlNotice_ByRowIDResult _rtnList = __info.GetCreditControlNotice_ByRowID(JsonConvert.DeserializeObject<RollsMary.Data.RequestModels.GetByRowIdRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlPenaltyProblem_ByRowIDTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlPenaltyProblem_ByRowID").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetCreditControlPenaltyProblem_ByRowIDResult _rtnList = __info.GetCreditControlPenaltyProblem_ByRowID(JsonConvert.DeserializeObject<RollsMary.Data.RequestModels.GetByRowIdRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlNoticeDataTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlNoticeData").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlNoticeDataResult> _rtnList = __info.GetCreditControlNoticeData(JsonConvert.DeserializeObject<GetCreditControlNoticeDataRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlLabelDisplay_ByAgentCodeInTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlLabelDisplay_ByAgentCodeIn").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlLabelDisplay_ByAgentCodeInResult> _rtnList = __info.GetCreditControlLabelDisplay_ByAgentCodeIn(JsonConvert.DeserializeObject<GetCreditControlLabelDisplay_ByAgentCodeInRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlRollingChartTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlRollingChart").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlRollingChartResult> _rtnList = __info.GetCreditControlRollingChart(JsonConvert.DeserializeObject<GetCreditControlRollingChartRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlAppointmentAnalysisTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAppointmentAnalysis").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlAppointmentAnalysisResult> _rtnList = __info.GetCreditControlAppointmentAnalysis(JsonConvert.DeserializeObject<GetCreditControlAppointmentAnalysisRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlAppointmentAnalysisListTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAppointmentAnalysisList").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlAppointmentAnalysisListResult> _rtnList = __info.GetCreditControlAppointmentAnalysisList(JsonConvert.DeserializeObject<GetCreditControlAppointmentAnalysisListRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlContactChartTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlContactChart").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlContactChartResult> _rtnList = __info.GetCreditControlContactChart(JsonConvert.DeserializeObject<GetCreditControlContactChartRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlContactNoContactLstTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlContactNoContactLst").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlContactNoContactLstResult> _rtnList = __info.GetCreditControlContactNoContactLst(JsonConvert.DeserializeObject<GetCreditControlContactNoContactLstRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCurrListByDateTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCurrListByDate").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<fnGetCurrListByDateResult> _rtnList = __info.GetCurrListByDate(ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlMarkerSumTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlMarkerSum").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlMarkerSumResult> _rtnList = __info.GetCreditControlMarkerSum(ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlMarkerAnalysisTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlMarkerAnalysis").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlMarkerAnalysisResult> _rtnList = __info.GetCreditControlMarkerAnalysis(JsonConvert.DeserializeObject<GetCreditControlMarkerAnalysisRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlMarkerAnalysisChartTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlMarkerAnalysisChart").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlMarkerAnalysisChartResult> _rtnList = __info.GetCreditControlMarkerAnalysisChart(JsonConvert.DeserializeObject<GetCreditControlMarkerAnalysisChartRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControl_MthInterestByCompTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControl_MthInterestByComp").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControl_MthInterestByCompResult> _rtnList = __info.GetCreditControl_MthInterestByComp(JsonConvert.DeserializeObject<GetCreditControl_MthInterestByCompRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControl_AgentSummaryTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControl_AgentSummary").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControl_AgentSummaryResult> _rtnList = __info.GetCreditControl_AgentSummary(JsonConvert.DeserializeObject<GetCreditControl_AgentSummaryRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlCapitalTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlCapital").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlCapitalResult> _rtnList = __info.GetCreditControlCapital(JsonConvert.DeserializeObject<GetCreditControlCapitalRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlMaxCreditMarkerTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlMaxCreditMarker").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlMaxCreditMarkerResult> _rtnList = __info.GetCreditControlMaxCreditMarker(JsonConvert.DeserializeObject<GetCreditControlMaxCreditMarkerRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlOverCreditMarkerTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlOverCreditMarker").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlOverCreditMarkerResult> _rtnList = __info.GetCreditControlOverCreditMarker(JsonConvert.DeserializeObject<GetCreditControlOverCreditMarkerRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCapitalTranDtl_ByCompTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCapitalTranDtl_ByComp").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCapitalTranDtl_ByCompResult> _rtnList = __info.GetCapitalTranDtl_ByComp(JsonConvert.DeserializeObject<GetCapitalTranDtl_ByCompRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentCredit_AgentCodeInTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCredit_AgentCodeIn").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentCredit_AgentCodeInResult> _rtnList = __info.GetAgentCredit_AgentCodeIn(JsonConvert.DeserializeObject<GetAgentCredit_AgentCodeInRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetCreditControlContactTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetCreditControlDocTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetCreditControlBookmarkTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetCreditControlAssessTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetCreditControlTmpCreditTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetCreditControlNoticeTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetCreditControlPenaltyProblemTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetCreditControlAgentListByFilterSetTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAgentListByFilterSet").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlAgentListByFilterSetResult> _rtnList = __info.GetCreditControlAgentListByFilterSet(JsonConvert.DeserializeObject<GetCreditControlAgentListByFilterSetRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlFilterSetTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlFilterSet").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlFilterSetResult> _rtnList = __info.GetCreditControlFilterSet(JsonConvert.DeserializeObject<GetCreditControlFilterSetRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlCreditSumTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlCreditSum").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlCreditSumResult> _rtnList = __info.GetCreditControlCreditSum(JsonConvert.DeserializeObject<GetCreditControlCreditSumRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentCapitalTest()
        {
            //List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCapital").ToList();

            //foreach (TestCaseModel _t in _tcl) {
            //    string _rtnMsg = "";
            //    Stopwatch _sw = Stopwatch.StartNew();
            //    List<GetAgentCapitalResult> _rtnList = __info.GetAgentCapital(JsonConvert.DeserializeObject<RollsMary.Data.RequestModels.GetByAgentCodeIn>(_t.wInputJson), ref _rtnMsg);

            //    if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
            //        Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            //}

            //Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

            Assert.Fail("Fail");
        }

        [Test()]
        public void GetAgentCredit_AgentSummaryTest()
        {
            //List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCredit_AgentSummary").ToList();

            //foreach (TestCaseModel _t in _tcl) {
            //    string _rtnMsg = "";
            //    Stopwatch _sw = Stopwatch.StartNew();
            //    List<GetAgentCredit_AgentSummaryResult> _rtnList = __info.GetAgentCredit_AgentSummary(JsonConvert.DeserializeObject<RollsMary.Data.RequestModels.GetByAgentCodeIn>(_t.wInputJson), ref _rtnMsg);

            //    if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
            //        Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            //}

            //Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

            Assert.Fail("Fail");
        }

        [Test()]
        public void GetAgentSummary_MthInterestByCompTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSummary_MthInterestByComp").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentSummary_MthInterestByCompResult> _rtnList = __info.GetAgentSummary_MthInterestByComp(JsonConvert.DeserializeObject<GetAgentSummary_MthInterestByCompRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentFollowGroupDetailTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentFollowGroupDetail").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentFollowGroupDetail_CreditControlResult> _rtnList = __info.GetAgentFollowGroupDetail(JsonConvert.DeserializeObject<RollsMary.Data.RequestModels.GetByAgentCodeIn>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentSummary_BAmountByCurrCodeTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSummary_BAmountByCurrCode").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentSummary_BAmountByCurrCodeResult> _rtnList = __info.GetAgentSummary_BAmountByCurrCode(JsonConvert.DeserializeObject<GetAgentSummary_BAmountByCurrCodeRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentSummary_HoldChipAmtByCurrCodeTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSummary_HoldChipAmtByCurrCode").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentSummary_HoldChipAmtByCurrCodeResult> _rtnList = __info.GetAgentSummary_HoldChipAmtByCurrCode(JsonConvert.DeserializeObject<GetAgentSummary_HoldChipAmtByCurrCodeRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentSummary_CapitalTran_DtlTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSummary_CapitalTran_Dtl").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentSummary_CapitalTran_DtlResult> _rtnList = __info.GetAgentSummary_CapitalTran_Dtl(JsonConvert.DeserializeObject<GetAgentSummary_CapitalTran_DtlRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetDocumentByRefRidTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDocumentByRefRid").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetDocumentByRefRid_CreditResult> _rtnList = __info.GetDocumentByRefRid(JsonConvert.DeserializeObject<GetDocumentByRefRidRt>(_t.wInputJson));

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCreditControlAppointmentTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAppointment").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCreditControlAppointmentResult> _rtnList = __info.GetCreditControlAppointment(JsonConvert.DeserializeObject<GetCreditControlAppointmentRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetCreditControlAppointmentTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetCreditControlAppointment_ByRowIDTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCreditControlAppointment_ByRowID").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetCreditControlAppointment_ByRowIDResult _rtnList = __info.GetCreditControlAppointment_ByRowID(JsonConvert.DeserializeObject<RequestModels.GetByRowIdRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetLyncsonReportTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetLyncsonReport").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetLyncsonReportResult> _rtnList = __info.GetLyncsonReport(JsonConvert.DeserializeObject<GetLyncsonReportRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetLyncsonReportLstTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetLyncsonReportLst").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetLyncsonReportLstResult> _rtnList = __info.GetLyncsonReportLst(JsonConvert.DeserializeObject<GetLyncsonReportLstRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        public void GetBFTranOutstanding_ByAgentCodeInTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBFTranOutstanding_ByAgentCodeIn").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBFTranOutstanding_ByAgentCodeInResult> _rtnList = __info.GetBFTranOutstanding_ByAgentCodeIn(JsonConvert.DeserializeObject<GetBFTranOutstanding_ByAgentCodeInRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
    }
}