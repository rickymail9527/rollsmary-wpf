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

        //[Test()]
        //public void SetAgentLoginPwTest() {
        //    if (__testCaseList.Any(x => x.wProcessGrp == "SetAgentLoginPw")) {
        //        List<TestFlowCaseModel> _tcl = __testCaseList.Where(w => w.wProcessGrp == "SetAndGetProcessPokerTran" && w.wStep > 0).OrderBy(s => s.wStep).ToList();
        //        DateTime dtStart = DateTime.Now;
        //        int iTestCaseSeqNo = 1;
        //        string TestResult = "";
        //        string rtnMsg = "";
        //        //long _refTestRID = 0;

        //        foreach (TestFlowCaseModel _t in _tcl) {
        //            string _rtnMsg = "";
        //            int? _rtnErrCode = 0;
        //            int _rtnErrorCode = 0;
        //            string _rtnErrMsg = null;
        //            //string _sGUID = null;
        //            Stopwatch _sw = Stopwatch.StartNew();
        //            SetAgentLoginPwRp _rtnList = null;

        //            try {
        //                if (_t.wAction == "Set" && _t.wMethod == "SetProcessPokerTran") {
        //                    _rtnList = __scmWebApiInfo.SetAgentLoginPw(JsonConvert.DeserializeObject<SetAgentLoginPwRt>(_t.wParams));

        //                    if (_rtnList != null) {
        //                        _rtnErrCode = 0;
        //                        _t.wRtnErrCode = 0;
        //                        _t.wRtnMsg = "OK";
        //                        _rtnMsg = "OK";
        //                    }

        //                }
        //                /*else if (_t.wAction == "Set" && _t.wMethod == "SetKeyAndCompareTran") {
        //                    string _rtn = "";
        //                    bool _status = false;
        //                    long _rid = 0;
        //                    TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.wParams);
        //                    _status = Func.SetKeyAndCompareTran(__sGUIDForTestBatchNo, _t, _rt.pRefKey, __testLogConnection, ref _rtn, ref _rtnErrorCode, ref _rtnErrMsg);
        //                    _refTestRID = _t.RowID;
        //                    if (_status) {
        //                        //_refTestRID = _rt.pRowID;
        //                        _t.wRtnErrCode = 0;
        //                        _t.wRtnMsg = "OK";
        //                        _rtnMsg = "OK";
        //                    } else {
        //                        _t.wRtnErrCode = _rtnErrorCode;
        //                        _t.wRtnMsg = _rtnErrMsg;
        //                        _rtnMsg = _rtnErrMsg;
        //                    }

        //                } else if (_t.wAction == "Set" && _t.wMethod == "SetTestFlowTranDel" && _refTestRID > 0) {
        //                    bool _status = false;
        //                    _rtnErrCode = 0;
        //                    _rtnErrMsg = "";
        //                    _status = Func.SetTestFlowTranDel(__sGUIDForTestBatchNo, _refTestRID, _t, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);

        //                    if (_status) {
        //                        _rtnList = new SetAgentLoginPwRp();
        //                        _t.wRtnErrCode = 0;
        //                        _t.wRtnMsg = "OK";
        //                        _rtnMsg = "OK";
        //                    } else {
        //                        _rtnList = null;
        //                        _t.wRtnErrCode = _rtnErrorCode;
        //                        _t.wRtnMsg = _rtnErrMsg;
        //                        _rtnMsg = _rtnErrMsg;
        //                    }
        //                }*/

        //                TestFlowResultDtlModel _testResultDtlModel = Func.AddToTestFlowResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _rtnMsg, false, null, __testresultlist);
        //                if (_testResultDtlModel.wTestResult == "Fail") {
        //                    TestResult = "Fail";
        //                    rtnMsg = _testResultDtlModel.wTestResultMessage;
        //                }
        //            } catch (Exception _ex) {
        //                TestFlowResultDtlModel _testResultDtlModel = Func.AddToTestFlowResult(_rtnList, __sGUIDForTestBatchNo, _sw, iTestCaseSeqNo, _t, _ex.Message, true, null, __testresultlist);
        //                TestResult = "Fail";
        //                rtnMsg = _testResultDtlModel.wTestResultMessage;
        //            }
        //            iTestCaseSeqNo++;
        //        }
        //        if (TestResult == "Fail") {
        //            Assert.Fail(rtnMsg);
        //        } else {
        //            Assert.Pass("Passed: " + _tcl.Count.ToString() + "Test(s)");
        //        }
        //    } else {
        //        Stopwatch _sw = Stopwatch.StartNew();
        //        string msg = "No insert record into RollsMary_TestFlow table for testing.";
        //        __testresultlist.Add(Func.AddToTestFlowResult(null, __sGUIDForTestBatchNo, _sw, 1, null, msg, true));
        //        Assert.Fail(msg);
        //    }
        //}

        [Test()]
        public void SetCustomerFundInTest() {
            if (__testCaseList.Any(x => x.wProcessGrp == "SetCustomerFundIn")) {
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

                    try {
                        if (_t.wAction == "Set" && _t.wMethod == "NewTelebetCustomer" && _isContinue) {

                            NewTelebetCustomer(_t, ref refKey, ref _rtnList, ref _rtnErrCode, ref _rtnMsg);
                            _t.wRtnErrCode = _rtnErrCode;
                            _t.wRtnMsg = _rtnMsg;

                        } else if (_t.wAction == "Set" && _t.wMethod == "EditCustPoint" && refKey != "" && _isContinue) {

                            EditCustPoint(_t, refKey, ref _rtnList, ref _curPointBal, ref _rtnErrCode, ref _rtnMsg);
                            _t.wRtnErrCode = _rtnErrCode;
                            _t.wRtnMsg = _rtnMsg;

                            /*EditCustPointRp _rtn = null;
                            EditCustPointRt _rt = JsonConvert.DeserializeObject<EditCustPointRt>(_t.wParams);
                            _rt.pCustomerRID = Convert.ToInt64(refKey);
                            _curPointBal = _rt.pCustPointAmt;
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
                            }*/

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetCustomerLoginPw" && refKey != "" && _isContinue) {

                            SetCustomerLoginPw(_t, ref refKey, ref _rtnList, ref _rtnErrCode, ref _rtnMsg);
                            _t.wRtnErrCode = _rtnErrCode;
                            _t.wRtnMsg = _rtnMsg;

                        } else if (_t.wAction == "Set" && _t.wMethod == "TelebetFundInRequest" && refKey != "" && _isContinue) {

                            TelebetFundInRequestRp _fundInRtn = new TelebetFundInRequestRp();
                            TelebetFundInRequestRt _rt = JsonConvert.DeserializeObject<TelebetFundInRequestRt>(_t.wParams);
                            _rt.pCustomerRID = Convert.ToInt64(refKey);

                            _admissionID = _rt.pAdmissionID;
                            _requestAmt = _rt.pAmount;
                            _agentCodeIn = _rt.pAgentCodeIn;
                            _scm_AssignRID = _rt.pRefRID;
                            _fundInRtn = __scmWebApiInfo.TelebetFundInRequest(_rt);

                            if (_fundInRtn != null) {
                                if (_fundInRtn.TelebetTranDtlRowID > 0) {
                                    _refFundInRID = _fundInRtn.TelebetTranDtlRowID;
                                    _t.wRtnErrCode = 0;
                                    _t.wRtnMsg = "OK";
                                    _rtnList = _fundInRtn;
                                    _rtnMsg = "OK";

                                    SCMv3_SetTelebetTranDtlRt _setTelebetTranDtlRt = JsonConvert.DeserializeObject<SCMv3_SetTelebetTranDtlRt>(_t.wParamExt);
                                    _setTelebetTranDtlRt.pTelebetTranDtlRID = _refFundInRID;

                                    _dtlRtn = __telebetInfo.SCMv3_SetTelebetTranDtl(_setTelebetTranDtlRt, ref _rtnErrCode, ref _rtnErrMsg);
                                    if (_dtlRtn <= 0) {
                                        _t.wRtnErrCode = _rtnErrorCode;
                                        _t.wRtnMsg = _rtnErrMsg;
                                        _rtnMsg = _rtnErrMsg;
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

                        }
                        /* else if (_t.wAction == "Set" && _t.wMethod == "SetTelebetTranDtl" && _refFundInRID > 0 && _isContinue) {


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

                         }*/
                        else if (_t.wAction == "Set" && _t.wMethod == "SetTransferCentre" && refKey != "" && _refFundInRID > 0 && _dtlRtn > 0 && _isContinue) {


                            // Replace Params
                            _t.wParams = _t.wParams.Replace("<<CustRID>>", refKey);
                            _t.wParams = _t.wParams.Replace("<<TeleTranDtlRID>>", _dtlRtn.ToString());

                            _transferCentreRt = JsonConvert.DeserializeObject<SetTransferCentreRt>(_t.wParams);
                            _guid = _transferCentreRt.pGUID;

                            _transferCentreRp = SetTransferCentre(_transferCentreRt, ref _guid, ref _rtnErrCode, ref _rtnErrMsg);

                            //_transferCentreRp = __baseInfo.SetTransferCentre(_transferCentreRt, ref _guid, ref _rtnErrCode, ref _rtnErrMsg);

                            if (_rtnErrCode == 0) {
                                //_status = Func.SetKeyFlowTran(__sGUIDForTestBatchNo, _t.RowID, _t, _guid, __projectName, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);
                                //if (_status) {
                                _rtnList = _transferCentreRp;
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                //} else {
                                //    _rtnErrCode = 1001;
                                //    _t.wRtnErrCode = 1001;
                                //    _t.wRtnMsg = "Error in Write TestFlowTran";
                                //    _rtnMsg = "Error in Write TestFlowTran";
                                //}

                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "TeleBetApprovalFundInComplete" && _refFundInRID > 0 &&
                                                                _dtlRtn > 0 && _transferCentreRp != null && _transferCentreRp.Count > 0 && _isContinue) {

                            TeleBetApprovalFundInComplete(_t, _refFundInRID, ref _rtnList, _transferCentreRt, ref _rtnErrCode, ref _rtnMsg);
                            _t.wRtnErrCode = _rtnErrCode;
                            _t.wRtnMsg = _rtnMsg;

                            /*TelebetTranDtlFundInRefModel _fundInRef = new TelebetTranDtlFundInRefModel();
                            List<TelebetTranDtlFundInRefModel> _fundInRefLst = new List<TelebetTranDtlFundInRefModel>();

                            SCMv3TeleBetApprovalFundInCompleteRt _rt = JsonConvert.DeserializeObject<SCMv3TeleBetApprovalFundInCompleteRt>(_t.wParams);
                            _rt.pTelebetTranDtlRID = _refFundInRID;
                            _rt.pIsFundInComplete = "Y";
                            _rt.bMainCompNo = 10;
                            _fundInRef = new TelebetTranDtlFundInRefModel {
                                ActionType = _transferCentreRt.pTransferModelExtend.ActionType,
                                AdmissionID = 0,
                                RecordState = "I",
                                RowID = 0,
                                TelebetTranDtlRID = _refFundInRID,
                                UUID = _transferCentreRt.pGUID,
                                UpdBy = (long)_transferCentreRt.pTransferModel.wUpdBy,
                                UpdDT = DateTime.Now
                            };
                            _fundInRefLst.Add(_fundInRef);
                            _rt.pTelebetTranDtlFundInRefLst = _fundInRefLst;
                            _rt.pChipTranMapping = new List<ChipTranMappingModel>();
                            _rt.pUpdBy = (long)_transferCentreRt.pTransferModel.wUpdBy;

                            __baseInfo.SCMv3TeleBetApprovalFundInComplete(_rt, ref _rtnErrCode, ref _rtnErrMsg);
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
                                _rtnList = "";
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode > 0 ? _rtnErrorCode : _rtnErrCode_end;
                                _t.wRtnMsg = _rtnErrMsg + _rtnErrCode_end;
                                _rtnMsg = _rtnErrMsg + _rtnErrCode_end;
                            }*/

                        } else if (_t.wAction == "Set" && _t.wMethod == "SyncGameHistory" && _refFundInRID > 0 &&
                                                                _dtlRtn > 0 && _transferCentreRp != null && _transferCentreRp.Count > 0 && _isContinue) {
                            SyncGameHistRp _rp = null;


                            SyncGameHistRt _rt = JsonConvert.DeserializeObject<SyncGameHistRt>(_t.wParams);

                            _rt.pDataList.ForEach(s => s.AdmissionID = _admissionID);
                            _rt.pDataList.ForEach(s => s.TranDateTime = DateTime.Now);
                            _rt.pDataList.ForEach(s => s.FundInRID = _refFundInRID);
                            _rt.pDataList.ForEach(s => s.NNChipAmt = _requestAmt);

                            _rp = SyncGameHistory(_rt);

                            if (_rp != null) {
                                _rtnList = _rp;
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "TelebetExit" && _refFundInRID > 0 &&
                                                                _dtlRtn > 0 && _transferCentreRp != null && _transferCentreRp.Count > 0 && _isContinue) {

                            TelebetExitRt _rt = JsonConvert.DeserializeObject<TelebetExitRt>(_t.wParams);
                            _rt.pAdmissionID = _admissionID;
                            _rt.pRefRID = 0;

                            TelebetExitRp _rp = __scmWebApiInfo.TelebetExit(_rt);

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
                        }
                        //else if (_t.wAction == "Set" && _t.wMethod == "SetRelatedTableKey") {
                        //    _applyKey = "";

                        //    //TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.wParams);

                        //    _applyKey = "{\"wAgentCodeIn\":\"" + _agentCodeIn + "\"," +
                        //               "\"wCustomerRID\":" + (refKey == "" ? "-1" : refKey) + "," +
                        //               "\"wAdmissionID\":" + _admissionID.ToString() + "," +
                        //               "\"wAdmissionIDAssign\":\"-999\"," +
                        //               "\"wSCM_AssignRID\":\"" + _scm_AssignRID.ToString() + "\"}";

                        //    _status = Func.SetKeyFlowTran(__sGUIDForTestBatchNo, _t.RowID, _t, _applyKey, __projectName, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);

                        //    if (_status) {
                        //        _t.wRtnErrCode = 0;
                        //        _t.wRtnMsg = "OK";
                        //        _rtnList = _applyKey;
                        //        _rtnMsg = "OK";

                        //    } else {
                        //        _t.wRtnErrCode = _rtnErrorCode;
                        //        _t.wRtnMsg = _rtnErrMsg;
                        //        _rtnMsg = _rtnErrMsg;
                        //    }

                        //} 
                        else if (_t.wAction == "Set" && _t.wMethod == "DataCompare") {

                            string _applyKey = "{\"wAgentCodeIn\":\"" + _agentCodeIn + "\"," +
                                       "\"wCustomerRID\":" + (refKey == "" ? "-1" : refKey) + "," +
                                       "\"wAdmissionID\":" + _admissionID.ToString() + "," +
                                       "\"wAdmissionIDAssign\":\"-999\"," +
                                       "\"wSCM_AssignRID\":\"" + _scm_AssignRID.ToString() + "\"}";
                      
                            _status = DataCompare(__sGUIDForTestBatchNo, _t, _applyKey, _isContinue, __testLogConnection,  __projectName, ref _rtnErrorCode, ref _rtnErrMsg);
                            if (_status) {                               
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                            /* _status = Func.SetKeyFlowTran(__sGUIDForTestBatchNo, _t.RowID, _t, _applyKey, __projectName, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);

                             if (_status) {

                                 string _rtn = "";
                                 TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.wParams);
                                 _status = Func.SetKeyAndCompareTran(__sGUIDForTestBatchNo, _t, "", _rt.pDelayTime, __testLogConnection, ref _rtn, ref _rtnErrorCode, ref _rtnErrMsg);

                                 if (_status) {
                                     _t.wRtnErrCode = 0;
                                     _t.wRtnMsg = "OK";
                                     _rtnMsg = "OK";
                                 } else {
                                     _t.wRtnErrCode = _rtnErrorCode;
                                     _t.wRtnMsg = _rtnErrMsg;
                                     _rtnMsg = _rtnErrMsg;
                                 }
                             } else {
                                 _t.wRtnErrCode = _rtnErrorCode;
                                 _t.wRtnMsg = _rtnErrMsg;
                                 _rtnMsg = _rtnErrMsg;
                             }*/

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTestFlowTranDel") {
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

        [Test()]
        public void SetCustomerFundInWalletTest() {
            if (__testCaseList.Any(x => x.wProcessGrp == "SetCustomerFundInWallet")) {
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
                string _scm_AssignRID = "";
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

                    try {
                        if (_t.wAction == "Set" && _t.wMethod == "NewTelebetCustomer" && _isContinue) {

                            NewTelebetCustomer(_t, ref refKey, ref _rtnList, ref _rtnErrCode, ref _rtnMsg);
                            _t.wRtnErrCode = _rtnErrCode;
                            _t.wRtnMsg = _rtnMsg;

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetCustomerLoginPw" && refKey != "" && _isContinue) {
                            SetCustomerLoginPw(_t, ref refKey, ref _rtnList, ref _rtnErrCode, ref _rtnMsg);
                            _t.wRtnErrCode = _rtnErrCode;
                            _t.wRtnMsg = _rtnMsg;

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetProcessTelebetWalletTran" && refKey != "" && _isContinue) {

                            SetProcessTelebetWalletTranRt _rt = JsonConvert.DeserializeObject<SetProcessTelebetWalletTranRt>(_t.wParams);

                            _agentCodeIn = _rt.pData.Select(s => s.AgentCodeIn).FirstOrDefault();
                            _walletTranRID = __telebetInfo.SetProcessTelebetWalletTran(_rt, ref _rtnErrCode, ref _rtnErrMsg);

                            if (_walletTranRID > 0) {

                                //_status = Func.SetKeyFlowTran(__sGUIDForTestBatchNo, _t.RowID, _t, _walletTranRID.ToString(), __projectName, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);

                                // if (_status) {
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnList = _walletTranRID;
                                _rtnMsg = "OK";
                                //} else {
                                //    _rtnErrCode = 1002;
                                //    _t.wRtnErrCode = 1002;
                                //    _t.wRtnMsg = "Error in Write Wallet Tran";
                                //    _rtnMsg = _t.wRtnMsg;
                                //}
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }
                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTransferCentre" && refKey != "" && _walletTranRID > 0 && _isContinue) {

                            // Replace Params
                            // _t.wParams = _t.wParams.Replace("<<CustRID>>", refKey);
                            _t.wParams = _t.wParams.Replace("<<TranRID>>", _walletTranRID.ToString());

                            _transferCentreRt = JsonConvert.DeserializeObject<SetTransferCentreRt>(_t.wParams);
                            _guid = _transferCentreRt.pGUID;
                            _customerRID_Chip = (long)_transferCentreRt.pTransferModel.wCustomerRid;

                            _transferCentreRp = SetTransferCentre(_transferCentreRt, ref _guid, ref _rtnErrCode, ref _rtnErrMsg);

                            // _transferCentreRp = __baseInfo.SetTransferCentre(_transferCentreRt, ref _guid, ref _rtnErrCode, ref _rtnErrMsg);

                            if (_rtnErrCode == 0) {
                                // _status = Func.SetKeyFlowTran(__sGUIDForTestBatchNo, _t.RowID, _t, _guid, __projectName, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);
                                //if (_status) {
                                _rtnList = _transferCentreRp;
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                //} else {
                                //    _rtnErrCode = 1001;
                                //    _t.wRtnErrCode = 1001;
                                //    _t.wRtnMsg = "Error in Write TestFlowTran";
                                //    _rtnMsg = "Error in Write TestFlowTran";
                                //}

                            } else {
                                _isContinue = false;
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetProcessTelebetWalletTranUpdate" && _guid != "" && _walletTranRID > 0 && _isContinue) {
                            List<GetTelebetWalletTranByRowIDResult> _walletLst = new List<GetTelebetWalletTranByRowIDResult>();
                            GetTelebetWalletTranByRowIDResult _rec = new GetTelebetWalletTranByRowIDResult();

                            GetTelebetWalletTranByRowIDRt _walletRt = new GetTelebetWalletTranByRowIDRt(); ;
                            _walletRt.pRowID = _walletTranRID;

                            _walletLst = __telebetInfo.GetTelebetWalletTranByRowID(_walletRt, ref _rtnErrMsg);

                            _rec = _walletLst.FirstOrDefault();

                            SetProcessTelebetWalletTranRt _rt = JsonConvert.DeserializeObject<SetProcessTelebetWalletTranRt>(_t.wParams);

                            _rt.pData.ForEach(fe => fe.RowID = _walletTranRID);
                            _rt.pData.ForEach(fe => fe.UUID = _rec.UUID);
                            _rt.pData.ForEach(fe => fe.UUIDChipB = _guid);

                            _walletTranRID = __telebetInfo.SetProcessTelebetWalletTran(_rt, ref _rtnErrCode, ref _rtnErrMsg);

                            if (_walletTranRID > 0 && _rtnErrCode == 0) {
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnList = _walletTranRID;
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }
                        } else if (_t.wAction == "Set" && _t.wMethod == "telebetAssignPoint" && refKey != "" && _isContinue) {

                            TelebetAssignPointRp _rp = new TelebetAssignPointRp();
                            TelebetAssignPointRt _rt = JsonConvert.DeserializeObject<TelebetAssignPointRt>(_t.wParams);
                            _admissionID = _rt.pAdmissionID;
                            _rt.pCustomerRID = Convert.ToInt64(refKey);
                            _scm_AssignRID = _rt.pRefRID.ToString();
                            _rp = __scmWebApiInfo.TelebetAssignPoint(_rt);

                            if (_rp != null && _rp.TelebetTranDtlRowID > 0) {
                                _refFundInRID = _rp.TelebetTranDtlRowID;
                                //_status = Func.SetKeyFlowTran(__sGUIDForTestBatchNo, _t.RowID, _t, _rp.TelebetTranDtlRowID.ToString(), __projectName, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);

                                //if (_status) {
                                _rtnList = _rp;
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                //} else {
                                //    _rtnErrCode = 1001;
                                //    _t.wRtnErrCode = 1001;
                                //    _t.wRtnMsg = "Error in Write SetKeyFlowTran";
                                //    _rtnMsg = _t.wRtnMsg;
                                //}
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "syncGameHistory" && refKey != "" && _refFundInRID > 0 && _admissionID > 0 && _isContinue) {

                            SyncGameHistRp _rp = new SyncGameHistRp();
                            SyncGameHistRt _rt = JsonConvert.DeserializeObject<SyncGameHistRt>(_t.wParams);
                            _rt.pDataList.ForEach(fs => fs.FundInRID = _refFundInRID);

                            _rp = SyncGameHistory(_rt);

                            if (_rp != null) {
                                _rtnList = _rp;
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "telebetFundInFromEasyBet" && refKey != "" && _refFundInRID > 0 && _isContinue) {

                            TelebetFundInFromEasyBetRp _rp = new TelebetFundInFromEasyBetRp();
                            TelebetFundInFromEasyBetRt _rt = JsonConvert.DeserializeObject<TelebetFundInFromEasyBetRt>(_t.wParams);
                            _admissionIDTo = _rt.pAdmissionIDTo;
                            _rp = __scmWebApiInfo.TelebetFundInFromEasyBet(_rt);

                            if (_rp != null && _rp.TelebetTranDtlRowID > 0) {
                                _easyBetFundInRID = _rp.TelebetTranDtlRowID;
                                // _status = Func.SetKeyFlowTran(__sGUIDForTestBatchNo, _t.RowID, _t, _easyBetFundInRID.ToString(), __projectName, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);

                                //  if (_status) {
                                _rtnList = _rp;
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                //} else {
                                //    _rtnErrCode = 1001;
                                //    _t.wRtnErrCode = 1001;
                                //    _t.wRtnMsg = "Error in Write SetKeyFlowTran";
                                //    _rtnMsg = _t.wRtnMsg;
                                //}
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "syncGameHistoryOther" && refKey != "" && _refFundInRID > 0 && _admissionID > 0 && _isContinue) {

                            SyncGameHistRp _rp = new SyncGameHistRp();
                            SyncGameHistRt _rt = JsonConvert.DeserializeObject<SyncGameHistRt>(_t.wParams);
                            _rt.pDataList.ForEach(fs => fs.FundInRID = _easyBetFundInRID);

                            _rp = SyncGameHistory(_rt);

                            if (_rp != null) {
                                _rtnList = _rp;
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "syncGameHistoryOnBet" && refKey != "" && _easyBetFundInRID > 0 && _admissionIDTo > 0 && _isContinue) {

                            SyncGameHistRp _rp = new SyncGameHistRp();
                            SyncGameHistRt _rt = JsonConvert.DeserializeObject<SyncGameHistRt>(_t.wParams);
                            _rt.pDataList.ForEach(fs => fs.FundInRID = _easyBetFundInRID);

                            _rp = SyncGameHistory(_rt);

                            if (_rp != null) {
                                _rtnList = _rp;
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "TelebetExit" && _refFundInRID > 0 && _admissionIDTo > 0 && _isContinue) {

                            TelebetExitRt _rt = JsonConvert.DeserializeObject<TelebetExitRt>(_t.wParams);
                            _rt.pAdmissionID = _admissionIDTo;
                            _rt.pRefRID = 0;

                            TelebetExitRp _rp = __scmWebApiInfo.TelebetExit(_rt);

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
                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTelebetWalletCashout" && _walletTranRID > 0 &&
                                                                  _transferCentreRp != null && _transferCentreRp.Count > 0 && _isContinue) {

                            SetTelebetWalletCashout(_t, ref _chipRID_Wallet, ref _rtnList, ref _rtnErrCode, ref _rtnMsg);
                            _t.wRtnErrCode = _rtnErrCode;
                            _t.wRtnMsg = _rtnMsg;

                            /* List<DataContext.SUNERP.TelebetContext.SetTelebetWalletCashoutResult> _rp = new List<DataContext.SUNERP.TelebetContext.SetTelebetWalletCashoutResult>();
                             SetTelebetWalletCashoutRt _rt = JsonConvert.DeserializeObject<SetTelebetWalletCashoutRt>(_t.wParams);

                             _rp = __telebetInfo.SetTelebetWalletCashout(_rt, ref _rtnErrCode, ref _rtnErrMsg, ref _cashoutGuid);

                             if (_rtnErrCode == 0 && !string.IsNullOrEmpty(_cashoutGuid)) {
                                 // _status = Func.SetKeyFlowTran(__sGUIDForTestBatchNo, _t.RowID, _t, _cashoutGuid, __projectName, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);

                                 //if (_status) {
                                 _chipRID_Wallet = (long)_rp.Select(s=>s.RowID).FirstOrDefault();
                                     _rtnList = _rp;
                                     _t.wRtnErrCode = 0;
                                     _t.wRtnMsg = "OK";
                                     _rtnMsg = "OK";
                                 //} else {
                                 //    _rtnErrCode = 1001;
                                 //    _t.wRtnErrCode = 1001;
                                 //    _t.wRtnMsg = "Error in Write SetKeyFlowTran";
                                 //    _rtnMsg = _t.wRtnMsg;
                                 //}
                             } else {
                                 _t.wRtnErrCode = _rtnErrorCode;
                                 _t.wRtnMsg = _rtnErrMsg;
                                 _rtnMsg = _rtnErrMsg;
                             }*/

                        } 
                        /*else if (_t.wAction == "Set" && _t.wMethod == "SetRelatedTableKey" && _isContinue) {

                            _applyKey = "{\"wAgentCodeIn\":\"" + _agentCodeIn + "\"," +
                                   "\"wCustomerRID\":" + (refKey == "" ? "-1" : refKey) + "," +
                                   "\"wAdmissionID\":" + _admissionID.ToString() + "," +
                                   "\"wAdmissionIDAssign\":\"" + _admissionIDTo.ToString() + "\"," +
                                   "\"wCustomerRID_Chip\":\"" + _customerRID_Chip.ToString() + "\"," +
                                   "\"wChipRID_Wallet\":\"" + _chipRID_Wallet.ToString() + "\"," +
                                   "\"wSCM_AssignRID\":\"" + _scm_AssignRID.ToString() + "\"}";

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

                        } */
                        else if (_t.wAction == "Set" && _t.wMethod == "DataCompare") {
                            string _applyKey = "{\"wAgentCodeIn\":\"" + _agentCodeIn + "\"," +
                                  "\"wCustomerRID\":" + (refKey == "" ? "-1" : refKey) + "," +
                                  "\"wAdmissionID\":" + _admissionID.ToString() + "," +
                                  "\"wAdmissionIDAssign\":\"" + _admissionIDTo.ToString() + "\"," +
                                  "\"wCustomerRID_Chip\":\"" + _customerRID_Chip.ToString() + "\"," +
                                  "\"wChipRID_Wallet\":\"" + _chipRID_Wallet.ToString() + "\"," +
                                  "\"wSCM_AssignRID\":\"" + _scm_AssignRID.ToString() + "\"}";

                            _status = DataCompare(__sGUIDForTestBatchNo, _t, _applyKey, _isContinue, __testLogConnection, __projectName, ref _rtnErrorCode, ref _rtnErrMsg);
                            if (_status) {
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }
                            /* string _rtn = "";
                            TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.wParams);

                            _status = Func.SetKeyAndCompareTran(__sGUIDForTestBatchNo, _t, "", _rt.pDelayTime, __testLogConnection, ref _rtn, ref _rtnErrorCode, ref _rtnErrMsg);
                            //_refTestRID = _t.RowID;
                            if (_status) {
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }*/

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTestFlowTranDel") {
                            _rtnErrCode = 0;
                            _rtnErrMsg = "";
                            _status = Func.SetTestFlowTranDel(__sGUIDForTestBatchNo, _t.RowID, _t, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);

                            if (_status) {
                                TestCaseRt _rt = new TestCaseRt() { pAgentCodeIn = _agentCodeIn };
                                _status = Func.RecalTelebetWalletBal_ByAgentCodeIn(__SUNERPConnection, _rt, ref _rtnErrorCode, ref _rtnErrMsg);

                                if (_status) {
                                    _t.wRtnErrCode = 0;
                                    _t.wRtnMsg = "OK";
                                    _rtnMsg = "OK";
                                    _rtnList = "Deleted";
                                } else {
                                    _t.wRtnErrCode = _rtnErrorCode;
                                    _t.wRtnMsg = _rtnErrMsg;
                                    _rtnMsg = _rtnErrMsg;
                                }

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

        [Test()]
        public void SetCustomerFundInEasyBetTest() {
            if (__testCaseList.Any(x => x.wProcessGrp == "SetCustomerFundInEasyBet")) {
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


                    //string _sGUID = null;
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnList = null;

                    try {
                        if (_t.wAction == "Set" && _t.wMethod == "NewTelebetCustomer" && _isContinue) {
                            NewTelebetCustomer(_t, ref refKey, ref _rtnList, ref _rtnErrCode, ref _rtnMsg);
                            _t.wRtnErrCode = _rtnErrCode;
                            _t.wRtnMsg = _rtnMsg;

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetCustomerLoginPw" && refKey != "" && _isContinue) {
                            SetCustomerLoginPw(_t, ref refKey, ref _rtnList, ref _rtnErrCode, ref _rtnMsg);
                            _t.wRtnErrCode = _rtnErrCode;
                            _t.wRtnMsg = _rtnMsg;

                        } else if (_t.wAction == "Set" && _t.wMethod == "EditCustPoint" && refKey != "" && _isContinue) {
                            decimal _tmpValue = 0;

                            EditCustPoint(_t, refKey, ref _rtnList, ref _tmpValue, ref _rtnErrCode, ref _rtnMsg);
                            _t.wRtnErrCode = _rtnErrCode;
                            _t.wRtnMsg = _rtnMsg;

                            /*
                            EditCustPointRp _rp = new EditCustPointRp();
                            EditCustPointRt _rt = JsonConvert.DeserializeObject<EditCustPointRt>(_t.wParams);
                            _rt.pCustomerRID = Convert.ToInt64(refKey);

                            _rp = __scmWebApiInfo.EditCustPoint(_rt);

                            if (_rp != null) {
                                //_status = Func.SetKeyFlowTran(__sGUIDForTestBatchNo, _t.RowID, _t, _rt.pRefRid.ToString(), __projectName, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);
                                //if (_status) {
                                    _rtnErrCode = 0;
                                    _t.wRtnErrCode = 0;
                                    _t.wRtnMsg = "OK";
                                    _rtnMsg = "OK";
                                //} else {
                                //    _rtnErrCode = 1001;
                                //    _t.wRtnErrCode = 1001;
                                //    _t.wRtnMsg = "Error in Write TestFlowTran";
                                //    _rtnMsg = "Error in Write TestFlowTran";
                                //}
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }*/

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetPropsChipTran" && refKey != "" && _isContinue) {

                            RequestModels.Telebet.SetPropsChipTranRt _rt = JsonConvert.DeserializeObject<RequestModels.Telebet.SetPropsChipTranRt>(_t.wParams);

                            _propsChipTranRID = __telebetInfo.SetPropsChipTran(_rt, ref _rtnErrCode, ref _rtnErrMsg);

                            if (_propsChipTranRID > 0) {
                                //_status = Func.SetKeyFlowTran(__sGUIDForTestBatchNo, _t.RowID, _t, _propsChipTranRID.ToString(), __projectName, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);

                                //if (_status) {
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnList = _propsChipTranRID;
                                _rtnMsg = "OK";
                                //} else {
                                //    _rtnErrCode = 1002;
                                //    _t.wRtnErrCode = 1002;
                                //    _t.wRtnMsg = "Error in Write SetPropsChipTran";
                                //    _rtnMsg = _t.wRtnMsg;
                                //}
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }
                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTransferCentre" && refKey != "" && _propsChipTranRID > 0 && _isContinue) {

                            // Replace Params
                            //_t.wParams = _t.wParams.Replace("<<CustRID>>", refKey);

                            _transferCentreRt = JsonConvert.DeserializeObject<SetTransferCentreRt>(_t.wParams);
                            _guid = _transferCentreRt.pGUID;
                            _transferCentreRp = new List<SetTransferCentreResult>();

                            _transferCentreRp = SetTransferCentre(_transferCentreRt, ref _guid, ref _rtnErrCode, ref _rtnErrMsg);
                            //_transferCentreRp = __baseInfo.SetTransferCentre(_transferCentreRt, ref _guid, ref _rtnErrCode, ref _rtnErrMsg);

                            if (_rtnErrorCode == 0) {
                                //_status = Func.SetKeyFlowTran(__sGUIDForTestBatchNo, _t.RowID, _t, _guid, __projectName, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);
                                //if (_status) {
                                _rtnList = _transferCentreRp;
                                _chipTranRID = (long)_transferCentreRp.Select(s => s.RowID).FirstOrDefault();
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                //} else {
                                //    _rtnErrCode = 1001;
                                //    _t.wRtnErrCode = 1001;
                                //    _t.wRtnMsg = "Error in Write TestFlowTran";
                                //    _rtnMsg = "Error in Write TestFlowTran";
                                //}

                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetPropsChipTranUpdate" && _guid != "" && _propsChipTranRID > 0 && _chipTranRID > 0 && _isContinue) {
                            /* update 
                             * RowID , eChipTranRID
                            */
                            RequestModels.Store.SetPropsChipTranRt _rt = JsonConvert.DeserializeObject<RequestModels.Store.SetPropsChipTranRt>(_t.wParams);
                            _rt.pData.RowID = _propsChipTranRID;
                            _rt.pData.wChipTranRid = _chipTranRID;

                            _propsChipTranRID = __storeInfo.SetPropsChipTran(_rt, ref _rtnErrCode, ref _rtnErrMsg);

                            if (_propsChipTranRID > 0) {
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnList = _propsChipTranRID;
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }
                        } else if (_t.wAction == "Set" && _t.wMethod == "ERollTranRecordInsertXML" && _guid != "" && _propsChipTranRID > 0 && _chipTranRID > 0 && _isContinue) {
                            string _rtnAgentMsg = "";
                            ERollTranRecordInsertXMLRt _rt = JsonConvert.DeserializeObject<ERollTranRecordInsertXMLRt>(_t.wParams);
                            _rollGuid = _rt.pData.Select(s => s.wGuid).FirstOrDefault();

                            __rollingInfo.ERollTranRecordInsertXML(_rt, ref _rtnErrCode, ref _rtnErrMsg, ref _rtnRollTranDtlRID, ref _rtnRollTranRID, ref _rtnAgentMsg);

                            if (_rtnErrCode == 0) {
                                //_status = Func.SetKeyFlowTran(__sGUIDForTestBatchNo, _t.RowID, _t, _rt.pData.Select(s => s.wGuid).FirstOrDefault(), __projectName, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);
                                //if (_status) {
                                _rtnList = "";
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                //} else {
                                //    _rtnErrCode = 1001;
                                //    _t.wRtnErrCode = 1001;
                                //    _t.wRtnMsg = "Error in Write TestFlowTran";
                                //    _rtnMsg = "Error in Write TestFlowTran";
                                //}

                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }
                        } else if (_t.wAction == "Set" && _t.wMethod == "SetAgentFollowForMDClient" && _rtnRollTranRID > 0 && _isContinue) {

                            List<SetAgentFollowForMDClientResult> _rp = new List<SetAgentFollowForMDClientResult>();
                            SetAgentFollowForMDClientRt _rt = JsonConvert.DeserializeObject<SetAgentFollowForMDClientRt>(_t.wParams);

                            _rp = __rollingInfo.SetAgentFollowForMDClient(_rt, ref _rtnErrCode, ref _rtnErrMsg);

                            if (_rtnErrCode == 0 || _rtnErrCode == 300 || _rtnErrCode == 100) {
                                _rtnList = _rp;
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";

                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "PropsChipFundIn" && _rtnRollTranRID > 0 && _isContinue) {

                            PropsChipFundInRt _rt = JsonConvert.DeserializeObject<PropsChipFundInRt>(_t.wParams);
                            _rt.pFundInTranRid = _propsChipTranRID;
                            _rt.pRollTranRid = (long)_rtnRollTranRID;
                            __rollingInfo.PropsChipFundIn(_rt, ref _rtnErrCode, ref _rtnErrMsg);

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

                        } else if (_t.wAction == "Set" && _t.wMethod == "EasybetFundInRequest" && refKey != "" && _isContinue) {

                            EasybetFundInRequestRp _rp = new EasybetFundInRequestRp();
                            EasybetFundInRequestRt _rt = JsonConvert.DeserializeObject<EasybetFundInRequestRt>(_t.wParams);
                            _rt.pCustomerRID = Convert.ToInt64(refKey);
                            _admissionID_Member = _rt.pAdmissionID;
                            _scm_AssignRID = _rt.pRefRID.ToString();
                            _agentCodeIn = _rt.pAgentCodeIn;

                            _rp = __scmWebApiInfo.EasybetFundInRequest(_rt);

                            if (_rp != null) {
                                _easyBetFundInRID_Member = _rp.TelebetTranDtlRowID;
                                //_status = Func.SetKeyFlowTran(__sGUIDForTestBatchNo, _t.RowID, _t, _easyBetFundInRID_Member.ToString(), __projectName, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);

                                //if (_status) {
                                _rtnList = _rp;
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                //} else {
                                //    _rtnErrCode = 1001;
                                //    _t.wRtnErrCode = 1001;
                                //    _t.wRtnMsg = "Error in Write SetKeyFlowTran";
                                //    _rtnMsg = _t.wRtnMsg;
                                //}

                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetProcessTelebetWalletTran" && refKey != "" && _isContinue) {

                            long _rp = 0;
                            SetProcessTelebetWalletTranRt _rt = JsonConvert.DeserializeObject<SetProcessTelebetWalletTranRt>(_t.wParams);
                            _rt.pData.ForEach(fs => fs.TelebetTranDtlRID = _easyBetFundInRID_Member);

                            _rp = __telebetInfo.SetProcessTelebetWalletTran(_rt, ref _rtnErrCode, ref _rtnErrMsg);

                            if (_rp > 0) {
                                _walletRID = _rp;
                                //_status = Func.SetKeyFlowTran(__sGUIDForTestBatchNo, _t.RowID, _t, _walletRID.ToString(), __projectName, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);

                                // if (_status) {
                                _rtnList = _rp;
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                //} else {
                                //    _rtnErrCode = 1001;
                                //    _t.wRtnErrCode = 1001;
                                //    _t.wRtnMsg = "Error in Write SetKeyFlowTran";
                                //    _rtnMsg = _t.wRtnMsg;
                                //}

                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTransferCentreMember" && refKey != "" && _easyBetFundInRID_Member > 0 && _walletRID > 0 && _isContinue) {

                            // Replace Params
                            //_t.wParams = _t.wParams.Replace("<<CustRID>>", refKey);

                            _transferCentreRt = JsonConvert.DeserializeObject<SetTransferCentreRt>(_t.wParams);
                            _transferCentreRt.pTransferModel.wCustomerRid = Convert.ToInt64(refKey);
                            _transferCentreRt.pTransferModelExtend.wTelebetWalletRowID = _walletRID;
                            _transferCentreRt.pTransferModelExtend.TelebetTranDtlRowID = _easyBetFundInRID_Member;
                            _guid_Member = _transferCentreRt.pGUID;

                            _transferCentreRp = SetTransferCentre(_transferCentreRt, ref _guid_Member, ref _rtnErrCode, ref _rtnErrMsg);

                            //_transferCentreRp = __baseInfo.SetTransferCentre(_transferCentreRt, ref _guid_Member, ref _rtnErrCode, ref _rtnErrMsg);

                            if (_rtnErrorCode == 0) {
                                //_status = Func.SetKeyFlowTran(__sGUIDForTestBatchNo, _t.RowID, _t, _guid_Member, __projectName, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);
                                //if (_status) {
                                _rtnList = _transferCentreRp;
                                _chipTranRID = (long)_transferCentreRp.Select(s => s.RowID).FirstOrDefault();
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                //} else {
                                //    _rtnErrCode = 1001;
                                //    _t.wRtnErrCode = 1001;
                                //    _t.wRtnMsg = "Error in Write TestFlowTran";
                                //    _rtnMsg = "Error in Write TestFlowTran";
                                //}

                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "TeleBetApprovalFundInComplete" && _easyBetFundInRID_Member > 0 &&
                                                                 _transferCentreRp != null && _transferCentreRp.Count > 0 && _isContinue) {

                            TeleBetApprovalFundInComplete(_t, _easyBetFundInRID_Member, ref _rtnList, _transferCentreRt, ref _rtnErrCode, ref _rtnMsg);
                            _t.wRtnErrCode = _rtnErrCode;
                            _t.wRtnMsg = _rtnMsg;

                            /*TelebetTranDtlFundInRefModel _fundInRef = new TelebetTranDtlFundInRefModel();
                            List<TelebetTranDtlFundInRefModel> _fundInRefLst = new List<TelebetTranDtlFundInRefModel>();

                            SCMv3TeleBetApprovalFundInCompleteRt _rt = JsonConvert.DeserializeObject<SCMv3TeleBetApprovalFundInCompleteRt>(_t.wParams);
                            _rt.pTelebetTranDtlRID = _easyBetFundInRID_Member;
                            _rt.pIsFundInComplete = "Y";
                            _rt.bMainCompNo = 10;
                            _fundInRef = new TelebetTranDtlFundInRefModel {
                                ActionType = _transferCentreRt.pTransferModelExtend.ActionType,
                                AdmissionID = 0,
                                RecordState = "I",
                                RowID = 0,
                                TelebetTranDtlRID = _easyBetFundInRID_Member,
                                UUID = _transferCentreRt.pGUID,
                                UpdBy = (long)_transferCentreRt.pTransferModel.wUpdBy,
                                UpdDT = DateTime.Now
                            };
                            _fundInRefLst.Add(_fundInRef);
                            _rt.pTelebetTranDtlFundInRefLst = _fundInRefLst;
                            _rt.pChipTranMapping = new List<ChipTranMappingModel>();
                            _rt.pUpdBy = (long)_transferCentreRt.pTransferModel.wUpdBy;

                            __baseInfo.SCMv3TeleBetApprovalFundInComplete(_rt, ref _rtnErrCode, ref _rtnErrMsg);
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
                                _rtnList = "";
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode > 0 ? _rtnErrorCode : _rtnErrCode_end;
                                _t.wRtnMsg = _rtnErrMsg + _rtnErrCode_end;
                                _rtnMsg = _rtnErrMsg + _rtnErrCode_end;
                            }*/

                        } else if (_t.wAction == "Set" && _t.wMethod == "syncGameHistory" && refKey != "" && _easyBetFundInRID_Member > 0 && _admissionID_Member > 0 && _isContinue) {

                            SyncGameHistRp _rp = new SyncGameHistRp();

                            _t.wParams = _t.wParams.Replace("<<TranRID>>", _easyBetFundInRID_Member.ToString());
                            SyncGameHistRt _rt = JsonConvert.DeserializeObject<SyncGameHistRt>(_t.wParams);
                            _rt.pDataList.ForEach(fs => fs.AdmissionID = _admissionID_Member);

                            _rp = SyncGameHistory(_rt);

                            if (_rp != null) {
                                _rtnList = _rp;
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "TelebetExit" && _easyBetFundInRID_Member > 0 && _admissionID_Member > 0 && _isContinue) {

                            TelebetExitRt _rt = JsonConvert.DeserializeObject<TelebetExitRt>(_t.wParams);
                            _rt.pAdmissionID = _admissionID_Member;
                            _rt.pRefRID = 0;

                            TelebetExitRp _rp = __scmWebApiInfo.TelebetExit(_rt);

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
                        } 
                        /*else if (_t.wAction == "Set" && _t.wMethod == "SetRelatedTableKey") {
                            _applyKey = "{\"wAgentCodeIn\":\"" + _agentCodeIn + "\"," +
                                  "\"wCustomerRID\":" + (refKey == "" ? "-1" : refKey) + "," +
                                  "\"wAdmissionID\":" + _admissionID_Member.ToString() + "," +
                                  "\"wAdmissionIDAssign\":\"" + _admissionIDTo.ToString() + "\"," +
                                  "\"wRollGuid\":\"" + _rollGuid + "\"," +
                                  "\"wPropsChipTranRID\":\"" + _propsChipTranRID.ToString() + "\"," +
                                  "\"wSCM_AssignRID\":\"" + _scm_AssignRID.ToString() + "\"}";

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

                        } */
                        else if (_t.wAction == "Set" && _t.wMethod == "DataCompare") {
                            string _applyKey = "{\"wAgentCodeIn\":\"" + _agentCodeIn + "\"," +
                                 "\"wCustomerRID\":" + (refKey == "" ? "-1" : refKey) + "," +
                                 "\"wAdmissionID\":" + _admissionID_Member.ToString() + "," +
                                 "\"wAdmissionIDAssign\":\"" + _admissionIDTo.ToString() + "\"," +
                                 "\"wRollGuid\":\"" + _rollGuid + "\"," +
                                 "\"wPropsChipTranRID\":\"" + _propsChipTranRID.ToString() + "\"," +
                                 "\"wSCM_AssignRID\":\"" + _scm_AssignRID.ToString() + "\"}";

                            _status = DataCompare(__sGUIDForTestBatchNo, _t, _applyKey, _isContinue, __testLogConnection, __projectName, ref _rtnErrorCode, ref _rtnErrMsg);
                            if (_status) {
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                            /*string _rtn = "";
                            TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.wParams);

                            _status = Func.SetKeyAndCompareTran(__sGUIDForTestBatchNo, _t, "", _rt.pDelayTime, __testLogConnection, ref _rtn, ref _rtnErrorCode, ref _rtnErrMsg);
                            //_refTestRID = _t.RowID;
                            if (_status) {
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }*/

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTestFlowTranDel") {
                            _rtnErrCode = 0;
                            _rtnErrMsg = "";
                            _status = Func.SetTestFlowTranDel(__sGUIDForTestBatchNo, _t.RowID, _t, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);

                            if (_status) {
                                TestCaseRt _rt = new TestCaseRt() { pAgentCodeIn = _agentCodeIn };
                                _status = Func.RecalTelebetWalletBal_ByAgentCodeIn(__SUNERPConnection, _rt, ref _rtnErrorCode, ref _rtnErrMsg);

                                if (_status) {
                                    _t.wRtnErrCode = 0;
                                    _t.wRtnMsg = "OK";
                                    _rtnMsg = "OK";
                                    _rtnList = "Deleted";
                                } else {
                                    _t.wRtnErrCode = _rtnErrorCode;
                                    _t.wRtnMsg = _rtnErrMsg;
                                    _rtnMsg = _rtnErrMsg;
                                }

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

        [Test()]
        public void SetCustomerFundInWalletEasyBetTest() {
            if (__testCaseList.Any(x => x.wProcessGrp == "SetCustomerFundInWalletEasyBet")) {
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

                    try {
                        if (_t.wAction == "Set" && _t.wMethod == "NewTelebetCustomer" && _isContinue) {
                            NewTelebetCustomer(_t, ref refKey, ref _rtnList, ref _rtnErrCode, ref _rtnMsg);
                            _t.wRtnErrCode = _rtnErrCode;
                            _t.wRtnMsg = _rtnMsg;

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetCustomerLoginPw" && refKey != "" && _isContinue) {
                            SetCustomerLoginPw(_t, ref refKey, ref _rtnList, ref _rtnErrCode, ref _rtnMsg);
                            _t.wRtnErrCode = _rtnErrCode;
                            _t.wRtnMsg = _rtnMsg;

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetProcessTelebetWalletTran" && refKey != "" && _isContinue) {

                            SetProcessTelebetWalletTranRt _rt = JsonConvert.DeserializeObject<SetProcessTelebetWalletTranRt>(_t.wParams);

                            _agentCodeIn = _rt.pData.Select(s => s.AgentCodeIn).FirstOrDefault();
                            _walletTranRID = __telebetInfo.SetProcessTelebetWalletTran(_rt, ref _rtnErrCode, ref _rtnErrMsg);

                            if (_walletTranRID > 0) {

                                //_status = Func.SetKeyFlowTran(__sGUIDForTestBatchNo, _t.RowID, _t, _walletTranRID.ToString(), __projectName, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);

                                //if (_status) {
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnList = _walletTranRID;
                                _rtnMsg = "OK";
                                //} else {
                                //    _rtnErrCode = 1002;
                                //    _t.wRtnErrCode = 1002;
                                //    _t.wRtnMsg = "Error in Write Wallet Tran";
                                //    _rtnMsg = _t.wRtnMsg;
                                //}
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }
                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTransferCentre" && refKey != "" && _walletTranRID > 0 && _isContinue) {

                            // Replace Params
                            _t.wParams = _t.wParams.Replace("<<CustRID>>", refKey);
                            _t.wParams = _t.wParams.Replace("<<TranRID>>", _walletTranRID.ToString());

                            _transferCentreRt = JsonConvert.DeserializeObject<SetTransferCentreRt>(_t.wParams);
                            _guid = _transferCentreRt.pGUID;

                            _transferCentreRp = SetTransferCentre(_transferCentreRt, ref _guid, ref _rtnErrCode, ref _rtnErrMsg);

                            //_transferCentreRp = __baseInfo.SetTransferCentre(_transferCentreRt, ref _guid, ref _rtnErrCode, ref _rtnErrMsg);

                            if (_rtnErrorCode == 0) {
                                //_status = Func.SetKeyFlowTran(__sGUIDForTestBatchNo, _t.RowID, _t, _guid, __projectName, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);
                                //if (_status) {
                                _rtnList = _transferCentreRp;
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                //} else {
                                //    _rtnErrCode = 1001;
                                //    _t.wRtnErrCode = 1001;
                                //    _t.wRtnMsg = "Error in Write TestFlowTran";
                                //    _rtnMsg = "Error in Write TestFlowTran";
                                //}

                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetProcessTelebetWalletTranUpdate" && _guid != "" && _walletTranRID > 0 && _isContinue) {
                            List<GetTelebetWalletTranByRowIDResult> _walletLst = new List<GetTelebetWalletTranByRowIDResult>();
                            GetTelebetWalletTranByRowIDResult _rec = new GetTelebetWalletTranByRowIDResult();

                            GetTelebetWalletTranByRowIDRt _walletRt = new GetTelebetWalletTranByRowIDRt(); ;
                            _walletRt.pRowID = _walletTranRID;

                            _walletLst = __telebetInfo.GetTelebetWalletTranByRowID(_walletRt, ref _rtnErrMsg);

                            _rec = _walletLst.FirstOrDefault();

                            SetProcessTelebetWalletTranRt _rt = JsonConvert.DeserializeObject<SetProcessTelebetWalletTranRt>(_t.wParams);

                            _rt.pData.ForEach(fe => fe.RowID = _walletTranRID);
                            _rt.pData.ForEach(fe => fe.UUID = _rec.UUID);
                            _rt.pData.ForEach(fe => fe.UUIDChipB = _guid);

                            _walletTranRID = __telebetInfo.SetProcessTelebetWalletTran(_rt, ref _rtnErrCode, ref _rtnErrMsg);

                            if (_walletTranRID > 0) {
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnList = _walletTranRID;
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }
                        } else if (_t.wAction == "Set" && _t.wMethod == "telebetAssignPoint" && refKey != "" && _isContinue) {
                            // 替Member存入點數$$萬
                            TelebetAssignPointRp _rp = new TelebetAssignPointRp();
                            TelebetAssignPointRt _rt = JsonConvert.DeserializeObject<TelebetAssignPointRt>(_t.wParams);
                            _admissionID = _rt.pAdmissionID;
                            _rt.pCustomerRID = Convert.ToInt64(refKey);
                            _scm_AssignRID = _rt.pRefRID;

                            _rp = __scmWebApiInfo.TelebetAssignPoint(_rt);

                            if (_rp != null && _rp.TelebetTranDtlRowID > 0) {
                                _refFundInRID = _rp.TelebetTranDtlRowID;
                                // _status = Func.SetKeyFlowTran(__sGUIDForTestBatchNo, _t.RowID, _t, _rp.TelebetTranDtlRowID.ToString(), __projectName, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);

                                //if (_status) {
                                _rtnList = _rp;
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                                //} else {
                                //    _rtnErrCode = 1001;
                                //    _t.wRtnErrCode = 1001;
                                //    _t.wRtnMsg = "Error in Write SetKeyFlowTran";
                                //    _rtnMsg = _t.wRtnMsg;
                                //}
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "syncGameHistory" && refKey != "" && _refFundInRID > 0 && _admissionID > 0 && _isContinue) {

                            SyncGameHistRp _rp = new SyncGameHistRp();
                            SyncGameHistRt _rt = JsonConvert.DeserializeObject<SyncGameHistRt>(_t.wParams);
                            _rt.pDataList.ForEach(fs => fs.FundInRID = _refFundInRID);

                            _rp = SyncGameHistory(_rt);

                            if (_rp != null) {
                                _rtnList = _rp;
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "syncGameHistoryOnBet" && refKey != "" && _refFundInRID > 0 && _admissionID > 0 && _isContinue) {

                            SyncGameHistRp _rp = new SyncGameHistRp();
                            SyncGameHistRt _rt = JsonConvert.DeserializeObject<SyncGameHistRt>(_t.wParams);
                            _rt.pDataList.ForEach(fs => fs.FundInRID = _refFundInRID);

                            _rp = SyncGameHistory(_rt);

                            if (_rp != null) {
                                _rtnList = _rp;
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "TelebetExit" && _refFundInRID > 0 && _admissionID > 0 && _isContinue) {

                            // 賭客按提取(離場)
                            TelebetExitRt _rt = JsonConvert.DeserializeObject<TelebetExitRt>(_t.wParams);
                            _rt.pAdmissionID = _admissionID;
                            _rt.pRefRID = 0;

                            TelebetExitRp _rp = __scmWebApiInfo.TelebetExit(_rt);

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

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTelebetWalletCashout" && _walletTranRID > 0 &&
                                                                  _transferCentreRp != null && _transferCentreRp.Count > 0 && _isContinue) {

                            // 還柴 
                            SetTelebetWalletCashout(_t, ref _chipRID_Wallet, ref _rtnList, ref _rtnErrCode, ref _rtnMsg);
                            _t.wRtnErrCode = _rtnErrCode;
                            _t.wRtnMsg = _rtnMsg;

                            /*
                            List<DataContext.SUNERP.TelebetContext.SetTelebetWalletCashoutResult> _rp = new List<DataContext.SUNERP.TelebetContext.SetTelebetWalletCashoutResult>();
                            SetTelebetWalletCashoutRt _rt = JsonConvert.DeserializeObject<SetTelebetWalletCashoutRt>(_t.wParams);

                            _rp = __telebetInfo.SetTelebetWalletCashout(_rt, ref _rtnErrCode, ref _rtnErrMsg, ref _cashoutGuid);

                            if (_rtnErrCode == 0 && !string.IsNullOrEmpty(_cashoutGuid)) {
                                //_status = Func.SetKeyFlowTran(__sGUIDForTestBatchNo, _t.RowID, _t, _cashoutGuid, __projectName, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);

                                //if (_status) {
                                _chipRID_Wallet = (long)_rp.Select(s => s.RowID).FirstOrDefault();
                                _rtnList = _rp;
                                    _t.wRtnErrCode = 0;
                                    _t.wRtnMsg = "OK";
                                    _rtnMsg = "OK";
                                //} else {
                                //    _rtnErrCode = 1001;
                                //    _t.wRtnErrCode = 1001;
                                //    _t.wRtnMsg = "Error in Write SetKeyFlowTran";
                                //    _rtnMsg = _t.wRtnMsg;
                                //}
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }*/

                        } 
                        /*else if (_t.wAction == "Set" && _t.wMethod == "SetRelatedTableKey") {
                            _applyKey = "{\"wAgentCodeIn\":\"" + _agentCodeIn + "\"," +
                                 "\"wCustomerRID\":" + (refKey == "" ? "-1" : refKey) + "," +
                                 "\"wAdmissionID\":" + _admissionID.ToString() + "," +
                                 "\"wAdmissionIDAssign\":\"\"," +
                                 "\"wRollGuid\":\"" + _rollGuid + "\"," +
                                 "\"wChipRID_Wallet\":\"" + _chipRID_Wallet.ToString() + "\"," +
                                 "\"wSCM_AssignRID\":\"" + _scm_AssignRID.ToString() + "\"}";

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

                        } */
                        else if (_t.wAction == "Set" && _t.wMethod == "DataCompare") {
                            string _applyKey = "{\"wAgentCodeIn\":\"" + _agentCodeIn + "\"," +
                                "\"wCustomerRID\":" + (refKey == "" ? "-1" : refKey) + "," +
                                "\"wAdmissionID\":" + _admissionID.ToString() + "," +
                                "\"wAdmissionIDAssign\":\"\"," +
                                "\"wRollGuid\":\"" + _rollGuid + "\"," +
                                "\"wChipRID_Wallet\":\"" + _chipRID_Wallet.ToString() + "\"," +
                                "\"wSCM_AssignRID\":\"" + _scm_AssignRID.ToString() + "\"}";

                            _status = DataCompare(__sGUIDForTestBatchNo, _t, _applyKey, _isContinue, __testLogConnection, __projectName, ref _rtnErrorCode, ref _rtnErrMsg);
                            if (_status) {
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }
                            /*string _rtn = "";
                            TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(_t.wParams);

                            _status = Func.SetKeyAndCompareTran(__sGUIDForTestBatchNo, _t, "", _rt.pDelayTime, __testLogConnection, ref _rtn, ref _rtnErrorCode, ref _rtnErrMsg);
                            //_refTestRID = _t.RowID;
                            if (_status) {
                                _t.wRtnErrCode = 0;
                                _t.wRtnMsg = "OK";
                                _rtnMsg = "OK";
                            } else {
                                _t.wRtnErrCode = _rtnErrorCode;
                                _t.wRtnMsg = _rtnErrMsg;
                                _rtnMsg = _rtnErrMsg;
                            }*/

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTestFlowTranDel") {
                            _rtnErrCode = 0;
                            _rtnErrMsg = "";
                            _status = Func.SetTestFlowTranDel(__sGUIDForTestBatchNo, _t.RowID, _t, __testLogConnection, ref _rtnErrorCode, ref _rtnErrMsg);

                            if (_status) {
                                TestCaseRt _rt = new TestCaseRt() { pAgentCodeIn = _agentCodeIn };
                                _status = Func.RecalTelebetWalletBal_ByAgentCodeIn(__SUNERPConnection, _rt, ref _rtnErrorCode, ref _rtnErrMsg);

                                if (_status) {
                                    _t.wRtnErrCode = 0;
                                    _t.wRtnMsg = "OK";
                                    _rtnMsg = "OK";
                                    _rtnList = "Deleted";
                                } else {
                                    _t.wRtnErrCode = _rtnErrorCode;
                                    _t.wRtnMsg = _rtnErrMsg;
                                    _rtnMsg = _rtnErrMsg;
                                }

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

        /* Create New Telebet Customer */
        private void NewTelebetCustomer(TestFlowCaseModel pTestCase, ref string pRefKey, ref object pRtnList, ref int? pRtnErrCode, ref string pRtnMsg) {
            NewTelebetCustomerRp _newTelebetCustomerRp = null;
            _newTelebetCustomerRp = __scmWebApiInfo.NewTelebetCustomer(JsonConvert.DeserializeObject<NewTelebetCustomerRt>(pTestCase.wParams));

            if (_newTelebetCustomerRp != null) {
                if (_newTelebetCustomerRp.RowID > 0) {
                    pRefKey = _newTelebetCustomerRp.RowID.ToString();
                    pRtnList = _newTelebetCustomerRp;
                    pRtnErrCode = 0;
                    pRtnMsg = "OK";

                } else {
                    pRtnErrCode = 1000;
                    pRtnMsg = "Unexpected Error";
                }
            } else {
                pRtnErrCode = 1000;
                pRtnMsg = "Unexpected Error";
            }
        }
        /* Set Change Customer New Password when first time login*/
        private void SetCustomerLoginPw(TestFlowCaseModel pTestCase, ref string pRefKey, ref object pRtnList, ref int? pRtnErrCode, ref string pRtnMsg) {
            string _oldPw = "";
            GetCustomer_ByRowID_TelebetResult _rtnLst = null;
            SetCustomerLoginPwRp _chgPwRtn = null;
            SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
            _symCrpt.Salt = Lang.wSalt; ;

            RequestModels.GetByRowIdRt _rt = new RequestModels.GetByRowIdRt();
            _rt.RowID = Convert.ToInt64(pRefKey);

            _rtnLst = __telebetInfo.GetCustomer_ByRowID_Telebet(_rt, ref pRtnMsg);

            // decryst password
            _oldPw = _symCrpt.Decrypt(_rtnLst.wTelbPw);

            SetCustomerLoginPwRt _chgPwRt = JsonConvert.DeserializeObject<SetCustomerLoginPwRt>(pTestCase.wParams);


            _chgPwRt.pCustomerRID = _rt.RowID;
            _chgPwRt.pOldPassword = _oldPw;
            _chgPwRtn = __scmWebApiInfo.SetCustomerLoginPw(_chgPwRt);

            if (_chgPwRtn != null) {
                _rtnLst = __telebetInfo.GetCustomer_ByRowID_Telebet(_rt, ref pRtnMsg);
                if (_chgPwRt.pNewPassword == _symCrpt.Decrypt(_rtnLst.wTelbPw)) {
                    pRtnList = _chgPwRtn;
                    pTestCase.wRtnErrCode = 0;
                    pTestCase.wRtnMsg = "OK";
                    pRtnMsg = "OK";
                } else {
                    pTestCase.wRtnErrCode = 900;
                    pTestCase.wRtnMsg = "Fail to change password";
                    pRtnMsg = "Fail to change password";
                }
            }
            //else {
            //    pTestCase.wRtnErrCode = pRtnErrCode;
            //    pTestCase.wRtnMsg = pRtnMsg;
            //    pRtnMsg = pRtnMsg;
            //}
        }

        /* Edit Customer Point or Assign Credit */
        private void EditCustPoint(TestFlowCaseModel pTestCase, string pRefKey, ref object pRtnList, ref decimal pCurPointBal, ref int? pRtnErrCode, ref string pRtnMsg) {
            // EditCustPointRp _rtn = null;
            EditCustPointRt _rt = JsonConvert.DeserializeObject<EditCustPointRt>(pTestCase.wParams);
            _rt.pCustomerRID = Convert.ToInt64(pRefKey);
            pCurPointBal = _rt.pCustPointAmt;
            pRtnList = __scmWebApiInfo.EditCustPoint(_rt);

            if (pRtnList != null) {
                pRtnErrCode = 0;
                //   _rtnList = _rtn;
                //   _t.wRtnErrCode = 0;
                //   _t.wRtnMsg = "OK";
                pRtnMsg = "OK";

            } else {
                pRtnErrCode = 999;
                pRtnMsg = "EditCustPoint Error";
            }


        }


        /*交還柴盒*/
        private void SetTelebetWalletCashout(TestFlowCaseModel pTestCase, ref long pChipRID_Wallet, ref object pRtnList, ref int? pRtnErrCode, ref string pRtnMsg) {
            /*交還柴盒*/
            List<DataContext.SUNERP.TelebetContext.SetTelebetWalletCashoutResult> _rp = new List<DataContext.SUNERP.TelebetContext.SetTelebetWalletCashoutResult>();
            SetTelebetWalletCashoutRt _rt = JsonConvert.DeserializeObject<SetTelebetWalletCashoutRt>(pTestCase.wParams);
            string _cashoutGuid = "";
            _rp = __telebetInfo.SetTelebetWalletCashout(_rt, ref pRtnErrCode, ref pRtnMsg, ref _cashoutGuid);

            if (pRtnErrCode == 0 && !string.IsNullOrEmpty(_cashoutGuid)) {
                pChipRID_Wallet = (long)_rp.Select(s => s.RowID).FirstOrDefault();
                pRtnList = _rp;
                pRtnMsg = "OK";
            } else {
                pRtnErrCode = 999;
                pRtnMsg = "SetTelebetWalletCashout";
            }
        }

        /* Set TelecbetTran  Status in 'C' */
        private void TeleBetApprovalFundInComplete(TestFlowCaseModel pTestCase, long pRefFundInRID, ref object pRtnList, SetTransferCentreRt pSetTransferCentreRt, ref int? pRtnErrCode, ref string pRtnMsg) {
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

            __baseInfo.SCMv3TeleBetApprovalFundInComplete(_rt, ref pRtnErrCode, ref pRtnMsg);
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


            if (pRtnErrCode == 0 && _rtnErrCode_end == 0) {

                if (_rtnErrCode_end != 0)
                    pRtnErrCode = _rtnErrCode_end;

                pRtnList = "";
                pRtnMsg = "OK";
            } else {
                pRtnMsg = pRtnMsg + _rtnErrMsg_end;
            }
        }

        private List<SetTransferCentreResult> SetTransferCentre(SetTransferCentreRt pSetTransferCentreRt, ref string pGuid, ref int? pRtnErrCode, ref string pRtnErrMsg) {
            List<SetTransferCentreResult> _rtnlst = new List<SetTransferCentreResult>();
            _rtnlst = __baseInfo.SetTransferCentre(pSetTransferCentreRt, ref pGuid, ref pRtnErrCode, ref pRtnErrMsg);
            return _rtnlst;
        }

        /* 在Gunner site , Gunner 替賭客下注$$$萬 */
        private SyncGameHistRp SyncGameHistory(SyncGameHistRt pRt) {
            SyncGameHistRp rp = new SyncGameHistRp();
            rp = __scmWebApiInfo.SyncGameHistory(pRt);
            return rp;
        }

        /* Compare Data (Dela Time (Sec) : Wait All Transaction have been written in DB) and Add Others Related Keys */
        private bool DataCompare(string pGuid, TestFlowCaseModel pTestCaseModel, string pApplyKey, bool pIsContinueDataCompare, string pTestLogConnection, string pProjectName, ref int pRtnErrCode, ref string pRtnErrMsg) {
            bool rtnStatus = false;
            rtnStatus = Func.SetKeyFlowTran(pGuid, pTestCaseModel.RowID, pTestCaseModel, pApplyKey, pProjectName, pTestLogConnection, ref pRtnErrCode, ref pRtnErrMsg);
            if (rtnStatus && pIsContinueDataCompare) {
                TestCaseRt _rt = JsonConvert.DeserializeObject<TestCaseRt>(pTestCaseModel.wParams);
                string _rtn = "";
                rtnStatus = Func.SetKeyAndCompareTran(pGuid, pTestCaseModel, "", _rt.pDelayTime, pTestLogConnection, ref _rtn, ref pRtnErrCode, ref pRtnErrMsg);

            } else if (!pIsContinueDataCompare) {
                rtnStatus = false;
                pRtnErrCode = 990;
                pRtnErrMsg = "Not to be Continue";
            }
            return rtnStatus;
        }

        [OneTimeTearDown]
        public void AfterAllTest() {
            //Save result to DB.
            Func.SaveTestFlowResult(__dtTestStartTime, __testresultlist, TestContext.CurrentContext.Result.PassCount, TestContext.CurrentContext.Result.FailCount, __testLogConnection, __testProcessID);

        }
    }

}
