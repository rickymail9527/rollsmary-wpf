using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Data.DataContext.BaseContext;
using RollsMary.Data.DataContext.CRMBarContext;
using RollsMary.Data.RequestModels.Base;
using RollsMary.Data.RequestModels.CRMBar;
using RollsMary.UnitTest.Models;
using System.Collections.Generic;
using System.Data;
using System.Diagnostics;
using System.Linq;


namespace RollsMary.Data.Infos.Base.Tests {
    [TestFixture()]
    [Parallelizable(ParallelScope.All)]
    public class BaseInfoTests {
        private List<TestCaseModel> __testCaseList = null;
        private BaseInfo __info = null;

        [TestFixtureSetUp]
        public void Setup() {
            UnitTest.Data.Repository.InitRepository("ROLLSMARY");

            if (__testCaseList == null) {
                __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "Base");
            }

            if (__info == null)
                __info = new BaseInfo();
        }

        [Test()]
        public void GetCheckActionAuthorityTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCheckActionAuthority").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCheckActionAuthorityResult> _rtnList = __info.GetCheckActionAuthority(JsonConvert.DeserializeObject<GetCheckActionAuthorityRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentByAgentCodeUCTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentByAgentCodeUC").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetAgentByAgentCode_UserControlResult _rtnList = __info.GetAgentByAgentCodeUC(JsonConvert.DeserializeObject<GetAgentByAgentCodeUCRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentFurtherInfoByAgentCodeUCTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentFurtherInfoByAgentCodeUC").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetAgentFurtherInfoByAgentCode_UserControlResult _rtnList = __info.GetAgentFurtherInfoByAgentCodeUC(JsonConvert.DeserializeObject<GetAgentFurtherInfoByAgentCodeUCRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCustomer_UserControlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustomer_UserControl").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustomer_UserControlResult> _rtnList = __info.GetCustomer_UserControl(JsonConvert.DeserializeObject<GetCustomerUCRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetSettlePeriodListTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSettlePeriodList").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSettlePeriodListResult> _rtnList = __info.GetSettlePeriodList(JsonConvert.DeserializeObject<GetSettlePeriodListRt>(_t.wInputJson), ref _rtnMsg);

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

        [Test()]
        public void GetAgentInfoForRollingUCTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentInfoForRollingUC").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentInfoForRollingResult> _rtnList = __info.GetAgentInfoForRollingUC(JsonConvert.DeserializeObject<GetAgentInfoForRollingUCRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentLock_ByRowIDTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentLock_ByRowID").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentLock_ByRowIDResult> _rtnList = __info.GetAgentLock_ByRowID(JsonConvert.DeserializeObject<GetByRowIdRt_Base>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetIVRAuthPersonTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetIVRAuthPerson").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetIVRAuthPersonResult> _rtnList = __info.GetIVRAuthPerson(JsonConvert.DeserializeObject<GetByAgentCodeIn_Base>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentByAgentCodeTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentByAgentCode").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentByAgentCodeResult> _rtnList = __info.GetAgentByAgentCode(JsonConvert.DeserializeObject<GetAgentByAgentCodeUCRt>(_t.wInputJson), ref _rtnMsg);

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
                List<GetAgent_ByKeyResult> _rtnList = __info.GetAgent_ByKey(JsonConvert.DeserializeObject<GetByAgentCodeIn_Base>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentTreeTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentTree").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentTreeResult> _rtnList = __info.GetAgentTree(JsonConvert.DeserializeObject<GetAgentTreeRt_Base>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCustomerByTelbCustIdOrRIdTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustomerByTelbCustIdOrRId").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustomerByTelbCustIdOrRIdResult> _rtnList = __info.GetCustomerByTelbCustIdOrRId(JsonConvert.DeserializeObject<GetCustomerByTelbCustIdOrRIdRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetFunctionFilterTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetFunctionFilter").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetFunctionFilterResult> _rtnList = __info.GetFunctionFilter(JsonConvert.DeserializeObject<GetFunctionFilterRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentRelationTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentRelation").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentRelationResult> _rtnList = __info.GetAgentRelation(JsonConvert.DeserializeObject<GetAgentRelationRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentRelation_DisplayTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentRelation_Display").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentRelation_DisplayResult> _rtnList = __info.GetAgentRelation_Display(JsonConvert.DeserializeObject<GetAgentRelationRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentLabelTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentLabel").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentLabelResult> _rtnList = __info.GetAgentLabel(JsonConvert.DeserializeObject<GetByAgentCodeIn_Base>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCardCodeTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCardCode").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCardCodeResult> _rtnList = __info.GetCardCode(JsonConvert.DeserializeObject<GetCardCodeRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetTransferAllTranTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTransferAllTran").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTransferAllTranResult> _rtnList = __info.GetTransferAllTran(JsonConvert.DeserializeObject<GetByGUIDRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetIOUTran_Base_GroupIOUTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetIOUTran_Base_GroupIOU").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetIOUTran_Base_GroupIOUResult> _rtnList = __info.GetIOUTran_Base_GroupIOU(JsonConvert.DeserializeObject<GetIOUTran_Base_GroupIOURt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentLock_ByAgentActionTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentLock_ByAgentAction").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentLock_ByAgentActionResult> _rtnList = __info.GetAgentLock_ByAgentAction(JsonConvert.DeserializeObject<GetAgentLock_ByAgentActionRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentAuth_UserControlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentAuth_UserControl").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentAuth_UserControlResult> _rtnList = __info.GetAgentAuth_UserControl(JsonConvert.DeserializeObject<GetByAgentCodeIn_Base>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetUser_UserControlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetUser_UserControl").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetUser_UserControlResult> _rtnList = __info.GetUser_UserControl(ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetFunctionSearchPanelTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetFunctionSearchPanel").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetFunctionSearchPanelResult> _rtnList = __info.GetFunctionSearchPanel(JsonConvert.DeserializeObject<GetFunctionSearchPanelRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        //[Test()]
        //public void SetTransferCentreTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetDocumentTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetAgentLockTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetAgentTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetFunctionFilterTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetUserEnquiryLogTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetAgentRelationTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetTransferCentreRollBackTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetAccountingSummaryValuesTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAccountingSummaryValues").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAccountingSummaryValuesResult> _rtnList = __info.GetAccountingSummaryValues(JsonConvert.DeserializeObject<GetAccountingSummaryValuesRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetPrintoutAlignLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPrintoutAlignLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<PrintoutAlignTypesRt> _rtnList = __info.GetPrintoutAlignLst(JsonConvert.DeserializeObject<GetPrintoutAlignLstRt>(_t.wInputJson));

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        //[Test()]
        //public void SetPrintoutAlignTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void WriteApiLogTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetUsrTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetUsr").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetUsrResult> _rtnList = __info.GetUsr(JsonConvert.DeserializeObject<GetUserRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        //[Test()]
        //public void SetUserTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetUsrTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void GenStaffCardActCodeTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GenStaffCardActCode").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        string _rtnList = __info.GenStaffCardActCode(JsonConvert.DeserializeObject<GenStaffCardActCodeRt>(_t.wInputJson), ref _rtnMsg);

        //        if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        //}

        [Test()]
        public void GetMUserByUsrIdTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMUserByUsrId").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMUserByUsrIdResult> _rtnList = __info.GetMUserByUsrId(JsonConvert.DeserializeObject<GetMUserByUsrIdRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentRemarkHistoryListTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentRemarkHistoryList").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetAgentRemarkHistoryListRt _rt = JsonConvert.DeserializeObject<GetAgentRemarkHistoryListRt>(_t.wInputJson);

                List<GetAgentRemarkHisForAgentSummayResult> _rtnList = __info.GetAgentRemarkHistoryList(_rt.pAgentCodeIn, _rt.pUserRid, _rt.pCompNo, _rt.pForFunc, _rt.pLocation, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetFlowSetTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetFlowSet").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetFlowSetResult> _rtnList = __info.GetFlowSet(JsonConvert.DeserializeObject<GetFlowSetRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetFlowDataTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetFlowData").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                DataTable _rtnList = __info.GetFlowData(JsonConvert.DeserializeObject<GetFlowDataRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }



        //[Test()]
        //public void Check_ContainsTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetAgentCreditLabelTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCreditLabel").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentCreditLabelResult> _rtnList = __info.GetAgentCreditLabel(JsonConvert.DeserializeObject<GetAgentCreditLabelRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetSettleTranDtlSumDeduct_BaseTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSettleTranDtlSumDeduct_Base").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSettleTranDtlSumDeduct_BaseResult> _rtnList = __info.GetSettleTranDtlSumDeduct_Base(JsonConvert.DeserializeObject<GetSettleTranDtlSumDeduct_BaseRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetSettleTranDtlSumPointExpDtl_BaseTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSettleTranDtlSumPointExpDtl_Base").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSettleTranDtlSumPointExpDtl_BaseResult> _rtnList = __info.GetSettleTranDtlSumPointExpDtl_Base(JsonConvert.DeserializeObject<GetSettleTranDtlSumPointExpDtl_BaseRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetDeptCommunicationListTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDeptCommunicationList").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetDeptCommunicationListResult> _rtnList = __info.GetDeptCommunicationList(JsonConvert.DeserializeObject<GetDeptCommunicationListRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        //[Test()]
        //public void SetDeptCommunicationTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetTeamList_BaseTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTeamList_Base").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTeamList_BaseResult> _rtnList = __info.GetTeamList_Base(JsonConvert.DeserializeObject<GetTeamList_BaseRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetTeamMemberList_BaseTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTeamMemberList_Base").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTeamMemberList_BaseResult> _rtnList = __info.GetTeamMemberList_Base(JsonConvert.DeserializeObject<GetTeamMemberList_BaseRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentSummaryCredit_OverdueCntTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSummaryCredit_OverdueCnt").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentSummaryCredit_OverdueCntResult> _rtnList = __info.GetAgentSummaryCredit_OverdueCnt(JsonConvert.DeserializeObject<GetAgentSummaryCredit_OverdueCntRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentSummary_RollingMonthLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSummary_RollingMonthLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentSummary_RollingMonthLstResult> _rtnList = __info.GetAgentSummary_RollingMonthLst(JsonConvert.DeserializeObject<GetAgentSummary_RollingMonthLstRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetIOUTran_Base_ByRowIDTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetIOUTran_Base_ByRowID").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetIOUTran_Base_ByRowIDResult _rtnList = __info.GetIOUTran_Base_ByRowID(JsonConvert.DeserializeObject<GetByRowIdRt_Base>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetChipTran_Base_RowIDTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetChipTran_Base_RowID").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetChipTran_Base_ByRowIDResult _rtnList = __info.GetChipTran_Base_RowID(JsonConvert.DeserializeObject<GetByRowIdRt_Base>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetChipTran_Base_ByGuidTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetChipTran_Base_ByGuid").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetChipTran_Base_ByGuidResult _rtnList = __info.GetChipTran_Base_ByGuid(JsonConvert.DeserializeObject<GetChipTran_Base_ByGuidRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetCapitalTran_Base_ByRowIDTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCapitalTran_Base_ByRowID").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetCapitalTran_Base_ByRowIDResult _rtnList = __info.GetCapitalTran_Base_ByRowID(JsonConvert.DeserializeObject<GetByRowIdRt_Base>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetSpecialIOUTran_Base_ByRowIDTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSpecialIOUTran_Base_ByRowID").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetSpecialIOUTran_Base_ByRowIDResult _rtnList = __info.GetSpecialIOUTran_Base_ByRowID(JsonConvert.DeserializeObject<GetByRowIdRt_Base>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetIOUTran_Base_RptAustTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetIOUTran_Base_RptAust").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetIOUTran_Base_RptAustResult _rtnList = __info.GetIOUTran_Base_RptAust(JsonConvert.DeserializeObject<GetIOUTran_Base_RptAustRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetIOUTran_Base_PrintDataTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetIOUTran_Base_PrintData").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetIOUTran_Base_PrintDataResult _rtnList = __info.GetIOUTran_Base_PrintData(JsonConvert.DeserializeObject<GetIOUTran_Base_PrintDataRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetSpecialIOUTran_Base_PrintDataTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSpecialIOUTran_Base_PrintData").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetSpecialIOUTran_Base_PrintDataResult _rtnList = __info.GetSpecialIOUTran_Base_PrintData(JsonConvert.DeserializeObject<GetIOUTran_Base_PrintDataRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetFoodDrinkBalSummaryTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetFoodDrinkBalSummary").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? _rtnErrorCode = 0;
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetFoodDrinkBalSummaryResult> _rtnList = __info.GetFoodDrinkBalSummary(JsonConvert.DeserializeObject<GetFoodDrinkBalSummaryRt>(_t.wInputJson), ref _rtnErrorCode, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetFoodDrinkBalSummary_V2Test() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetFoodDrinkBalSummary_V2").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? _rtnErrorCode = 0;
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetFoodDrinkBalSummary_V2Result> _rtnList = __info.GetFoodDrinkBalSummary_V2(JsonConvert.DeserializeObject<GetFoodDrinkBalSummary_V2Rt>(_t.wInputJson), ref _rtnErrorCode, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetUsrSMSTel_BASETest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetUsrSMSTel_BASE").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetUsrSMSTel_BASEResult> _rtnList = __info.GetUsrSMSTel_BASE(JsonConvert.DeserializeObject<GetUsrSMSTel_BASERt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetSettleTranCommSummaryTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSettleTranCommSummary").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? _rtnErrorCode = 0;
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSettleTranCommSummaryResult> _rtnList = __info.GetSettleTranCommSummary(JsonConvert.DeserializeObject<GetSettleTranCommSummaryRt>(_t.wInputJson), ref _rtnErrorCode, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentPointAndCommByYearMthTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentPointAndCommByYearMth").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? _rtnErrorCode = 0;
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentPointAndCommByYearMthResult> _rtnList = __info.GetAgentPointAndCommByYearMth(JsonConvert.DeserializeObject<GetAgentPointAndCommByYearMthRt>(_t.wInputJson), ref _rtnErrorCode, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentAuthList_ByAgentCodeInTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentAuthList_ByAgentCodeIn").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentAuthList_ByAgentCodeInResult> _rtnList = __info.GetAgentAuthList_ByAgentCodeIn(JsonConvert.DeserializeObject<GetByAgentCodeIn_Base>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentAuthList_ByAgentCodeTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentAuthList_ByAgentCode").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentAuthList_ByAgentCodeResult> _rtnList = __info.GetAgentAuthList_ByAgentCode(JsonConvert.DeserializeObject<GetAgentAuthList_AgentCodeRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentAuthList_ByCNameTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentAuthList_ByCName").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentAuthList_ByCNameResult> _rtnList = __info.GetAgentAuthList_ByCName(JsonConvert.DeserializeObject<GetAgentAuthList_ByCNameRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentSubLevelList_ByAgentCodeInTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSubLevelList_ByAgentCodeIn").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentSubLevelList_ByAgentCodeInResult> _rtnList = __info.GetAgentSubLevelList_ByAgentCodeIn(JsonConvert.DeserializeObject<GetByAgentCodeIn_Base>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentCustomerList_ByAgentCodeInTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCustomerList_ByAgentCodeIn").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentCustomerList_ByAgentCodeInResult> _rtnList = __info.GetAgentCustomerList_ByAgentCodeIn(JsonConvert.DeserializeObject<GetByAgentCodeIn_Base>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentRollRankTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentRollRank").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentRollRankResult> _rtnList = __info.GetAgentRollRank(JsonConvert.DeserializeObject<GetAgentRollRankRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentRollingFlowTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentRollingFlow").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentRollingFlowResult> _rtnList = __info.GetAgentRollingFlow(JsonConvert.DeserializeObject<GetAgentRollingFlowRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentCustWLSettleInstantTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCustWLSettleInstant").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentCustWLSettleInstantResult> _rtnList = __info.GetAgentCustWLSettleInstant(JsonConvert.DeserializeObject<GetAgentCustWLSettleInstantRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentIOUTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentIOU").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentIOUResult> _rtnList = __info.GetAgentIOU(JsonConvert.DeserializeObject<GetAgentIOURt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        //[Test()]
        //public void GetAgentCreditTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCredit").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";

        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetAgentCreditResult> _rtnList = __info.GetAgentCredit(JsonConvert.DeserializeObject<GetAgentCreditRt>(_t.wInputJson), ref _rtnMsg);

        //        if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        //}

        [Test()]
        public void GetAgentTypeCRMDashTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentTypeCRMDash").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentTypeCRMDashResult> _rtnList = __info.GetAgentTypeCRMDash(JsonConvert.DeserializeObject<GetAgentTypeCRMDashRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentSummaryCredit_UpLvl_V2Test() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSummaryCredit_UpLvl_V2").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentSummaryCredit_UpLvl_V2Result> _rtnList = __info.GetAgentSummaryCredit_UpLvl_V2(JsonConvert.DeserializeObject<GetAgentSummaryCredit_UpLvl_Dtl_V2Rt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }


        [Test()]
        public void GetAgentSummaryCredit_UpLvl_V3Test() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSummaryCredit_UpLvl_V3").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentSummaryCredit_UpLvl_V3Result> _rtnList = __info.GetAgentSummaryCredit_UpLvl_V3(JsonConvert.DeserializeObject<GetAgentSummaryCredit_UpLvl_Dtl_V3Rt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }


        [Test()]
        public void GetAgentSummaryCredit_UpLvl_Dtl_V2Test() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSummaryCredit_UpLvl_Dtl_V2").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentSummaryCredit_UpLvl_Dtl_V2Result> _rtnList = __info.GetAgentSummaryCredit_UpLvl_Dtl_V2(JsonConvert.DeserializeObject<GetAgentSummaryCredit_UpLvl_Dtl_V2Rt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentSummaryCredit_UpLvl_Dtl_V3Test() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSummaryCredit_UpLvl_Dtl_V3").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentSummaryCredit_UpLvl_Dtl_V3Result> _rtnList = __info.GetAgentSummaryCredit_UpLvl_Dtl_V3(JsonConvert.DeserializeObject<GetAgentSummaryCredit_UpLvl_Dtl_V3Rt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentSummaryCredit_Dtl_V2Test() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSummaryCredit_Dtl_V2").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentSummaryCredit_Dtl_V2Result> _rtnList = __info.GetAgentSummaryCredit_Dtl_V2(JsonConvert.DeserializeObject<GetAgentSummaryCredit_UpLvl_Dtl_V2Rt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentSummaryCredit_Dtl_V3Test() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSummaryCredit_Dtl_V3").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentSummaryCredit_Dtl_V3Result> _rtnList = __info.GetAgentSummaryCredit_Dtl_V3(JsonConvert.DeserializeObject<GetAgentSummaryCredit_UpLvl_Dtl_V3Rt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }



        [Test()]
        public void GetAgentSummaryCredit_FreezeDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSummaryCredit_FreezeDtl").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentSummaryCredit_FreezeDtlResult> _rtnList = __info.GetAgentSummaryCredit_FreezeDtl(JsonConvert.DeserializeObject<GetAgentSummaryCredit_FreezeDtlRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetMthEndFxRateTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMthEndFxRate").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMthEndFxRateResult> _rtnList = __info.GetMthEndFxRate(JsonConvert.DeserializeObject<GetMthEndFxRateRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        //[Test()]
        //public void SetMthEndFxRateTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void PostCentroidTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetCentroidPersonCheckHTMLTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCentroidPersonCheckHTML").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                string _rtnList = __info.GetCentroidPersonCheckHTML(JsonConvert.DeserializeObject<GetCentroidPersonCheckHTMLRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetHtmlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHtml").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                string _rtnList = __info.GetHtml(JsonConvert.DeserializeObject<GetHtmlRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentSummaryCredit_IOUPenalty_V2Test() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSummaryCredit_IOUPenalty_V2").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentSummaryCredit_IOUPenalty_V2Result> _rtnList = __info.GetAgentSummaryCredit_IOUPenalty_V2(JsonConvert.DeserializeObject<GetAgentSummaryCredit_IOUPenalty_V2Rt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        //[Test()]
        //public void CheckSSO_AccountEnableTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetBFPointSummary_ByAgentCodeInTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBFPointSummary_ByAgentCodeIn").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBFPointSummary_ByAgentCodeInResult> _rtnList = __info.GetBFPointSummary_ByAgentCodeIn(JsonConvert.DeserializeObject<GetBFPointSummary_ByAgentCodeInRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetMthEndCurrListTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMthEndCurrList").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMthEndCurrListResult> _rtnList = __info.GetMthEndCurrList(JsonConvert.DeserializeObject<GetMthEndCurrListRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        //[Test()]
        //public void GetAddressListTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAddressList").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";

        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetAddressListResult> _rtnList = __info.GetAddressList(JsonConvert.DeserializeObject<GetAddressListRt>(_t.wInputJson), ref _rtnMsg);

        //        if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        //}

        [Test()]
        public void GetAgentLabel_MDTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentLabel_MD").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentLabel_MDResult> _rtnList = __info.GetAgentLabel_MD(JsonConvert.DeserializeObject<GetAgentLabelMDRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetNameCardTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetNameCard").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetNameCardResult> _rtnList = __info.GetNameCard(JsonConvert.DeserializeObject<GetNameCardRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        //[Test()]
        //public void SetNameCardTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetNameCardLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetNameCardLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetNameCardLstResult> _rtnList = __info.GetNameCardLst(JsonConvert.DeserializeObject<GetNameCardLstRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        //[Test()]
        //public void SetDocumentWithAgentContractTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetCustomerRemarkTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustomerRemark").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustomerRemarkResult> _rtnList = __info.GetCustomerRemark(JsonConvert.DeserializeObject<GetCustomerRemarkRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentIdentityLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentIdentityLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentIdentityLstResult> _rtnList = __info.GetAgentIdentityLst(JsonConvert.DeserializeObject<GetAgentIdentityLstRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentSummaryPhotoTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSummaryPhoto").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentSummaryPhotoResult> _rtnList = __info.GetAgentSummaryPhoto(JsonConvert.DeserializeObject<GetAgentSummaryPhotoRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetCalendarInfoByDateTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCalendarInfoByDate").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCalendarInfoByDateResult> _rtnList = __info.GetCalendarInfoByDate(JsonConvert.DeserializeObject<GetCalendarInfoByDateRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetCalendarInfoListTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCalendarInfoList").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCalendarInfoListResult> _rtnList = __info.GetCalendarInfoList(JsonConvert.DeserializeObject<GetCalendarInfoListRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }


        [Test()]
        public void GetCalendarInfoTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCalendarInfo").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCalendarInfoResult> _rtnList = __info.GetCalendarInfo(JsonConvert.DeserializeObject<GetCalendarInfoRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }


        [Test()]
        public void GetAgentProfileTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentProfile").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                SUNCRM_GetAgentProfileResult _rtnList = __info.GetAgentProfile(JsonConvert.DeserializeObject<GetAgentCRMBarByKeyRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetMD_AgentDataAnalysis_BaseTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMD_AgentDataAnalysis").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMD_AgentDataAnalysisResult> _rtnList = __info.GetMD_AgentDataAnalysis_Base(JsonConvert.DeserializeObject<GetMD_AgentDataAnalysis_BaseRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();

        }


        [Test()]
        public void GetMDAgentList_MDDTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMDAgentList_MDD").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMDAgentList_MDDResult> _rtnList = __info.GetMDAgentList_MDD(JsonConvert.DeserializeObject<GetMDAgentSearchRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }



        [Test()]
        public void GetMDAgentNewAssignList_MDDTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMDAgentNewAssignList_MDD").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMDAgentNewAssignList_MDDResult> _rtnList = __info.GetMDAgentNewAssignList_MDD(JsonConvert.DeserializeObject<GetMDAgentSearchRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }


        [Test()]
        public void GetMDAgentTransferList_MDDTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMDAgentTransferList_MDD").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMDAgentTransferList_MDDResult> _rtnList = __info.GetMDAgentTransferList_MDD(JsonConvert.DeserializeObject<GetMDAgentSearchRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentTripListByRollInTime_MDDTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentTripListByRollInTime").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentTripListByRollInTimeResult> _rtnList = __info.GetAgentTripListByRollInTime(JsonConvert.DeserializeObject<GetAgentTripListByRollInTimeRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }


        [Test()]
        public void GetMDAgentTripList_MonthSchedule_MDDTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMDAgentTripList_MonthSchedule_MDD").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMDAgentTripList_MonthSchedule_MDDResult> _rtnList = __info.GetMDAgentTripList_MonthSchedule_MDD(JsonConvert.DeserializeObject<GetMDAgentTripList_MonthSchedule_MDDRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }


        [Test()]
        public void GetMDAgentTripList_Month_MDDTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMDAgentTripList_Month_MDD").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMDAgentTripList_Month_MDDResult> _rtnList = __info.GetMDAgentTripList_Month_MDD(JsonConvert.DeserializeObject<GetMDAgentTripList_Month_MDDRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetTeamMemberList_MDDGetMDAgentTripDtlList_Month_MDDTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMDAgentTripDtlList_Month_MDD").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMDAgentTripDtlList_Month_MDDResult> _rtnList = __info.GetMDAgentTripDtlList_Month_MDD(JsonConvert.DeserializeObject<GetMDAgentTripDtlList_Month_MDDRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }


        [Test()]
        public void GetDocumentLstByRefRIDTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMDAgentTripDtlList_Month_MDD").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetDocumentLstByRefRIDResult> _rtnList = __info.GetDocumentLstByRefRID(JsonConvert.DeserializeObject<GetDocumentLstByRefRIDRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetMDTeamAnalysisTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMDTeamAnalysis").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMDTeamAnalysisResult> _rtnList = __info.GetMDTeamAnalysis(JsonConvert.DeserializeObject<GetMDTeamAnalysisRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetMDTeamAnalysiGetMDTeamContactTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMDTeamContact").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMDTeamContactResult> _rtnList = __info.GetMDTeamContact(JsonConvert.DeserializeObject<GetMDTeamContactRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetMDBossPhoto_ByAgentCodeInTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMDBossPhoto_ByAgentCodeIn").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMDBossPhoto_ByAgentCodeInResult> _rtnList = __info.GetMDBossPhoto_ByAgentCodeIn(JsonConvert.DeserializeObject<GetMDBossPhoto_ByAgentCodeInRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }


        [Test()]
        public void GetCheckIVRTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCheckIVR").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCheckIVRResult> _rtnList = __info.GetCheckIVR(JsonConvert.DeserializeObject<GetCheckIVRRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }


        [Test()]
        public void GetDocumentByGuidTest()
        {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDocumentByGuid").ToList();             

            foreach (TestCaseModel _t in _tcl)
            {
                string _rtnMsg = "";
                
                if (_t.wInputJson.IndexOf(",\"pSizeType\":null") > 0) {
                    _t.wInputJson = _t.wInputJson.Replace(",\"pSizeType\":null", "");                                      
                }
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetDocumentByGuidResult> _rtnList = __info.GetDocumentByGuid(JsonConvert.DeserializeObject<GetDocumentByGuidRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetMDAgentList_MDD_V2Test() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMDAgentList_MDD_V2").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMDAgentList_MDD_V2Result> _rtnList = __info.GetMDAgentList_MDD_V2(JsonConvert.DeserializeObject<GetMDAgentSearchRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetFollowTeamMember_ByAgentCodeInTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetFollowTeamMember_ByAgentCodeIn").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetFollowTeamMember_ByAgentCodeInResult> _rtnList = __info.GetFollowTeamMember_ByAgentCodeIn(JsonConvert.DeserializeObject<GetFollowTeamMember_ByAgentCodeInRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }


        [Test()]
        public void GetIOUDialTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetIOUDial").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetIOUDialResult> _rtnList = __info.GetIOUDial(JsonConvert.DeserializeObject<GetByRowIdRt_Base>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetIOUDialDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetIOUDialDtl").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetIOUDialDtlResult> _rtnList = __info.GetIOUDialDtl(JsonConvert.DeserializeObject<GetByRowIdRt_Base>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetMD_AgentDataAnalysis_V2_Manage_DinnerTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMD_AgentDataAnalysis_V2_Manage_Dinner").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMD_AgentDataAnalysis_V2_Manage_DinnerResult> _rtnList = __info.GetMD_AgentDataAnalysis_V2_Manage_Dinner(JsonConvert.DeserializeObject<GetMD_AgentDataAnalysis_V2Rt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }


        [Test()]
        public void GetMD_AgentDataAnalysis_V2_Manage_MeetingTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMD_AgentDataAnalysis_V2_Manage_Meeting").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMD_AgentDataAnalysis_V2_Manage_MeetingResult> _rtnList = __info.GetMD_AgentDataAnalysis_V2_Manage_Meeting(JsonConvert.DeserializeObject<GetMD_AgentDataAnalysis_V2Rt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }


        [Test()]
        public void GetAgentPointExp_V2Test() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentPointExp_V2").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? _rtnErrCode = -1;

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentPointExp_V2Result> _rtnList = __info.GetAgentPointExp_V2(JsonConvert.DeserializeObject<GetAgentPointExp_V2Rt>(_t.wInputJson), ref _rtnErrCode, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }


        [Test()]
        public void GetRollComboTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRollCombo").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRollComboResult> _rtnList = __info.GetRollCombo(JsonConvert.DeserializeObject<GetRollComboRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }


        [Test()]
        public void GetUsrSMSTel_ByAgentCodeInTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetUsrSMSTel_ByAgentCodeIn").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetUsrSMSTel_ByAgentCodeInResult> _rtnList = __info.GetUsrSMSTel_ByAgentCodeIn(JsonConvert.DeserializeObject<GetUsrSMSRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }


        [Test()]
        public void GetTeamMemberList_MDDTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTeamMemberList_MDD").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTeamMemberList_MDDResult> _rtnList = __info.GetTeamMemberList_MDD(JsonConvert.DeserializeObject<GetTeamMemberList_MDDRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentFollowTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentFollow").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentFollowResult> _rtnList = __info.GetAgentFollow(JsonConvert.DeserializeObject<GetAgentCRMBarByKeyRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentType_tagsTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentType_tags").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentType_tagsResult> _rtnList = __info.GetAgentType_tags(JsonConvert.DeserializeObject<GetAgentCRMBarByKeyRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentPerformanceTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentPerformance").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentPerformanceResult> _rtnList = __info.GetAgentPerformance(JsonConvert.DeserializeObject<GetAgentCRMBarByKeyRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentPerformance_RollingTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentPerformance_Rolling").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentPerformance_RollingResult> _rtnList = __info.GetAgentPerformance_Rolling(JsonConvert.DeserializeObject<GetAgentCRMBarByKeyRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentCredit_SUNCRMTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCredit_SUNCRM").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentCreditResult> _rtnList = __info.GetAgentCredit_SUNCRM(JsonConvert.DeserializeObject<GetAgentCRMBarByKeyRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentCredit_tagsTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCredit_tags").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentCreditResult> _rtnList = __info.GetAgentCredit_SUNCRM(JsonConvert.DeserializeObject<GetAgentCRMBarByKeyRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentCheckInTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCheckIn").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentCheckInResult> _rtnList = __info.GetAgentCheckIn(JsonConvert.DeserializeObject<GetAgentCRMBarByKeyRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentCheckIn_tagsTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCheckIn_tags").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentCheckIn_tagsResult> _rtnList = __info.GetAgentCheckIn_tags(JsonConvert.DeserializeObject<GetAgentCRMBarByKeyRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentGamingProductsTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentGamingProducts").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentGamingProductsResult> _rtnList = __info.GetAgentGamingProducts(JsonConvert.DeserializeObject<GetAgentCRMBarByKeyRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentWinLossDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentWinLossDtl").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentWinLossDtlResult> _rtnList = __info.GetAgentWinLossDtl(JsonConvert.DeserializeObject<GetAgentCRMBarByKeyRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentExpensesTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentExpenses").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentExpensesResult> _rtnList = __info.GetAgentExpenses(JsonConvert.DeserializeObject<GetAgentCRMBarByKeyRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentLastActivityTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentLastActivity").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentLastActivityResult> _rtnList = __info.GetAgentLastActivity(JsonConvert.DeserializeObject<GetAgentCRMBarByKeyRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentCheckinActivitiesTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCheckinActivities").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentCheckinActivitiesResult> _rtnList = __info.GetAgentCheckinActivities(JsonConvert.DeserializeObject<GetAgentCRMBarByKeyRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentCheckinActivitiesDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentCheckinActivitiesDtl").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentCheckinActivitiesDtlResult> _rtnList = __info.GetAgentCheckinActivitiesDtl(JsonConvert.DeserializeObject<GetAgentCRMBarByKeyRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentFavoriteVIPHotelTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentFavoriteVIPHotel").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentFavoriteVIPHotelResult> _rtnList = __info.GetAgentFavoriteVIPHotel(JsonConvert.DeserializeObject<GetAgentCRMBarByKeyRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentTreeViewTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentTreeView").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentTreeViewResult> _rtnList = __info.GetAgentTreeView(JsonConvert.DeserializeObject<GetAgentCRMBarByKeyRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentScheduleTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentSchedule").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentScheduleResult> _rtnList = __info.GetAgentSchedule(JsonConvert.DeserializeObject<GetAgentCRMBarByKeyRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentMeetUpTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentMeetUp").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentMeetUpResult> _rtnList = __info.GetAgentMeetUp(JsonConvert.DeserializeObject<GetAgentCRMBarByKeyRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentMeetUpDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentMeetUpDtl").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentMeetUpDtlResult> _rtnList = __info.GetAgentMeetUpDtl(JsonConvert.DeserializeObject<GetAgentCRMBarByKeyRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentCommentTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentComment").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentCommentResult> _rtnList = __info.GetAgentComment(JsonConvert.DeserializeObject<GetAgentCRMBarByKeyRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail();
        }

        [Test()]
        public void GetAgentPreferenceAndInterestTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentPreferenceAndInterest").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentPreferenceAndInterestResult> _rtnList = __info.GetAgentPreferenceAndInterest(JsonConvert.DeserializeObject<GetAgentCRMBarByKeyRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail(); Assert.Fail();
        }

        [Test()]
        public void GetAgentShoppingRecordTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentShoppingRecord").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentShoppingRecordResult> _rtnList = __info.GetAgentShoppingRecord(JsonConvert.DeserializeObject<GetAgentCRMBarByKeyRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail(); Assert.Fail();
        }

        [Test()]
        public void SUNCRM_GetAgentActivityDateTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentActivityDate").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<SUNCRM_GetAgentActivityDateResult> _rtnList = __info.SUNCRM_GetAgentActivityDate(JsonConvert.DeserializeObject<SUNCRM_GetAgentActivityDateRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail(); Assert.Fail();
        }
        [Test()]
        public void GetAgentTripListByRollInTimeTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentTripListByRollInTime").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentTripListByRollInTimeResult> _rtnList = __info.GetAgentTripListByRollInTime(JsonConvert.DeserializeObject<GetAgentTripListByRollInTimeRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail(); Assert.Fail();
        }


        [Test()]
        public void GetMDAgentTripDtlList_Month_MDDTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMDAgentTripDtlList_Month_MDD").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMDAgentTripDtlList_Month_MDDResult> _rtnList = __info.GetMDAgentTripDtlList_Month_MDD(JsonConvert.DeserializeObject<GetMDAgentTripDtlList_Month_MDDRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail(); Assert.Fail();
        }


        [Test()]
        public void GetMDTeamContactTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMDTeamContact").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMDTeamContactResult> _rtnList = __info.GetMDTeamContact(JsonConvert.DeserializeObject<GetMDTeamContactRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)"); Assert.Fail(); Assert.Fail();
        }

    }
}