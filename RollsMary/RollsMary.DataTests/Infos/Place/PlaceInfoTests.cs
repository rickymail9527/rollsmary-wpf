using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Data.DataContext.Place_CRMContext;
using RollsMary.Data.DataContext.PlaceContext;
using RollsMary.Data.RequestModels.Place;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
namespace RollsMary.Data.Infos.Place.Tests {
    [TestFixture()]
    public class PlaceInfoTests {
        private List<TestCaseModel> __testCaseList = null;
        private PlaceInfo __info = null;

        [TestFixtureSetUp]
        public void Setup() {
            UnitTest.Data.Repository.InitRepository("ROLLSMARY");

            if (__testCaseList == null) {
                __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "Place");
            }

            if (__info == null)
                __info = new PlaceInfo();
        }
        [Test()]
        public void GetCustWinLossTranByCompTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustWinLossTranByComp").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustWinLossTranByCompResult> _rtnList = __info.GetCustWinLossTranByComp(JsonConvert.DeserializeObject<GetCustWinLossTranByCompRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRollTranInForPlaceByCageTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRollTranInForPlaceByCage").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRollTranInForPlaceByCageResult> _rtnList = __info.GetRollTranInForPlaceByCage(JsonConvert.DeserializeObject<GetRollTranInForPlaceByCageRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRollTranDtlByTranTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRollTranDtlByTran").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRollTranDtlByTranResult> _rtnList = __info.GetRollTranDtlByTran(JsonConvert.DeserializeObject<GetRollTranDtlByTranRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetIOUTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetIOU").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetIOU_PLACEResult> _rtnList = __info.GetIOU(JsonConvert.DeserializeObject<GetIOURt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCustomerTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustomer").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustomer_PLACEResult> _rtnList = __info.GetCustomer(JsonConvert.DeserializeObject<GetCustomerRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCompTableTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCompTable").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCompTableResult> _rtnList = __info.GetCompTable(JsonConvert.DeserializeObject<GetCompTableRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetTableSummaryTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTableSummary").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTableSummaryResult> _rtnList = __info.GetTableSummary(JsonConvert.DeserializeObject<RollsMary.Data.RequestModels.OnlyBaseRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetTableTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTable").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTableResult> _rtnList = __info.GetTable(JsonConvert.DeserializeObject<GetTableRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetTableDtl_ByTableCodeInTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTableDtl_ByTableCodeIn").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTableDtl_ByTableCodeInResult> _rtnList = __info.GetTableDtl_ByTableCodeIn(JsonConvert.DeserializeObject<GetTableDtl_ByTableCodeInRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetTableDtl_ByRowIdTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTableDtl_ByRowId").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetTableDtl_ByRowIdResult _rtnList = __info.GetTableDtl_ByRowId(JsonConvert.DeserializeObject<RollsMary.Data.RequestModels.GetByRowIdRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetRemarkTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetFloorPlanTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetFloorPlan").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetFloorPlanResult> _rtnList = __info.GetFloorPlan(JsonConvert.DeserializeObject<GetFloorPlanRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void SetFloorPlanTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetFloorPlanSeatTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetTableTranTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetCustWinLossTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustWinLoss").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustWinLoss_PLACEResult> _rtnList = __info.GetCustWinLoss(JsonConvert.DeserializeObject<GetCustWinLossRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetPlaceShiftTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPlaceShift").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPlaceShiftResult> _rtnList = __info.GetPlaceShift(JsonConvert.DeserializeObject<GetPlaceShiftRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        //[Test()]
        //public void SetCustWinLossTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetPlaceShiftTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetRemarkTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRemark").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRemark_PLACEResult> _rtnList = __info.GetRemark(JsonConvert.DeserializeObject<GetRemarkRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        //[Test()]
        //public void SetPlaceQuitRollTranTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetRollTranSMSStatusTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetCustomerByAgentCodeInTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustomerByAgentCodeIn").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustomerByAgentCodeInResult> _rtnList = __info.GetCustomerByAgentCodeIn(JsonConvert.DeserializeObject<GetCustomerByAgentCodeInRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetCustWinLossRemarkTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustWinLossRemark").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustWinLossRemarkResult> _rtnList = __info.GetCustWinLossRemark(JsonConvert.DeserializeObject<GetCustWinLossRemarkRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetTableStatusTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTableStatus").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTableStatusResult> _rtnList = __info.GetTableStatus(JsonConvert.DeserializeObject<GetTableStatusRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetBPlayTranDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBPlayTranDtl").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBPlayTranDtl_PLACEResult> _rtnList = __info.GetBPlayTranDtl(JsonConvert.DeserializeObject<GetBPlayTranDtlRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetBPlayTranAgentTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetBPlayTranAgent").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetBPlayTranAgent_PLACEResult> _rtnList = __info.GetBPlayTranAgent(JsonConvert.DeserializeObject<GetBPlayTranAgentRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        //[Test()]
        //public void SetSMSTableRollTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetTable_ByRowIdTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTable_ByRowId").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTable_ByRowIdResult> _rtnList = __info.GetTable_ByRowId(JsonConvert.DeserializeObject<RequestModels.GetByRowIdRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        //[Test()]
        //public void SetTableTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetSysTable_ByItemCode_PlaceTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSysTable_ByItemCode_Place").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSysTable_ByItemCode_PlaceResult> _rtnList = __info.GetSysTable_ByItemCode_Place(_t.wInputJson, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetTableSummary_ByCompNoTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTableSummary_ByCompNo").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTableSummary_ByCompNoResult> _rtnList = __info.GetTableSummary_ByCompNo(JsonConvert.DeserializeObject<RequestModels.GetByRowIdRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetMCustomerTelbLogBySessionIDTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMCustomerTelbLogBySessionID").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMCustomerTelbLogBySessionIDResult> _rtnList = __info.GetMCustomerTelbLogBySessionID(JsonConvert.DeserializeObject<GetMCustomerTelbLogBySessionIDRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetIOUByRollTranNo_PLACETest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetIOUByRollTranNo_PLACE").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetIOUByRollTranNo_PLACEResult> _rtnList = __info.GetIOUByRollTranNo_PLACE(JsonConvert.DeserializeObject<GetIOUByRollTranNo_PLACERt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetCustTotalWinLossByRollTranNo_PLACETest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustTotalWinLossByRollTranNo_PLACE").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustTotalWinLossByRollTranNo_PLACEResult> _rtnList = __info.GetCustTotalWinLossByRollTranNo_PLACE(JsonConvert.DeserializeObject<GetCustTotalWinLossByRollTranNo_PLACERt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void CheckPlaceShiftTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "CheckPlaceShift").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                bool _rtnList = __info.CheckPlaceShift(JsonConvert.DeserializeObject<CheckPlaceShiftRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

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
            Assert.Fail();
        }

        //[Test()]
        //public void SetProcessOperatingApprovalTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetCustWinLossTranByCustomerTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustWinLossTranByCustomer").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustWinLossTranByCustomerResult> _rtnList = __info.GetCustWinLossTranByCustomer(JsonConvert.DeserializeObject<GetCustWinLossTranByCustomerRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetCustomerCountTelebetTranTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustomerCountTelebetTran").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustomerCountTelebetTranResult> _rtnList = __info.GetCustomerCountTelebetTran(JsonConvert.DeserializeObject<GetCustomerCountTelebetTranRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetPlaceNotifyTranLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPlaceNotifyTranLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPlaceNotifyTranLstResult> _rtnList = __info.GetPlaceNotifyTranLst(JsonConvert.DeserializeObject<GetPlaceNotifyTranLstRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetPlaceNotifyTranMDLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPlaceNotifyTranMDLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPlaceNotifyTranMDLstResult> _rtnList = __info.GetPlaceNotifyTranMDLst(JsonConvert.DeserializeObject<GetPlaceNotifyTranLstRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetRemark_InReading_PLACETest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRemark_InReading_PLACE").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRemark_InReading_PLACEResult> _rtnList = __info.GetRemark_InReading_PLACE(JsonConvert.DeserializeObject<GetRemark_InReading_PLACERt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        //[Test()]
        //public void SetPlaceNotifyTranTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetCustWinLossStaffTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustWinLossStaff").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustWinLossStaffResult> _rtnList = __info.GetCustWinLossStaff(JsonConvert.DeserializeObject<GetCustWinLossStaffRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        //[Test()]
        //public void SetCustWinLossStaffTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetShiftUser_PlaceFollowTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetShiftUser_PlaceFollow").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetShiftUser_PlaceFollowResult> _rtnList = __info.GetShiftUser_PlaceFollow(JsonConvert.DeserializeObject<GetShiftUser_PlaceFollowRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetAllShiftUser_PlaceTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAllShiftUser_Place").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAllShiftUser_PlaceResult> _rtnList = __info.GetAllShiftUser_Place(JsonConvert.DeserializeObject<GetAllShiftUser_PlaceRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void SC_GETCustInfoTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SC_GETCustInfo").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<SC_GetCustInfoResult> _rtnList = __info.SC_GETCustInfo(JsonConvert.DeserializeObject<GetCustInfo_PlaceRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetCompWinLossTranTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCompWinLossTran").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCompWinLossTranResult> _rtnList = __info.GetCompWinLossTran(JsonConvert.DeserializeObject<GetCompWinLossTranRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetCompWinLossTranDtl_ByCompWLTranRIDTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCompWinLossTranDtl_ByCompWLTranRID").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCompWinLossTranDtl_ByCompWLTranRIDResult> _rtnList = __info.GetCompWinLossTranDtl_ByCompWLTranRID(JsonConvert.DeserializeObject<GetCompWinLossTranDtl_ByCompWLTranRIDRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        //[Test()]
        //public void SetCompWinLossTranDtlTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetTable_MaroonTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTable_Maroon").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTable_MaroonResult> _rtnList = __info.GetTable_Maroon(JsonConvert.DeserializeObject<GetTable_MaroonRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetLastPlaceShiftTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetLastPlaceShift").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetLastPlaceShiftResult> _rtnList = __info.GetLastPlaceShift(JsonConvert.DeserializeObject<GetLastPlaceShiftRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void CheckCustWinLossSeatTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "CheckCustWinLossSeat").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                bool _rtnList = __info.CheckCustWinLossSeat(JsonConvert.DeserializeObject<CheckCustWinLossSeatRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        //[Test()]
        //public void GetOperateTranDtl_PLACE_CntTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTranDtl_PLACE_Cnt").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        int _rtnList = __info.GetOperateTranDtl_PLACE_Cnt(JsonConvert.DeserializeObject<GetOperateTranDtl_PLACE_CntRt>(_t.wInputJson), ref _rtnMsg);

        //        if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //    Assert.Fail();
        //}

        [Test()]
        public void GetCustWinLossReadingTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustWinLossReading").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustWinLossReadingResult> _rtnList = __info.GetCustWinLossReading(JsonConvert.DeserializeObject<GetCustWinLossReadingRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetCustWinLossReadingInfoTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustWinLossReadingInfo").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetCustWinLossReadingInfoResult _rtnList = __info.GetCustWinLossReadingInfo(JsonConvert.DeserializeObject<GetCustWinLossReadingInfoRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        //[Test()]
        //public void GetAgentRelation_ByAgentCodeInTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentRelation_ByAgentCodeIn").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetAgentRelation_ByAgentCodeInResult> _rtnList = __info.GetAgentRelation_ByAgentCodeIn(JsonConvert.DeserializeObject<GetAgentRelation_ByAgentCodeInRt>(_t.wInputJson), ref _rtnMsg);

        //        if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetCustWinLossReadingTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetCustWinLossRemarkByRollTranNoTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustWinLossRemarkByRollTranNo").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustWinLossRemarkByRollTranNoResult> _rtnList = __info.GetCustWinLossRemarkByRollTranNo(JsonConvert.DeserializeObject<GetCustWinLossRemarkByRollTranNoRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        //[Test()]
        //public void CallBookCoinsFundOutTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetProcessCustExternalRollTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetCustExternalRollSettleTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void UpdateAgentTypeRatioTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetSysTableTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void OPDB_GetValue_SetPlaceQuitRollTranTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetCustWinLossRelatedTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustWinLossRelated").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustWinLoss_RelatedResult> _rtnList = __info.GetCustWinLossRelated(Convert.ToInt64(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetSMSCustWinLossRemarkTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSMSCustWinLossRemark").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSMSCustWinLossRemarkResult> _rtnList = __info.GetSMSCustWinLossRemark(Convert.ToInt64(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        //[Test()]
        //public void SetCustWinLossTranForTableTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetCustWinLossTableStaffTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetCustWinLossTableStaff_ShifCutTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetCustWinLossTableStaff_ShifCutTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustWinLossTableStaff_ShifCut").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? _rtnErrorCode = 0;
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustWinLossTableStaff_ShifCutResult> _rtnList = __info.GetCustWinLossTableStaff_ShifCut(JsonConvert.DeserializeObject<GetCustWinLossTableStaff_ShifCutRt>(_t.wInputJson), ref _rtnErrorCode, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        //[Test()]
        //public void SetQuickTranRequestTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetQuickTranRequestByStaffTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetQuickTranRequestByStaff").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                GetQuickTranRequestByStaffRt _rt = JsonConvert.DeserializeObject<GetQuickTranRequestByStaffRt>(_t.wInputJson);
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetQuickTranRequestByStaffResult> _rtnList = __info.GetQuickTranRequestByStaff(_rt.pFollowBy, _rt.pCompNo, _rt.pDeviceUID, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetQuickTranRequestByRowIDTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetQuickTranRequestByRowID").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetQuickTranRequestByRowIDResult> _rtnList = __info.GetQuickTranRequestByRowID(Convert.ToInt64(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        //[Test()]
        //public void SUNCRM_GetAgentTest() {

        //}

        //[Test()]
        //public void GetAgentBySPNameAndParamTest() {

        //}

        [Test()]
        public void SUNCRM_GetAgentInRightBarTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SUNCRM_GetAgentInRightBar").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                SUNCRM_GetAgentResult _rtnList = __info.SUNCRM_GetAgentInRightBar(_t.wInputJson, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetCompWinLossTranRatioTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCompWinLossTranRatio").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCompWinLossTranRatioResult> _rtnList = __info.GetCompWinLossTranRatio(JsonConvert.DeserializeObject<GetCompWinLossTranRatioRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        //[Test()]
        //public void SetCompWinLossTranRatioTest() {
        //    Assert.Fail();
        //}

        [Test()]
        public void GetMDContactNotesLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMDContactNotesLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMDContactNotesLstResult> _rtnList = __info.GetMDContactNotesLst(JsonConvert.DeserializeObject<GetMDContactNotesLstRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetMDContactNotesDtlLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMDContactNotesDtlLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMDContactNotesDtlLstResult> _rtnList = __info.GetMDContactNotesDtlLst(JsonConvert.DeserializeObject<GetMDContactNotesDtlLstRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        //[Test()]
        //public void SetMDContactNotesTest() {
        //    Assert.Fail();
        //}

        //[Test()]
        //public void SetQuickTranRequestWithLoginUsrTest() {
        //    Assert.Fail();
        //}

        //20180411
        [Test()]
        public void GetCustomerMemberClub_CompanyTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustomerMemberClub_Company").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustomerMemberClub_CompanyResult> _rtnList = __info.GetCustomerMemberClub_Company(JsonConvert.DeserializeObject<GetCustomerMemberClub_CompanyRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetCustWinLossTableStaffLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustWinLossTableStaffLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustWinLossTableStaffLstResult> _rtnList = __info.GetCustWinLossTableStaffLst(JsonConvert.DeserializeObject<GetCustWinLossTableStaffLstRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetRollTranInForPlaceByCageV2Test() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRollTranInForPlaceByCageV2").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRollTranInForPlaceByCageV2Result> _rtnList = __info.GetRollTranInForPlaceByCageV2(JsonConvert.DeserializeObject<GetRollTranInForPlaceByCageV2Rt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetCustWinLossTranByCompV2Test() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustWinLossTranByCompV2").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustWinLossTranByCompV2Result> _rtnList = __info.GetCustWinLossTranByCompV2(JsonConvert.DeserializeObject<GetCustWinLossTranByCompV2Rt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetAgentTripDtlByTranTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentTripDtlByTran").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentTripDtlByTranResult> _rtnList = __info.GetAgentTripDtlByTran(JsonConvert.DeserializeObject<GetAgentTripDtlByTranRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetRollTranPlaceAgentPhotoTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRollTranPlaceAgentPhoto").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRollTranPlaceAgentPhotoResult> _rtnList = __info.GetRollTranPlaceAgentPhoto(JsonConvert.DeserializeObject<GetRollTranInForPlaceByCageV2Rt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetRollTranDtlByTranV2Test() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRollTranDtlByTranV2").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRollTranDtlByTranV2Result> _rtnList = __info.GetRollTranDtlByTranV2(JsonConvert.DeserializeObject<GetRollTranDtlByTranV2Rt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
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

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }


        [Test()]
        public void GetMDContactNotesByRollTranNoTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMDContactNotesByRollTranNo").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMDContactNotesByRollTranNoResult> _rtnList = __info.GetMDContactNotesByRollTranNo(JsonConvert.DeserializeObject<GetMDContactNotesByRollTranNoRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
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

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetCustWinLossTranLogTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustWinLossTranLog").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustWinLossTranLogResult> _rtnList = __info.GetCustWinLossTranLog(JsonConvert.DeserializeObject<GetCustWinLossTranLogRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetAgentTypeRatioTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentTypeRatio").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentTypeRatioResult> _rtnList = __info.GetAgentTypeRatio(JsonConvert.DeserializeObject<GetAgentTypeRatioRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetAgent_ByKeyTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgent_ByKey").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                GetAgent_ByKeyResult _rtnList = __info.GetAgent_ByKey(JsonConvert.DeserializeObject<GetAgentByKeyRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetCustWinLossDtl_DraftTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustWinLossDtl_Draft").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustWinLossDtl_DraftResult> _rtnList = __info.GetCustWinLossDtl_Draft(JsonConvert.DeserializeObject<GetCustWinLossDtl_DraftRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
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

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }


        [Test()]
        public void GetCustWinLossTran_MDAgentTypeTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustWinLossTran_MDAgentType").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                GetCustWinLossTran_MDAgentTypeResult _rtnList = __info.GetCustWinLossTran_MDAgentType(JsonConvert.DeserializeObject<RollsMary.Data.RequestModels.GetByRowIdRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetAgentAuthByCodeInTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentAuthByCodeIn").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentAuthByCodeInResult> _rtnList = __info.GetAgentAuthByCodeIn(JsonConvert.DeserializeObject<GetAgentAuthByCodeInRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }



        [Test()]
        public void GetDocumentByGuidTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDocumentByGuid").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetDocumentByGuidResult> _rtnList = __info.GetDocumentByGuid(JsonConvert.DeserializeObject<GetDocumentByGuidRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }


        [Test()]
        public void GetAgentFollowMD_ByAgentCodeInTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentFollowMD_ByAgentCodeIn").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentFollowMD_ByAgentCodeInResult> _rtnList = __info.GetAgentFollowMD_ByAgentCodeIn(JsonConvert.DeserializeObject<GetAgentFollowMD_ByAgentCodeInRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }


        [Test()]
        public void GetCustWinLossIPadTableAmtTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustWinLossIPadTableAmt").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? pErrCode = 0;

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustWinLossIPadTableAmtResult> _rtnList = __info.GetCustWinLossIPadTableAmt(JsonConvert.DeserializeObject<GetCustWinLossIPadTableAmtRt>(_t.wInputJson), ref pErrCode, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetMDContactNotesAgentTypeRatioTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetMDContactNotesAgentTypeRatio").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetMDContactNotesAgentTypeRatioResult> _rtnList = __info.GetMDContactNotesAgentTypeRatio(JsonConvert.DeserializeObject<GetMDContactNotesAgentTypeRatioRt>(_t.wInputJson));

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }


        [Test()]
        public void GetOpenTranRequestTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOpenTranRequest").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOpenTranRequestResult> _rtnList = __info.GetOpenTranRequest(JsonConvert.DeserializeObject<GetOpenTranRequestRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }


        [Test()]
        public void GetOpenTranRequestDtlLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOpenTranRequestDtlLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOpenTranRequestDtlLstResult> _rtnList = __info.GetOpenTranRequestDtlLst(JsonConvert.DeserializeObject<GetOpenTranRequestDtlLstRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetOpenTranRequestLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOpenTranRequestLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetOpenTranRequestLstResult> _rtnList = __info.GetOpenTranRequestLst(JsonConvert.DeserializeObject<GetOpenTranRequestLstRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetOperateTranDtl_PLACE_CntTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetOperateTranDtl_PLACE_Cnt").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                int _rtnList = __info.GetOperateTranDtl_PLACE_Cnt(JsonConvert.DeserializeObject<GetOperateTranDtl_PLACE_CntRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetRoleFunctionListTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoleFunctionList").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRoleFunctionList_ByTypeResult> _rtnList = __info.GetRoleFunctionList(JsonConvert.DeserializeObject<GetRoleFunctionList_ByTypeRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetSMSCustWinLossTripTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSMSCustWinLossTrip").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                long? pTripRid = 0;
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSMSCustWinLossTripResult> _rtnList = __info.GetSMSCustWinLossTrip(JsonConvert.DeserializeObject<GetSMSCustWinLossTripRt>(_t.wInputJson), ref pTripRid, ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }

        [Test()]
        public void GetVersionTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVersion").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";

                Stopwatch _sw = Stopwatch.StartNew();
                List<GetVersionResult> _rtnList = __info.GetVersion(JsonConvert.DeserializeObject<GetVersionRt>(_t.wInputJson), ref _rtnMsg);

                if ((_rtnMsg != "" && _rtnMsg.ToUpper() != "OK") || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            Assert.Fail();
        }


    }
}