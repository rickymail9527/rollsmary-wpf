using NUnit.Framework;
using RollsMary.Data.DataContext.UpdateClientContext;
using RollsMary.UnitTest.Models;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;

namespace RollsMary.Data.Infos.UpdateClient.Tests {
    [TestFixture()]
    public class UpdateClientInfoTests {
        private List<TestCaseModel> __testCaseList = null;
        private UpdateClientInfo __info = null;

        [TestFixtureSetUp]
        public void Setup() {
            UnitTest.Data.Repository.InitRepository("ROLLSMARY");

            if (__testCaseList == null) {
                __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "UpdateClient");
            }

            if (__info == null)
                __info = new UpdateClientInfo();
        }

        [Test()]
        public void GetSysTable_ByItem_UpdateClientTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSysTable_ByItem_UpdateClient").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetSysTable_ByItemCode_UpdateClientResult _rtnList = __info.GetSysTable_ByItem_UpdateClient(_t.wInputJson, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }


    }
}