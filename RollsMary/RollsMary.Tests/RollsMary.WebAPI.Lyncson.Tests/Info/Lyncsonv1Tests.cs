using NUnit.Framework;
using Newtonsoft.Json;
using Rollsmary.WebAPI.Lyncson.Controllers.V1;
using Rollsmary.WebAPI.Lyncson.DataContext;
using Rollsmary.WebAPI.Lyncson.Models;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Net.Http;
using System.Text;
using System.Threading.Tasks;
using System.Diagnostics;
using System.Transactions;
using System.Web.Http.Results;
using System.Reflection;

namespace RollsMary.WebAPI.Lyncson.Info.Tests {
    [TestFixture()]
    public class Lyncsonv1Tests {
        private List<TestCaseModel> __testCaseList = null;
        private LyncsonReportController __info = null;
        private List<TestResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;

        [OneTimeSetUp]
        public void Setup() {
            try {
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetUnitTestQueryList("", "WebAPI_Lyncson");
                }

                if (__info == null)
                    __info = new LyncsonReportController();

                if (__testresultlist == null)
                    __testresultlist = new List<TestResultDtlModel>();

                RollsMary.UnitTest.Global.TestInfo.Init(ref __testProcessID, ref __sGUIDForTestBatchNo, ref __dtTestStartTime, "Rollsmary");

            } catch (System.Exception) {

                throw;
            }
        }

        [Test()]
        public void UploadReportTest() { //Request pass null value 
            //    if (__testCaseList.Any(x => x.wFunctionName == "UploadReport"))
            //    {
            //        List<TestCaseModel> _tcl = __testCaseList.Where(w => w.wFunctionName == "UploadReport").ToList();
            //        DateTime dtStart = DateTime.Now;
            //        int iTestCaseSeqNo = 1;
            //        string TestResult = "";
            //        string errMsg = "";
            //        foreach (TestCaseModel _t in _tcl)
            //        {
            //            string _rtnMsg = "";
            //            Stopwatch _sw = Stopwatch.StartNew();
            //            HttpResponseMessage _result = null;
            //            List<HttpResponseMessage> _rtnList = null;
            //            try
            //            {
            //                if (Func.IsUnitTestCase(_t.wType))  // when wType = [STRUCTURE] skip this 
            //                    _result = __info.UploadReport(JsonConvert.DeserializeObject<LyncsonReportUploadRt>(_t.wInputJson));
            //                _rtnList = new List<HttpResponseMessage>();
            //                if (_result == null)
            //                {
            //                    _result = new HttpResponseMessage();
            //                }
            //                _rtnList.Add(_result);

            //                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, typeof(HttpResponseMessage), __testresultlist);
            //                //__testresultlist.Add(_testResultDtlModel);
            //                if (_testResultDtlModel.wTestResult == "Fail")
            //                {
            //                    TestResult = "Fail";
            //                    errMsg = _testResultDtlModel.wTestResultMessage;
            //                }
            //            }
            //            catch (Exception _ex)
            //            {
            //                TestResultDtlModel _testResultDtlModel = Func.AddToTestResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
            //                //__testresultlist.Add(_testResultDtlModel);
            //                TestResult = "Fail";
            //                errMsg = _testResultDtlModel.wTestResultMessage;
            //            }
            //            iTestCaseSeqNo++;
            //        }
            //        if (TestResult == "Fail")
            //        {
            //            Assert.Fail(errMsg);
            //        }
            //        else
            //        {
            //            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            //        }
            //    }
            //    else
            //    {
            //        Stopwatch _sw = Stopwatch.StartNew();
            //        string msg = "No insert record into qa.mUnitTest table for testing.";
            //        __testresultlist.Add(Func.AddToTestResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true, null, null));
            //        Assert.Fail(msg);
            //    }
        }

        [OneTimeTearDown]
        public void AfterAllTest() {
            //Save result to DB.
            Func.SaveTestResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount,
                System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString, __testProcessID);

        }
    }
}