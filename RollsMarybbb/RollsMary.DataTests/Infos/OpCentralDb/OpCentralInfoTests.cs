using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Data.DataContext.OpCentralDbContext;
using RollsMary.Data.RequestModels.OpCentralDb;
using RollsMary.UnitTest.Models;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;


namespace RollsMary.Data.Infos.OpCentralDb.Tests {
    [TestFixture()]
    [Parallelizable(ParallelScope.All)]
    public class OpCentralInfoTests {
        private List<TestCaseModel> __testCaseList = null;
        private OpCentralInfo __info = null;

        [TestFixtureSetUp]
        public void Setup() {
            UnitTest.Data.Repository.InitRepository("ROLLSMARY");

            if (__testCaseList == null) {
                __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "OpCentral");
            }

            if (__info == null)
                __info = new OpCentralInfo();
        }
        [Test()]
        public void GetOperateTranDtlByRefNoOutsideBySeqNoTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTranDtlByRefNoOutsideBySeqNo").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOperateTranDtlByRefNoOutsideBySeqNoResult> _rtnList = __info.GetOperateTranDtlByRefNoOutsideBySeqNo(JsonConvert.DeserializeObject<GetOperateTranDtlByRefNoOutsideBySeqNoRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetSysTableByItemCodeTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSysTableByItemCode").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSysTableByItemCodeResult> _rtnList = __info.GetSysTableByItemCode(JsonConvert.DeserializeObject<GetSysTableByItemCodeRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetOpTranCompListTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSysTableByItemCode").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSysTableByItemCodeResult> _rtnList = __info.GetSysTableByItemCode(JsonConvert.DeserializeObject<GetSysTableByItemCodeRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void WriteErrorLogTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetOperateTranCustHisTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTranCustHis").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOperateTranCustHisResult> _rtnList = __info.GetOperateTranCustHis(JsonConvert.DeserializeObject<GetOperateTranCustHisRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void OperateTranInsertUpdateTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "OperateTranInsertUpdate").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                long _rtnList = __info.OperateTranInsertUpdate(JsonConvert.DeserializeObject<OperateTranInsertUpdateRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void OperateUpdateAllowTranForBidTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "OperateUpdateAllowTranForBid").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                __info.OperateUpdateAllowTranForBid(JsonConvert.DeserializeObject<OperateUpdateAllowTranForBidRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAppsRegistrationInfoByAppsIDTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAppsRegistrationInfoByAppsID").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                __info.OperateUpdateAllowTranForBid(JsonConvert.DeserializeObject<OperateUpdateAllowTranForBidRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void WriteOperateTranLogTest() {
        //    Assert.Fail();
        //}
    }
}