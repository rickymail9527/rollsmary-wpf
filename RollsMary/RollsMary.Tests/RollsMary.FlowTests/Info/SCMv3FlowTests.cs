using NUnit.Framework;
using Newtonsoft.Json;
using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Diagnostics;
using RollsMarySCMWebApiInfo = RollsMary.WebAPI.SCM.Info.DataAccessObject;
using RollsMaryTelebetInfo = RollsMary.Data.Infos.Telebet.TelebetInfo;
using RollsMaryBaseInfo = RollsMary.Data.Infos.Base.BaseInfo;
using RollsMaryStoreInfo = RollsMary.Data.Infos.Store.StoreInfo;
using RollsMaryRollingInfo = RollsMary.Data.Infos.Rolling.RollingInfo;
using RollsMary.WebAPI.SCM.Models.RequestModels.V3;
using RollsMary.WebAPI.SCM.Models.ResponseModels.V3;
using RollsMary.Data.DataContext.TelebetContext;
using RollsMary.Share.WebAPI.Helper;
using RollsMary.Share.WebAPI.Resources;
using RollsMary.Data.RequestModels.Telebet;
using RollsMary.Data.RequestModels.Base;
using RollsMary.Data.DataContext.BaseContext;
using RollsMary.Data.RequestModels.Store;
using RollsMary.Data.DataContext.SUNERP.TelebetContext;
using RollsMary.Data.RequestModels.Rolling;
using RollsMary.Data.DataContext.RollingContext;
using RollsMary.Data.FlowTests.Models;
using System.Transactions;

namespace RollsMary.Data.FlowTests {
    [TestFixture()]
    public class SCMv3FlowTests {
        private List<TestFlowCaseModel> __testCaseList = null;
        //  private DataAccessObject __webapiInfo = null;
        private RollsMarySCMWebApiInfo __scmWebApiInfo = new RollsMarySCMWebApiInfo();
        private RollsMaryTelebetInfo __telebetInfo = new RollsMaryTelebetInfo();
        private RollsMaryBaseInfo __baseInfo = new RollsMaryBaseInfo();
        private RollsMaryStoreInfo __storeInfo = new RollsMaryStoreInfo();
        private RollsMaryRollingInfo __rollingInfo = new RollsMaryRollingInfo();
        private string __testLogConnection = "";
        private string __SUNERPConnection = "";
        private string __projectName = "RollsMary";

        private List<TestFlowResultDtlModel> __testresultlist = null;
        DateTime __dtTestStartTime;
        string __sGUIDForTestBatchNo = null;
        string __testProcessID = null;

        [OneTimeSetUp]
        public void Setup() {
            try {
                __testLogConnection = System.Configuration.ConfigurationManager.ConnectionStrings["UnitTest.Data.Properties.Settings.UnitTestConnectionString"].ConnectionString;
                __SUNERPConnection = System.Configuration.ConfigurationManager.ConnectionStrings["SUNERPConnectionString"].ConnectionString;

                UnitTest.Data.Repository.InitRepository("ROLLSMARY");
                UnitTest.Data.Repository.InitRepository("ROLLSMARYRPT");
                UnitTest.Data.Repository.InitRepository("SUNERP");

                if (__testCaseList == null) {
                    __testCaseList = UnitTest.Data.Repository.GetFlowTestQueryList("ROLLSMARY");
                }

                if (__scmWebApiInfo == null)
                    __scmWebApiInfo = new RollsMarySCMWebApiInfo();



                if (__testresultlist == null)
                    __testresultlist = new List<TestFlowResultDtlModel>();

                RollsMary.UnitTest.Global.TestInfo.Init(ref __testProcessID, ref __sGUIDForTestBatchNo, ref __dtTestStartTime, "Rollsmary");

            } catch (System.Exception ex) {

                throw;
            }
        }

        [Test()]
        public void SetCustomerFundInTest() {
            SetFlowTest("SetCustomerFundIn");

            /*if (__testCaseList.Any(x => x.wProcessGrp == "SetCustomerFundIn")) {
                List<TestFlowCaseModel> _tcl = __testCaseList.Where(w => w.wProcessGrp == "SetCustomerFundIn" && w.wStep > 0).OrderBy(s => s.wStep).ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                string refKey = "";
                //long _refTestRID = 0;
                long _refFundInRID = 1;
                long _dtlRtn = 0;
                string _guid = "";
                long _admissionID = 0;
                decimal _requestAmt = 0;
                decimal _curPointBal = 0;
                string _agentCodeIn = "";
                long _scm_AssignRID = 0;
                //string _applyKey = "";
                bool _isContinue = true;
                TestSetKeyModel _setKey = new TestSetKeyModel();


                SetTransferCentreRt _transferCentreRt = new SetTransferCentreRt();
                List<SetTransferCentreResult> _transferCentreRp = new List<SetTransferCentreResult>();
                foreach (TestFlowCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = 0;
                    int _rtnErrorCode = 0;
                    string _rtnErrMsg = null;
                    bool _status = false;

                    //string _sGUID = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnList = null;
                    long _dummyValue = 0;

                    try {
                        if (_t.wAction == "Set" && _t.wMethod == "NewTelebetCustomer" && _isContinue) {
                            NewTelebetCustomer(_t, ref refKey, ref _rtnList, ref _rtnMsg);
                        } else if (_t.wAction == "Set" && _t.wMethod == "EditCustPoint" && refKey != "" && _isContinue) {
                            EditCustPoint(_t, refKey, ref _rtnList, ref _curPointBal, ref _rtnMsg);
                        } else if (_t.wAction == "Set" && _t.wMethod == "SetCustomerLoginPw" && refKey != "" && _isContinue) {
                            SetCustomerLoginPw(_t, ref refKey, ref _rtnList, ref _rtnMsg);
                        } else if (_t.wAction == "Set" && _t.wMethod == "TelebetFundInRequest" && refKey != "" && _isContinue) {
                            TelebetFundInRequest(_t, Convert.ToInt64(refKey), ref _admissionID, ref _requestAmt, ref _agentCodeIn, ref _scm_AssignRID, ref _refFundInRID, ref _dtlRtn, ref _rtnList, ref _rtnMsg);
                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTransferCentre" && refKey != "" && _refFundInRID > 0 && _dtlRtn > 0 && _isContinue) {
                            SetTransferCentre(_t, refKey, _dtlRtn, ref _guid, ref _transferCentreRt, ref _dummyValue, ref _dummyValue, ref _dummyValue, ref _dummyValue, ref _rtnList, ref _rtnMsg);
                        } else if (_t.wAction == "Set" && _t.wMethod == "TeleBetApprovalFundInComplete" && _refFundInRID > 0 && _dtlRtn > 0 && _transferCentreRt != null && _isContinue) {
                            TeleBetApprovalFundInComplete(_t, _refFundInRID, ref _rtnList, _transferCentreRt, ref _rtnMsg);
                        } else if (_t.wAction == "Set" && _t.wMethod == "SyncGameHistory" && _refFundInRID > 0 && _dtlRtn > 0 && _isContinue) {
                            SyncGameHistory(_t, _admissionID, _refFundInRID, _requestAmt, 0, ref _rtnList, ref _rtnMsg);
                        } else if (_t.wAction == "Set" && _t.wMethod == "TelebetExit" && _refFundInRID > 0 && _dtlRtn > 0 && _isContinue) {
                            TelebetExit(_t, _admissionID, ref _rtnList, ref _rtnMsg);
                        } else if (_t.wAction == "Set" && _t.wMethod == "DataCompare") {

                            string _applyKey = "{\"wAgentCodeIn\":\"" + _agentCodeIn + "\"," +
                                       "\"wCustomerRID\":" + (refKey == "" ? "-1" : refKey) + "," +
                                       "\"wAdmissionID\":" + _admissionID.ToString() + "," +
                                       "\"wAdmissionIDAssign\":\"-999\"," +
                                       "\"wSCM_AssignRID\":\"" + _scm_AssignRID.ToString() + "\"}";

                            _setKey.wAgentCodeIn = _agentCodeIn;
                            _setKey.wCustomerRID = (refKey == "") ? -1 : Convert.ToInt64(refKey);
                            _setKey.wAdmissionID = _admissionID;
                            _setKey.wAdmissionIDAssign = -999;
                            _setKey.wSCM_AssignRID = _scm_AssignRID;

                            string _testapplyKey = JsonConvert.SerializeObject(_setKey);

                            DataCompare(__sGUIDForTestBatchNo, _t, _applyKey, _isContinue, __testLogConnection, __projectName, ref _rtnMsg);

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
            }*/
        }

        [Test()]
        public void SetCustomerFundInWalletTest() {
            SetFlowTest("SetCustomerFundInWallet");

            /*if (__testCaseList.Any(x => x.wProcessGrp == "SetCustomerFundInWallet")) {
                List<TestFlowCaseModel> _tcl = __testCaseList.Where(w => w.wProcessGrp == "SetCustomerFundInWallet" && w.wStep > 0).OrderBy(s => s.wStep).ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                string refKey = "";
                long _refTestRID = 0;
                long _refFundInRID = 0;
                long _easyBetFundInRID = 0;
                long _dtlRtn = 0;
                string _guid = "";
                string _cashoutGuid = "";
                long _admissionID = 0;
                long _admissionIDTo = 0;
                decimal _requestAmt = 0;
                decimal _curPointBal = 0;
                long _walletTranRID = 0;
                string _agentCodeIn = "";
                //  string _applyKey = "";
                long _scm_AssignRID = 0;
                bool _isContinue = true;
                long _customerRID_Chip = 0;
                long _chipRID_Wallet = -999;

                SetTransferCentreRt _transferCentreRt = new SetTransferCentreRt();

                List<SetTransferCentreResult> _transferCentreRp = new List<SetTransferCentreResult>();

                foreach (TestFlowCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = 0;
                    int _rtnErrorCode = 0;
                    string _rtnErrMsg = null;
                    bool _status = false;


                    //string _sGUID = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnList = null;
                    long _dummyValue = 0;

                    try {
                        if (_t.wAction == "Set" && _t.wMethod == "NewTelebetCustomer" && _isContinue) {
                            NewTelebetCustomer(_t, ref refKey, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetCustomerLoginPw" && refKey != "" && _isContinue) {
                            SetCustomerLoginPw(_t, ref refKey, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetProcessTelebetWalletTran" && refKey != "" && _isContinue) {
                            SetProcessTelebetWalletTran(_t, "", "", 0, ref _agentCodeIn, ref _walletTranRID, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTransferCentre" && refKey != "" && _walletTranRID > 0 && _isContinue) {
                            SetTransferCentre(_t, refKey, _dtlRtn, ref _guid, ref _transferCentreRt, ref _walletTranRID, ref _dummyValue, ref _customerRID_Chip, ref _dummyValue, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetProcessTelebetWalletTranUpdate" && _guid != "" && _walletTranRID > 0 && _isContinue) {
                            SetProcessTelebetWalletTranUpdate(_t, _guid, ref _walletTranRID, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "telebetAssignPoint" && refKey != "" && _isContinue) {
                            TelebetAssignPoint(_t, Convert.ToInt64(refKey), ref _admissionID, ref _scm_AssignRID, ref _refFundInRID, ref _rtnList, ref _rtnMsg);
                        } else if (_t.wAction == "Set" && _t.wMethod == "syncGameHistory" && refKey != "" && _refFundInRID > 0 && _admissionID > 0 && _isContinue) {
                            SyncGameHistory(_t, 0, _refFundInRID, 0, 0, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "telebetFundInFromEasyBet" && refKey != "" && _refFundInRID > 0 && _isContinue) {
                            telebetFundInFromEasyBet(_t, ref _admissionIDTo, ref _easyBetFundInRID, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "syncGameHistoryOther" && refKey != "" && _refFundInRID > 0 && _admissionID > 0 && _isContinue) {
                            SyncGameHistory(_t, 0, _easyBetFundInRID, 0, 0, ref _rtnList, ref _rtnMsg);
                        } else if (_t.wAction == "Set" && _t.wMethod == "syncGameHistoryOnBet" && refKey != "" && _easyBetFundInRID > 0 && _admissionIDTo > 0 && _isContinue) {
                            SyncGameHistory(_t, 0, _easyBetFundInRID, 0, 0, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "TelebetExit" && _refFundInRID > 0 && _admissionIDTo > 0 && _isContinue) {
                            TelebetExit(_t, _admissionIDTo, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTelebetWalletCashout" && _walletTranRID > 0 && _isContinue) {
                            SetTelebetWalletCashout(_t, ref _chipRID_Wallet, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "DataCompare") {
                            string _applyKey = "{\"wAgentCodeIn\":\"" + _agentCodeIn + "\"," +
                                  "\"wCustomerRID\":" + (refKey == "" ? "-1" : refKey) + "," +
                                  "\"wAdmissionID\":" + _admissionID.ToString() + "," +
                                  "\"wAdmissionIDAssign\":\"" + _admissionIDTo.ToString() + "\"," +
                                  "\"wCustomerRID_Chip\":\"" + _customerRID_Chip.ToString() + "\"," +
                                  "\"wChipRID_Wallet\":\"" + _chipRID_Wallet.ToString() + "\"," +
                                  "\"wSCM_AssignRID\":\"" + _scm_AssignRID.ToString() + "\"}";
                            DataCompare(__sGUIDForTestBatchNo, _t, _applyKey, _isContinue, __testLogConnection, __projectName, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTestFlowTranDel") {
                            _rtnErrCode = 0;
                            _rtnErrMsg = "";
                            Func.SetTestFlowTranDel(__sGUIDForTestBatchNo, _t.RowID, _t, __testLogConnection, ref _rtnMsg);
                            Func.RecalTelebetWalletBal_ByAgentCodeIn(__SUNERPConnection, _agentCodeIn, ref _rtnList, ref _rtnMsg);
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
            }*/
        }

        [Test()]
        public void SetCustomerFundInEasyBetTest() {
            SetFlowTest("SetCustomerFundInEasyBet");
            /*if (__testCaseList.Any(x => x.wProcessGrp == "SetCustomerFundInEasyBet")) {
                List<TestFlowCaseModel> _tcl = __testCaseList.Where(w => w.wProcessGrp == "SetCustomerFundInEasyBet" && w.wStep > 0).OrderBy(s => s.wStep).ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                string refKey = "";
                //long _refTestRID = 0;
                long _refFundInRID = 0;
                long _easyBetFundInRID_Member = 0;
                long _propsChipTranRID = 0;
                long _chipTranRID = 0;
                string _guid = "";
                string _guid_Member = "";
                //long _admissionID = 0;

                long _admissionID_Member = 0;
                long _walletRID = 0;

                string _agentCodeIn = "";
                long? _rtnRollTranDtlRID = 0;
                long? _rtnRollTranRID = 0;
                //string _applyKey = "";
                string _admissionIDTo = "-999";
                string _scm_AssignRID = "";
                string _rollGuid = "";
                bool _isContinue = true;

                SetTransferCentreRt _transferCentreRt = new SetTransferCentreRt();

                List<SetTransferCentreResult> _transferCentreRp = new List<SetTransferCentreResult>();

                foreach (TestFlowCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = 0;
                    int _rtnErrorCode = 0;
                    string _rtnErrMsg = null;
                    bool _status = false;
                    string _tmpStr = "";

                    //string _sGUID = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnList = null;
                    decimal _tmpValue = 0;
                    long _dummyValue = 0;

                    try {
                        if (_t.wAction == "Set" && _t.wMethod == "NewTelebetCustomer" && _isContinue) {
                            NewTelebetCustomer(_t, ref refKey, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetCustomerLoginPw" && refKey != "" && _isContinue) {
                            SetCustomerLoginPw(_t, ref refKey, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "EditCustPoint" && refKey != "" && _isContinue) {
                            EditCustPoint(_t, refKey, ref _rtnList, ref _tmpValue, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetPropsChipTran" && refKey != "" && _isContinue) {
                            SetPropsChipTran_Telebet(_t, ref _propsChipTranRID, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTransferCentre" && refKey != "" && _propsChipTranRID > 0 && _isContinue) {
                            SetTransferCentre(_t, refKey, 0, ref _guid, ref _transferCentreRt, ref _dummyValue, ref _dummyValue, ref _dummyValue, ref _chipTranRID, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetPropsChipTranUpdate" && _guid != "" && _propsChipTranRID > 0 && _chipTranRID > 0 && _isContinue) {
                            SetPropsChipTran(_t, _propsChipTranRID, _chipTranRID, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "ERollTranRecordInsertXML" && _guid != "" && _propsChipTranRID > 0 && _chipTranRID > 0 && _isContinue) {
                            ERollTranRecordInsertXML(_t, ref _rollGuid, ref _rtnRollTranDtlRID, ref _rtnRollTranRID, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetAgentFollowForMDClient" && _rtnRollTranRID > 0 && _isContinue) {
                            SetAgentFollowForMDClient(_t, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "PropsChipFundIn" && _rtnRollTranRID > 0 && _isContinue) {
                            PropsChipFundIn(_t, _propsChipTranRID, (long)_rtnRollTranRID, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "EasybetFundInRequest" && refKey != "" && _isContinue) {
                            EasybetFundInRequest(_t, Convert.ToInt64(refKey), ref _admissionID_Member, ref _scm_AssignRID, ref _agentCodeIn,  ref _easyBetFundInRID_Member, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetProcessTelebetWalletTran" && refKey != "" && _isContinue) {
                            SetProcessTelebetWalletTran(_t, "", "", _easyBetFundInRID_Member, ref _tmpStr, ref _walletRID, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTransferCentreMember" && refKey != "" && _easyBetFundInRID_Member > 0 && _walletRID > 0 && _isContinue) {
                            SetTransferCentre(_t, refKey, 0, ref _guid_Member, ref _transferCentreRt, ref _walletRID, ref _easyBetFundInRID_Member, ref _dummyValue, ref _chipTranRID, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "TeleBetApprovalFundInComplete" && _easyBetFundInRID_Member > 0 && _isContinue) {
                            TeleBetApprovalFundInComplete(_t, _easyBetFundInRID_Member, ref _rtnList, _transferCentreRt, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "syncGameHistory" && refKey != "" && _easyBetFundInRID_Member > 0 && _admissionID_Member > 0 && _isContinue) {
                            SyncGameHistory(_t, _admissionID_Member, _refFundInRID, 0, _easyBetFundInRID_Member, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "TelebetExit" && _easyBetFundInRID_Member > 0 && _admissionID_Member > 0 && _isContinue) {
                            TelebetExit(_t, _admissionID_Member, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "DataCompare") {
                            string _applyKey = "{\"wAgentCodeIn\":\"" + _agentCodeIn + "\"," +
                                 "\"wCustomerRID\":" + (refKey == "" ? "-1" : refKey) + "," +
                                 "\"wAdmissionID\":" + _admissionID_Member.ToString() + "," +
                                 "\"wAdmissionIDAssign\":\"" + _admissionIDTo.ToString() + "\"," +
                                 "\"wRollGuid\":\"" + _rollGuid + "\"," +
                                 "\"wPropsChipTranRID\":\"" + _propsChipTranRID.ToString() + "\"," +
                                 "\"wSCM_AssignRID\":\"" + _scm_AssignRID.ToString() + "\"}";

                            DataCompare(__sGUIDForTestBatchNo, _t, _applyKey, _isContinue, __testLogConnection, __projectName, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTestFlowTranDel") {
                            //_rtnErrCode = 0;
                            //_rtnErrMsg = "";
                            Func.SetTestFlowTranDel(__sGUIDForTestBatchNo, _t.RowID, _t, __testLogConnection, ref _rtnMsg);
                            Func.RecalTelebetWalletBal_ByAgentCodeIn(__SUNERPConnection, _agentCodeIn, ref _rtnList, ref _rtnMsg);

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
            }*/
        }

        [Test()]
        public void SetCustomerFundInWalletEasyBetTest() {
            SetFlowTest("SetCustomerFundInWalletEasyBet");

            /*if (__testCaseList.Any(x => x.wProcessGrp == "SetCustomerFundInWalletEasyBet")) {
                List<TestFlowCaseModel> _tcl = __testCaseList.Where(w => w.wProcessGrp == "SetCustomerFundInWalletEasyBet" && w.wStep > 0).OrderBy(s => s.wStep).ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                string refKey = "";
                //long _refTestRID = 0;
                long _refFundInRID = 0;
                //  long _easyBetFundInRID = 0;
                long _dtlRtn = 0;
                string _guid = "";
                string _cashoutGuid = "";
                long _admissionID = 0;
                //  long _admissionIDTo = 0;
                // decimal _requestAmt = 0;
                //   decimal _curPointBal = 0;
                long _walletTranRID = 0;
                string _agentCodeIn = "";
                //string _applyKey = "";
                string _rollGuid = "";
                long _scm_AssignRID = 0;
                bool _isContinue = true;

                SetTransferCentreRt _transferCentreRt = new SetTransferCentreRt();

                List<SetTransferCentreResult> _transferCentreRp = new List<SetTransferCentreResult>();

                foreach (TestFlowCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = 0;
                    int _rtnErrorCode = 0;
                    string _rtnErrMsg = null;
                    bool _status = false;
                    long _chipRID_Wallet = -999;

                    //string _sGUID = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnList = null;
                    long _dummyValue = 0;

                    try {
                        if (_t.wAction == "Set" && _t.wMethod == "NewTelebetCustomer" && _isContinue) {
                            NewTelebetCustomer(_t, ref refKey, ref _rtnList, ref _rtnMsg);
                        } else if (_t.wAction == "Set" && _t.wMethod == "SetCustomerLoginPw" && refKey != "" && _isContinue) {
                            SetCustomerLoginPw(_t, ref refKey, ref _rtnList, ref _rtnMsg);
                        } else if (_t.wAction == "Set" && _t.wMethod == "SetProcessTelebetWalletTran" && refKey != "" && _isContinue) {
                            SetProcessTelebetWalletTran(_t, "", "", 0, ref _agentCodeIn, ref _walletTranRID, ref _rtnList, ref _rtnMsg);
                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTransferCentre" && refKey != "" && _walletTranRID > 0 && _isContinue) {
                            SetTransferCentre(_t, refKey, 0, ref _guid, ref _transferCentreRt, ref _walletTranRID, ref _dummyValue, ref _dummyValue, ref _dummyValue, ref _rtnList, ref _rtnMsg);
                        } else if (_t.wAction == "Set" && _t.wMethod == "SetProcessTelebetWalletTranUpdate" && _guid != "" && _walletTranRID > 0 && _isContinue) {
                            SetProcessTelebetWalletTranUpdate(_t, _guid, ref _walletTranRID, ref _rtnList, ref _rtnMsg);
                        } else if (_t.wAction == "Set" && _t.wMethod == "telebetAssignPoint" && refKey != "" && _isContinue) {
                            TelebetAssignPoint(_t, Convert.ToInt64(refKey), ref _admissionID, ref _scm_AssignRID, ref _refFundInRID, ref _rtnList, ref _rtnMsg);
                        } else if (_t.wAction == "Set" && _t.wMethod == "SyncGameHistory" && refKey != "" && _refFundInRID > 0 && _admissionID > 0 && _isContinue) {
                            SyncGameHistory(_t, 0, _refFundInRID, 0, 0, ref _rtnList, ref _rtnMsg);
                        } else if (_t.wAction == "Set" && _t.wMethod == "SyncGameHistoryOnBet" && refKey != "" && _refFundInRID > 0 && _admissionID > 0 && _isContinue) {
                            SyncGameHistory(_t, 0, _refFundInRID, 0, 0, ref _rtnList, ref _rtnMsg);
                        } else if (_t.wAction == "Set" && _t.wMethod == "TelebetExit" && _refFundInRID > 0 && _admissionID > 0 && _isContinue) {
                            TelebetExit(_t, _admissionID, ref _rtnList, ref _rtnMsg);
                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTelebetWalletCashout" && _walletTranRID > 0 && _isContinue) {
                            SetTelebetWalletCashout(_t, ref _chipRID_Wallet, ref _rtnList, ref _rtnMsg);
                        } else if (_t.wAction == "Set" && _t.wMethod == "DataCompare") {
                            string _applyKey = "{\"wAgentCodeIn\":\"" + _agentCodeIn + "\"," +
                                "\"wCustomerRID\":" + (refKey == "" ? "-1" : refKey) + "," +
                                "\"wAdmissionID\":" + _admissionID.ToString() + "," +
                                "\"wAdmissionIDAssign\":\"\"," +
                                "\"wRollGuid\":\"" + _rollGuid + "\"," +
                                "\"wChipRID_Wallet\":\"" + _chipRID_Wallet.ToString() + "\"," +
                                "\"wSCM_AssignRID\":\"" + _scm_AssignRID.ToString() + "\"}";
                            DataCompare(__sGUIDForTestBatchNo, _t, _applyKey, _isContinue, __testLogConnection, __projectName, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTestFlowTranDel") {
                            //_rtnErrCode = 0;
                            //_rtnErrMsg = "";
                            Func.SetTestFlowTranDel(__sGUIDForTestBatchNo, _t.RowID, _t, __testLogConnection, ref _rtnMsg);
                            Func.RecalTelebetWalletBal_ByAgentCodeIn(__SUNERPConnection, _agentCodeIn, ref _rtnList, ref _rtnMsg);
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
            }*/
        }

        /* Create New Telebet Customer */
        private void NewTelebetCustomer(TestFlowCaseModel pTestCase, ref string pRefKey, ref object pRtnList, ref string pRtnMsg) {
            NewTelebetCustomerRp _newTelebetCustomerRp = null;
            _newTelebetCustomerRp = __scmWebApiInfo.NewTelebetCustomer(JsonConvert.DeserializeObject<NewTelebetCustomerRt>(pTestCase.wParams));

            if (_newTelebetCustomerRp != null) {
                if (_newTelebetCustomerRp.RowID > 0) {
                    pRefKey = _newTelebetCustomerRp.RowID.ToString();
                    pRtnList = _newTelebetCustomerRp;
                    pTestCase.wRtnErrCode = 0;
                    pTestCase.wRtnMsg = "OK";

                } else {
                    pTestCase.wRtnErrCode = 1000;
                    pTestCase.wRtnMsg = "Unexpected Error";
                }
            } else {
                pTestCase.wRtnErrCode = 1000;
                pTestCase.wRtnMsg = "Unexpected Error";
            }
            pRtnMsg = pTestCase.wRtnMsg;
        }

        /* Set Change Customer New Password when first time login*/
        private void SetCustomerLoginPw(TestFlowCaseModel pTestCase, ref string pRefKey, ref object pRtnList, ref string pRtnMsg) {
            string _rtnMsg = "";
            string _oldPw = "";
            GetCustomer_ByRowID_TelebetResult _rtnLst = null;
            SetCustomerLoginPwRp _chgPwRtn = null;
            SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
            _symCrpt.Salt = Lang.wSalt; ;

            RequestModels.GetByRowIdRt _rt = new RequestModels.GetByRowIdRt();
            _rt.RowID = Convert.ToInt64(pRefKey);

            _rtnLst = __telebetInfo.GetCustomer_ByRowID_Telebet(_rt, ref _rtnMsg);

            // decryst password
            _oldPw = _symCrpt.Decrypt(_rtnLst.wTelbPw);

            SetCustomerLoginPwRt _chgPwRt = JsonConvert.DeserializeObject<SetCustomerLoginPwRt>(pTestCase.wParams);


            _chgPwRt.pCustomerRID = _rt.RowID;
            _chgPwRt.pOldPassword = _oldPw;
            _chgPwRtn = __scmWebApiInfo.SetCustomerLoginPw(_chgPwRt);

            if (_chgPwRtn != null) {
                _rtnLst = __telebetInfo.GetCustomer_ByRowID_Telebet(_rt, ref _rtnMsg);
                if (_chgPwRt.pNewPassword == _symCrpt.Decrypt(_rtnLst.wTelbPw)) {
                    pRtnList = _chgPwRtn;
                    pTestCase.wRtnErrCode = 0;
                    pTestCase.wRtnMsg = "OK";
                    pRtnMsg = pTestCase.wRtnMsg;
                } else {
                    pTestCase.wRtnErrCode = 900;
                    pTestCase.wRtnMsg = "Fail to change password";
                    pRtnMsg = pTestCase.wRtnMsg;
                }
            }
            //else {
            //    pTestCase.wRtnErrCode = pRtnErrCode;
            //    pTestCase.wRtnMsg = pRtnMsg;
            //    pRtnMsg = pRtnMsg;
            //}

        }

        /* Edit Customer Point or Assign Credit */
        private void EditCustPoint(TestFlowCaseModel pTestCase, string pRefKey, ref object pRtnList, ref decimal pCurPointBal, ref string pRtnMsg) {
            // EditCustPointRp _rtn = null;
            EditCustPointRt _rt = JsonConvert.DeserializeObject<EditCustPointRt>(pTestCase.wParams);
            _rt.pCustomerRID = Convert.ToInt64(pRefKey);
            pCurPointBal = _rt.pCustPointAmt;
            pRtnList = __scmWebApiInfo.EditCustPoint(_rt);

            if (pRtnList != null) {
                //pRtnErrCode = 0;
                //   _rtnList = _rtn;
                pTestCase.wRtnErrCode = 0;
                pTestCase.wRtnMsg = "OK";
                pRtnMsg = pTestCase.wRtnMsg;

            } else {
                pTestCase.wRtnErrCode = 999;
                pTestCase.wRtnMsg = "EditCustPoint Error";
                pRtnMsg = pTestCase.wRtnMsg;
            }


        }


        /*交還柴盒*/
        private void SetTelebetWalletCashout(TestFlowCaseModel pTestCase, ref long pChipRID_Wallet, ref object pRtnList, ref string pRtnMsg) {
            /*交還柴盒*/
            List<DataContext.SUNERP.TelebetContext.SetTelebetWalletCashoutResult> _rp = new List<DataContext.SUNERP.TelebetContext.SetTelebetWalletCashoutResult>();
            SetTelebetWalletCashoutRt _rt = JsonConvert.DeserializeObject<SetTelebetWalletCashoutRt>(pTestCase.wParams);
            string _cashoutGuid = "";
            int? _rtnErrorCode = 0;
            string _rtnMsg = "";
            _rp = __telebetInfo.SetTelebetWalletCashout(_rt, ref _rtnErrorCode, ref _rtnMsg, ref _cashoutGuid);

            if (_rtnErrorCode == 0 && !string.IsNullOrEmpty(_cashoutGuid)) {
                pChipRID_Wallet = (long)_rp.Select(s => s.RowID).FirstOrDefault();
                pTestCase.wRtnErrCode = _rtnErrorCode;
                pTestCase.wRtnMsg = "OK";
                pRtnMsg = pTestCase.wRtnMsg;
                pRtnList = _rp;
            } else {
                pTestCase.wRtnErrCode = 999;
                pTestCase.wRtnMsg = "SetTelebetWalletCashout:" + _rtnMsg;
                pRtnMsg = pTestCase.wRtnMsg;
            }
        }

        /* Set TelecbetTran  Status in 'C' */
        private void TeleBetApprovalFundInComplete(TestFlowCaseModel pTestCase, long pRefFundInRID, ref object pRtnList, SetTransferCentreRt pSetTransferCentreRt, ref string pRtnMsg) {
            int? _rtnErrCode = 0;
            TelebetTranDtlFundInRefModel _fundInRef = new TelebetTranDtlFundInRefModel();
            List<TelebetTranDtlFundInRefModel> _fundInRefLst = new List<TelebetTranDtlFundInRefModel>();

            SCMv3TeleBetApprovalFundInCompleteRt _rt = JsonConvert.DeserializeObject<SCMv3TeleBetApprovalFundInCompleteRt>(pTestCase.wParams);
            _rt.pTelebetTranDtlRID = pRefFundInRID;
            _rt.pIsFundInComplete = "Y";
            _rt.bMainCompNo = 10;
            _fundInRef = new TelebetTranDtlFundInRefModel {
                ActionType = pSetTransferCentreRt.pTransferModelExtend.ActionType,
                AdmissionID = 0,
                RecordState = "I",
                RowID = 0,
                TelebetTranDtlRID = pRefFundInRID,
                UUID = pSetTransferCentreRt.pGUID,
                UpdBy = (long)pSetTransferCentreRt.pTransferModel.wUpdBy,
                UpdDT = DateTime.Now
            };
            _fundInRefLst.Add(_fundInRef);
            _rt.pTelebetTranDtlFundInRefLst = _fundInRefLst;
            _rt.pChipTranMapping = new List<ChipTranMappingModel>();
            _rt.pUpdBy = (long)pSetTransferCentreRt.pTransferModel.wUpdBy;


            __baseInfo.SCMv3TeleBetApprovalFundInComplete(_rt, ref _rtnErrCode, ref pRtnMsg);
            int _rtnErrCode_end = 0;
            string _rtnErrMsg_end = "";

            Func.SetProcessTeleBetApprovalFundInComplete_End(__SUNERPConnection,
                new TestCaseRt() {
                    pRowID = _rt.pTelebetTranDtlRID,
                    pStatus = "S",
                    pUpdBy = _rt.pUpdBy,
                    pCompNo = (int)_rt.bMainCompNo
                },
                ref _rtnErrCode_end, ref _rtnErrMsg_end);


            if (_rtnErrCode == 0 && _rtnErrCode_end == 0) {

                if (_rtnErrCode_end != 0)
                    _rtnErrCode = _rtnErrCode_end;

                pRtnList = "";
                pRtnMsg = "OK";
            } else {
                pRtnMsg = pRtnMsg + _rtnErrMsg_end;
            }
            pTestCase.wRtnErrCode = _rtnErrCode;
            pTestCase.wRtnMsg = pRtnMsg;
        }

        /* private List<SetTransferCentreResult> SetTransferCentre(SetTransferCentreRt pSetTransferCentreRt, ref string pGuid, ref int? pRtnErrCode, ref string pRtnErrMsg) {
             List<SetTransferCentreResult> _rtnlst = new List<SetTransferCentreResult>();
             _rtnlst = __baseInfo.SetTransferCentre(pSetTransferCentreRt, ref pGuid, ref pRtnErrCode, ref pRtnErrMsg);
             return _rtnlst;
         }*/

        /* 在Gunner site , Gunner 替賭客下注$$$萬 */
        private void SyncGameHistory(TestFlowCaseModel pTestCase, long pAdmissionID, long pRefFunInRID, decimal pRequestAmt, long pEasyBetFundInRID, ref object pRtnList, ref string pRtnErrMsg) {

            if (pEasyBetFundInRID > 0) {
                pTestCase.wParams = pTestCase.wParams.Replace("<<TranRID>>", pEasyBetFundInRID.ToString());
            }

            SyncGameHistRt _rt = JsonConvert.DeserializeObject<SyncGameHistRt>(pTestCase.wParams);
            _rt.pDataList.ForEach(s => s.TranDateTime = DateTime.Now);
            if (pAdmissionID > 0) {
                _rt.pDataList.ForEach(s => s.AdmissionID = pAdmissionID);
            }
            if (pRefFunInRID > 0) {
                _rt.pDataList.ForEach(s => s.FundInRID = pRefFunInRID);
            }
            if (pRequestAmt > 0) {
                _rt.pDataList.ForEach(s => s.NNChipAmt = pRequestAmt);
            }
            // SyncGameHistRp rp = new SyncGameHistRp();
            pRtnList = __scmWebApiInfo.SyncGameHistory(_rt);

            //return rp;
            if (pRtnList != null) {
                pTestCase.wRtnErrCode = 0;
                pTestCase.wRtnMsg = "OK";
            } else {
                pTestCase.wRtnErrCode = 999;
                pTestCase.wRtnMsg = "SyncGameHistory - Error";
            }
            pRtnErrMsg = pTestCase.wRtnMsg;
        }

        /* Compare Data (Dela Time (Sec) : Wait All Transaction have been written in DB) and Add Others Related Keys */
        /*
        private static void DataCompare(string pGuid, TestFlowCaseModel pTestCaseModel, TestSetKeyModel pSetKey, bool pIsContinueDataCompare, string pTestLogConnection, string pProjectName, ref string pRtnMsg) {
            bool rtnStatus = false;
            int _rtnErrCode = 0;
            string _rtnErrMsg = "";
            string _applyKey = JsonConvert.SerializeObject(pSetKey);

            rtnStatus = Func.SetKeyFlowTran(pGuid, pTestCaseModel.RowID, pTestCaseModel, _applyKey, pProjectName, pTestLogConnection, ref _rtnErrCode, ref _rtnErrMsg);
            if (rtnStatus && pIsContinueDataCompare) {
                TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(pTestCaseModel.wParams);
                string _rtn = "";
                rtnStatus = Func.SetKeyAndCompareTran(pGuid, pTestCaseModel, "", _rt.pDelayTime, pTestLogConnection, ref _rtn, ref _rtnErrCode, ref _rtnErrMsg);
                if (rtnStatus) {
                    pTestCaseModel.wRtnErrCode = 0;
                    pTestCaseModel.wRtnMsg = "OK";
                } else {
                    pTestCaseModel.wRtnErrCode = _rtnErrCode;
                    pTestCaseModel.wRtnMsg = _rtnErrMsg;
                }
                pRtnMsg = pTestCaseModel.wRtnMsg;

            } else if (!pIsContinueDataCompare) {
                rtnStatus = false;
                pTestCaseModel.wRtnErrCode = 990;
                pTestCaseModel.wRtnMsg = "Not to be Continue";
                pRtnMsg = pTestCaseModel.wRtnMsg;
            }
            //return rtnStatus;
        }
        */
        // 賭客按提取(離場)
        private void TelebetExit(TestFlowCaseModel pTestCase, long pAdmissionID, ref object pRtnList, ref string pRtnMsg) {
            TelebetExitRt _rt = JsonConvert.DeserializeObject<TelebetExitRt>(pTestCase.wParams);
            _rt.pAdmissionID = pAdmissionID;
            _rt.pRefRID = 0;

            TelebetExitRp _rp = null;
            _rp = __scmWebApiInfo.TelebetExit(_rt);

            if (_rp != null) {
                pRtnList = "";
                pTestCase.wRtnErrCode = 0;
                pTestCase.wRtnMsg = "OK";
                pRtnMsg = pTestCase.wRtnMsg;
            } else {
                pTestCase.wRtnErrCode = 904;
                pTestCase.wRtnMsg = "TelebetExit Fail";
                pRtnMsg = pTestCase.wRtnMsg;
            }

        }

        //Add New Wallet Value for Agent
        private void SetProcessTelebetWalletTran(TestFlowCaseModel pTestCase, string pGuid, string pUUID, long pEasyBetFundInRID, ref string pAgentCodeIn, ref long pWalletTranRID, ref object pRtnList, ref string pRtnMsg) {
            int? _rtnErrCode = 0;
            string _rtnErrMsg = "";
            SetProcessTelebetWalletTranRt _rt = JsonConvert.DeserializeObject<SetProcessTelebetWalletTranRt>(pTestCase.wParams);

            // case by case
            if (!string.IsNullOrEmpty(pUUID)) {
                long _walletTranRID = pWalletTranRID;
                _rt.pData.ForEach(fe => fe.RowID = _walletTranRID);
                _rt.pData.ForEach(fe => fe.UUID = pUUID);
                _rt.pData.ForEach(fe => fe.UUIDChipB = pGuid);

            } else if (pEasyBetFundInRID > 0) {
                _rt.pData.ForEach(fs => fs.TelebetTranDtlRID = pEasyBetFundInRID);
            }
            pAgentCodeIn = _rt.pData.Select(s => s.AgentCodeIn).FirstOrDefault();
            pWalletTranRID = __telebetInfo.SetProcessTelebetWalletTran(_rt, ref _rtnErrCode, ref _rtnErrMsg);
            pRtnList = pWalletTranRID;
            pRtnMsg = (_rtnErrMsg != "OK" ? (_rtnErrCode.ToString() + ":") : "") + _rtnErrMsg;
        }

        private void SetProcessTelebetWalletTranUpdate(TestFlowCaseModel pTestCase, string pGuid, ref long pWalletTranRID, ref object pRtnList, ref string pRtnMsg) {
            List<GetTelebetWalletTranByRowIDResult> _walletLst = new List<GetTelebetWalletTranByRowIDResult>();
            GetTelebetWalletTranByRowIDResult _rec = new GetTelebetWalletTranByRowIDResult();

            GetTelebetWalletTranByRowIDRt _walletRt = new GetTelebetWalletTranByRowIDRt(); ;
            _walletRt.pRowID = pWalletTranRID;
            string _rtnErrMsg = "";
            _walletLst = GetTelebetWalletTranByRowID(_walletRt, ref _rtnErrMsg);
            _rec = _walletLst.FirstOrDefault();

            //SetProcessTelebetWalletTranRt _rt = JsonConvert.DeserializeObject<SetProcessTelebetWalletTranRt>(_t.wParams);

            //_rt.pData.ForEach(fe => fe.RowID = _walletTranRID);
            //_rt.pData.ForEach(fe => fe.UUID = _rec.UUID);
            //_rt.pData.ForEach(fe => fe.UUIDChipB = _guid);

            string _UUID = _rec.UUID;
            string _agentCodeIn = _rec.AgentCodeIn;
            SetProcessTelebetWalletTran(pTestCase, pGuid, _UUID, 0, ref _agentCodeIn, ref pWalletTranRID, ref pRtnList, ref pRtnMsg);

        }

        // Get Telebet Wallet Tran Info.
        private List<GetTelebetWalletTranByRowIDResult> GetTelebetWalletTranByRowID(GetTelebetWalletTranByRowIDRt pRt, ref string pRtnErrMsg) {
            List<GetTelebetWalletTranByRowIDResult> _rp = new List<GetTelebetWalletTranByRowIDResult>();
            _rp = __telebetInfo.GetTelebetWalletTranByRowID(pRt, ref pRtnErrMsg);
            return _rp;
        }

        // 替Member存入點數$$萬
        private void TelebetAssignPoint(TestFlowCaseModel pTestCase, long pRefKey, ref long pAdmissionID, ref long pScm_AssignRID, ref long pRefFundInRID, ref object pRtnList, ref string pRtnMsg) {
            TelebetAssignPointRp _rp = new TelebetAssignPointRp();
            TelebetAssignPointRt _rt = JsonConvert.DeserializeObject<TelebetAssignPointRt>(pTestCase.wParams);
            _rt.pCustomerRID = pRefKey;
            pAdmissionID = _rt.pAdmissionID;
            pScm_AssignRID = _rt.pRefRID;

            _rp = __scmWebApiInfo.TelebetAssignPoint(_rt);
            if (_rp != null) {
                pTestCase.wRtnErrCode = 0;
                pTestCase.wRtnMsg = "OK";
                pRtnMsg = pTestCase.wRtnMsg;
                pRefFundInRID = _rp.TelebetTranDtlRowID;
                pRtnList = _rp;
            } else {
                pTestCase.wRtnErrCode = 1001;
                pTestCase.wRtnMsg = "Error in Write SetKeyFlowTran";
                pRtnMsg = pTestCase.wRtnMsg;
                pRefFundInRID = 0;
            }

        }

        //Add Point for Member
        private void telebetFundInFromEasyBet(TestFlowCaseModel pTestCase, ref long pAdmissionIDTo, ref long pEasyBetFundInRID, ref object pRtnList, ref string pRtnMsg) {
            TelebetFundInFromEasyBetRt _rt = JsonConvert.DeserializeObject<TelebetFundInFromEasyBetRt>(pTestCase.wParams);
            pAdmissionIDTo = _rt.pAdmissionIDTo;
            TelebetFundInFromEasyBetRp _rp = __scmWebApiInfo.TelebetFundInFromEasyBet(_rt);
            if (_rp != null) {
                pTestCase.wRtnErrCode = 0;
                pTestCase.wRtnMsg = "OK";
                pRtnList = _rp;
                pEasyBetFundInRID = _rp.TelebetTranDtlRowID; ;
            } else {
                pTestCase.wRtnErrCode = 1001;
                pTestCase.wRtnMsg = "Error in telebetFundInFromEasyBet";
            }
            pRtnMsg = pTestCase.wRtnMsg;
        }

        // adding Rolling Transaction 
        private void ERollTranRecordInsertXML(TestFlowCaseModel pTestCase, ref string pRollGuid, ref long? pTranDtlRID, ref long? pTranRID, ref object pRtnList, ref string pRtnMsg) {
            string _rtnAgentMsg = "";
            int? _rtnErrCode = 0;
            string _rRtnErrMsg = "";
            ERollTranRecordInsertXMLRt _rt = JsonConvert.DeserializeObject<ERollTranRecordInsertXMLRt>(pTestCase.wParams);
            pRollGuid = _rt.pData.Select(s => s.wGuid).FirstOrDefault();
            __rollingInfo.ERollTranRecordInsertXML(_rt, ref _rtnErrCode, ref _rRtnErrMsg, ref pTranDtlRID, ref pTranRID, ref _rtnAgentMsg);
            if (_rtnErrCode == 0) {
                pRtnList = "";
                pTestCase.wRtnErrCode = 0;
                pTestCase.wRtnMsg = "OK";
            } else {
                pTestCase.wRtnErrCode = _rtnErrCode;
                pTestCase.wRtnMsg = _rRtnErrMsg;
            }
            pRtnMsg = pTestCase.wRtnMsg;
        }

        //出柴
        private void PropsChipFundIn(TestFlowCaseModel pTestCase, long pPropsChipTranRID, long pRollTranRID, ref object pRtnList, ref string pRtnMsg) {
            int? _rtnErrCode = 0;
            string _rtnErrMsg = "";
            PropsChipFundInRt _rt = JsonConvert.DeserializeObject<PropsChipFundInRt>(pTestCase.wParams);
            _rt.pFundInTranRid = pPropsChipTranRID;
            _rt.pRollTranRid = pRollTranRID;
            __rollingInfo.PropsChipFundIn(_rt, ref _rtnErrCode, ref _rtnErrMsg);

            if (_rtnErrCode == 0) {
                pRtnList = "";
                pTestCase.wRtnErrCode = 0;
                pTestCase.wRtnMsg = "OK";
            } else {
                pTestCase.wRtnErrCode = _rtnErrCode;
                pTestCase.wRtnMsg = _rtnErrMsg;
            }
            pRtnMsg = pTestCase.wRtnMsg;
        }

        //Select Agent to follow
        private void SetAgentFollowForMDClient(TestFlowCaseModel pTestCase, ref object pRtnList, ref string pRtnMsg) {
            SetAgentFollowForMDClientRt _rt = JsonConvert.DeserializeObject<SetAgentFollowForMDClientRt>(pTestCase.wParams);
            int? _rtnErrCode = 0;
            string _rtnErrMsg = "";
            List<SetAgentFollowForMDClientResult> _rp = __rollingInfo.SetAgentFollowForMDClient(_rt, ref _rtnErrCode, ref _rtnErrMsg);
            if (_rtnErrCode == 0 || _rtnErrCode == 300 || _rtnErrCode == 100) {
                pRtnList = _rp;
                pTestCase.wRtnErrCode = 0;
                pTestCase.wRtnMsg = "OK";
            } else {
                pTestCase.wRtnErrCode = _rtnErrCode;
                pTestCase.wRtnMsg = _rtnErrMsg;
            }
            pRtnMsg = pTestCase.wRtnMsg;
        }

        //Add Point for Member
        private void EasybetFundInRequest(TestFlowCaseModel pTestCase, long pRefKey, ref long pAdmissionID_Member, ref string pScm_AssignRID, ref string pAgentCodeIn, ref long pEasyBetFundInRID_Member, ref object pRtnList, ref string pRtnMsg) {

            EasybetFundInRequestRt _rt = JsonConvert.DeserializeObject<EasybetFundInRequestRt>(pTestCase.wParams);
            _rt.pCustomerRID = pRefKey;

            pAdmissionID_Member = _rt.pAdmissionID;
            pScm_AssignRID = _rt.pRefRID.ToString();
            pAgentCodeIn = _rt.pAgentCodeIn;

            EasybetFundInRequestRp _rp = __scmWebApiInfo.EasybetFundInRequest(_rt);
            if (_rp != null) {
                pEasyBetFundInRID_Member = _rp.TelebetTranDtlRowID;
                pRtnList = _rp;
                pTestCase.wRtnErrCode = 0;
                pTestCase.wRtnMsg = "OK";
            } else {
                pTestCase.wRtnErrCode = 1001;
                pTestCase.wRtnMsg = "Error in Write SetKeyFlowTran";
            }
            pRtnMsg = pTestCase.wRtnMsg;
        }

        //Add New Easybet Value for Agent
        private void SetPropsChipTran_Telebet(TestFlowCaseModel pTestCase, ref long pPropsChipRID, ref object pRtnList, ref string pRtnMsg) {
            int? _rtnCode = 0;
            string _rtnErrMsg = "";
            RequestModels.Telebet.SetPropsChipTranRt _rt = JsonConvert.DeserializeObject<RequestModels.Telebet.SetPropsChipTranRt>(pTestCase.wParams);

            long _rp = __telebetInfo.SetPropsChipTran(_rt, ref _rtnCode, ref _rtnErrMsg);
            if (_rp > 0) {
                pRtnList = _rp;
                pPropsChipRID = _rp;
                pTestCase.wRtnErrCode = _rtnCode;
                pTestCase.wRtnMsg = "OK";
            } else {
                pTestCase.wRtnErrCode = _rtnCode;
                pTestCase.wRtnMsg = _rtnErrMsg;
            }
            pRtnMsg = pTestCase.wRtnMsg;
        }

        //Add New Easybet Value for Agent
        private void SetPropsChipTran(TestFlowCaseModel pTestCase, long pPropsChipTranRID, long pChipTranRID, ref object pRtnList, ref string pRtnMsg) {
            long _rp = 0;
            int? _rtnErrCode = 0;
            string _rtnErrMsg = "";
            RequestModels.Store.SetPropsChipTranRt _rt = JsonConvert.DeserializeObject<RequestModels.Store.SetPropsChipTranRt>(pTestCase.wParams);
            _rt.pData.RowID = pPropsChipTranRID;
            _rt.pData.wChipTranRid = pChipTranRID;

            _rp = __storeInfo.SetPropsChipTran(_rt, ref _rtnErrCode, ref _rtnErrMsg);
            if (_rp > 0) {
                pTestCase.wRtnErrCode = 0;
                pTestCase.wRtnMsg = "OK";
                pRtnList = _rp;
            } else {
                pTestCase.wRtnErrCode = _rtnErrCode;
                pTestCase.wRtnMsg = _rtnErrMsg;
            }
            pRtnMsg = pTestCase.wRtnMsg;
        }

        //Telebet FundIn Request
        private void TelebetFundInRequest(TestFlowCaseModel pTestCase, long pCustomerRID, ref long pAdmissionID, ref decimal pAmount, ref string pAgentCodeIn, ref long pRefRID, ref long pRefFundInRID, ref long pDtlRID, ref object pRtnList, ref string pRtnMsg) {
            TelebetFundInRequestRp _fundInRtn = new TelebetFundInRequestRp();
            TelebetFundInRequestRt _rt = JsonConvert.DeserializeObject<TelebetFundInRequestRt>(pTestCase.wParams);
            _rt.pCustomerRID = pCustomerRID;

            pAdmissionID = _rt.pAdmissionID;
            pAmount = _rt.pAmount;
            pAgentCodeIn = _rt.pAgentCodeIn;
            pRefRID = _rt.pRefRID;

            TelebetFundInRequestRp _rtn = __scmWebApiInfo.TelebetFundInRequest(_rt);

            if (_rtn != null) {
                if (_rtn.TelebetTranDtlRowID > 0) {
                    pRefFundInRID = _rtn.TelebetTranDtlRowID;
                    pTestCase.wRtnErrCode = 0;
                    pTestCase.wRtnMsg = "OK";
                    pRtnList = _rtn;
                    pRtnMsg = pTestCase.wRtnMsg;

                    SCMv3_SetTelebetTranDtlRt _setTelebetTranDtlRt = JsonConvert.DeserializeObject<SCMv3_SetTelebetTranDtlRt>(pTestCase.wParamExt);
                    _setTelebetTranDtlRt.pTelebetTranDtlRID = pRefFundInRID;
                    int? _rtnErrCode = 0;
                    string _rtnErrMsg = "";

                    pDtlRID = __telebetInfo.SCMv3_SetTelebetTranDtl(_setTelebetTranDtlRt, ref _rtnErrCode, ref _rtnErrMsg);
                    if (pDtlRID <= 0) {
                        pTestCase.wRtnErrCode = _rtnErrCode;
                        pTestCase.wRtnMsg = _rtnErrMsg;
                        pRtnMsg = pTestCase.wRtnMsg;
                    }

                } else {
                    pTestCase.wRtnErrCode = 901;
                    pTestCase.wRtnMsg = "Fail to get Fund In Return";
                    pRtnMsg = pTestCase.wRtnMsg;
                }
            } else {
                pTestCase.wRtnErrCode = 902;
                pTestCase.wRtnMsg = "Fail in TelebetFundInRequest";
                pRtnMsg = pTestCase.wRtnMsg;
            }
        }

        //Add Point for Member
        private void SetTransferCentre(TestFlowCaseModel pTestCase, string pRefKey, long pDtlRID, ref string pGuid, ref SetTransferCentreRt _pRt, ref long pWalletTranRID, ref long pEasyBetFundInRID_Member, ref long pCustomerRID_Chip, ref long pChipTranRID, ref object pRtnList, ref string pRtnMsg) {
            // Replace Params
            pTestCase.wParams = pTestCase.wParams.Replace("<<CustRID>>", pRefKey);
            pTestCase.wParams = pTestCase.wParams.Replace("<<TranRID>>", pWalletTranRID.ToString());
            pTestCase.wParams = pTestCase.wParams.Replace("<<TeleTranDtlRID>>", pDtlRID.ToString());

            SetTransferCentreRt _transferCentreRt = JsonConvert.DeserializeObject<SetTransferCentreRt>(pTestCase.wParams);
            if (pEasyBetFundInRID_Member > 0) {
                _transferCentreRt.pTransferModel.wCustomerRid = Convert.ToInt64(pRefKey);
                _transferCentreRt.pTransferModelExtend.wTelebetWalletRowID = pWalletTranRID;
                _transferCentreRt.pTransferModelExtend.TelebetTranDtlRowID = pEasyBetFundInRID_Member;
            }
            pGuid = _transferCentreRt.pGUID;
            pCustomerRID_Chip = (long)_transferCentreRt.pTransferModel.wCustomerRid;

            int? _rtnErrCode = 0;
            string _rtnErrMsg = "";
            //List<SetTransferCentreResult> _transferCentreRp = SetTransferCentre(_transferCentreRt, ref pGuid, ref _rtnErrCode, ref _rtnErrMsg);

            List<SetTransferCentreResult> _transferCentreRp = __baseInfo.SetTransferCentre(_transferCentreRt, ref pGuid, ref _rtnErrCode, ref _rtnErrMsg);


            if (_rtnErrCode == 0) {
                pRtnList = _transferCentreRp;
                pChipTranRID = (long)_transferCentreRp.Select(s => s.RowID).FirstOrDefault();
                pTestCase.wRtnErrCode = 0;
                pTestCase.wRtnMsg = "OK";
                pRtnMsg = pTestCase.wRtnMsg;
            } else {
                pTestCase.wRtnErrCode = _rtnErrCode;
                pTestCase.wRtnMsg = _rtnErrMsg;
                pRtnMsg = pTestCase.wRtnMsg;
            }
            _pRt = _transferCentreRt;
        }

        public void SetFlowTest(string pProcessGrp) {
            if (__testCaseList.Any(x => x.wProcessGrp == pProcessGrp)) {
                List<TestFlowCaseModel> _tcl = __testCaseList.Where(w => w.wProcessGrp == pProcessGrp && w.wStep > 0).OrderBy(s => s.wStep).ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                string refKey = "";
                //long _refTestRID = 0;
                long _refFundInRID = 1;
                long _easyBetFundInRID = 0;
                long _dtlRtn = 0;
                string _guid = "";
                long _admissionID = 0;
                long _admissionIDTo = 0;
                decimal _requestAmt = 0;
                decimal _curPointBal = 0;
                string _agentCodeIn = "";
                long _scm_AssignRID = 0;
                //string _applyKey = "";
                bool _isContinue = true;

                long _walletTranRID = 0;
                long _chipRID_Wallet = -999;
                string _rollGuid = "";
                long _customerRID_Chip = 0;
                long _propsChipTranRID = 0;
                long _chipTranRID = 0;
                long? _rtnRollTranDtlRID = 0;
                long? _rtnRollTranRID = 0;
                long _admissionID_Member = 0;
                long _easyBetFundInRID_Member = 0;
                string _scm_AssignRID_str = "";
                long _walletRID = 0;
                string _guid_Member = "";

                TestSetKeyModel_Scm _setKey = new TestSetKeyModel_Scm {
                    wAgentCodeIn = "",
                    wCustomerRID = 0,
                    wAdmissionID = 0,
                    wAdmissionIDAssign = "0",
                    wChipRID_Wallet = "-999",
                    wCustomerRID_Chip = "0",
                    wSCM_AssignRID = "0",
                    wRollGuid = "",
                    wPropsChipTranRID = 0
                };

                SetTransferCentreRt _transferCentreRt = new SetTransferCentreRt();
                List<SetTransferCentreResult> _transferCentreRp = new List<SetTransferCentreResult>();
                foreach (TestFlowCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    //int? _rtnErrCode = 0;
                    //int _rtnErrorCode = 0;
                    //string _rtnErrMsg = null;
                    //bool _status = false;

                    //string _sGUID = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnList = null;
                    long _dummyValue = 0;
                    string _tmpStr = "";

                    try {
                        if (_t.wAction == "Set" && _t.wMethod == "NewTelebetCustomer" && _isContinue) {
                            NewTelebetCustomer(_t, ref refKey, ref _rtnList, ref _rtnMsg);
                            _setKey.wCustomerRID = (refKey == "") ? -1 : Convert.ToInt64(refKey);

                        } else if (_t.wAction == "Set" && _t.wMethod == "EditCustPoint" && refKey != "" && _isContinue) {
                            EditCustPoint(_t, refKey, ref _rtnList, ref _curPointBal, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetCustomerLoginPw" && refKey != "" && _isContinue) {
                            SetCustomerLoginPw(_t, ref refKey, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetPropsChipTran" && refKey != "" && _isContinue) {
                            SetPropsChipTran_Telebet(_t, ref _propsChipTranRID, ref _rtnList, ref _rtnMsg);
                            _setKey.wPropsChipTranRID = _propsChipTranRID;

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetProcessTelebetWalletTran" && refKey != "" && pProcessGrp != "SetCustomerFundInEasyBet" && _isContinue) {
                            SetProcessTelebetWalletTran(_t, "", "", 0, ref _agentCodeIn, ref _walletTranRID, ref _rtnList, ref _rtnMsg);
                            _setKey.wAgentCodeIn = _agentCodeIn;
                            if (_rtnMsg != "OK") {
                                _t.wRtnMsg = _rtnMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "TelebetFundInRequest" && refKey != "" && _isContinue) {
                            TelebetFundInRequest(_t, Convert.ToInt64(refKey), ref _admissionID, ref _requestAmt, ref _agentCodeIn, ref _scm_AssignRID, ref _refFundInRID, ref _dtlRtn, ref _rtnList, ref _rtnMsg);
                            _setKey.wAgentCodeIn = _agentCodeIn;
                            _setKey.wAdmissionID = _admissionID;
                            _setKey.wSCM_AssignRID = _scm_AssignRID.ToString();

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTransferCentre" && refKey != "" && _propsChipTranRID > 0 && _isContinue) {
                            SetTransferCentre(_t, refKey, 0, ref _guid, ref _transferCentreRt, ref _dummyValue, ref _dummyValue, ref _dummyValue, ref _chipTranRID, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetPropsChipTranUpdate" && _guid != "" && _propsChipTranRID > 0 && _chipTranRID > 0 && _isContinue) {
                            SetPropsChipTran(_t, _propsChipTranRID, _chipTranRID, ref _rtnList, ref _rtnMsg);


                        } else if (_t.wAction == "Set" && _t.wMethod == "ERollTranRecordInsertXML" && _guid != "" && _propsChipTranRID > 0 && _chipTranRID > 0 && _isContinue) {
                            ERollTranRecordInsertXML(_t, ref _rollGuid, ref _rtnRollTranDtlRID, ref _rtnRollTranRID, ref _rtnList, ref _rtnMsg);
                            _setKey.wRollGuid = _rollGuid;

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetAgentFollowForMDClient" && _rtnRollTranRID > 0 && _isContinue) {
                            SetAgentFollowForMDClient(_t, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "PropsChipFundIn" && _rtnRollTranRID > 0 && _isContinue) {
                            PropsChipFundIn(_t, _propsChipTranRID, (long)_rtnRollTranRID, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "EasybetFundInRequest" && refKey != "" && _isContinue) {
                            EasybetFundInRequest(_t, Convert.ToInt64(refKey), ref _admissionID_Member, ref _scm_AssignRID_str, ref _agentCodeIn, ref _easyBetFundInRID_Member, ref _rtnList, ref _rtnMsg);
                            _setKey.wAdmissionID = _admissionID_Member;
                            _setKey.wAgentCodeIn = _agentCodeIn;
                            _setKey.wSCM_AssignRID = _scm_AssignRID_str;

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetProcessTelebetWalletTran" && refKey != "" && pProcessGrp == "SetCustomerFundInEasyBet" && _isContinue) {
                            SetProcessTelebetWalletTran(_t, "", "", _easyBetFundInRID_Member, ref _tmpStr, ref _walletRID, ref _rtnList, ref _rtnMsg);
                            if (_rtnMsg != "OK") {
                                _t.wRtnMsg = _rtnMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTransferCentreMember" && refKey != "" && _easyBetFundInRID_Member > 0 && _walletRID > 0 && _isContinue) {
                            SetTransferCentre(_t, refKey, 0, ref _guid_Member, ref _transferCentreRt, ref _walletRID, ref _easyBetFundInRID_Member, ref _dummyValue, ref _chipTranRID, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "TeleBetApprovalFundInComplete" && _easyBetFundInRID_Member > 0 && _isContinue) {
                            TeleBetApprovalFundInComplete(_t, _easyBetFundInRID_Member, ref _rtnList, _transferCentreRt, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "syncGameHistory" && refKey != "" && _easyBetFundInRID_Member > 0 && _admissionID_Member > 0 && _isContinue) {
                            SyncGameHistory(_t, _admissionID_Member, _refFundInRID, 0, _easyBetFundInRID_Member, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "TelebetExit" && _easyBetFundInRID_Member > 0 && _admissionID_Member > 0 && _isContinue) {
                            TelebetExit(_t, _admissionID_Member, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTransferCentre" && refKey != "" && (_refFundInRID > 0 || _walletTranRID > 0) && _isContinue) {
                            SetTransferCentre(_t, refKey, _dtlRtn, ref _guid, ref _transferCentreRt, ref _walletTranRID, ref _dummyValue, ref _customerRID_Chip, ref _dummyValue, ref _rtnList, ref _rtnMsg);
                            _setKey.wCustomerRID_Chip = _customerRID_Chip.ToString();

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetProcessTelebetWalletTranUpdate" && _guid != "" && _walletTranRID > 0 && _isContinue) {
                            SetProcessTelebetWalletTranUpdate(_t, _guid, ref _walletTranRID, ref _rtnList, ref _rtnMsg);
                            if (_rtnMsg != "OK") {
                                _t.wRtnMsg = _rtnMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "telebetAssignPoint" && refKey != "" && _isContinue) {
                            TelebetAssignPoint(_t, Convert.ToInt64(refKey), ref _admissionID, ref _scm_AssignRID, ref _refFundInRID, ref _rtnList, ref _rtnMsg);
                            _setKey.wAdmissionID = _admissionID;
                            _setKey.wSCM_AssignRID = _scm_AssignRID.ToString();

                        } else if (_t.wAction == "Set" && _t.wMethod == "TeleBetApprovalFundInComplete" && _refFundInRID > 0 && _dtlRtn > 0 && _transferCentreRt != null && _isContinue) {
                            TeleBetApprovalFundInComplete(_t, _refFundInRID, ref _rtnList, _transferCentreRt, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "syncGameHistory" && refKey != "" && _refFundInRID > 0 && _admissionID > 0 && pProcessGrp == "SetCustomerFundInWallet" && _isContinue) {
                            SyncGameHistory(_t, 0, _refFundInRID, 0, 0, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && (_t.wMethod == "SyncGameHistory" || _t.wMethod == "syncGameHistory" || _t.wMethod == "syncGameHistoryOnBet") && pProcessGrp != "SetCustomerFundInWallet" && _isContinue) {
                            SyncGameHistory(_t, _admissionID, _refFundInRID, _requestAmt, 0, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "syncGameHistoryOther" && refKey != "" && _refFundInRID > 0 && _admissionID > 0 && _isContinue) {
                            SyncGameHistory(_t, 0, _easyBetFundInRID, 0, 0, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "syncGameHistoryOnBet" && refKey != "" && _easyBetFundInRID > 0 && _admissionIDTo > 0 && _isContinue) {
                            SyncGameHistory(_t, 0, _easyBetFundInRID, 0, 0, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "telebetFundInFromEasyBet" && refKey != "" && _refFundInRID > 0 && _isContinue) {
                            telebetFundInFromEasyBet(_t, ref _admissionIDTo, ref _easyBetFundInRID, ref _rtnList, ref _rtnMsg);
                            _setKey.wAdmissionIDAssign = _admissionIDTo.ToString();

                        } else if (_t.wAction == "Set" && _t.wMethod == "TelebetExit" && _refFundInRID > 0 && _admissionIDTo <= 0 && _isContinue) {
                            TelebetExit(_t, _admissionID, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "TelebetExit" && _refFundInRID > 0 && _admissionIDTo > 0 && _isContinue) {
                            TelebetExit(_t, _admissionIDTo, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTelebetWalletCashout" && _walletTranRID > 0 && _isContinue) {
                            SetTelebetWalletCashout(_t, ref _chipRID_Wallet, ref _rtnList, ref _rtnMsg);
                            _setKey.wChipRID_Wallet = _chipRID_Wallet.ToString();

                        } else if (_t.wAction == "Set" && _t.wMethod == "DataCompare") {
                            Func.DataCompare(__sGUIDForTestBatchNo, _t, JsonConvert.SerializeObject(_setKey), _isContinue, __testLogConnection, __projectName, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTestFlowTranDel") {
                            Func.SetTestFlowTranDel(__sGUIDForTestBatchNo, _t.RowID, _t, __testLogConnection, ref _rtnMsg);

                            if (pProcessGrp == "SetCustomerFundInWalletEasyBet" || pProcessGrp == "SetCustomerFundInWallet") {
                                Func.RecalTelebetWalletBal_ByAgentCodeIn(__SUNERPConnection, _agentCodeIn, ref _rtnList, ref _rtnMsg);
                            }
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

        [OneTimeTearDown]
        public void AfterAllTest() {
            //Save result to DB.
            Func.SaveTestFlowResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount, __testLogConnection, __testProcessID);

        }
    }

}
