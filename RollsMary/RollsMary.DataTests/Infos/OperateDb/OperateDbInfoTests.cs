using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Data.DataContext.OperateDbContext;
using RollsMary.Data.RequestModels.OperateDb;
using RollsMary.Share.Models.Operate;
using RollsMary.UnitTest.Models;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using GetDocumentByCategoryTypeResult = RollsMary.Data.DataContext.OperateDbContext.GetDocumentByCategoryTypeResult;
using GetDocumentByCategoryTypeRt = RollsMary.Data.RequestModels.OperateDb.GetDocumentByCategoryTypeRt;
using GetRollTranDtlByOperateTranDtlRIDRt = RollsMary.Data.RequestModels.OperateDb.GetRollTranDtlByOperateTranDtlRIDRt;

namespace RollsMary.Data.Infos.OperateDb.Tests {
    [TestFixture()]
    public class OperateDbInfoTests {
        private List<TestCaseModel> __testCaseList = null;
        private OperateDbInfo __info = null;

        [TestFixtureSetUp]
        public void Setup() {
            UnitTest.Data.Repository.InitRepository("ROLLSMARY");

            if (__testCaseList == null) {
                __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "OperateDb");
            }

            if (__info == null)
                __info = new OperateDbInfo();
        }
        [Test()]
        public void GetEnquiryTranLogTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetEnquiryTranLog").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetEnquiryTranLogResult> _rtnList = __info.GetEnquiryTranLog(JsonConvert.DeserializeObject<GetEnquiryTranLogRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetOperateCompDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateCompDtl").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOperateCompDtlResult> _rtnList = __info.GetOperateCompDtl(JsonConvert.DeserializeObject<GetOperateCompDtlRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetOperateCompDtlByAgentCodeInTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateCompDtlByAgentCodeIn").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOperateCompDtlResult> _rtnList = __info.GetOperateCompDtlByAgentCodeIn(JsonConvert.DeserializeObject<GetOperateCompDtlRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetOperateCompLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateCompLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOperateCompLstResult> _rtnList = __info.GetOperateCompLst(JsonConvert.DeserializeObject<GetOperateCompLstRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetOperateCompCreditTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateCompCredit").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOperateCompCreditResult> _rtnList = __info.GetOperateCompCredit(JsonConvert.DeserializeObject<GetOperateCompCreditRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetOperateCompCreditTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetOperateCompTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetOperateCompDtlTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetOperateTranCompLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTranCompLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOperateTranCompLstResult> _rtnList = __info.GetOperateTranCompLst(JsonConvert.DeserializeObject<GetOperateTranCompLstRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetOperateTranDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTranDtl").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOperateTranDtlResult> _rtnList = __info.GetOperateTranDtl(JsonConvert.DeserializeObject<GetOperateTranDtlRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetOperateTranLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTranLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOperateTranLstResult> _rtnList = __info.GetOperateTranLst(JsonConvert.DeserializeObject<GetOperateTranLstRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetOperateTranDtl_ByCustomerRIDTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTranDtl_ByCustomerRID").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOperateTranDtl_ByCustomerRIDResult> _rtnList = __info.GetOperateTranDtl_ByCustomerRID(JsonConvert.DeserializeObject<GetOperateTranDtl_ByCustomerRIDRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetOperateTranCountTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTranCount").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                int _rtnList = __info.GetOperateTranCount(JsonConvert.DeserializeObject<GetOperateTranCountRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetOperateTranCustHisLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTranCustHisLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOperateTranCustHisLstResult> _rtnList = __info.GetOperateTranCustHisLst(JsonConvert.DeserializeObject<GetOperateTranCustHisLstRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetOperateTranIOULstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTranIOULst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOperateTranIOULstResult> _rtnList = __info.GetOperateTranIOULst(JsonConvert.DeserializeObject<GetOperateTranIOULstRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetOperateTranDtlPhotoLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTranDtlPhotoLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOperateTranDtlPhotoLstResult> _rtnList = __info.GetOperateTranDtlPhotoLst(JsonConvert.DeserializeObject<GetOperateTranDtlPhotoLstRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetOperateTranSettleDtlByOperateTranRIDTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTranSettleDtlByOperateTranRID").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOperateTranSettleDtlByOperateTranRIDResult> _rtnList = __info.GetOperateTranSettleDtlByOperateTranRID(JsonConvert.DeserializeObject<GetOperateTranSettleDtlByOperateTranRIDRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetLookUpByTypeLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetLookUpByTypeLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetLookUpByTypeLstResult> _rtnList = __info.GetLookUpByTypeLst(JsonConvert.DeserializeObject<GetLookUpByTypeLstRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void CheckOperateStatusBeforeSettleTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "CheckOperateStatusBeforeSettle").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                bool? _rtn = false;
                Stopwatch _sw = Stopwatch.StartNew();
                __info.CheckOperateStatusBeforeSettle(JsonConvert.DeserializeObject<CheckOperateStatusBeforeSettleRt>(_t.wInputJson), ref _rtn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void EOperateSettleProcessTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "EOperateSettleProcess").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? _rtn = 0;
                Stopwatch _sw = Stopwatch.StartNew();
                List<eOperateSettleProcessResult> _rtnList = __info.EOperateSettleProcess(JsonConvert.DeserializeObject<EOperateSettleProcessRt>(_t.wInputJson), ref _rtn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetOperateTranByRefNoTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTranByRefNo").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOperateTranByRefNoResult> _rtnList = __info.GetOperateTranByRefNo(JsonConvert.DeserializeObject<GetOperateTranByRefNoRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetSMSOperateCustStatusTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSMSOperateCustStatus").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSMSOperateCustStatusResult> _rtnList = __info.GetSMSOperateCustStatus(JsonConvert.DeserializeObject<GetSMSOperateCustStatusRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void ActionOperateTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "ActionOperate").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        GetOperateTranDtlResult dtl = new GetOperateTranDtlResult();
        //        long? _rid = 0;

        //        Stopwatch _sw = Stopwatch.StartNew();
        //        int _rtnList = __info.ActionOperate(JsonConvert.DeserializeObject<ActionOperateRt>(_t.wInputJson), ref dtl, ref _rid, ref _rtnMsg);

        //        if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        [Test()]
        public void GetSMSOperateShareTelLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSMSOperateShareTelLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSMSOperateShareTelLstResult> _rtnList = __info.GetSMSOperateShareTelLst(JsonConvert.DeserializeObject<GetSMSOperateShareTelLstRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetSMSDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSMSDtl").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSMSDtlResult> _rtnList = __info.GetSMSDtl(JsonConvert.DeserializeObject<GetSMSDtlRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetSMSTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSMS").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSMSResult> _rtnList = __info.GetSMS(JsonConvert.DeserializeObject<GetSMSRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetSMSMessageLangTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSMSMessageLang").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSMSMessageLangResult> _rtnList = __info.GetSMSMessageLang(JsonConvert.DeserializeObject<GetSMSMessageLangRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetSMSDtlTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void OP_GetRollTranDtlByOperateTranDtlRIDTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "OP_GetRollTranDtlByOperateTranDtlRID").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<WS_OP.OP_GetRollTranDtlByOperateTranDtlRIDResult> _rtnList = __info.OP_GetRollTranDtlByOperateTranDtlRID(JsonConvert.DeserializeObject<GetRollTranDtlByOperateTranDtlRIDRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void OP_GetValue_CurrRateTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "OP_GetValue_CurrRate").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";

        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<WS_OP.OP_GetValue_CurrRateResult> _rtnList = __info.OP_GetValue_CurrRate(JsonConvert.DeserializeObject<WS_OP.OP_GetValue_ByTableCodeKeyListRt>(_t.wInputJson), ref _rtnMsg);

        //        if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        [Test()]
        public void OP_GetOperateGameSiteLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "OP_GetOperateGameSiteLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<WS_OP.OP_GetOperateGameSiteLstResult> _rtnList = __info.OP_GetOperateGameSiteLst(ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void OP_GetOperateAvailableGameSiteLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "OP_GetOperateAvailableGameSiteLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<WS_OP.OP_GetOperateGameSiteLstResult> _rtnList = __info.OP_GetOperateAvailableGameSiteLst(JsonConvert.DeserializeObject<GetOperateAvailableGameSiteLstRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void CheckOperateSettleCutOffTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "CheckOperateSettleCutOff").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                bool _rtnList = __info.CheckOperateSettleCutOff(JsonConvert.DeserializeObject<CheckOperateSettleCutOffRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetOperateTranDtlPhotoTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void OP_GetValue_EOperateSettleProcessTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "OP_GetValue_EOperateSettleProcessLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                List<WS_OP.OpTableCodeKeyModel> pOpTableKeyList = new List<WS_OP.OpTableCodeKeyModel>();
                pOpTableKeyList.Add(new WS_OP.OpTableCodeKeyModel { wTableName = _t.wInputJson });

                WS_OP.OP_GetValue_ByTableCodeKeyListRt _Rt = new WS_OP.OP_GetValue_ByTableCodeKeyListRt {
                    pOpTableKeyList = pOpTableKeyList.ToArray()
                };
                Stopwatch _sw = Stopwatch.StartNew();
                List<WS_OP.OP_GetValue_EOperateSettleProcessResult> _rtnList = __info.OP_GetValue_EOperateSettleProcess(_Rt, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void OP_SetExt_EOperateSettleProcessTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetOperateTranStaffTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTranStaff").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                bool _rtn = false;
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOperateTranStaffResult> _rtnList = __info.GetOperateTranStaff(JsonConvert.DeserializeObject<GetOperateTranStaffRt>(_t.wInputJson), ref _rtn, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetOperateTranStaffTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetOperateTranStaffStatus_ByKeyListTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTranStaffStatus_ByKeyList").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOperateTranStaffStatus_ByKeyListResult> _rtnList = __info.GetOperateTranStaffStatus_ByKeyList(JsonConvert.DeserializeObject<List<WS_OP.OpTableCodeKeyModel>>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void OP_GetAllShiftUserTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "OP_GetAllShiftUser").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<WS_OP.OP_GetAllShiftUserResult> _rtnList = __info.OP_GetAllShiftUser(JsonConvert.DeserializeObject<WS_OP.OP_GetAllShiftUserRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetOperateTranStaff_ForGetFollowByTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTranStaff_ForGetFollowBy").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOperateTranStaff_ForGetFollowByResult> _rtnList = __info.GetOperateTranStaff_ForGetFollowBy(JsonConvert.DeserializeObject<WS_OP.OP_GetShiftUser_OperateFollowRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void OP_GetShiftUser_OperateFollowTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "OP_GetShiftUser_OperateFollow").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<WS_OP.OP_GetShiftUser_OperateFollowResult> _rtnList = __info.OP_GetShiftUser_OperateFollow(JsonConvert.DeserializeObject<WS_OP.OP_GetShiftUser_OperateFollowRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetOperateTranSectionTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetOperateTranSectionTempTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetOperateTranSeqSectionSiteTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTranSeqSectionSite").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOperateTranSeqSectionSiteResult> _rtnList = __info.GetOperateTranSeqSectionSite(JsonConvert.DeserializeObject<GetOperateTranSeqSectionSiteRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetOperateSMSTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateSMS").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOperateSMSResult> _rtnList = __info.GetOperateSMS(JsonConvert.DeserializeObject<GetOperateSMSRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetOperateTranSMSTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void GenOperateDailySMSTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetOperateTranDtl_PLACETest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTranDtl_PLACE").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOperateTranDtl_PLACEResult> _rtnList = __info.GetOperateTranDtl_PLACE(JsonConvert.DeserializeObject<GetOperateTranDtl_PLACERt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetProcessOperatingApprovalTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetRouteListTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRouteList").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<WS_OpApp.OP_RouteHist> _rtnList = __info.GetRouteList(JsonConvert.DeserializeObject<GetRouteListRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void OP_SetChangeAppsPasswordTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetDetectFaceTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDetectFace").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                string _code = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<OpFaceModel> _rtnList = __info.GetDetectFace(JsonConvert.DeserializeObject<GetDetectFaceRt>(_t.wInputJson), ref _code, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetIdentifyFaceTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetIdentifyFace").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<OpIdentifyFaceCustModel> _rtnList = __info.GetIdentifyFace(JsonConvert.DeserializeObject<GetIdentifyFaceRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetOperateTranFaceTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void DeleteFacePhotoTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetOperateTranCustInfoTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTranCustInfo").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<OpIdentifyFaceCustModel> _rtnList = __info.GetOperateTranCustInfo(JsonConvert.DeserializeObject<GetDetectFaceRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetOperateTranDtl_ByCustomerListTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTranDtl_ByCustomerList").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOperateTranDtl_ByCustomerListResult> _rtnList = __info.GetOperateTranDtl_ByCustomerList(JsonConvert.DeserializeObject<GetOperateTranDtl_ByCustomerListRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetOperateLoacationGrpDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateLoacationGrpDtl").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<WS_OP.OP_GetValue_GetOperateLocationGrpDtlResult> _rtnList = __info.GetOperateLoacationGrpDtl(JsonConvert.DeserializeObject<GetOperateLocationMappingRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void OP_GetValue_GetOperateLoacationGrpLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "OP_GetValue_GetOperateLoacationGrpLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<WS_OP.OP_GetValue_GetOperateLocationGrpLstResult> _rtnList = __info.OP_GetValue_GetOperateLoacationGrpLst(JsonConvert.DeserializeObject<WS_OP.OP_GetValue_GetOperateLocationGrpLstRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void OP_SetOperateLocationGrpTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetOperateLocationMappingTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetOperateGameSiteTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void CheckOperateGameSiteTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "CheckOperateGameSite").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                bool _rtnList = __info.CheckOperateGameSite(JsonConvert.DeserializeObject<CheckOperateGameSiteRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetShiftUser_SameOperateTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetShiftUser_SameOperate").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetShiftUser_SameOperateResult> _rtnList = __info.GetShiftUser_SameOperate(JsonConvert.DeserializeObject<GetShiftUser_SameOperateRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetOperateTranSectionTempTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTranSectionTemp").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOperateTranSectionTempResult> _rtnList = __info.GetOperateTranSectionTemp(JsonConvert.DeserializeObject<GetOperateTranSectionTempRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetOperateTranSectionTempForCheckTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTranSectionTempForCheck").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOperateTranSectionTempForCheckResult> _rtnList = __info.GetOperateTranSectionTempForCheck(JsonConvert.DeserializeObject<GetOperateTranSectionTempForCheckRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetCustomerTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetCustomerWithCheckTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetCustomerTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustomer").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustomerResult> _rtnList = __info.GetCustomer(JsonConvert.DeserializeObject<GetCustomerRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCustomerFilterTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustomerFilter").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustomerFilterResult> _rtnList = __info.GetCustomerFilter(JsonConvert.DeserializeObject<GetCustomerFilterRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetDocumentByRowIDTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDocumentByRowID").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetDocumentByRowIDResult> _rtnList = __info.GetDocumentByRowID(JsonConvert.DeserializeObject<GetDocumentByRowIDRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetDocumentByCategoryTypeTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDocumentByCategoryType").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetDocumentByCategoryTypeResult> _rtnList = __info.GetDocumentByCategoryType(JsonConvert.DeserializeObject<GetDocumentByCategoryTypeRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetDocumentTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void OP_SetExt_EOPTranDtlSectionTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetOperateTranDtlCapitalTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTranDtlCapital").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOperateTranDtlCapitalResult> _rtnList = __info.GetOperateTranDtlCapital(JsonConvert.DeserializeObject<GetOperateTranDtlCapitalRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetOperateTranComp_ResendTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTranComp_Resend").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOperateTranComp_ResendResult> _rtnList = __info.GetOperateTranComp_Resend(JsonConvert.DeserializeObject<GetOperateTranComp_ResendRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetOperateTableHisListTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTableHisList").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOperateTableHisListResult> _rtnList = __info.GetOperateTableHisList(JsonConvert.DeserializeObject<GetOperateTableHisListRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetOperateTableHis_ByRowIDTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTableHis_ByRowID").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                GetOperateTableHis_ByRowIDResult _rtnList = __info.GetOperateTableHis_ByRowID(JsonConvert.DeserializeObject<RollsMary.Data.RequestModels.GetByRowIdRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCustomerMappingLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustomerMappingLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustomerMappingLstResult> _rtnList = __info.GetCustomerMappingLst(JsonConvert.DeserializeObject<GetCustomerMappingLstRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetIdentifyFaceListTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetIdentifyFaceList").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<OpPersonIdentityModel> _rtnList = __info.GetIdentifyFaceList(JsonConvert.DeserializeObject<GetIdentifyFaceListRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetOperateCustPhotoByDocumentTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateCustPhotoByDocument").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOperateCustPhotoByDocumentResult> _rtnList = __info.GetOperateCustPhotoByDocument(JsonConvert.DeserializeObject<GetOperateCustPhotoByDocumentRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
        [Test()]
        public void GetCustomerMappingByCustRIDTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustomerMappingByCustRID").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustomerMappingByCustRIDResult> _rtnList = __info.GetCustomerMappingByCustRID(JsonConvert.DeserializeObject<GetCustomerMappingByCustRIDRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void OP_GetValue_CurrRateTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "OP_GetValue_CurrRate").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<WS_OP.OP_GetValue_CurrRateResult> _rtnList = __info.OP_GetValue_CurrRate(JsonConvert.DeserializeObject<WS_OP.OP_GetValue_ByTableCodeKeyListRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }
    }
}