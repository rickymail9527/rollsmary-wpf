using CRM.Data.DataContext.InventoryDataContext;
using CRM.Data.RequestModels.Inventory;
using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Transactions;

namespace CRM.Data.Infos.Inventory.Tests {
    [TestFixture()]
    public class InventoryInfoTests {
        private List<TestCaseModel> __testCaseList = null;
        private InventoryInfo __info = null;
        // Store test result and save to DB after all tests finished
        private List<TestResultDtlModel> __testresultlist = null;
        // Store test start time
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;

        [OneTimeSetUp]
        public void Setup() {
            RollsMary.UnitTest.Data.Repository.InitRepository("CRM");
            if (__testCaseList == null)
                __testCaseList = RollsMary.UnitTest.Data.Repository.GetUnitTestQueryList("", "Inventory", "CRM");

            if (__info == null)
                __info = new InventoryInfo();

            if (__testresultlist == null)
                __testresultlist = new List<TestResultDtlModel>();
            if (__sGUIDForTestBatchNo == null)
                __sGUIDForTestBatchNo = Guid.NewGuid().ToString();
            __dtTestStartTime = DateTime.Now;
        }

        [Test()]
        public void GetItemLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetItemLst").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetItemLstResult> _rtnList = __info.GetItemLst(JsonConvert.DeserializeObject<GetItemLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetItemLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetItemLst] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void GetItemSerialLstTest() {

        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetItemSerialLst").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetItemSerialLstResult> _rtnList = __info.GetItemSerialLst(JsonConvert.DeserializeObject<GetItemSerialLstRt>(_t.wInputJson), ref _rtnMsg);

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemSerialLstResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemSerialLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        [Test()]
        public void GetItemTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetItem").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetItemResult> _rtnList = __info.GetItem(JsonConvert.DeserializeObject<GetItemRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetItem] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetItem] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItem", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetItemSerialTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetItemSerial").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetItemSerialResult> _rtnList = __info.GetItemSerial(JsonConvert.DeserializeObject<GetItemSerialRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetItemSerial] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetItemSerial] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemSerialResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemSerial", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetItemTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetItem").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                List<SetItemResult> _rtnList;
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope()) {
                    _rtnList = __info.SetItem(JsonConvert.DeserializeObject<SetItemRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }
            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetItemSerialTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetItemSerial").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                List<SetItemSerialResult> _rtnList;
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope()) {
                    _rtnList = __info.SetItemSerial(JsonConvert.DeserializeObject<SetItemSerialRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }
            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetItemSerialLstByItemTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetItemSerialLstByItem").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetItemSerialLstByItemResult> _rtnList = __info.GetItemSerialLstByItem(JsonConvert.DeserializeObject<GetItemSerialLstByItemRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetItemSerialLstByItem] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetItemSerialLstByItem] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemSerialLstByItemResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemSerialLstByItem", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
             
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetItemByKeyTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetItemByKey").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetItemByKeyResult> _rtnList = __info.GetItemByKey(JsonConvert.DeserializeObject<GetItemByKeyRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetItemByKey] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetItemByKey] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemByKeyResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemByKey", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetItemCategoryLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetItemCategoryLst").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetItemCategoryLstResult> _rtnList = __info.GetItemCategoryLst(JsonConvert.DeserializeObject<GetItemCategoryLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetItemCategoryLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetItemCategoryLst] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemCategoryLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemCategoryLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetItemCategoryTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetItemCategory").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetItemCategoryResult> _rtnList = __info.GetItemCategory(JsonConvert.DeserializeObject<GetItemCategoryRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetItemCategory] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetItemCategory] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemCategoryResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemCategory", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetItemCategoryTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetItemCategory").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                List<SetItemCategoryResult> _rtnList;
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();
                using (TransactionScope scope = new TransactionScope()) {
                    _rtnList = __info.SetItemCategory(JsonConvert.DeserializeObject<SetItemCategoryRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetVendorLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVendorLst").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetVendorLstResult> _rtnList = __info.GetVendorLst(JsonConvert.DeserializeObject<GetVendorLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetVendorLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetVendorLst] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetVendorLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetVendorLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetVendorTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVendor").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetVendorResult> _rtnList = __info.GetVendor(JsonConvert.DeserializeObject<GetVendorRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetVendor] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetVendor] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetVendorResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetVendor", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetVendorTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetVendor").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                List<SetVendorResult> _rtnList;
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();
                using (TransactionScope scope = new TransactionScope()) {
                    _rtnList = __info.SetVendor(JsonConvert.DeserializeObject<SetVendorRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetWarehouseLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetWarehouseLst").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetWarehouseLstResult> _rtnList = __info.GetWarehouseLst(JsonConvert.DeserializeObject<GetWarehouseLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetWarehouseLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetWarehouseLst] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetWarehouseLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetWarehouseLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetWarehouseTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetWarehouse").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetWarehouseResult> _rtnList = __info.GetWarehouse(JsonConvert.DeserializeObject<GetWarehouseRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetWarehouse] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetWarehouse] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetWarehouseResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetWarehouse", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetWarehouseTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetWarehouse").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                List<SetWarehouseResult> _rtnList;
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();
                using (TransactionScope scope = new TransactionScope()) {
                    _rtnList = __info.SetWarehouse(JsonConvert.DeserializeObject<SetWarehouseRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetPurchaseLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPurchaseLst").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPurchaseLstResult> _rtnList = __info.GetPurchaseLst(JsonConvert.DeserializeObject<GetPurchaseLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetPurchaseLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetPurchaseLst] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPurchaseLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPurchaseLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetPurchaseDtlLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPurchaseDtlLst").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPurchaseDtlLstResult> _rtnList = __info.GetPurchaseDtlLst(JsonConvert.DeserializeObject<GetPurchaseDtlLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetPurchaseDtlLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetPurchaseDtlLst] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPurchaseDtlLstResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPurchaseDtlLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetPurchaseTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPurchase").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPurchaseResult> _rtnList = __info.GetPurchase(JsonConvert.DeserializeObject<GetPurchaseRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetPurchase] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL. 
                if (_rtnList[0].RowID == 0 || _rtnList[0].RecordState == null || _rtnList[0].wAgentCodeIn == null || _rtnList[0].wCurrCode == null || _rtnList[0].wType == null || _rtnList[0].wPurchaseStatus == null) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetPurchase] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }
            /*
             * Commented by Robbie.
             * There are extended class in GetPurchaseRt. Those fields will be field by C# after sp result.
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPurchaseResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPurchase", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
                */

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetPurchaseDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPurchaseDtl").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPurchaseDtlResult> _rtnList = __info.GetPurchaseDtl(JsonConvert.DeserializeObject<GetPurchaseDtlRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetPurchaseDtl] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetPurchaseDtl] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            /*
             * Commented by Robbie.
             * There are extended class in GetPurchaseDtlResult. Those fields will be field by C# after sp result.
             * 
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPurchaseDtlResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPurchaseDtl", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
            */
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetPurchaseTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetPurchase").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                List<SetPurchaseResult> _rtnList = __info.SetPurchase(JsonConvert.DeserializeObject<SetPurchaseRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }
            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetPurchaseDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetPurchaseDtl").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                List<SetPurchaseDtlResult> _rtnList = __info.SetPurchaseDtl(JsonConvert.DeserializeObject<SetPurchaseDtlRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetStockAdjustmentLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetStockAdjustmentLst").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetStockAdjustmentLstResult> _rtnList = __info.GetStockAdjustmentLst(JsonConvert.DeserializeObject<GetStockAdjustmentLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetStockAdjustmentLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetStockAdjustmentLst] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockAdjustmentLstResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockAdjustmentLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetStockAdjustmentItemTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetStockAdjustmentItem").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetStockAdjustmentItemResult> _rtnList = __info.GetStockAdjustmentItem(JsonConvert.DeserializeObject<GetStockAdjustmentItemRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetStockAdjustmentItem] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetStockAdjustmentItem] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockAdjustmentItemResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockAdjustmentItem", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetStockAdjustmentTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetStockAdjustment").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetStockAdjustmentResult> _rtnList = __info.GetStockAdjustment(JsonConvert.DeserializeObject<GetStockAdjustmentRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingHotel] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingHotel] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockAdjustmentResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockAdjustment", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetStockAdjustmentDtlLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetStockAdjustmentDtlLst").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetStockAdjustmentDtlLstResult> _rtnList = __info.GetStockAdjustmentDtlLst(JsonConvert.DeserializeObject<GetStockAdjustmentDtlLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetStockAdjustmentDtlLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }
               
                //Check if key field is NULL. 
                if (_rtnList[0].RecordState == null || _rtnList[0].RowID == 0 || _rtnList[0].wItemRid == 0 || _rtnList[0].wStockAdjustmentRid == 0 || _rtnList[0].wItemRid == 0) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetStockAdjustmentDtlLst] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            /*
             * Commented by Robbie.
             * There are extended class in GetStockAdjustmentDtlLstResult. Those fields will be field by C# after sp result.
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockAdjustmentDtlLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockAdjustmentDtlLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
            */
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetStockAdjustmentDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetStockAdjustmentDtl").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetStockAdjustmentDtlResult> _rtnList = __info.GetStockAdjustmentDtl(JsonConvert.DeserializeObject<GetStockAdjustmentDtlRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetStockAdjustmentDtl] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetStockAdjustmentDtl] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockAdjustmentDtlResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockAdjustmentDtl", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetStockAdjustmentTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetStockAdjustment").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                List<SetStockAdjustmentResult> _rtnList;
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope()) {
                   _rtnList = __info.SetStockAdjustment(JsonConvert.DeserializeObject<SetStockAdjustmentRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);
                }


                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetStockAdjustmentDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetStockAdjustmentDtl").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                List<SetStockAdjustmentDtlResult> _rtnList = __info.SetStockAdjustmentDtl(JsonConvert.DeserializeObject<SetStockAdjustmentDtlRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetStockAdjustmentItemTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetStockAdjustmentItem").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                List<SetStockAdjustmentItemResult> _rtnList = __info.SetStockAdjustmentItem(JsonConvert.DeserializeObject<SetStockAdjustmentItemRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetStockAdjustmentItemLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetStockAdjustmentItemLst").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetStockAdjustmentItemLstResult> _rtnList = __info.GetStockAdjustmentItemLst(JsonConvert.DeserializeObject<GetStockAdjustmentItemLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetStockAdjustmentItemLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                if (_rtnList[0].RecordState == null || _rtnList[0].RowID == 0 || _rtnList[0].wBatchNo == null || _rtnList[0].wStockAdjustmentDtlRid == 0) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetStockAdjustmentItemLst] is null.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            /*
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockAdjustmentItemLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockAdjustmentItemLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
            */
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetProcessLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetProcessLst").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetProcessLst_InventoryResult> _rtnList = __info.GetProcessLst(JsonConvert.DeserializeObject<GetProcessLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingHotel] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingHotel] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetProcessLst_InventoryResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetProcessLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetStockSalesTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetStockSales").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetStockSalesResult> _rtnList = __info.GetStockSales(JsonConvert.DeserializeObject<GetStockSalesRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetStockSales] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetStockSales] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockSalesResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockSales", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }


        [Test()]
        public void GetStockSalesDtlLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetStockSalesDtlLst").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetStockSalesDtlLstResult> _rtnList = __info.GetStockSalesDtlLst(JsonConvert.DeserializeObject<GetStockSalesDtlLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetStockSalesDtlLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetStockSalesDtlLst] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }
            // Skip due to Extend field
            /*
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockSalesDtlLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockSalesDtlLst", "CRM"), new List<string> { "TempRowID" });

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
                */

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetStockSalesItemTest() {
            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockSalesItemResult)),
            //    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockSalesItem", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetStockSalesItem").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetStockSalesItemResult> _rtnList = __info.GetStockSalesItem(JsonConvert.DeserializeObject<GetStockSalesItemRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetStockSalesItem] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetStockSalesItem] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockSalesItemResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockSalesItem", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetStockSalesItemLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetStockSalesItemLst").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetStockSalesItemLstResult> _rtnList = __info.GetStockSalesItemLst(JsonConvert.DeserializeObject<GetStockSalesItemLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetStockSalesItemLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetStockSalesItemLst] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockSalesItemLstResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockSalesItemLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetStockSalesLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetStockSalesLst").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetStockSalesLstResult> _rtnList = __info.GetStockSalesLst(JsonConvert.DeserializeObject<GetStockSalesLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetStockSalesLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetStockSalesLst] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockSalesLstResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockSalesLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetStockSalesTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetStockSales").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                List<SetStockSalesResult> _rtnList;
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope()) {
                    _rtnList = __info.SetStockSales(JsonConvert.DeserializeObject<SetStockSalesRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetStockSalesDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetStockSalesDtl").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                List<SetStockSalesDtlResult> _rtnList;
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();
                try {
                    using (TransactionScope scope = new TransactionScope()) {
                        _rtnList = __info.SetStockSalesDtl(JsonConvert.DeserializeObject<SetStockSalesDtlRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);
                    }
                }
                catch(Exception ex) {
                    _rtnList = new List<SetStockSalesDtlResult>();
                    sMessage = ex.Message;
                }
                
                

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetStockSalesItemTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetStockSalesItem").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                List<SetStockSalesItemResult> _rtnList;
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope()) {
                    _rtnList = __info.SetStockSalesItem(JsonConvert.DeserializeObject<SetStockSalesItemRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetStockMovementTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetStockMovement").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetStockMovementResult> _rtnList = __info.GetStockMovement(JsonConvert.DeserializeObject<GetStockMovementRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetStockMovement] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetStockMovement] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockMovementResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockMovement", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetStockMovementDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetStockMovementDtl").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetStockMovementDtlResult> _rtnList = __info.GetStockMovementDtl(JsonConvert.DeserializeObject<GetStockMovementDtlRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetStockMovementDtl] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetStockMovementDtl] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockMovementDtlResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockMovementDtl", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetStockMovementDtlLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetStockMovementDtlLst").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetStockMovementDtlLstResult> _rtnList = __info.GetStockMovementDtlLst(JsonConvert.DeserializeObject<GetStockMovementDtlLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetStockMovementDtlLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetStockMovementDtlLst] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }


            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetStockMovementItemTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetStockMovementItem").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetStockMovementItemResult> _rtnList = __info.GetStockMovementItem(JsonConvert.DeserializeObject<GetStockMovementItemRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetStockMovementItem] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }
             
                //Check if key field is NULL.
                if (_rtnList[0].RowID == 0 || _rtnList[0].RecordState == null || _rtnList[0].wStockMovementDtlRid == 0 || _rtnList[0].wPurchaseRid == 0 ) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetStockMovementItem].";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockMovementItemResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockMovementItem", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure excessing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetStockMovementItemLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetStockMovementItemLst").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetStockMovementItemLstResult> _rtnList = __info.GetStockMovementItemLst(JsonConvert.DeserializeObject<GetStockMovementItemLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetStockMovementItemLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }
               
                //Check if key field is NULL.
                if (_rtnList[0].RowID == 0 || _rtnList[0].RecordState == null || _rtnList[0].wStockMovementDtlRid == 0 || _rtnList[0].wPurchaseRid == 0) {
                    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetStockMovementItemLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareStoredProcedureResultSetToType(RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockMovementItemLst", "CRM"),
            //    Func.GetModelTypeStringList(typeof(GetStockMovementItemLstResult)));

            ////List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockMovementItemLstResult)),
            ////                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockMovementItemLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetStockMovementLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetStockMovementLst").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetStockMovementLstResult> _rtnList = __info.GetStockMovementLst(JsonConvert.DeserializeObject<GetStockMovementLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetBookingHotel] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetBookingHotel] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockMovementLstResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockMovementLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetStockInventoryLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetStockInventoryLst").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetStockInventoryLstResult> _rtnList = __info.GetStockInventoryLst(JsonConvert.DeserializeObject<GetStockInventoryLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetStockInventoryLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetStockInventoryLst] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockInventoryLstResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockInventoryLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetPurchaseDtlLstByItemTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPurchaseDtlLstByItem").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPurchaseDtlLstByItemResult> _rtnList = __info.GetPurchaseDtlLstByItem(JsonConvert.DeserializeObject<GetPurchaseDtlLstByItemRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetPurchaseDtlLstByItem] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetPurchaseDtlLstByItem] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPurchaseDtlLstByItemResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPurchaseDtlLstByItem", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetStockAdjustmentDtlLstByItemTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetStockAdjustmentDtlLstByItem").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetStockAdjustmentDtlLstByItemResult> _rtnList = __info.GetStockAdjustmentDtlLstByItem(JsonConvert.DeserializeObject<GetStockAdjustmentDtlLstByItemRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0)
                {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetStockAdjustmentDtlLstByItem] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetStockAdjustmentDtlLstByItem] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockAdjustmentDtlLstByItemResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockAdjustmentDtlLstByItem", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetStockMovementDtlLstByItemTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetStockMovementDtlLstByItem").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetStockMovementDtlLstByItemResult> _rtnList = __info.GetStockMovementDtlLstByItem(JsonConvert.DeserializeObject<GetStockMovementDtlLstByItemRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0)
                {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetStockMovementDtlLstByItem] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetStockMovementDtlLstByItem] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockMovementDtlLstByItemResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockMovementDtlLstByItem", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetStockSalesDtlLstByItemTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetStockSalesDtlLstByItem").ToList();
            int iTestCaseSeqNo = 0; 
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetStockSalesDtlLstByItemResult> _rtnList = __info.GetStockSalesDtlLstByItem(JsonConvert.DeserializeObject<GetStockSalesDtlLstByItemRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0)
                {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetStockSalesDtlLstByItem] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetStockSalesDtlLstByItem] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockSalesDtlLstByItemResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockSalesDtlLstByItem", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }



        [Test()]
        public void GetItemSerialLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetItemSerialLst").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetItemSerialLstResult> _rtnList = __info.GetItemSerialLst(JsonConvert.DeserializeObject<GetItemSerialLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0)
                {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetItemSerialLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetItemSerialLst] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemSerialLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemSerialLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetUsers_ByDeptTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetUsers_ByDept").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetUsers_ByDeptResult> _rtnList = __info.GetUsers_ByDept(JsonConvert.DeserializeObject<GetUsers_ByDeptRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0)
                {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetUsers_ByDept] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetUsers_ByDept] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetUsers_ByDeptResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetUsers_ByDept", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetStockSalesDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetStockSalesDtl").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetStockSalesDtlResult> _rtnList = __info.GetStockSalesDtl(JsonConvert.DeserializeObject<GetStockSalesDtlRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0)
                {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetStockSalesDtl] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetStockSalesDtl] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockSalesDtlResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockSalesDtl", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetStockSalesItemLstByItemTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetStockSalesItemLstByItem").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetStockSalesItemLstByItemResult> _rtnList = __info.GetStockSalesItemLstByItem(JsonConvert.DeserializeObject<GetStockSalesItemLstByItemRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0)
                {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetStockSalesItemLstByItem] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetStockSalesItemLstByItem] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            // It used temp table to result!
            /*
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockSalesItemLstByItemResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockSalesItemLstByItem", "CRM"), new List<string>());
            
            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
            */

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetStockSalesItemLstByAgentTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetStockSalesItemLstByAgent").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetStockSalesItemLstByAgentResult> _rtnList = __info.GetStockSalesItemLstByAgent(JsonConvert.DeserializeObject<GetStockSalesItemLstByAgentRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0)
                {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetStockSalesItemLstByAgent] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetStockSalesItemLstByAgent] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }
            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockSalesItemLstByAgentResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockSalesItemLstByAgent", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
            
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetStockInventorySummaryLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetStockInventorySummaryLst").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetStockInventorySummaryLstResult> _rtnList = __info.GetStockInventorySummaryLst(JsonConvert.DeserializeObject<GetStockInventorySummaryLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0)
                {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetStockInventorySummaryLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null)
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetStockInventorySummaryLst] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetStockInventorySummaryLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetStockInventorySummaryLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //[Test()]
        //public void ActionInventoryStockSalesTest() {
        //    Assert.Fail();
        //}


        [Test()]
        public void SetStockMovementTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetStockMovement").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                List<SetStockMovementResult> _rtnList;
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                try
                {
                    using (TransactionScope scope = new TransactionScope())
                    {
                        _rtnList = __info.SetStockMovement(JsonConvert.DeserializeObject<SetStockMovementRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);
                    }
                }
                catch(Exception ex)
                {
                    _rtnMsg = ex.Message;
                    _rtnList = new List<SetStockMovementResult>();
                }
                

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }
            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }



        [Test()]
        public void SetStockMovementDtlTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetStockMovementDtl").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                List<SetStockMovementDtlResult> _rtnList = __info.SetStockMovementDtl(JsonConvert.DeserializeObject<SetStockMovementDtlRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetStockMovementItemTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetStockMovementItem").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                List<SetStockMovementItemResult> _rtnList = __info.SetStockMovementItem(JsonConvert.DeserializeObject<SetStockMovementItemRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }
                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }


        /// <summary>
        /// This function will run after a test is finished. One test one call.
        /// </summary>
        [NUnit.Framework.TearDown]
        public void AfterEachTest()
        {
            // Some tests may not have test case. Insert to  __testresultlist if no test case           
            if (TestContext.CurrentContext.Result.Message == "Passed: 0Test(s)")
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, DateTime.Now, DateTime.Now, 0, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, 1, "", "", "Fail",
                       "No test case"));
        }


        /// <summary>
        /// This function will run after all selected test in this class is finished.
        /// </summary>
        [NUnit.Framework.OneTimeTearDown]
        public void AfterAllTest()
        {
            //Save result to DB.
            Func.SaveTestResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount, System.Configuration.ConfigurationManager.ConnectionStrings["CRM.Data.Properties.Settings.RollsMaryRptConnectionString"].ConnectionString);
        }


    }
}



