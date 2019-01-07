using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Data.DataContext.VIPContext;
using RollsMary.Data.RequestModels.VIP;
using RollsMary.UnitTest.Models;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;



namespace RollsMary.Data.Infos.VIP.Tests {
    [TestFixture()]
    public class VIPInfoTests {
        private List<TestCaseModel> __testCaseList = null;
        private VIPInfo __info = null;

        [TestFixtureSetUp]
        public void Setup() {
            UnitTest.Data.Repository.InitRepository("ROLLSMARY");

            if (__testCaseList == null) {
                __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "VIP");
            }

            if (__info == null)
                __info = new VIPInfo();
        }

        [Test()]
        public void GetTipsTranTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTipsTran").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                int _RecordCount = 1;
                List<GetTipsTranFilterResult> _rtnList = __info.GetTipsTranFilter(JsonConvert.DeserializeObject<GetTipsTranFilterRt>(_t.wInputJson), ref _RecordCount, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgent_ByKeyTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgent_ByKey").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgent_ByKeyResult> _rtnList = __info.GetAgent_ByKey(JsonConvert.DeserializeObject<GetAgent_ByKeyRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetUsr_ByRowIDTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetUsr_ByRowID").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetUsr_ByRowIDResult> _rtnList = __info.GetUsr_ByRowID(JsonConvert.DeserializeObject<GetUsr_ByRowIDRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetTipsTranTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetTipsTran").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        SetTipsTranResult _rtnList = __info.SetTipsTran(JsonConvert.DeserializeObject<SetTipsTranRt>(_t.wInputJson),false, ref _rtnMsg);

        //        if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }
        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}


        [Test()]
        public void GetVIPRollTranInTouchTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVIPRollTranInTouch").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetVIPRollTranInTouchResult _rtnList = __info.GetVIPRollTranInTouch(JsonConvert.DeserializeObject<GetVIPRollTranInTouchRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetVIPInTouchAgentIdentityTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVIPInTouchAgentIdentity").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetVIPInTouchAgentIdentityResult> _rtnList = __info.GetVIPInTouchAgentIdentity(JsonConvert.DeserializeObject<GetVIPInTouchAgentIdentityRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetVIPServiceStaffTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVIPServiceStaff").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetVIPServiceStaffResult> _rtnList = __info.GetVIPServiceStaff(JsonConvert.DeserializeObject<GetVIPServiceStaffRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }


        //[Test()]
        //public void SetVIPRollTranInTouchTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetVIPRollTranInTouch").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        SetVIPRollTranInTouchResult _rtnList = __info.SetVIPRollTranInTouch(JsonConvert.DeserializeObject<SetVIPRollTranInTouchRt>(_t.wInputJson), ref _rtnMsg);

        //        if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }
        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        [Test()]
        public void GetVIPServiceListTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVIPServiceList").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetVIPServiceListResult> _rtnList = __info.GetVIPServiceList(JsonConvert.DeserializeObject<GetVIPServiceListRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetVIPServiceStaffListTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVIPServiceStaffList").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetVIPServiceStaffListResult> _rtnList = __info.GetVIPServiceStaffList(JsonConvert.DeserializeObject<GetVIPServiceStaffListRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetVIPRollTranTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVIPRollTran").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetVIPRollTranResult> _rtnList = __info.GetVIPRollTran(JsonConvert.DeserializeObject<GetVIPRollTranRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetTipsTranFilterTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTipsTranFilter").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int _RecordCount = 0;
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTipsTranFilterResult> _rtnList = __info.GetTipsTranFilter(JsonConvert.DeserializeObject<GetTipsTranFilterRt>(_t.wInputJson), ref _RecordCount, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetVIPServiceDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVIPServiceDtl").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetVIPServiceDtlResult> _rtnList = __info.GetVIPServiceDtl(JsonConvert.DeserializeObject<GetVIPServiceDtlRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
        [Test()]
        public void GetVIPServiceDtlByLstFilterTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVIPServiceDtlByLstFilter").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetVIPServiceDtlByLstFilterResult> _rtnList = __info.GetVIPServiceDtlByLstFilter(JsonConvert.DeserializeObject<GetVIPServiceListRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
        [Test()]
        public void GetVIPServiceTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVIPService").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetVIPServiceResult> _rtnList = __info.GetVIPService(JsonConvert.DeserializeObject<GetVIPServiceRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
        [Test()]
        public void GetRollTranInTouchLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRollTranInTouchLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRollTranInTouchLstResult> _rtnList = __info.GetRollTranInTouchLst(JsonConvert.DeserializeObject<GetRollTranInTouchLstRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetVIPRealTimeWorkRecordListTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVIPRealTimeWorkRecordList").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetVIPRealTimeWorkRecordListResult> _rtnList = __info.GetVIPRealTimeWorkRecordList(JsonConvert.DeserializeObject<GetVIPRealTimeWorkRecordListRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentAuthLstForVIPTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentAuthLstForVIP").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentAuthLstForVIPResult> _rtnList = __info.GetAgentAuthLstForVIP(JsonConvert.DeserializeObject<GetAgentAuthLstForVIPRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentFollowForVIPTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentFollowForVIP").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentFollowForVIPResult> _rtnList = __info.GetAgentFollowForVIP(JsonConvert.DeserializeObject<GetAgentFollowForVIPRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBirthdayDailyLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBirthdayDailyLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBirthdayDailyLstResult> _rtnList = __info.GetBirthdayDailyLst(JsonConvert.DeserializeObject<GetBirthdayDailyLstRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBirthdayDailySummaryTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBirthdayDailySummary").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBirthdayDailySummaryResult> _rtnList = __info.GetBirthdayDailySummary(JsonConvert.DeserializeObject<GetBirthdayDailySummaryRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBirthdayGiftLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBirthdayGiftLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBirthdayGiftLstResult> _rtnList = __info.GetBirthdayGiftLst(JsonConvert.DeserializeObject<GetBirthdayGiftLstRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBirthdayLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBirthdayLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBirthdayLstResult> _rtnList = __info.GetBirthdayLst(JsonConvert.DeserializeObject<GetBirthdayLstRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetBirthdayMonthSummaryTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBirthdayMonthSummary").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBirthdayMonthSummaryResult> _rtnList = __info.GetBirthdayMonthSummary(JsonConvert.DeserializeObject<GetBirthdayMonthSummaryRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void GetBirthdayReportTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBirthdayReport").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetBirthdayReportResult> _rtnList = __info.GetBirthdayReport(JsonConvert.DeserializeObject<GetBirthdayMonthSummaryRt>(_t.wInputJson), ref _rtnMsg);

        //        if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }
        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        [Test()]
        public void GetDocumentForVIPTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBirthdayMonthSummary").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetDocumentForVIPResult> _rtnList = __info.GetDocumentForVIP(JsonConvert.DeserializeObject<GetDocumentForVIPRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRollTranInTouchLst_HistoryTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRollTranInTouchLst_History").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRollTranInTouchLst_HistoryResult> _rtnList = __info.GetRollTranInTouchLst_History(JsonConvert.DeserializeObject<GetRollTranInTouchLst_HistoryRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRptBirthdayTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptBirthday").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRptBirthdayResult> _rtnList = __info.GetRptBirthday(JsonConvert.DeserializeObject<GetRptBirthdayRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void GetRptBirthdayApprovalTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptBirthdayApproval").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetRptBirthdayApprovalResult> _rtnList = __info.GetRptBirthdayApproval(JsonConvert.DeserializeObject<GetRptBirthdayApprovalRt>(_t.wInputJson), ref _rtnMsg);

        //        if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }
        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        //[Test()]
        //public void GetRptBirthdayRefundTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRptBirthdayRefund").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetRptBirthdayRefundResult> _rtnList = __info.GetRptBirthdayRefund(JsonConvert.DeserializeObject<GetRptBirthdayRefundRt>(_t.wInputJson), ref _rtnMsg);

        //        if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }
        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        [Test()]
        public void GetVIPPersonLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVIPPersonLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetVIPPersonLstResult> _rtnList = __info.GetVIPPersonLst(JsonConvert.DeserializeObject<GetVIPPersonLstRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetVIPPersonLstByAgentCodeTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVIPPersonLstByAgentCode").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetVIPPersonLstByAgentCodeResult> _rtnList = __info.GetVIPPersonLstByAgentCode(JsonConvert.DeserializeObject<GetVIPPersonLstByAgentCodeRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetVIPPersonLstByAgentCodeGetVIPPersonShipLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVIPPersonLstByAgentCode").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetVIPPersonLstByAgentCodeResult> _rtnList = __info.GetVIPPersonLstByAgentCode(JsonConvert.DeserializeObject<GetVIPPersonLstByAgentCodeRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }


        [Test()]
        public void GetVIPPersonShipLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVIPPersonShipLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetVIPPersonShipLstResult> _rtnList = __info.GetVIPPersonShipLst(JsonConvert.DeserializeObject<GetVIPPersonShipLstRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetVIPServiceAgentListTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVIPServiceAgentList").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetVIPServiceAgentListResult> _rtnList = __info.GetVIPServiceAgentList(JsonConvert.DeserializeObject<GetVIPServiceStaffListRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
    }
}
