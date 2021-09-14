
using NUnit.Framework;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;

using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;

namespace RollsMary.Data.FlowTests {

    public interface ITestController {

        //    public TestControllerCore(string p_processGrp, string p_projectName, string p_sGUIDForTestBatchNo, string p_testLogConnection);

        List<TestFlowCaseModel> getProcessCaseList();

        bool setCaseList(bool isAssert, List<TestFlowCaseModel> p_lst);

        bool stepFinish(bool isAssert);

        bool stepDataCompare();

        bool stepSetFlowTestTranDel();

        List<TestFlowResultDtlModel> getRstLst();

        bool runStep(string p_type, string p_name, int p_step);
    }

    public class TestControllerCore : ITestController {

        protected DateTime _dtStart = DateTime.Now;
        protected bool _terminate = false;
        protected bool _isContinue = true;
        protected int _iTestCaseSeqNo = 1;
        protected string _processGrp = "";
        protected string _projectName = "";
        protected List<TestFlowResultDtlModel> _rstLst = null;
        protected string _rtnMsg = "";
        protected string _sGUIDForTestBatchNo = "";
        protected List<TestFlowCaseModel> _tcl = null;
        protected string _testLogConnection = "";
        protected string _testResult = "";

        protected Dictionary<string, TestFlowCaseModel> _caseMap = null;
        protected Dictionary<string, string> _KVMap = null;

        public TestControllerCore(string p_processGrp, string p_projectName, string p_sGUIDForTestBatchNo, string p_testLogConnection) {
            _processGrp = p_processGrp;
            _projectName = p_projectName;
            _sGUIDForTestBatchNo = p_sGUIDForTestBatchNo;
            _testLogConnection = p_testLogConnection;
            _KVMap = new Dictionary<string, string>();
        }

        protected virtual void onSetCaseList() {
            ;
        }

        protected bool HasKVMapValue(string p_key) {
            string str = "";
            if (_KVMap.TryGetValue(p_key, out str)) {
                return true;
            }

            return false;
        }

        protected void SetKVMapStr(string p_key, string p_value) {
            _KVMap[p_key] = p_value;
        }

        protected string GetKVMapStr(string p_key) {
            string str = "";
            if (_KVMap.TryGetValue(p_key, out str)) {
                return str;
            }

            return "";
        }

        protected void SetKVMapInt(string p_key, int p_value) {
            _KVMap[p_key] = p_value.ToString();
        }

        protected int GetKVMapInt(string p_key) {
            string str = "";
            if (_KVMap.TryGetValue(p_key, out str)) {
                try {
                    int value = Int32.Parse(str);
                    return value;
                } catch (FormatException e) {
                    return 0;
                }
            }

            return 0;
        }

        public List<TestFlowCaseModel> getProcessCaseList() {
            return _tcl;
        }

        public bool setCaseList(bool isAssert, List<TestFlowCaseModel> p_lst) {
            onSetCaseList();
            _rstLst = new List<TestFlowResultDtlModel>();
            _terminate = false;

            if (p_lst.Any(x => x.wProcessGrp == _processGrp)) {
                _caseMap = new Dictionary<string, TestFlowCaseModel>();
                _dtStart = DateTime.Now;
                _isContinue = true;
                _iTestCaseSeqNo = 1;
                _rtnMsg = "";
                _tcl = p_lst.Where(w => w.wProcessGrp == _processGrp && w.wStep > 0).OrderBy(s => s.wStep).ToList();
                _testResult = "";

                foreach (TestFlowCaseModel t in _tcl) {
                    string keyUq = (t.wAction + ":" + t.wMethod).ToLower();
                    string key = keyUq + "@" + t.wStep;
                    _caseMap[keyUq] = t;
                    _caseMap[key] = t;
                }

                return true;
            }

            _terminate = true;
            Stopwatch sw = Stopwatch.StartNew();
            string msg = "No insert records for testing.";
            _rstLst.Add(Func.AddToTestFlowResult(null, _sGUIDForTestBatchNo, sw, 1, null, msg, true));
            if (isAssert) Assert.Fail(msg);
            return false;
        }

        public bool stepFinish(bool isAssert) {
            if (_testResult == "Fail") {
                if (isAssert) Assert.Fail(_rtnMsg);
                return false;
            }

            if (isAssert) Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
            return true;
        }

        public bool stepDataCompare() {
            return runStep("Set", "DataCompare", 0);
        }

        public bool stepSetFlowTestTranDel() {
            return runStep("Set", "SetFlowTestTranDel", 0);
        }

        public List<TestFlowResultDtlModel> getRstLst() {
            return _rstLst;
        }

        protected virtual string getSetKeyJsonStr() {
            //  return JsonConvert.SerializeObject(_setKey);
            return "";
        }

        protected virtual bool onRunStep(string p_key, ref TestFlowCaseModel p_t, ref object rtnList, ref string rtnMsg) {
            return true;
        }

        public bool runStep(string p_type, string p_name, int p_step) {
            if (_terminate) {
                return false;
            }

            string currTestRst = "";
            int rtnErrCode = 0;
            object rtnList = null;
            string rtnMsg = "";
            Stopwatch sw = Stopwatch.StartNew();

            string keyUq = (p_type + ":" + p_name).ToLower();
            string key = keyUq + "@" + p_step;
            TestFlowCaseModel t = null;
            if (!_caseMap.TryGetValue(key, out t)) {
                if (!_caseMap.TryGetValue(keyUq, out t)) {
                    Console.WriteLine("-- Test Message -- runStep not found : " + keyUq);
                    return false;
                }
            }

            //  If testing feature steps only
            //  return true;

            try {
                if (keyUq == "Set:DataCompare".ToLower()) {
                    Func.DataCompare(_sGUIDForTestBatchNo, t, getSetKeyJsonStr(), _isContinue, _testLogConnection, _projectName, ref rtnMsg);
                } else if (keyUq == "Set:SetFlowTestTranDel".ToLower()) {
                    Func.SetFlowTestTranDel(_sGUIDForTestBatchNo, t.RowID, t, _testLogConnection, ref rtnMsg);
                } else if (!onRunStep(keyUq, ref t, ref rtnList, ref rtnMsg)) {
                    Console.WriteLine("-- Test Message -- unknown runStep : " + keyUq);
                }

                TestFlowResultDtlModel testResultDtlModel = Func.AddToTestFlowResult(rtnList, _sGUIDForTestBatchNo, sw, _iTestCaseSeqNo, t, rtnMsg, false, null, _rstLst);
                if (testResultDtlModel.wTestResult == "Fail") {
                    currTestRst = "Fail";
                    _rtnMsg = testResultDtlModel.wMsg;
                }
            } catch (Exception _ex) {
                TestFlowResultDtlModel testResultDtlModel = Func.AddToTestFlowResult(rtnList, _sGUIDForTestBatchNo, sw, _iTestCaseSeqNo, t, _ex.Message, true, null, _rstLst);
                currTestRst = "Fail";
                _isContinue = false;
                _rtnMsg = testResultDtlModel.wMsg;
            }

            if (currTestRst != "") _testResult = currTestRst;
            Func.SetKeyFlowTran(_sGUIDForTestBatchNo, t.RowID, t, getSetKeyJsonStr(), _projectName, _testLogConnection, ref rtnErrCode, ref rtnMsg);
            _iTestCaseSeqNo++;

            if (currTestRst == "Fail") {
                Console.WriteLine("-- Test Message -- fail result found after " + keyUq);
                Console.WriteLine("-- Test Message -- wTestBatchID = '" + _sGUIDForTestBatchNo + "';");
                return false;
            }

            return true;
        }

    }

    public class FlowTestCore {

        protected ITestController _ctrl = null;
        protected string _processGrp = "";
        private bool _runFinishWhenFail = false;

        protected DateTime __dtTestStartTime;
        protected string __projectName = "";
        protected string __sGUIDForTestBatchNo = null;
        protected List<TestFlowCaseModel> __testCaseList = null;
        protected string __testLogConnection = "";
        protected string __testProcessID = null;
        protected List<TestFlowResultDtlModel> __testResultList = null;

        protected virtual void onSetup() {
            ;
        }

        [OneTimeSetUp]
        public void Setup() {
            try {
                __testLogConnection = System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString;

                onSetup();

                if (__testResultList == null)
                    __testResultList = new List<TestFlowResultDtlModel>();

                string env = System.Configuration.ConfigurationManager.AppSettings["TEST_ENVIRONMENT"];
                Console.WriteLine("-- Test Message -- env : " + env);

                UnitTest.Global.TestInfo.Init(ref __testProcessID, ref __sGUIDForTestBatchNo, ref __dtTestStartTime, __projectName);

            } catch (Exception ex) {

                throw;
            }
        }

        protected void runSetFlowTestTranDel(string p_processGrp, string p_batchNo) {
            _processGrp = p_processGrp;
            __sGUIDForTestBatchNo = p_batchNo;
            __testLogConnection = System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString;
            List<TestFlowCaseModel> tcl = __testCaseList.Where(w => w.wProcessGrp == _processGrp && w.wStep > 0).OrderBy(s => s.wStep).ToList();
            foreach (TestFlowCaseModel t in tcl) {
                if (t.wMethod == "SetFlowTestTranDel") {
                    string rtnMsg = "";
                    Func.SetFlowTestTranDel(__sGUIDForTestBatchNo, t.RowID, t, __testLogConnection, ref rtnMsg);
                }
            }
        }

        protected virtual ITestController createCtrl() {
            return null;
        }

        protected bool safeStep(bool p_val) {
            if (p_val) return true;

            if (_runFinishWhenFail) stepFinish();

            return false;
        }

        public void SetFlowTest(string p_processGrp) {
            _processGrp = p_processGrp;
            _ctrl = createCtrl();
            if (_ctrl.setCaseList(true, __testCaseList)) {
                List<TestFlowCaseModel> tcl = _ctrl.getProcessCaseList();
                foreach (TestFlowCaseModel t in tcl) {
                    _ctrl.runStep(t.wAction, t.wMethod, t.wStep);
                }
                _ctrl.stepFinish(true);
            }
            __testResultList = _ctrl.getRstLst();
        }

        [OneTimeTearDown]
        public void AfterAllTest() {
            //Save result to DB.
            Func.SaveTestFlowResult(__dtTestStartTime, __testResultList, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount, __testLogConnection, __testProcessID);
            Func.SaveTestFlowResultDtlCall(__testResultList);
        }

        public bool stepStart(string p_processGrp, bool p_runFinishWhenFail) {
            _processGrp = p_processGrp;
            _runFinishWhenFail = p_runFinishWhenFail;
            _ctrl = createCtrl();
            return _ctrl.setCaseList(false, __testCaseList);
        }

        public bool stepDataCompare() {
            return safeStep(_ctrl.stepDataCompare());
            //return _ctrl.stepDataCompare();
        }

        public bool stepFinish() {
            if (!_ctrl.stepSetFlowTestTranDel()) return false;

            if (!_ctrl.stepFinish(false)) return false;

            __testResultList = _ctrl.getRstLst();
            AfterAllTest();
            return true;
        }

    }

}
