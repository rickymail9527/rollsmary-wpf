using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Data.RequestModels.SMSOperateDb;
using RollsMary.UnitTest.Models;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;

namespace RollsMary.Data.Infos.SMSOperateDb.Tests {
    [TestFixture()]
    public class SMSOperateDbInfoTests {
        private List<TestCaseModel> __testCaseList = null;
        private SMSOperateDbInfo __info = null;

        [TestFixtureSetUp]
        public void Setup() {
            UnitTest.Data.Repository.InitRepository("ROLLSMARY");

            if (__testCaseList == null) {
                __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "SMSOperateDb");
            }

            if (__info == null)
                __info = new SMSOperateDbInfo();
        }
        //[Test()]
        //public void SetTransferSMS_OperateTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetBeforeProcessSMS_OperateTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetProcessSMS_OperateTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetDataModelLangTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetSMSOperateShareTelLstTest() {
            //List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSMSOperateShareTelLst").ToList();

            //foreach (TestCaseModel _t in _tcl) {
            //    string _rtnMsg = "";
            //    GetSMSOperateShareTelLstRt _rt = JsonConvert.DeserializeObject<GetSMSOperateShareTelLstRt>(_t.wInputJson)
            //    Stopwatch _sw = Stopwatch.StartNew();
            //    List<GetSMSOperateShareTelLstResult> _rtnList = __info.GetSMSOperateShareTelLst(_rt.p, ref _rtnMsg);

            //    if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
            //        Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            //}

            //Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetSMSLvlTemplateTest() {
            //List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSMSLvlTemplate").ToList();

            //foreach (TestCaseModel _t in _tcl) {
            //    string _rtnMsg = "";
            //    Stopwatch _sw = Stopwatch.StartNew();
            //    List<GetSMSLvlTemplateResult> _rtnList = __info.GetSMSLvlTemplate(JsonConvert.DeserializeObject<GetSMSTemplateRt>(_t.wInputJson), ref _rtnMsg);

            //    if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
            //        Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            //}

            //Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }



        [Test()]
        public void GetOpValue_SMSOperateCustStatus_ByKeyListTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOpValue_SMSOperateCustStatus_ByKeyList").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                //ReportTestModel rt = JsonConvert.DeserializeObject<ReportTestModel>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<WS_OP.OP_GetValue_SMSOperateCustStatusResult> _rtnList = __info.GetOpValue_SMSOperateCustStatus_ByKeyList(JsonConvert.DeserializeObject<GetOp_ByTableCodeKeyListRt>(_t.wInputJson), ref _rtnMsg); ;

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

            Assert.Fail("Fail");
        }
    }
}