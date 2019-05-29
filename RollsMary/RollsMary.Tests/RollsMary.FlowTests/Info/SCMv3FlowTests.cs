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
using RollsMary.WebAPI.SCM.Models.RequestModels.V3;
using RollsMary.WebAPI.SCM.Models.ResponseModels.V3;
using RollsMary.Data.DataContext.TelebetContext;
using RollsMary.Share.WebAPI.Helper;
using RollsMary.Share.WebAPI.Resources;
using RollsMary.Data.RequestModels.Telebet;
using RollsMary.Data.RequestModels.Base;
using RollsMary.Data.DataContext.BaseContext;
using RollsMary.Data.RequestModels.Store;

namespace RollsMary.Data.FlowTests {
    [TestFixture()]
    public class SCMv3FlowTests {
        private List<TestFlowCaseModel> __testCaseList = null;
        //  private DataAccessObject __webapiInfo = null;
        private RollsMarySCMWebApiInfo __scmWebApiInfo = new RollsMarySCMWebApiInfo();
        private RollsMaryTelebetInfo __telebetInfo = new RollsMaryTelebetInfo();
        private RollsMaryBaseInfo __baseInfo = new RollsMaryBaseInfo();
        private RollsMaryStoreInfo __storeInfo = new RollsMaryStoreInfo();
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
        public void SetAgentLoginPwTest() {
            if (__testCaseList.Any(x => x.wProcessGrp == "SetAgentLoginPw")) {
                List<TestFlowCaseModel> _tcl = __testCaseList.Where(w => w.wProcessGrp == "SetAndGetProcessPokerTran" && w.wStep > 0).OrderBy(s => s.wStep).ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                long _refTestRID = 0;

                foreach (TestFlowCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = 0;
                    int _rtnErrorCode = 0;
                    string _rtnErrMsg = null;
                    //string _sGUID = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    SetAgentLoginPwRp _rtnList = null;

                    try {
                        if (_t.wAction == "Set" && _t.wMethod == "SetProcessPokerTran") {
                            _rtnList = __scmWebApiInfo.SetAgentLoginPw(JsonConvert.DeserializeObject<SetAgentLoginPwRt>(_t.wParams));

                            if (_rtnList != null) {
                                _rtnErrCode = 0;
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            }

                        }
                        /*else if (_t.wAction == "Set" && _t.wMethod == "SetKeyAndCompareTran") {
                            string _rtn = "";
                            bool _status = false;
                            long _rid = 0;
                            TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.wParams);
                            _status = Func.SetKeyAndCompareTran(__sGUIDForTestBatchNo, _t, _rt.pRefKey, __testLogConnection, ref _rtn, ref _rtnErrorCode, ref _rtnErrMsg);
                            _refTestRID = _t.RowID;
                            if (_status) {
                                //_refTestRID = _rt.pRowID;
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTestFlowTranDel" && _refTestRID > 0) {
                            bool _status = false;
                            _rtnErrCode = 0;
                            _rtnErrMsg = "";
                            _status = Func.SetTestFlowTranDel(__sGUIDForTestBatchNo, _refTestRID, _t, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);

                            if (_status) {
                                _rtnList = new SetAgentLoginPwRp();
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _rtnList = null;
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }
                        }*/

                        TestFlowResultDtlModel _testResultDtlModel = Func.AddToTestFlowResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestFlowResultDtlModel _testResultDtlModel = Func.AddToTestFlowResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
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

        [Test()]
        public void SetCustomerFundInTest() {
            if (__testCaseList.Any(x => x.wProcessGrp == "SetCustomerFundIn")) {
                List<TestFlowCaseModel> _tcl = __testCaseList.Where(w => w.wProcessGrp == "SetCustomerFundIn" && w.wStep > 0).OrderBy(s => s.wStep).ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                string refKey = "";
                long _refTestRID = 0;
                long _refFundInRID = 1;
                long _dtlRtn = 0;
                string _guid = "";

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

                    try {
                        if (_t.wAction == "Set" && _t.wMethod == "NewTelebetCustomer") {
                            NewTelebetCustomerRp _newTelebetCustomerRp = null;
                            _newTelebetCustomerRp = __scmWebApiInfo.NewTelebetCustomer(JsonConvert.DeserializeObject<NewTelebetCustomerRt>(_t.wParams));

                            if (_newTelebetCustomerRp != null) {
                                if (_newTelebetCustomerRp.RowID > 0) {
                                    refKey = _newTelebetCustomerRp.RowID.ToString();
                                    _rtnList = _newTelebetCustomerRp;
                                    _status = Func.SetKeyFlowTran(__sGUIDForTestBatchNo, _t.RowID, _t, refKey, __projectName, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);
                                    if (_status) {
                                        _rtnErrCode = 0;
                                        _t.wRtnErrCode = 0;
                                        _t.wRtnMsg = "OK";
                                        _rtnMsg = "OK";
                                    } else {
                                        _rtnErrCode = 1001;
                                        _t.wRtnErrCode = 1001;
                                        _t.wRtnMsg = "Error in Write TestFlowTran";
                                        _rtnMsg = "Error in Write TestFlowTran";
                                    }
                                } else {
                                    _rtnErrCode = 1000;
                                    _t.wRtnErrCode = 1000;
                                    _t.wRtnMsg = "Unexpected Error";
                                    _rtnMsg = "Unexpected Error";
                                }
                            } else {
                                _rtnErrCode = 1000;
                                _t.wRtnErrCode = 1000;
                                _t.wRtnMsg = "Unexpected Error";
                                _rtnMsg = "Unexpected Error";
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "EditCustPoint" && refKey != "") {

                            EditCustPointRp _rtn = null;
                            EditCustPointRt _rt = JsonConvert.DeserializeObject<EditCustPointRt>(_t.wParams);
                            _rt.pCustomerRID = Convert.ToInt64(refKey);

                            _rtn = __scmWebApiInfo.EditCustPoint(_rt);

                            if (_rtn != null) {
                                _rtnList = _rtn;
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";

                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetCustomerLoginPw" && refKey != "") {
                            string _oldPw = "";
                            GetCustomer_ByRowID_TelebetResult _rtnLst = null;
                            SetCustomerLoginPwRp _chgPwRtn = null;
                            SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                            _symCrpt.Salt = Lang.wSalt; ;

                            RequestModels.GetByRowIdRt _rt = new RequestModels.GetByRowIdRt();
                            _rt.RowID = Convert.ToInt64(refKey);

                            _rtnLst = __telebetInfo.GetCustomer_ByRowID_Telebet(_rt, ref _rtnErrMsg);

                            // decryst password
                            _oldPw = _symCrpt.Decrypt(_rtnLst.wTelbPw);

                            SetCustomerLoginPwRt _chgPwRt = JsonConvert.DeserializeObject<SetCustomerLoginPwRt>(_t.wParams);


                            _chgPwRt.pCustomerRID = _rt.RowID;
                            _chgPwRt.pOldPassword = _oldPw;
                            _chgPwRtn = __scmWebApiInfo.SetCustomerLoginPw(_chgPwRt);

                            if (_chgPwRtn != null) {
                                _rtnLst = __telebetInfo.GetCustomer_ByRowID_Telebet(_rt, ref _rtnErrMsg);
                                if (_chgPwRt.pNewPassword == _symCrpt.Decrypt(_rtnLst.wTelbPw)) {
                                    _rtnList = _chgPwRtn;
                                    _t.wRtnErrCode = 0;
                                    _t.wRtnMsg = "OK";
                                    _rtnMsg = "OK";
                                } else {
                                    _t.wRtnErrCode = 900;
                                    _t.wRtnMsg = "Fail to change password";
                                    _rtnMsg = "Fail to change password";
                                }
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "TelebetFundInRequest" && refKey != "") {

                            TelebetFundInRequestRp _fundInRtn = new TelebetFundInRequestRp();
                            TelebetFundInRequestRt _rt = JsonConvert.DeserializeObject<TelebetFundInRequestRt>(_t.wParams);
                            _rt.pCustomerRID = Convert.ToInt64(refKey);

                            _fundInRtn = __scmWebApiInfo.TelebetFundInRequest(_rt);

                            if (_fundInRtn != null) {
                                if (_fundInRtn.TelebetTranDtlRowID > 0) {
                                    _refFundInRID = _fundInRtn.TelebetTranDtlRowID;
                                    _status = Func.SetKeyFlowTran(__sGUIDForTestBatchNo, _t.RowID, _t, _refFundInRID.ToString(), __projectName, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);
                                    if (_status) {
                                        _t.wRtnErrCode = 0;
                                        _t.wRtnMsg = "OK";
                                        _rtnList = _fundInRtn;
                                        _rtnMsg = "OK";
                                    } else {
                                        _rtnErrCode = 1001;
                                        _t.wRtnErrCode = 1001;
                                        _t.wRtnMsg = "Error in Write TestFlowTran";
                                        _rtnMsg = "Error in Write TestFlowTran";
                                    }

                                } else {
                                    _t.wRtnErrCode = 901;
                                    _t.wRtnMsg = "Fail to get Fund In Return";
                                    _rtnMsg = "Fail to get Fund In Return";
                                }
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTelebetTranDtl" && _refFundInRID > 0) {


                            SCMv3_SetTelebetTranDtlRt _rt = JsonConvert.DeserializeObject<SCMv3_SetTelebetTranDtlRt>(_t.wParams);
                            _rt.pTelebetTranDtlRID = _refFundInRID;

                            _dtlRtn = __telebetInfo.SCMv3_SetTelebetTranDtl(_rt, ref _rtnErrCode, ref _rtnErrMsg);

                            if (_dtlRtn > 0) {
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnList = _dtlRtn;
                                _rtnMsg = "OK";

                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTransferCentre" && refKey != "" && _refFundInRID > 0 && _dtlRtn > 0) {
                           

                            // Replace Params
                            _t.wParams = _t.wParams.Replace("<<CustRID>>", refKey);
                            _t.wParams = _t.wParams.Replace("<<TeleTranDtlRID>>", _dtlRtn.ToString());

                            SetTransferCentreRt _rt = JsonConvert.DeserializeObject<SetTransferCentreRt>(_t.wParams);
                            _guid = _rt.pGUID;

                            _transferCentreRp = __baseInfo.SetTransferCentre(_rt, ref _guid, ref _rtnErrCode, ref _rtnErrMsg);

                            if (_rtnErrorCode == 0) {
                                _status = Func.SetKeyFlowTran(__sGUIDForTestBatchNo, _t.RowID, _t, _guid, __projectName, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);
                                if (_status) {
                                    _rtnList = _transferCentreRp;
                                    _t.wRtnErrCode = 0;
                                    _t.wRtnMsg = "OK";
                                    _rtnMsg = "OK";
                                } else {
                                    _rtnErrCode = 1001;
                                    _t.wRtnErrCode = 1001;
                                    _t.wRtnMsg = "Error in Write TestFlowTran";
                                    _rtnMsg = "Error in Write TestFlowTran";
                                }

                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "TeleBetApprovalFundInComplete" && _refFundInRID > 0 &&
                                                                _dtlRtn > 0 && _transferCentreRp != null && _transferCentreRp.Count > 0) {

                            SCMv3TeleBetApprovalFundInCompleteRt _rt = JsonConvert.DeserializeObject<SCMv3TeleBetApprovalFundInCompleteRt>(_t.wParams);
                            _rt.pTelebetTranDtlRowID = _refFundInRID;
                            __storeInfo.SCMv3TeleBetApprovalFundInComplete(_rt, ref _rtnErrCode, ref _rtnErrMsg);

                            if (_rtnErrCode == 0) {
                                _rtnList = "";
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }
                        } else if (_t.wAction == "Set" && _t.wMethod == "SetRelatedTableKey" && _refFundInRID > 0) {
                            string _applyKey = "";

                            TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.wParams);

                            if (_rt.pApplyKeyName == "wCustomerRID")
                                _applyKey = refKey;
                            else if (_rt.pApplyKeyName == "TelebetTranRID")
                                _applyKey = _refFundInRID.ToString();
                            else if (_rt.pApplyKeyName == "wGuid")
                                _applyKey = _guid;

                            _status = Func.SetKeyFlowTran(__sGUIDForTestBatchNo, _t.RowID, _t, _applyKey, __projectName, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);

                            if (_status) {
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnList = _applyKey;
                                _rtnMsg = "OK";

                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                        } else if (_t.wAction == "Get" && _t.wMethod == "DataCompare" && _refFundInRID > 0) {
                            string _rtn = "";
                            _status = Func.SetKeyAndCompareTran(__sGUIDForTestBatchNo, _t, "", __testLogConnection, ref _rtn, ref _rtnErrorCode, ref _rtnErrMsg);
                            _refTestRID = _t.RowID;
                            if (_status) {                              
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTestFlowTranDel" && _refFundInRID > 0) {                      
                            _rtnErrCode = 0;
                            _rtnErrMsg = "";
                            _status = Func.SetTestFlowTranDel(__sGUIDForTestBatchNo, _t.RowID, _t, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);

                            if (_status) {                               
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _rtnList = null;
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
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


        /*
        [Test()]
        public void SetAndGetDepartmentTest() {
            if (__testCaseList.Any(x => x.wProcessGrp == "SetAndGetDepartment")) {
                List<TestFlowCaseModel> _tcl = __testCaseList.Where(w => w.wProcessGrp == "SetAndGetDepartment").OrderBy(s => s.wStep).ToList();
                DateTime dtStart = DateTime.Now;
                int iTestCaseSeqNo = 1;
                string TestResult = "";
                string rtnMsg = "";
                long rtnRowID = 0;
                long _refTestRID = 0;

                foreach (TestFlowCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    int? _rtnErrCode = 0;
                    int _rtnErrorCode = 0;
                    string _rtnErrMsg = null;
                    //string _sGUID = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnList = null;

                    try {
                        if (_t.wAction == "Set" && _t.wMethod == "SetDepartment") {
                            _rtnList = __masterInfo.SetDepartment(JsonConvert.DeserializeObject<SetDepartmentRt>(_t.wParams), ref _rtnErrCode, ref _rtnMsg);

                            if (_rtnList != null) {
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            }

                        } else if (_t.wAction == "Get" && _t.wMethod == "GetDepartmentLst") {
                            rtnRowID = 0;
                            List<GetDepartmentLstResult> _rtnDeptLst = new List<GetDepartmentLstResult>();
                            _rtnDeptLst = __masterInfo.GetDepartmentLst(JsonConvert.DeserializeObject<GetDepartmentLstRt>(_t.wParams), ref _rtnMsg);

                            if (_rtnDeptLst != null) {
                                rtnRowID = _rtnDeptLst.Select(s => s.RowID).FirstOrDefault();
                                _rtnList = _rtnDeptLst;
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "UnitTest_SetTestFlowTran" && rtnRowID > 0) {
                            bool _status = false;
                            _rtnErrCode = 0;
                            _rtnErrMsg = "";
                            _refTestRID = _t.RowID;
                            TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.wParams);
                            TestFlowTranModel _testFlowRt = new TestFlowTranModel {
                                RowID = rtnRowID,
                                wDBName = _rt.pDBName,
                                wTableName = _rt.pTableName
                            };

                            _status = Func.SaveTestFlowTran(__sGUIDForTestBatchNo, _t.RowID, _testFlowRt, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);

                            if (_status) {
                                _rtnList = "true";
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _rtnList = "false";
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }
                            rtnRowID = 0;
                        } else if (_t.wAction == "Get" && _t.wMethod == "CompareTran" && _refTestRID > 0) {
                            bool _status = false;
                            _rtnErrCode = 0;
                            _rtnErrMsg = "";
                            TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.wParams);
                            string _test = _rt.pDataStr.ToString();

                            _status = Func.CompareTestTran(__sGUIDForTestBatchNo, _refTestRID, _rt.pFieldLst, _rt.pDataStr.ToString(), __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);

                            if (_status) {
                                _rtnList = "true";
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _rtnList = "false";
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }
                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTestFlowTran_Del" && _refTestRID > 0) {
                            bool _status = false;
                            _rtnErrCode = 0;
                            _rtnErrMsg = "";
                            //_refRID = _t.RowID;
                            //TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.wParams);

                            _status = Func.SetTestFlowTran_Del(__sGUIDForTestBatchNo, _refTestRID, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);

                            if (_status) {
                                _rtnList = "true";
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _rtnList = "false";
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }
                            rtnRowID = 0;
                        }
                        TestFlowResultDtlModel _testResultDtlModel = Func.AddToTestFlowResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
                        if (_testResultDtlModel.wTestResult == "Fail") {
                            TestResult = "Fail";
                            rtnMsg = _testResultDtlModel.wTestResultMessage;
                        }
                    } catch (Exception _ex) {
                        TestFlowResultDtlModel _testResultDtlModel = Func.AddToTestFlowResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
                        TestResult = "Fail";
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
                string msg = "No insert record into qa.mUnitTest table for testing.";
                __testresultlist.Add(Func.AddToTestFlowResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
                Assert.Fail(msg);
            }
        }
        */
        [OneTimeTearDown]
        public void AfterAllTest() {
            //Save result to DB.
            Func.SaveTestFlowResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount, __testLogConnection, __testProcessID);

        }
    }

}
