using RollsMary.UnitTest.Models;
using System;
using System.Configuration;
using System.IO;
using System.Collections.Generic;
using NUnit.Framework;

namespace RollsMary.UnitTest.Global {

    public static class TestInfo {
        private static TestInfoModel __TestModelInfo = new TestInfoModel {
            TestInfoDtl = new List<TestInfoDtlModel>()
        };

        public static void Init(ref string pTestProcessID, ref string pTestBatchID, ref DateTime pTestStartTime, string pProjectName = "Rollsmary") {
            try {
                TestInfoDtlModel _testInfoRec = null;
                string _className = TestContext.CurrentContext.Test.ClassName;
                DateTime _testStartTime = DateTime.Now;
                string _testBatchID = Guid.NewGuid().ToString();

                __TestModelInfo.TestProcessID = (__TestModelInfo.TestProcessID == null || __TestModelInfo.TestProcessID == "") ? Guid.NewGuid().ToString() : __TestModelInfo.TestProcessID;

                _testInfoRec = new TestInfoDtlModel() {
                    ProjectName = pProjectName,
                    ClassName = _className,
                    TestStartTime = _testStartTime,
                    TestBatchID = _testBatchID,
                };
                __TestModelInfo.TestInfoDtl.Add(_testInfoRec);

                // set ref variable
                pTestProcessID = __TestModelInfo.TestProcessID;
                pTestBatchID = _testBatchID;
                pTestStartTime = _testStartTime;

            } catch (System.Exception _e) {
                throw;
            }
        }

        public static TestInfoModel Info() {
            return __TestModelInfo;
        }

    }
}