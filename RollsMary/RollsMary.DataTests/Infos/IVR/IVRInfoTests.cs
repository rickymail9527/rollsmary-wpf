using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Data.DataContext.IVRContext;
using RollsMary.Data.RequestModels.IVR;
using RollsMary.UnitTest.Models;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;

namespace RollsMary.Data.Infos.IVR.Tests {
    [TestFixture()]
    public class IVRInfoTests {
        private List<TestCaseModel> __testCaseList = null;
        private IVRInfo __info = null;

        [TestFixtureSetUp]
        public void Setup() {
            UnitTest.Data.Repository.InitRepository("ROLLSMARY");

            if (__testCaseList == null) {
                __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "IVR");
            }

            if (__info == null)
                __info = new IVRInfo();
        }

        [Test()]
        public void GetIVRActionVerifyRequestDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetIVRActionVerifyRequestDtl").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetIVRActionVerifyRequestDtlResult> _rtnList = __info.GetIVRActionVerifyRequestDtl(JsonConvert.DeserializeObject<GetIVRActionVerifyRequestDtlRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetIVRActionVerifyRequestByRowIDTest() {
            //List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetIVRActionVerifyRequestByRowID").ToList();

            //foreach (TestCaseModel _t in _tcl) {
            //    string _rtnMsg = "";
            //    Stopwatch _sw = Stopwatch.StartNew();
            //    GetIVRActionVerifyRequestByRowIDResult _rtnList = __info.GetIVRActionVerifyRequestByRowID(JsonConvert.DeserializeObject<RollsMary.Data.RequestModels.GetByRowIdRt>(_t.wInputJson), ref _rtnMsg);

            //    if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
            //        Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            //}

            //Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

            Assert.Fail("Fail");
        }
    }
}
