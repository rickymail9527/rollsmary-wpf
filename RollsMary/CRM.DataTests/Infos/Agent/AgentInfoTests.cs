using CRM.Data.DataContext.AgentDataContext;
using NUnit.Framework;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Linq;

namespace CRM.Data.Infos.Agent.Tests {
    [TestFixture()]
    public class CRM_AgentInfoTests {
        private List<TestCaseModel> __testCaseList = null;
        private AgentInfo __info = null;

        [OneTimeSetUp]
        public void Setup() {
            RollsMary.UnitTest.Data.Repository.InitRepository("CRM");
            RollsMary.UnitTest.Data.Repository.InitRepository("ROLLSMARY");
            //if (__testCaseList == nullAgentInfo
            //    __testCaseList = RollsMary.UnitTest.Data.Repository.GetUnitTestQueryList("", "Agent", "CRM");

            if (__info == null)
                __info = new AgentInfo();
        }

        [Test()]
        public void GetDownlineSettingsTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetDownlineSettingsResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetDownlineSettings", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetAccountAnalysisTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAccountAnalysisResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAccountAnalysis", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetAccountAnalysisAgentInfoTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAccountAnalysisAgentInfoResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAccountAnalysisAgentInfo", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetAccountAnalysisAgentRollingTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAccountAnalysisAgentRollingResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAccountAnalysisAgentRolling", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        [Test()]
        public void GetAccountRelationshipAnalysisTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAccountRelationshipAnalysisResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAccountRelationshipAnalysis", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //[Test()]
        //public void ActionAccountRelationshipsAnalysisTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetDownlineSettingsResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetDownlineSettings", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}

        [Test()]
        public void GetAlterationOfShareTest() {
            List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetAlterationOfShareResult)),
               RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetAlterationOfShare", "CRM"), new List<string>());

            if (_mismatchColList.Count() > 0)
                Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        }

        //[Test()]
        //public void SetAlterationOfShareTest() {
        //    List<string> _mismatchColList = Func.CompareTypeToStoredProcedureResultSet(Func.GetModelTypeStringList(typeof(GetDownlineSettingsResult)),
        //       RollsMary.UnitTest.Data.Repository.GetStoredProcedureResultListStructure("spq", "GetDownlineSettings", "CRM"), new List<string>());

        //    if (_mismatchColList.Count() > 0)
        //        Assert.Fail("Stored procedure missing: " + String.Join(", ", _mismatchColList.ToArray()));
        //}
    }
}