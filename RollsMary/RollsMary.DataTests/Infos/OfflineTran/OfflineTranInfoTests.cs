using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Data.DataContext.OfflineTranDataContext;
using RollsMary.Data.Infos.OfflineTran;
using RollsMary.Data.RequestModels.OfflineTran;
using RollsMary.UnitTest.Models;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;

namespace RollsMary.DataTests.Infos.OfflineTran.Tests {
    [TestFixture()]
    public class OfflineTranInfoTests {
        private List<TestCaseModel> __testCaseList = null;
        private OfflineTranInfo __info = null;


        [TestFixtureSetUp]
        public void Setup() {
            UnitTest.Data.Repository.InitRepository("ROLLSMARY");

            if (__testCaseList == null) {
                __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "OfflineTran");
            }

            if (__info == null)
                __info = new OfflineTranInfo();
        }

        [Test()]
        public void GetOfflineTranBatchLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOfflineTranBatchLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                OfflineTranTestRt _rt = JsonConvert.DeserializeObject<OfflineTranTestRt>(_t.wInputJson);

                List<GetOfflineTranBatchLstResult> _rtn = __info.GetOfflineTranBatchLst(_rt.pRowID);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetOfflineTranLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOfflineTranLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                OfflineTranTestRt _rt = JsonConvert.DeserializeObject<OfflineTranTestRt>(_t.wInputJson);

                List<GetOfflineTranLstResult> _rtn = __info.GetOfflineTranLst(_rt.pRowID, _rt.pCompNo);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetOfflineOALstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOfflineOALst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                OfflineTranTestRt _rt = JsonConvert.DeserializeObject<OfflineTranTestRt>(_t.wInputJson);

                List<GetOfflineOALstResult> _rtn = __info.GetOfflineOALst(_rt.pRowID, _rt.pBatchID, _rt.pStatus, _rt.pUpdDt, ref _rtnMsg, _rt.pOARefNo, _rt.pRefNo);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetOfflineTranDtlMappingLst() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOfflineTranDtlMappingLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                OfflineTranTestRt _rt = JsonConvert.DeserializeObject<OfflineTranTestRt>(_t.wInputJson);

                List<GetOfflineTranDtlMappingLstResult> _rtn = __info.GetOfflineTranDtlMappingLst(_rt.pRowID, _rt.pCompNo);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
    }
}
