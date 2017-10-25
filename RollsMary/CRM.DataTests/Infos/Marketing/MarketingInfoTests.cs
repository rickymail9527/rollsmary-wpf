using CRM.Data.DataContext.MarketingDataContext;
using CRM.Data.RequestModels.Marketing;
using Newtonsoft.Json;
using NUnit.Framework;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Transactions;

namespace CRM.Data.Infos.Marketing.Tests {
    [TestFixture()]
    public class MarketingInfoTests {
        private List<TestCaseModel> __testCaseList = null;
        private MarketingInfo __info = null;

        [OneTimeSetUp]
        public void Setup() {
            RollsMary.UnitTest.Data.Repository.InitRepository("CRM");

            if (__testCaseList == null)
                __testCaseList = RollsMary.UnitTest.Data.Repository.GetUnitTestQueryList("", "Marketing", "CRM");

            if (__info == null)
                __info = new MarketingInfo();
        }

        //[Test()]
        //public void SetParentChildTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}       

        //[Test()]
        //public void SetDiaryTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}        

        //[Test()]
        //public void SetCounterTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void SetCounterDtlTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}              

        //[Test()]
        //public void SetCounterShiftTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}              

        //[Test()]
        //public void SetDeptShiftTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}


        //[Test()]
        //public void SetAgentRequestSetTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}        

        //[Test()]
        //public void SetAgentMembershipInfoTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}       

        //[Test()]
        //public void SetWorkDiaryTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void SetAuthCustHabitTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetContactTranLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetContactTranLstResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetContactTranLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetContactTranTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetContactTranResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetContactTran", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetContactTranUsrTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetContactTranUsrResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetContactTranUsr", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetContactTranParticipantTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetContactTranParticipantResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetContactTranParticipant", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //[Test()]
        //public void SetContactTranTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetContactTranParticipantLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetContactTranParticipantLstResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetContactTranParticipantLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetContactTranUsrLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetContactTranUsrLstResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetContactTranUsrLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //[Test()]
        //public void SetContactTranUsrTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void SetContactTranParticipantTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetDocumentByRefTableTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetDocumentByRefTable_MarketingResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetDocumentByRefTable_Marketing", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //[Test()]
        //public void SetAuthCustRelationshipTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetCorpEventLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCorpEventLstResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCorpEventLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetCorpEventAgentLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCorpEventAgentLstResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCorpEventAgentLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetCorpEventGuestLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCorpEventGuestLstResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCorpEventGuestLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetCorpEventTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCorpEventResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCorpEvent", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //[Test()]
        //public void SetCorpEventTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetCorpEventAgentTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCorpEventAgentResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCorpEventAgent", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetCorpEventGuestTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetCorpEventGuestResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetCorpEventGuest", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //[Test()]
        //public void SetCorpEventAgentTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        //[Test()]
        //public void SetCorpEventGuestTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetGiftTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetGiftResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetGift", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetGiftLstTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "GetGiftLst").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                Stopwatch _sw = Stopwatch.StartNew();
                List<GetGiftLstResult> _rtnList = __info.GetGiftLst(JsonConvert.DeserializeObject<GetGiftLstRt>(_t.wInputJson), ref _rtnMsg);

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetGiftLstResult)),
                            RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetGiftLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetGiftTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetGift").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                using (TransactionScope scope = new TransactionScope()) {
                    List<SetGiftResult> _rtnList = __info.SetGift(JsonConvert.DeserializeObject<SetGiftRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);
                }

                if (_rtnMsg.ToUpper() != "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void SetGiftFailTest() {
            List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "SetGiftFail").ToList();

            foreach (TestCaseModel _t in _tcl) {
                string _rtnMsg = "";
                int? _errCode = -1;
                Stopwatch _sw = Stopwatch.StartNew();

                try {
                    using (TransactionScope scope = new TransactionScope()) {
                        List<SetGiftResult> _rtnList = __info.SetGift(JsonConvert.DeserializeObject<SetGiftRt>(_t.wInputJson), ref _errCode, ref _rtnMsg);
                    }
                }
                catch(Exception _ex) {
                }

                if (_rtnMsg.ToUpper() == "OK" || (_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds / 1000) > _t.wMaxSec))
                    Assert.Fail(_rtnMsg + ((_t.wMaxSec > 0 && (_sw.ElapsedMilliseconds * 1000) > _t.wMaxSec) ? (" and time is longer than expected: " + (_sw.ElapsedMilliseconds / 1000) + "sec") : ""));
            }

            //List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(SetGiftResult)),
            //                RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "SetGift", "CRM"), new List<string>());

            //if (_mismatchColList.Count() > 0)
            //    Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));

            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        }

        [Test()]
        public void GetPreferenceOptionsTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPreferenceOptionsResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPreferenceOptions", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetPreferenceOptionsLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPreferenceOptionsLstResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPreferenceOptionsLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //[Test()]
        //public void SetPreferenceOptionsTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetItemLstResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetItemLst", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetAgentPreferenceByRefTableTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAgentPreferenceByRefTableResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAgentPreferenceByRefTable", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetAgentPreferenceTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAgentPreferenceResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAgentPreference", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //[Test()]
        //public void SetAgentPreferenceTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAgentPreferenceResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAgentPreference", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetAgentPersonByAgentCodeInTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAgentPersonByAgentCodeInResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAgentPersonByAgentCodeIn", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetPromotionSMSAgentLstTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetPromotionSMSAgentLstResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetPromotionSMSAgentLst", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }
    }
}