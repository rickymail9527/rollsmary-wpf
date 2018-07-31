using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Data.DataContext.VIPContext;
using RollsMary.Data.RequestModels;
using RollsMary.Data.RequestModels.VIP;
using RollsMary.UnitTest.Models;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;



namespace RollsMary.Data.Infos.VIP.Tests
{
    [TestFixture()]
    public class VIPInfoTests
    {
        private List<TestCaseModel> __testCaseList = null;
        private VIPInfo __info = null;

        [TestFixtureSetUp]
        public void Setup()
        {
            UnitTest.Data.Repository.InitRepository("ROLLSMARY");

            if (__testCaseList == null)
            {
                __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "VIP");
            }

            if (__info == null)
                __info = new VIPInfo();
        }

        [Test()]
        public void GetTipsTranTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTipsTran").ToList();

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTipsTranFilterResult> _rtnList = __info.GetTipsTranFilter(JsonConvert.DeserializeObject<GetTipsTranFilterRt>(_t.wInputJson), ref _rtnMsg);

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





    }
}
 