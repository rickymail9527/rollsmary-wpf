using NUnit.Framework;
using Newtonsoft.Json;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Diagnostics;
//using RollsMaryPokerWebApiInfo = RollsMary.WebAPI.POKER.Info.DataAccessObject;
using RollsMaryPokerInfo = RollsMary.Data.Infos.Poker.PokerInfo;
using RollsMaryRollingInfo = RollsMary.Data.Infos.Rolling.RollingInfo;
using RollsMarySMSInfo = RollsMary.Data.Infos.SMS.SMSInfo;
using RollsMaryQueueInfo = RollsMary.Queue.Infos.QueueInfo;
using RollsMaryBaseInfo = RollsMary.Data.Infos.Base.BaseInfo;

using RollsMary.Data.RequestModels.Poker;
//using RollsMary.WebAPI.POKER.Models.RequestModels;
//using RollsMary.WebAPI.POKER.Models.ResponseModels;
using RollsMary.Data.RequestModels.Base;
using RollsMary.Data.DataContext.BaseContext;
using RollsMary.Data.DataContext;
using RollsMary.Data.RequestModels.Rolling;
using RollsMary.Data.DataContext.RollingContext;
using System.Xml.Linq;
using RollsMary.Data.RequestModels.SMS;
using RollsMary.Data.DataContext.SMSContext;
using RollsMary.Queue.Infos;
using RollsMary.Queue.DataContext;
using RollsMary.Queue.CRM;

namespace RollsMary.Data.FlowTests {
    [TestFixture()]
    public class SMSFlowTests {
        private List<TestFlowCaseModel> __testCaseList = null;
        //  private DataAccessObject __webapiInfo = null;
        private RollsMaryPokerInfo __pokerInfo = new RollsMaryPokerInfo();
        private RollsMaryRollingInfo __rollingInfo = new RollsMaryRollingInfo();
        private RollsMarySMSInfo __smsInfo = new RollsMarySMSInfo();
        private RollsMaryBaseInfo __baseInfo = new RollsMaryBaseInfo();

        private string __testLogConnection = "";
        private string __projectName = "RollsMary";

        private List<TestFlowResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;

        [OneTimeSetUp]
        public void Setup() {
            try {
                __testLogConnection = System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString;
                UnitTest.Data.Repository.InitRepository("ROLLSMARY");
                UnitTest.Data.Repository.InitRepository("ROLLSMARYRPT");
                UnitTest.Data.Repository.InitRepository("SUNERP");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetFlowTestQueryList("ROLLSMARY");
                }


                if (__testresultlist == null)
                    __testresultlist = new List<TestFlowResultDtlModel>();

                RollsMary.UnitTest.Global.TestInfo.Init(ref __testProcessID, ref __sGUIDForTestBatchNo, ref __dtTestStartTime, "Rollsmary");

            } catch (System.Exception ex) {

                throw;
            }
        }
     
        [Test()]
        public void SetSmsIOUTranTest() {
            /*
             * RollsMaryQueueInfo _queueInfo = new RollsMaryQueueInfo();
            DateTime? _currApiLogDateTime = null;
            List<GetApiLogQueueResult> _dataList = new List<GetApiLogQueueResult>();
            _dataList =_queueInfo.GetApiLogQueue("CRM,SMS_UO,SMS_SUNSMS, SMS_INTERNAL,UOAPP", "CALI_API,SMARTAPI", null, ref _currApiLogDateTime);

            Queue.ApiProcess _apiProcess = new Queue.ApiProcess();
            GetApiLogQueueResult _data = new GetApiLogQueueResult();
            if (_dataList != null && _dataList.Count()> 0) {
                _data = _dataList.Where(q => q.wReferRID == 10000000137633).FirstOrDefault();
                if (_data != null) {
                    _apiProcess.CallApi(_data);
                }
            }*/
            SetFlowTest("SetSmsIOUTran");
        }

        public void SetFlowTest(string pProcessGrp) {
            if (__testCaseList.Any(x => x.wProcessGrp == pProcessGrp)) {
                List<TestFlowCaseModel> _tcl = __testCaseList.Where(w => w.wProcessGrp == pProcessGrp && w.wStep > 0).OrderBy(s => s.wStep).ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                string refKey = "";
                long refRID = 0;
                bool _isContinue = true;
                string _agentLockToken = "";
                long _agentLockRID = 0;
                string _guid = "";

                TestSetPokerKeyModel _setKey = new TestSetPokerKeyModel {
                    AgentCodeIn = "",
                    PokerTranRID = 0,
                    RefNo = "",
                    CentreApprRID = 0,
                    PokaiAppRID = "",
                    TableRID = 0,
                    PokerTranAgentRollRID = 0,
                    PokerAgentRollRID = 0,
                    RollTranNo = "",
                    RollingCentreBatchGuid = "",
                    RollingCentreRefNo = "",
                    RollingGuid = "",
                    RollingRID = 0,
                    RefRID = 0,
                    CentreGuid = ""
                };
              
                SetTransferCentreRt _transferCentreRt = new SetTransferCentreRt();
                List<SetTransferCentreResult> _transferCentreRp = new List<SetTransferCentreResult>();
                foreach (TestFlowCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnList = null;
                    //long _dummyValue = 0;
                    //string _tmpStr = "";
                                     
                    try {
                        if (_t.wAction == "Set" && _t.wMethod == "SetAgentLock") {
                            SetAgentLock(_t, ref _agentLockToken, ref _agentLockRID, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTransferCentre") {
                            SetTransferCentre(_t, ref refKey, ref refRID, ref _guid, ref _rtnList, ref _rtnMsg);
                            if (_rtnMsg == "OK") {
                                _setKey.RefRID = refRID;
                                _setKey.CentreGuid = _guid;
                            } else {
                                _isContinue = false;
                            }
                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTransferSMS" && _isContinue) {
                            SetTransferSMSRt _rt = JsonConvert.DeserializeObject<SetTransferSMSRt>(_t.wParams);
                            List<Share.Models.SMS.SMSResultModel> _rp = new List<Share.Models.SMS.SMSResultModel>();
                          
                            _rt.pRowID = _setKey.RefRID;
                            _rt.pGuid = _setKey.CentreGuid;

                            if (_rt.pRowID > 0) {
                                SetTransferSMS(_t, _rt, ref _rp, ref _rtnList, ref _rtnMsg);
                                if (_rtnMsg == "OK") {
                                    _setKey.RefRID = refRID;
                                } else {
                                    _t.wRtnErrCode = 999;
                                    _t.wRtnMsg = _rtnMsg;
                                    _isContinue = false;
                                }
                            } else {
                                _rtnMsg = "Missing RowID";
                                _rtnList = _rtnMsg;
                                _t.wRtnErrCode = 999;
                                _t.wRtnMsg = _rtnMsg;
                                _isContinue = false;
                            }
                            
                        } else if (_t.wAction == "Set" && _t.wMethod == "DataCompare") {
                            Func.DataCompare(__sGUIDForTestBatchNo, _t, JsonConvert.SerializeObject(_setKey), _isContinue, __testLogConnection, __projectName, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTestFlowTranDel") {
                            Func.SetTestFlowTranDel(__sGUIDForTestBatchNo, _t.RowID, _t, __testLogConnection, ref _rtnMsg);
                        }

                        TestFlowResultDtlModel _testResultDtlModel = Func.AddToTestFlowResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestFlowResultDtlModel _testResultDtlModel = Func.AddToTestFlowResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
                        _isContinue = false;
                        rtnMsg = _testResultDtlModel.wTestResultMessage;
                    }
                    iTestCaseSeqNo++;
                }

                if (TestResult == "Fail") {
                    Assert.Fail(rtnMsg);
                } else {
                    Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
                }

            } else {
                Stopwatch _sw = Stopwatch.StartNew();
                string msg = "No insert record into RollsMary_TestFlow table for testing.";
                __testresultlist.Add(Func.AddToTestFlowResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }
        private void SetAgentLock(TestFlowCaseModel pTestCase, ref string pToken, ref long pRefRID, ref object pRtnList, ref string pRtnMsg) {
            int? _rtnErrorCode = 0;
            string _rtnMsg = "";
            string _token = "";
            long _refRID = 0;
            SetAgentLockRt _rt = JsonConvert.DeserializeObject<SetAgentLockRt>(pTestCase.wParams);

            if (_rt != null && pToken == "") {
                 _token = Guid.NewGuid().ToString();
                _rt.pAgentLockData.ForEach(fe => fe.wToken = _token);
                pToken = _token;                
            } else {
                _token = pToken;
                _refRID = pRefRID;
                _rt.pAgentLockData.ForEach(fe => fe.wToken = _token);
                _rt.pAgentLockData.ForEach(fe => fe.RowID = _refRID);

            }

            List<SetAgentLockResult> _rp = __baseInfo.SetAgentLock(_rt, ref _rtnErrorCode, ref _rtnMsg);

            if (_rtnErrorCode == 0) {                
                if (_rp != null && _rp.Count > 0) {
                    pRefRID = (long)_rp.Select(s => s.RowID).FirstOrDefault();
                    pTestCase.wRtnErrCode = 0;
                    pTestCase.wRtnMsg = "OK";
                } else {
                    pTestCase.wRtnErrCode = _rtnErrorCode;
                    pTestCase.wRtnMsg = _rtnMsg;
                }
                pRtnList = _rp;

            } else {
                pTestCase.wRtnErrCode = _rtnErrorCode;
                pTestCase.wRtnMsg = _rtnMsg;
            }
            pRtnMsg = pTestCase.wRtnMsg;
        }

        private void SetTransferCentre(TestFlowCaseModel pTestCase, ref string pRefKey, ref long pRefRID, ref string pGuid, ref object pRtnList, ref string pRtnMsg) {
            int? _rtnErrorCode = 0;
            string _rtnMsg = "";
           
            SetTransferCentreRt _rt = JsonConvert.DeserializeObject<SetTransferCentreRt>(pTestCase.wParams);
            pGuid = _rt.pGUID;
            List<SetTransferCentreResult> _rp = __baseInfo.SetTransferCentre(_rt, ref pGuid, ref _rtnErrorCode, ref _rtnMsg);

            if (_rtnErrorCode == 0) {
                pRefKey = _rt.pTransferModel.wAgentCodeIn;

                if (_rp != null && _rp.Count > 0) {
                    SetTransferCentreResult _rc = _rp.FirstOrDefault();
                    pRefRID = (long)_rc.RowID;                   
                    pTestCase.wRtnErrCode = 0;
                    pTestCase.wRtnMsg = "OK";
                } else {
                    pTestCase.wRtnErrCode = _rtnErrorCode;
                    pTestCase.wRtnMsg = _rtnMsg;                 
                }
                pRtnList = _rp;
                
            } else {
                pTestCase.wRtnErrCode = _rtnErrorCode;
                pTestCase.wRtnMsg = _rtnMsg;
            }
            pRtnMsg = pTestCase.wRtnMsg;
        }

        private void SetTransferSMS(TestFlowCaseModel pTestCase, SetTransferSMSRt pRt, ref List<Share.Models.SMS.SMSResultModel> pRp, ref object pRtnList, ref string pRtnMsg) {
            //int? _rtnErrorCode = 0;
            string _rtnMsg = "";
            pRp = __smsInfo.SetTransferSMS(pRt, ref _rtnMsg);

            if (_rtnMsg == "") {
                pRtnList = pRp;
                pTestCase.wRtnErrCode = 0;
                pTestCase.wRtnMsg = "OK";
            } else {
                pTestCase.wRtnErrCode = 9999;
                pTestCase.wRtnMsg = _rtnMsg;
            }
            pRtnMsg = pTestCase.wRtnMsg;
        }

        [OneTimeTearDown]
        public void AfterAllTest() {
            //Save result to DB.
            Func.SaveTestFlowResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount, __testLogConnection, __testProcessID);

        }
    }

}
