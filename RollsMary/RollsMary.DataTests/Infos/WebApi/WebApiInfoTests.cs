using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.UnitTest.Models;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;


namespace RollsMary.Data.Infos.WebApi.Tests {
    [TestFixture()]
    public class WebApiInfoTests {
        private List<TestCaseModel> __testCaseList = null;
        private WebApiInfo __info = null;

        [TestFixtureSetUp]
        public void Setup() {
            UnitTest.Data.Repository.InitRepository("ROLLSMARY");

            if (__testCaseList == null) {
                __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebApi");
            }

            if (__info == null)
                __info = new WebApiInfo();
        }


        [Test()]
        public void OP_GetAgent_ByKeyLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "OP_GetAgent_ByKeyLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<OP_GetAgent_ByKeyLstResult> _rtnList = __info.OP_GetAgent_ByKeyLst(JsonConvert.DeserializeObject<OP_GetAgent_ByKeyLstRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void OP_GetValue_GetEnquiryTranLogTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "OP_GetValue_GetEnquiryTranLog").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<OP_GetValue_GetEnquiryTranLogResult> _rtnList = __info.OP_GetValue_GetEnquiryTranLog(JsonConvert.DeserializeObject<OP_GetValue_ByTableCodeKeyListRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCustomer_ByRowIDTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustomer_ByRowID").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetCustomer_ByRowID_WebApiResult _rtnList = __info.GetCustomer_ByRowID(JsonConvert.DeserializeObject<RollsMary.Data.RequestModels.GetByRowIdRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void ProcessRetrySCMTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetCustomerTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void NewTelebetCustomerTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetUsrSMSTel_ByUser_WebApiTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetUsrSMSTel_ByUser_WebApi").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetUsrSMSTel_ByUser_WebApiResult> _rtnList = __info.GetUsrSMSTel_ByUser_WebApi(JsonConvert.DeserializeObject<GetUsrSMS_WebApiRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentBySmartCardTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentBySmartCard").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentBySmartCardResult> _rtnList = __info.GetAgentBySmartCard(JsonConvert.DeserializeObject<GetAgentBySmartCardRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetLookUpByTypeByActiveTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetLookUpByTypeByActive").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetLookUpByTypeByActiveResult> _rtnList = __info.GetLookUpByTypeByActive(JsonConvert.DeserializeObject<GetLookUpByTypeByActiveRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetLookUpTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetForeignGameSiteTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetForeignGameSite").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetForeignGameSiteResult> _rtnList = __info.GetForeignGameSite(JsonConvert.DeserializeObject<RollsMary.Data.RequestModels.GetByRowIdRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetForeignTranDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetForeignTranDtl").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetForeignTranDtlResult> _rtnList = __info.GetForeignTranDtl(JsonConvert.DeserializeObject<GetForeignTranDtlRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetForeignTranDtlInOutTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetForeignTranDtlInOut").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetForeignTranDtlInOutResult> _rtnList = __info.GetForeignTranDtlInOut(JsonConvert.DeserializeObject<GetForeignTranDtlInOutRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetForeignTranSettleByTourNoTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetForeignTranSettleByTourNo").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetForeignTranSettleByTourNoResult> _rtnList = __info.GetForeignTranSettleByTourNo(JsonConvert.DeserializeObject<GetForeignTranSettleByTourNoRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetForeignTourTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetCRMAgentPhotoTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCRMAgentPhoto").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCRMAgentPhotoResult> _rtnList = __info.GetCRMAgentPhoto(JsonConvert.DeserializeObject<GetEmptyRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCRMAgentPhotoByAgentCodeTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCRMAgentPhotoByAgentCode").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCRMAgentPhotoByAgentCodeResult> _rtnList = __info.GetCRMAgentPhotoByAgentCode(JsonConvert.DeserializeObject<GetCRMAgentPhotoByAgentCodeRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCRMMonthlyRollingWinLossTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCRMRollingTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCRMRollingPeriodTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCRMCommissionTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCRMExpensePeriodTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCRMSavingPeriodTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCRMMarkerHistoryTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCRMLikeAccountTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCRMOperateOrForeignPeriodTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetSettlePeriod_ByYearMth_WebApiTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCRMMarkerTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCRMMarketingAgentSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCRMMarketingAgentTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCRMAgentCreditTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentRemittanceTranPeriodTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCRMPlaceCntTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentAssistanceTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCRMPayMethodHistoryTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetFoodDrinkBalByDrinkGrpTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentSummary_ByAgentCodeTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetSettleItemSet_AgentTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRollingLatest3MonthsTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetExpenseOsCreditByCardTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentRemarkHis_ForCRMTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetExpTranByRowId_ForCRMTest() {
            Assert.Fail();
        }

        [Test()]
        public void CheckCompNoAndAgentCodeInTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCompShift_ByCompAndDateTimeTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetSettlePeriod_ByCompAndDateTimeTest() {
            Assert.Fail();
        }

        [Test()]
        public void CheckMonthEndExistTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetPeriodCodeInTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetSysTable_ByItemCodeTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetIsOperateNewDbFlowTest() {
            Assert.Fail();
        }

        [Test()]
        public void SetAgentAssistanceTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCompany_ByCompNoTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCRMAgentTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgent_ForCaliApiTest() {
            Assert.Fail();
        }

        [Test()]
        public void ForInsertUpdAgentTest() {
            Assert.Fail();
        }

        [Test()]
        public void SynRecToOthLineGrpTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUOAPP_AgentTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCustomerByAgentCodeInTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentByLineGrpTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCageByCompNoLstTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCompShiftV2Test() {
            Assert.Fail();
        }

        [Test()]
        public void GetVLineAgentListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetVLineAgentSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetVLineIouSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetVLineCageIOUDetailTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetVLineAgentIOUDetailTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetVLineRollingSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetVLineCageRollingDtlTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetVLineRollingTranDtlTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetVLineWinlossLstTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetVLineExpenseLstTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetVLineChipDepositSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetVLineChipDepositDetailTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetVLineSyncLogTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetVLineSyncLogUpdateTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetVLineMasterCodeLookupTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentByCodeNullableTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentByRowIDTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentSummary_AmountByCageByAgentCodeTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentCardByCardNoTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCompanyLineGrpTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetTelbCustLoginTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetMAgentByAgentCodeTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCustomerByTelbCustId_WebApiTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetTelBCustomerByAgentCodeInTest() {
            Assert.Fail();
        }

        [Test()]
        public void UpdateTelbCustCreditTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetChipTranByAgentCodeCageTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetIOUTranByAgentCodeCageTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRollTranDtlByAgentCodeCageTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetExpTranByAgentCodeCageTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetBFExpenseTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentCommDrinkDtlByAgentCodeTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCurrShiftYearMthTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetActiveAgentCardTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentByAgentCodeOnlyTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentByAgentCodeTest() {
            Assert.Fail();
        }

        [Test()]
        public void Telb_SetAgentPasswordTest() {
            Assert.Fail();
        }

        [Test()]
        public void SetAgentUpdateTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetTableTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCompany_ByCompNoTest1() {
            Assert.Fail();
        }

        [Test()]
        public void Add_ErrorLogTest() {
            Assert.Fail();
        }

        [Test()]
        public void Process_AgentCardTest() {
            Assert.Fail();
        }

        [Test()]
        public void Process_AgentCardOperateTest() {
            Assert.Fail();
        }

        [Test()]
        public void UpdateMAgentCardTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetEliteCustInfoTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUOAgentTranferToTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetEliUoEliteMemberSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetEliUoEliteRollingSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetEliUoEliteRollingCompanySummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetEliUoEliteRollingListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetEliUoEliteWinLossSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetEliUoEliteWinLossListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetEliUoEliteExpenseSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetEliUoEliteExpenseGroupSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetEliUoEliteExpenseListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetEliUoEliteSummary_AmountTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetEliUoEliteGiftListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetEliUoEliteCustomerIOUPerCompanyTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetEliUoCustomerIOUListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUsrByActionCodeTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUOAPP_UsrTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoIouSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoSpIouSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void GeUoCompanyIouSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoAgentPenaltyLstTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoIOURecordHisTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoAgentIouListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoBorrowerIouRecordTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoAgentSpIouListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoBorrowerSpIouRecordTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoChipTranByAgentCodeCageTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoChipTranByRowIDTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetEIOUTranByIouRefTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoCapitalTranByAgentCodeInByDateTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoCapitalTranByRowIDTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoAgentRollingByYearMthTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoRollingWinLossByYearMthTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCompanyTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoBonusPointSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoExpTranByAgentCodeInYearMthTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoCollectedBonusPointTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoCompanyByDrinkGrpTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoCompCommByAgentTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoCompeExpTranByAgentCodeInYearMthTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoAgentCommByCompTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoIouRollListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoSubAgentIncomeTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoSubAgentInfoTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentPhotoByAgentCodeInTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoAgentTreeTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoRollingByAgentTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoAgentCardBalTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoAgentCodeInTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUOAgentTranferToTest1() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoCusWinLossTest() {
            Assert.Fail();
        }

        [Test()]
        public void GeUoAgentSummary_AmountTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoAgentRollWinLossDetailTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUoSubAgentInfoDtlTest() {
            Assert.Fail();
        }

        [Test()]
        public void Process_AgentEatValueTest() {
            Assert.Fail();
        }

        [Test()]
        public void Process_GetYongValueTest() {
            Assert.Fail();
        }

        [Test()]
        public void Process_GetXiaoFeiByCardNoTest() {
            Assert.Fail();
        }

        [Test()]
        public void Process_UpdateCardNoTest() {
            Assert.Fail();
        }

        [Test()]
        public void Process_UpdateCardInfoTest() {
            Assert.Fail();
        }

        [Test()]
        public void Process_PrepaidContactUpdateTest() {
            Assert.Fail();
        }

        [Test()]
        public void Process_KeyCodeCheckTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentByCodeInTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetSettleTranByAgentCodeInYearMthTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCustomerLoginSeqNoTest() {
            Assert.Fail();
        }

        [Test()]
        public void SetExpTranTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetRolling3MthByLoctionGrpTest() {
            Assert.Fail();
        }

        [Test()]
        public void spaGetRowIDTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCurrRateTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentChipsByCageWithCompNoTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCapitalTran_WebApiTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCapitalTran_Base_ByRowIDTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgent_CompStoreCardTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentByAgentCode_ForApiTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetMUserTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetMUserByUsrIdTest() {
            Assert.Fail();
        }

        [Test()]
        public void WS_CRM_IsExpenseExistTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgent_ByKeyTest() {
            Assert.Fail();
        }

        [Test()]
        public void Process_TelebetMovementTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetTelebetExtNoTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCustomerTelebetLogTest() {
            Assert.Fail();
        }

        [Test()]
        public void CallTelebetExtNoTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetTelbCustSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetTelebCustListTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetTelebCustListByCustIDTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetTelebetFundTranTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetTelebetCustBalTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetTelbCustWinLossTranTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCustomerWalletInfo_WebApiTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetTelebetReserveRollingLstTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetTelebetReserveRollingLstByIdTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetTelebetCompTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetTelebetCompSet_WebApiTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetTelebetCustAvailCreditTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgent_WebApiTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetUsr_WebApiTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetTelbAgentCreditByAgentCodeInTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentBalTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCountryCodeTest() {
            Assert.Fail();
        }

        [Test()]
        public void CheckTelebetLogReserveRollingTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetReserveRollingDataTest() {
            Assert.Fail();
        }

        [Test()]
        public void Process_TelebetReservationTest() {
            Assert.Fail();
        }

        [Test()]
        public void Process_TelebetGameOpCustLoginTest() {
            Assert.Fail();
        }

        [Test()]
        public void Process_TelebetGameOpFundInOutTest() {
            Assert.Fail();
        }

        [Test()]
        public void Process_TelebetPointInOutTest() {
            Assert.Fail();
        }

        [Test()]
        public void Process_TelebetWinLossInOutTest() {
            Assert.Fail();
        }

        [Test()]
        public void Process_TelebetLiveWinLossInOutTest() {
            Assert.Fail();
        }

        [Test()]
        public void AddSMSRequestToApiLogTest() {
            Assert.Fail();
        }

        [Test()]
        public void SetGunnerType_TelebetTest() {
            Assert.Fail();
        }

        [Test()]
        public void ConvertTelNumberToSMSFormatTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentByCodeTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentCredit_ByFilterTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentSummaryCredit_UpLvlTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentSummaryCredit_UpLvl_DtlTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentSummaryCredit_UpLvl_AgentLevelTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCRM30ReportTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentFirstCheckInInfoTest() {
            Assert.Fail();
        }

        [Test()]
        public void WriteApiLogTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetMonthlyInterestWorkListTest() {
            Assert.Fail();
        }

        [Test()]
        public void SetProcessMonthlyInterestTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetAgentSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetAgentSummaryDetailTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetAgentCardBalTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetAgentSavingDetailTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetAgentExpenseDetailTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetAgentPointDtlByMthTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetAgentBFSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetAgentPointTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetFreezeDepositDtlTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetShareRollingRankTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetAgentRollingRankTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetAgentActiveRankTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetAgentWinLossRankTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetAgentMarkerRankTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetAgentInHouseSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetAgentInHouseSummaryRemarkTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetAgentInHouseSummaryByCageTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetAgentMarkerSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetAgentMarkerDetailByTypeTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetAgentInterestCalcTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetPenaltySummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetFreezeMarkerDtlTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetFreezePenaltySummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetCurrencyRateTest() {
            Assert.Fail();
        }

        [Test()]
        public void GenTokenTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCompLstTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetSMSSettingTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_SetSMSSettingTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetAgentSMSTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetAgentSMSByPhoneNoTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetAgentSMSByPhoneNoBySequenceTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetSubAgentInfoTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetSubAgentInfoByTypeTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetAgentByCodeInTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetSubAgentInfoSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetAgentInfoTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetAgentLevelInfoTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetAgentPhotoByAgentCodeInWithTypeTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetSubAgentCreditTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetSubAgentRollingByMonthsTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetSubAgentPenaltyTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetIOURecordHisTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetSubAgentMarkerTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetSubAgentRollingTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetIOUSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetSpecialIOUSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetAgentSPIouListTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetBorrowerSpecialIOURecordTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetCompCommDrinkDtlByAgentTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetAgentCommByCompTest() {
            Assert.Fail();
        }

        [Test()]
        public void UO_GetCodeDictTest() {
            Assert.Fail();
        }

        [Test()]
        public void CRM_GetAgentSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void CRM_GetAgentInfoTest() {
            Assert.Fail();
        }

        [Test()]
        public void CRM_GetAgentInfo_AuthTest() {
            Assert.Fail();
        }

        [Test()]
        public void CRM_GetUsrSMSTelTest() {
            Assert.Fail();
        }

        [Test()]
        public void CRM_GetAgentRemarkHisTest() {
            Assert.Fail();
        }

        [Test()]
        public void CRM_GetExpDrinkTest() {
            Assert.Fail();
        }

        [Test()]
        public void CRM_SetExpTranTest() {
            Assert.Fail();
        }

        [Test()]
        public void CRM_GetAgentBalRollingMthTest() {
            Assert.Fail();
        }

        [Test()]
        public void ReSyncTranTest() {
            Assert.Fail();
        }

        [Test()]
        public void ProcessLoginTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetSuncityGrpEmployeeIDTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetSysTableTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetLookUpTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetFloorPlanTest() {
            Assert.Fail();
        }

        [Test()]
        public void SetCustWinLossTest() {
            Assert.Fail();
        }

        [Test()]
        public void SetFloorPlanSeatTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetDocumentByCategoryTypeTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetValue_EOperateSettleProcessTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_SetExt_EOperateSettleProcessTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetValue_OperateTranInOrUpTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetValue_OperateTranDtlTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_CheckForUpdateCustomerTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetSysTableByTypeTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetValue_OperateCompDtlTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetSMSLvl1TemplateTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetSMSLvl2TemplateTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetSMSLvl3TemplateTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetAgent_ByKeyTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetAgentLevelLst_ByAgentCodeInTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetValue_SMSOperateShareTelTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetCompEnquiryTelTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetUsrSMSTelTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetUsrSMSGroupBySMSTypeTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetUsrSMSTel_ForManageTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetValue_SMSOperateCustStatusTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetSysTable_ByItemCodeTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetValue_SetProcessSMSTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetValue_GetOpUsr_ByKeyListTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetValue_GetOperateSMSTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetValue_GetSMSTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetValue_GenOperateDailySMSTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetValue_GetOperateGameSiteLstTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetRollTranDtlByOperateTranDtlRIDTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_CheckOperateSettleCutOffTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetValue_SetSMSDtlTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetValue_CurrRateTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_SetChangeAppsPasswordTest() {
            Assert.Fail();
        }

        [Test()]
        public void Op_GetValue_GetOperateTranDtl_PLACETest() {
            Assert.Fail();
        }

        [Test()]
        public void GetCheckActionAuthorityTest() {
            Assert.Fail();
        }

        [Test()]
        public void LIMO_SetExpTranTest() {
            Assert.Fail();
        }

        [Test()]
        public void LIMO_GetAgentInfoTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetAllShiftUserTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetShiftUser_OperateFollowTest() {
            Assert.Fail();
        }

        [Test()]
        public void LIMO_GetCustomerProfileTest() {
            Assert.Fail();
        }

        [Test()]
        public void LIMO_GetCustomerProfileByAgentCodeInResultTest() {
            Assert.Fail();
        }

        [Test()]
        public void LIMO_GetCustomerProfile_TelTest() {
            Assert.Fail();
        }

        [Test()]
        public void LIMO_GetCustomerDailyRollingTest() {
            Assert.Fail();
        }

        [Test()]
        public void LIMO_GetPointCommInfoTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentSummaryDetailTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentCardBalTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentSavingDetailTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentExpenseDetailTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentPointDtlByMthTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentBFSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentPointTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetFreezeDepositDtlTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentCommissionTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentSummaryInHKDTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentMarkerInHKDTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentNetPointInHKDTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetShareRollingRankTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentRollingRankTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentActiveRankTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentWinLossRankTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentMarkerRankTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentInHouseSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentInHouseSummaryRemarkTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentInHouseSummaryByCageTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentMarkerSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentMarkerDetailByTypeTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentInterestCalcTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetPenaltySummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetFreezeMarkerDtlTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetFreezePenaltySummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetCurrencyRateTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentSMSByPhoneNoBySequenceTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetSMSSettingTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_SetSMSSettingTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentSMSTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentSMSByPhoneNoTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetSubAgentRollingByMonthsTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetSubAgentLevelInfoTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetSubAgentInfoTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetSubAgentInfoByTypeTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentByCodeInTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetSubAgentInfoSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentInfoTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentLevelInfoTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentPhotoByAgentCodeInWithTypeTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetSubAgentCreditTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetSubAgentPenaltyTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetIOURecordHisTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetSubAgentMarkerTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetSubAgentRollingTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetIOUSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetSpecialIOUSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentSPIouListTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetBorrowerSpecialIOURecordTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetCompCommDrinkDtlByAgentTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentCommByCompTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetCodeDictTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetRptMDWinLossInfoTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentCreditTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentMDWinLossMthDtlTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetRptAgentDataTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentSummary_ForAgentDataRptTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetCreditTran_ForAgentDataRptTest() {
            Assert.Fail();
        }

        [Test()]
        public void SUN_GetAgentYearMonthTest() {
            Assert.Fail();
        }

        [Test()]
        public void TG_GetAgentBalTest() {
            Assert.Fail();
        }

        [Test()]
        public void TG_GetRequestIDRemainTimeTest() {
            Assert.Fail();
        }

        [Test()]
        public void EMI_GetAvailableBalByCardNoTest() {
            Assert.Fail();
        }

        [Test()]
        public void EMI_SetUsrChipTranWithdrawTest() {
            Assert.Fail();
        }

        [Test()]
        public void EMI_SetUsrChipRollBackTest() {
            Assert.Fail();
        }

        [Test()]
        public void CRMDB_GetAgentInfoTest() {
            Assert.Fail();
        }

        [Test()]
        public void CRMDB_GetAgentRelatedAccountTest() {
            Assert.Fail();
        }

        [Test()]
        public void CRMDB_GetAgentTreeViewTest() {
            Assert.Fail();
        }

        [Test()]
        public void CRMDB_GetAgentHSCheckInTest() {
            Assert.Fail();
        }

        [Test()]
        public void CRMDB_GetAgentHSRollingTest() {
            Assert.Fail();
        }

        [Test()]
        public void CRMDB_GetAgentHSExpenseTest() {
            Assert.Fail();
        }

        [Test()]
        public void CRMDB_GetAgentHSWinLossTest() {
            Assert.Fail();
        }

        [Test()]
        public void CRMDB_GetAgentHSCreditTest() {
            Assert.Fail();
        }

        [Test()]
        public void CRMDB_GetAgentInHouseSummaryTest() {
            Assert.Fail();
        }

        [Test()]
        public void CRMDB_GetAgentLastTranTest() {
            Assert.Fail();
        }

        [Test()]
        public void CRMDB_GetAgentCheckInByCageTest() {
            Assert.Fail();
        }

        [Test()]
        public void CRMDB_GetAgentFollowTest() {
            Assert.Fail();
        }

        [Test()]
        public void SetProcessCustExternalRollTest() {
            Assert.Fail();
        }

        [Test()]
        public void SetAgentCardApplicationTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentCard_ByCardCodeInTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentCardApplication_ByRowIDTest() {
            Assert.Fail();
        }

        [Test()]
        public void SetAgentCard_BNUTest() {
            Assert.Fail();
        }

        [Test()]
        public void GetAgentCardApplication_ByCardCodeInTest() {
            Assert.Fail();
        }

        [Test()]
        public void BNU_SetExpTranTest() {
            Assert.Fail();
        }

        [Test()]
        public void SetPushData_APICallTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_SetDocumentTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_SetExt_EOperateTranInsertUpdateTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetValue_GetOperateLocationGrpLstTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetValue_GetOperateLocationGrpDtlTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_SetOperateLocationGrpTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetOperateGameSiteLstTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetValue_GetOperateTranStaffTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_CheckCompanyCompNoTest() {
            Assert.Fail();
        }

        [Test()]
        public void CISCO_GetLookUpLangTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_CheckBeforeSetCustomerTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_SetCustomerTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_GetValue_SetCustomerTest() {
            Assert.Fail();
        }

        [Test()]
        public void LIMO_SetExpTranUpdateTest() {
            Assert.Fail();
        }

        [Test()]
        public void OP_SetExt_EOPTranDtlSectionTest() {
            Assert.Fail();
        }
    }
}