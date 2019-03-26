using CRM.Data.DataContext.ShareContext;
using CRM.Data.RequestModels.Share;
using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.Share.Global.Constants;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Transactions;

namespace CRM.Data.Infos.Share.Tests {
    [TestFixture()]
    public class ShareInfoTests {
        private List<TestCaseModel> __testCaseList = null;
        private ShareInfo __info = null;
        // Store test result and save to DB after all tests finished
        private List<TestResultDtlModel> __testresultlist = null;
        // Store test start time
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;

        [OneTimeSetUp]
        public void Setup() {
            RollsMary.UnitTest.Data.Repository.InitRepository("CRM");
            RollsMary.UnitTest.Data.Repository.InitRepository("ROLLSMARY");
            if (__testCaseList == null)
                __testCaseList = RollsMary.UnitTest.Data.Repository.GetUnitTestQueryList("", "Share", "CRM");

            if (__info == null)
                __info = new ShareInfo();

            if (__testresultlist == null)
                __testresultlist = new List<TestResultDtlModel>();
            if (__sGUIDForTestBatchNo == null)
                __sGUIDForTestBatchNo = Guid.NewGuid().ToString();

            if (RollsMary.UnitTest.Global.Func.TestProcessID == "") {
                RollsMary.UnitTest.Global.Func.TestProcessID = Guid.NewGuid().ToString();
                __testProcessID = RollsMary.UnitTest.Global.Func.TestProcessID;
            } else {
                __testProcessID = RollsMary.UnitTest.Global.Func.TestProcessID;
            }

            __dtTestStartTime = DateTime.Now;
        }

        [Test()]
        public void GetTaskSheetLst_BaseTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTaskSheetLst_Base").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTaskSheetLst_BaseResult> _rtnList = __info.GetTaskSheetLst_Base(JsonConvert.DeserializeObject<GetTaskSheetLst_Base_ShareRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetTaskSheetLst_Base] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetTaskSheetLst_Base] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTaskSheetLst_BaseResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTaskSheetLst_Base", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");

        }

        [Test()]
        public void GetTaskSheetTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTaskSheet").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetTaskSheetResult _rtnResult = __info.GetTaskSheet(JsonConvert.DeserializeObject<GetTaskSheet_ShareRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnResult), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }


                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetTaskSheet] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnResult), "Pass", sMessage));

            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTaskSheetResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTaskSheet", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetTaskSheetTypeLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTaskSheetTypeLst").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTaskSheetTypeLst_ShareResult> _rtnList = __info.GetTaskSheetTypeLst(JsonConvert.DeserializeObject<GetTaskSheetTypeLst_ShareRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetTaskSheetTypeLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetTaskSheetTypeLst] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTaskSheetTypeLst_ShareResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTaskSheetTypeLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetTaskSheetTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetTaskSheet").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                List<SetTaskSheetResult> _rtnList;
                Stopwatch _sw = Stopwatch.StartNew();

                ActionType actiontype;
                switch (JsonConvert.DeserializeObject<SetTaskSheet_ShareRt>(_t.wInputJson).bActionType) {
                    case 'I':
                        actiontype = ActionType.INSERT;
                        break;
                    case 'U':
                        actiontype = ActionType.UPDATE;
                        break;
                    case 'D':
                        actiontype = ActionType.DELETE;
                        break;
                    default:
                        actiontype = ActionType.INSERT;
                        break;
                }
                using (TransactionScope scope = new TransactionScope()) {
                    _rtnList = __info.SetTaskSheet(JsonConvert.DeserializeObject<SetTaskSheet_ShareRt>(_t.wInputJson), actiontype, ref _errCode, ref _rtnMsg);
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
        public void GetTaskSheetTypeTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTaskSheetType").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTaskSheetType_ShareResult> _rtnList = __info.GetTaskSheetType(JsonConvert.DeserializeObject<GetTaskSheetType_ShareRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetTaskSheetType] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetTaskSheetType] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTaskSheetType_ShareResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTaskSheetType", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentAuthListsTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentAuthLists").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentAuthListsResult> _rtnList = __info.GetAgentAuthLists("zh-TW", ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetAgentAuthLists] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetAgentAuthLists] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAgentAuthListsResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAgentAuthLists", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentAuthList_ByCNameTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentAuthList_ByCName").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentAuthList_ByCNameResult> _rtnList = __info.GetAgentAuthList_ByCName(JsonConvert.DeserializeObject<GetAgentAuthList_ByCName_ShareRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetAgentAuthList_ByCName] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetAgentAuthList_ByCName] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAgentAuthList_ByCNameResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAgentAuthList_ByCName", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetAgentAuthListDtl_ByAgentCodeInTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetAgentAuthListDtl_ByAgentCodeIn").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetAgentAuthListDtl_ByAgentCodeInResult> _rtnList = __info.GetAgentAuthListDtl_ByAgentCodeIn(JsonConvert.DeserializeObject<GetAgentAuthListDtl_ByAgentCodeIn_ShareRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetAgentAuthListDtl_ByAgentCodeIn] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetAgentAuthListDtl_ByAgentCodeIn] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAgentAuthListDtl_ByAgentCodeInResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAgentAuthListDtl_ByAgentCodeIn", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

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
                List<GetUsers_ByDeptResult> _rtnList = __info.GetUsers_ByDept(JsonConvert.DeserializeObject<GetUsers_ByDept_ShareRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetUsers_ByDept] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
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

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetUsers_ByDeptResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetUsers_ByDept", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetDeptFollowUserTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDeptFollowUser").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetDeptFollowUserResult> _rtnList = __info.GetDeptFollowUser(JsonConvert.DeserializeObject<GetDeptFollowUser_ShareRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetDeptFollowUser] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetDeptFollowUser] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetDeptFollowUserResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetDeptFollowUser", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetHotelTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotel").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHotel_ShareResult> _rtnList = __info.GetHotel(JsonConvert.DeserializeObject<GetHotel_ShareRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetHotel] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetHotel] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotel_ShareResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotel", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetHotelRoomTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetHotelRoom").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetHotelRoomResult> _rtnList = __info.GetHotelRoom(JsonConvert.DeserializeObject<GetHotelRoom_ShareRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetHotelRoom] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetHotelRoom] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetHotelRoomResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetHotelRoom", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetRoomAllotmentTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoomAllotment").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRoomAllotmentResult> _rtnList = __info.GetRoomAllotment(JsonConvert.DeserializeObject<GetRoomAllotment_ShareRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetRoomAllotment] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetRoomAllotment] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetRoomAllotmentResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetRoomAllotment", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        // Function GetExpenseType, type GetExpenseType_ShareResult does not exist
        //[Test()]
        //public void GetExpenseTypeTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetExpenseType").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetExpenseType_ShareResult> _rtnList = __info.GetExpenseType(JsonConvert.DeserializeObject<GetExpenseType_ShareRt>(_t.wInputJson), ref _rtnMsg);

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetExpenseType_ShareResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetExpenseType", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        // Function GetExpenseSubtype, type GetExpenseSubtypeResult does not exist
        //[Test()]
        //public void GetExpenseSubtypeTest()
        //{
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetExpenseSubtype").ToList();

        //    foreach (TestCaseModel _t in _tcl)
        //    {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetExpenseSubtypeResult> _rtnList = __info.GetExpenseSubtype(JsonConvert.DeserializeObject<GetExpenseSubtype_ShareRt>(_t.wInputJson), ref _rtnMsg);

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetExpenseSubtypeResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetExpenseSubtype", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        [Test()]
        public void GetRouteTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetRoute").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetRoute_ShareResult> _rtnList = __info.GetRoute(JsonConvert.DeserializeObject<GetRoute_ShareRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetRoute] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetRoute] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetRoute_ShareResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetRoute", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        // Function GetPerson, type GetPersonResult does not exist
        //[Test()]
        //public void GetPersonTest()
        //{
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPerson").ToList();

        //    foreach (TestCaseModel _t in _tcl)
        //    {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetPersonResult> _rtnList = __info.GetPerson(JsonConvert.DeserializeObject<GetPerson_ShareRt>(_t.wInputJson), ref _rtnMsg);

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPersonResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPerson", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        // Function GetPersonAuth, type GetPersonAuthResult does not exist
        //[Test()]
        //public void GetPersonAuthTest()
        //{
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPersonAuth").ToList();

        //    foreach (TestCaseModel _t in _tcl)
        //    {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetPersonAuthResult> _rtnList = __info.GetPersonAuth(JsonConvert.DeserializeObject<GetPerson_ShareRt>(_t.wInputJson), out _rtnMsg);

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPersonAuthResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPersonAuth", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        // Function GetPersonList, type GetPersonListResult does not exist
        //[Test()]
        //public void GetPersonListTest()
        //{
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPersonList").ToList();

        //    foreach (TestCaseModel _t in _tcl)
        //    {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetPersonListResult> _rtnList = __info.GetPersonList(ref _rtnMsg);

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPersonListResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPersonList", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        [Test()]
        public void GetPersonTravelDocTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetPersonTravelDoc").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetPersonTravelDocResult> _rtnList = __info.GetPersonTravelDoc(JsonConvert.DeserializeObject<GetPersonTravelDoc_ShareRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetPersonTravelDoc] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetPersonTravelDoc] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPersonTravelDocResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPersonTravelDoc", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetTicketCollectionPointTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTicketCollectionPoint").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTicketCollectionPointResult> _rtnList = __info.GetTicketCollectionPoint(JsonConvert.DeserializeObject<GetTicketCollectionPoint_ShareRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetTicketCollectionPoint] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetTicketCollectionPoint] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTicketCollectionPointResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTicketCollectionPoint", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetVoucherTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetVoucher").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetVoucherResult> _rtnList = __info.GetVoucher(JsonConvert.DeserializeObject<GetVoucher_ShareRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetVoucher] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetVoucher] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetVoucherResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetVoucher", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetVoucherTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetVoucher").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                List<SetVoucherResult> _rtnList;
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                ActionType actiontype;
                switch (JsonConvert.DeserializeObject<SetVoucher_ShareRt>(_t.wInputJson).bActionType) {
                    case 'I':
                        actiontype = ActionType.INSERT;
                        break;
                    case 'U':
                        actiontype = ActionType.UPDATE;
                        break;
                    case 'D':
                        actiontype = ActionType.DELETE;
                        break;
                    default:
                        actiontype = ActionType.INSERT;
                        break;
                }
                using (TransactionScope scope = new TransactionScope()) {
                    _rtnList = __info.SetVoucher(JsonConvert.DeserializeObject<SetVoucher_ShareRt>(_t.wInputJson), actiontype, ref _errCode, ref _rtnMsg);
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
        public void GetCmpyLineGrpTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCmpyLineGrp").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCmpyLineGrpResult> _rtnList = __info.GetCmpyLineGrp(ref _rtnMsg);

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

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCmpyLineGrpResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCmpyLineGrp"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetShowTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetShow").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetShowResult> _rtnList = __info.GetShow(JsonConvert.DeserializeObject<GetShow_ShareRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetShow] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetShow] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetShowResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetShow", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetTravelPackageListTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTravelPackageList").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTravelPackageListResult> _rtnList = __info.GetTravelPackageList(JsonConvert.DeserializeObject<GetTravelPackageList_ShareRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetTravelPackageList] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetTravelPackageList] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTravelPackageListResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTravelPackageList", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetSMSHistoryTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSMSHistory").ToList();
            int iTestCaseSeqNo = 0;

            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string _rtnMsg = "";
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSMSHistoryResult> _rtnList = __info.GetSMSHistory(JsonConvert.DeserializeObject<GetSMSHistory_ShareRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetSMSHistory] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetSMSHistory] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));


            }
            /*
             * Commented by Robbie
             * The sp used temp table and the function dm_exec_describe_first_result_set_for_object to get meta table will not work.
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetSMSHistoryResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetSMSHistory", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
            */
            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetSMSTemplateByPrefixTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSMSTemplateByPrefix").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetSMSTemplateByPrefixResult> _rtnList = __info.GetSMSTemplateByPrefix(JsonConvert.DeserializeObject<GetSMSTemplateByPrefix_ShareRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetSMSTemplateByPrefix] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetSMSTemplateByPrefix] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetSMSTemplateByPrefixResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetSMSTemplateByPrefix", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        //No GetSpaList in ShareInfo
        //[Test()]
        //public void GetSpaListTest() {
        //    List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetSpaList").ToList();

        //    foreach (TestCaseModel _t in _tcl) {
        //        string _rtnMsg = "";
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        List<GetSpaListResult> _rtnList = __info.GetSpaList(JsonConvert.DeserializeObject<GetSpaList_ShareRt>(_t.wInputJson), ref _rtnMsg);

        //        if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
        //            Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
        //    }

        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetSpaListResult)),
        //                    RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetSpaList", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

        //    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //}

        [Test()]
        public void GetEventCodeListTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetEventCodeList").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetEventCodeListResult> _rtnList = __info.GetEventCodeList(JsonConvert.DeserializeObject<GetEventCodeList_ShareRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetEventCodeList] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetEventCodeList] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetEventCodeListResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetEventCodeList", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetDocumentByRefTableTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetDocumentByRefTable").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetDocumentByRefTable_ShareResult> _rtnList = __info.GetDocumentByRefTable(JsonConvert.DeserializeObject<GetDocumentByRefTable_ShareRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetDocumentByRefTable] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetDocumentByRefTable] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetDocumentByRefTable_ShareResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetDocumentByRefTable", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetTravelAgencyListForShareTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetTravelAgencyListForShare").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetTravelAgencyListForShareResult> _rtnList = __info.GetTravelAgencyList(JsonConvert.DeserializeObject<GetTravelAgencyList_ShareRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetTravelAgencyListForShare] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetTravelAgencyListForShare] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetTravelAgencyListForShareResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetTravelAgencyListForShare", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCompByUserTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCompByUser").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCompByUserResult> _rtnList = __info.GetCompByUser(JsonConvert.DeserializeObject<GetCompByUser_ShareRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetCompByUser] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetCompByUser] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCompByUserResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCompByUser", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetUnqualifiedLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetUnqualifiedLst").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetUnqualifiedLstResult> _rtnList = __info.GetUnqualifiedLst(JsonConvert.DeserializeObject<GetUnqualifiedLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetUnqualifiedLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetUnqualifiedLst] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetUnqualifiedLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetUnqualifiedLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetUnqualifiedTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetUnqualified").ToList();
            int iTestCaseSeqNo = 0;
            string sMessage = "";
            DateTime dtStart = DateTime.Now;
            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                GetUnqualifiedResult _rtnResult = __info.GetUnqualified(JsonConvert.DeserializeObject<GetUnqualifiedRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnResult), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }



                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetUnqualified] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnResult), "Pass", sMessage));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetUnqualifiedResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetUnqualified", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetUnqualifiedTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetUnqualified").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                List<SetUnqualifiedResult> _rtnList;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope()) {
                    _rtnList = __info.SetUnqualified(JsonConvert.DeserializeObject<SetUnqualifiedRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);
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
        public void GetCustomQueryTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustomQuery").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustomQueryResult> _rtnList = __info.GetCustomQuery(JsonConvert.DeserializeObject<GetCustomQuery_ShareRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetCustomQuery] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetCustomQuery] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCustomQueryResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCustomQuery", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCustomQueryLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustomQueryLst").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustomQueryLstResult> _rtnList = __info.GetCustomQueryLst(JsonConvert.DeserializeObject<GetCustomQueryLst_ShareRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetCustomQueryLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetCustomQueryLst] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCustomQueryLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCustomQueryLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetCustomQueryTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetCustomQuery").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                List<SetCustomQueryResult> _rtnList;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope()) {
                    _rtnList = __info.SetCustomQuery(JsonConvert.DeserializeObject<SetCustomQuery_ShareRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);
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
        public void GetCustomQueryColumnTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustomQueryColumn").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustomQueryColumnResult> _rtnList = __info.GetCustomQueryColumn(JsonConvert.DeserializeObject<GetCustomQueryColumn_ShareRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetCustomQueryColumn] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetCustomQueryColumn] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCustomQueryColumnResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCustomQueryColumn", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCustomQueryColumnLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustomQueryColumnLst").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustomQueryColumnLstResult> _rtnList = __info.GetCustomQueryColumnLst(JsonConvert.DeserializeObject<GetCustomQueryColumnLst_ShareRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetCustomQueryColumnLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetCustomQueryColumnLst] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCustomQueryColumnLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCustomQueryColumnLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetCustomQueryColumnTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetCustomQueryColumn").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                List<SetCustomQueryColumnResult> _rtnList;
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope()) {
                    _rtnList = __info.SetCustomQueryColumn(JsonConvert.DeserializeObject<SetCustomQueryColumn_ShareRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);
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
        public void GetCustomQueryFilterTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustomQueryFilter").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustomQueryFilterResult> _rtnList = __info.GetCustomQueryFilter(JsonConvert.DeserializeObject<GetCustomQueryFilter_ShareRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetCustomQueryFilter] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetCustomQueryFilter] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCustomQueryFilterResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCustomQueryFilter", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetCustomQueryFilterLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustomQueryFilterLst").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustomQueryFilterLstResult> _rtnList = __info.GetCustomQueryFilterLst(JsonConvert.DeserializeObject<GetCustomQueryFilterLst_ShareRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetCustomQueryFilterLst] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetCustomQueryFilterLst] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));

            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCustomQueryFilterLstResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCustomQueryFilterLst", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetCustomQueryFilterTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetCustomQueryFilter").ToList();
            int iTestCaseSeqNo = 0;
            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                List<SetCustomQueryFilterResult> _rtnList;
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope()) {
                    _rtnList = __info.SetCustomQueryFilter(JsonConvert.DeserializeObject<SetCustomQueryFilter_ShareRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);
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
        public void GetCustomQueryLstByTargetGroupTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetCustomQueryLstByTargetGroup").ToList();
            int iTestCaseSeqNo = 0;

            foreach (TestCaseModel _t in _tcl) {
                iTestCaseSeqNo++;
                string sMessage = "";
                DateTime dtStart = DateTime.Now;
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetCustomQueryLstByTargetGroupResult> _rtnList = __info.GetCustomQueryLstByTargetGroup(JsonConvert.DeserializeObject<GetCustomQueryLstByTargetGroup_ShareRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec)) {
                    // Create a test result object to list  
                    sMessage = _rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000).ToString() + "sec") : "");
                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                         TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));

                    Assert.Fail(sMessage);
                }

                if (_rtnList.Count == 0) {
                    sMessage = "There is no result output from Stored Procedure [spq].[GetCustomQueryLstByTargetGroup] by testing input.";

                    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                    Assert.Fail(sMessage);
                }

                //Check if key field is NULL.
                //if (_rtnList[0].wBookingStatus == null || _rtnList[0].wBedType == null || _rtnList[0].RowID == 0 || _rtnList[0].wPaymentMethod == null )
                //{
                //    sMessage = "There are some key field(s) in the output result from Stored Procedure [spq].[GetCustomQueryLstByTargetGroup] is null.";

                //    __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                //       TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Fail", sMessage));
                //    Assert.Fail(sMessage);
                //}

                sMessage = "Test case is passed";
                __testresultlist.Add(Func.GetTestResultObject(__sGUIDForTestBatchNo, dtStart, DateTime.Now, _sw.ElapsedMilliseconds, TestContext.CurrentContext.Test.ClassName,
                           TestContext.CurrentContext.Test.MethodName, iTestCaseSeqNo, _t.wInputJson, JsonConvert.SerializeObject(_rtnList), "Pass", sMessage));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCustomQueryLstByTargetGroupResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCustomQueryLstByTargetGroup", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        /// <summary>
        /// This function will run after a test is finished. One test one call.
        /// </summary>
        [NUnit.Framework.TearDown]
        public void AfterEachTest() {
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
        public void AfterAllTest() {
            //Save result to DB.
            Func.SaveTestResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount, System.Configuration.ConfigurationManager.ConnectionStrings["CRM.Data.Properties.Settings.RollsMaryRptConnectionString"].ConnectionString, __testProcessID);
        }

        [Test()]
        public void testLog() {
            CRM.Data.Infos.Log.LogInfo _info = new CRM.Data.Infos.Log.LogInfo();
            int __threadID = System.Threading.Thread.CurrentThread.ManagedThreadId;
            _info.WriteRequestLog(
                    "CRM",
                    Environment.MachineName,
                     __threadID,
                    "REQUEST",
                     "TESTLOG",
                     "TESTLOG",
                    "",
                     0,
                    new TimeSpan(),
                    "TEST",
                    "192.168.0.131",
                    DateTime.Now,
                    ""
                );
        }
    }
}