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


namespace RollsMary.Data.FlowTests {
    [TestFixture()]
    public class PokerFlowTests {
        private List<TestFlowCaseModel> __testCaseList = null;
        //  private DataAccessObject __webapiInfo = null;
        private RollsMaryPokerInfo __pokerInfo = new RollsMaryPokerInfo();
        private RollsMaryRollingInfo __rollingInfo = new RollsMaryRollingInfo();
        private RollsMarySMSInfo __smsInfo = new RollsMarySMSInfo();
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
        public void SetProcessPokerTranTest() {
            SetFlowTest("SetProcessPokerTran");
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
                    RollingRID = 0
                };

                SetTransferCentreRt _transferCentreRt = new SetTransferCentreRt();
                List<SetTransferCentreResult> _transferCentreRp = new List<SetTransferCentreResult>();
                foreach (TestFlowCaseModel _t in _tcl) {
                    string _rtnMsg = "";
                    Stopwatch _sw = Stopwatch.StartNew();
                    object _rtnList = null;
                    //long _dummyValue = 0;
                    string _tmpStr = "";

                    try {
                        if (_t.wAction == "Set" && _t.wMethod == "SetPokerReserveWithPokerNickName" && _isContinue) {
                            SetPokerReserveWithPokerNickName(_t, ref refKey, ref refRID, ref _rtnList, ref _rtnMsg);
                            // _setKey.AgentCodeIn = refKey;
                            // _setKey.PokerTranRID = refRID;
                        } else if (_t.wAction == "Set" && _t.wMethod == "SetProcessPokerAddCapitalRequest" && _isContinue) {
                            SetProcessPokerAddCapitalRequestRt _rt = JsonConvert.DeserializeObject<SetProcessPokerAddCapitalRequestRt>(_t.wParams);
                            _setKey.AgentCodeIn = _rt.PokerAddCapitalList.Select(s => s.AgentCodeIn).FirstOrDefault();
                            _setKey.PokerTranRID = _rt.PokerAddCapitalList.Select(s => s.PokerTranRID).FirstOrDefault();
                            //_rt.PokerAddCapitalList.ForEach(fe => fe.AgentCodeIn = _setKey.AgentCodeIn);
                            SetProcessPokerAddCapitalRequest(_t, _rt, ref refRID, ref _rtnList, ref _rtnMsg);
                            //if (_rtnMsg == "OK") {
                            //    _setKey.CentreApprRID = refRID;
                            //}
                        } else if (_t.wAction == "Get" && _t.wMethod == "GetPokerTranCentreRequest" && _setKey.AgentCodeIn != "" && _isContinue) {
                            GetPokerTranCentreRequestRt _rt = JsonConvert.DeserializeObject<GetPokerTranCentreRequestRt>(_t.wParams);
                            List<GetPokerTranCentreRequestResult> _rp = new List<GetPokerTranCentreRequestResult>();
                            GetPokerTranCentreRequest(_t, _rt, ref _rp, ref _rtnList, ref _rtnMsg);
                            if (_rp != null) {
                                GetPokerTranCentreRequestResult _rc = _rp.Where(s => s.AgentCodeIn == _setKey.AgentCodeIn && s.PokerTranRID == _setKey.PokerTranRID).FirstOrDefault();
                                _setKey.CentreApprRID = (long)_rc.RowID;
                            }
                        } else if (_t.wAction == "Set" && _t.wMethod == "SetPokerTranCentreApproval" && _setKey.CentreApprRID > 0 && _isContinue) {
                            SetPokerTranCentreApprovalRt _rt = JsonConvert.DeserializeObject<SetPokerTranCentreApprovalRt>(_t.wParams);
                            _rt.pRowid = _setKey.CentreApprRID;
                            SetPokerTranCentreApproval(_t, _rt, ref _tmpStr, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Get" && _t.wMethod == "GetPokerTranLst" && _setKey.AgentCodeIn != "" && _isContinue) {
                            GetPokerTranLstRt _rt = JsonConvert.DeserializeObject<GetPokerTranLstRt>(_t.wParams);
                            List<GetPokerTranLstResult> _rp = new List<GetPokerTranLstResult>();
                            _rt.pAgentCodeIn = _setKey.AgentCodeIn;
                            GetPokerTranLst(_t, _rt, ref _rp, ref _rtnList, ref _rtnMsg);
                            if (_rp != null) {
                                GetPokerTranLstResult _rc = _rp.FirstOrDefault();
                                _setKey.PokaiAppRID = _rc.PokaiAppRID;
                                _setKey.TableRID = _rc.TableRID;

                            }

                        } else if (_t.wAction == "Get" && _t.wMethod == "GetPokerTranAgentLst" && _setKey.AgentCodeIn != "" && _isContinue) {
                            GetPokerTranAgentLstRt _rt = JsonConvert.DeserializeObject<GetPokerTranAgentLstRt>(_t.wParams);
                            List<GetPokerTranAgentLstResult> _rp = new List<GetPokerTranAgentLstResult>();
                            _rt.pPokerTranRID = _setKey.PokerTranRID;
                            GetPokerTranAgentLst(_t, _rt, ref _rp, ref _rtnList, ref _rtnMsg);
                            if (_rp != null) {
                                GetPokerTranAgentLstResult _rc = _rp.Where(s => s.AgentCodeIn == _setKey.AgentCodeIn).FirstOrDefault();
                                _setKey.PokerTranAgentRollRID = (long)_rc.PokerTranAgentRollRID;
                                _setKey.PokerAgentRollRID = (long)_rc.PokerAgentRollRID;
                                _setKey.RollingCentreBatchGuid = _rc.RollingCentreBatchGuid;
                                _setKey.RollingCentreRefNo = _rc.RollingCentreRefNo;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetProcessPokerTranAgent" && _setKey.PokerTranRID > 0 && _isContinue) {
                            SetProcessPokerTranAgentRt _rt = JsonConvert.DeserializeObject<SetProcessPokerTranAgentRt>(_t.wParams);
                            _rt.PokerTranRID = _setKey.PokerTranRID;
                        
                            if (_rt.pTableRID == 0) {
                                _rt.PokaiAppRID = _setKey.PokaiAppRID;
                                _rt.pTableRID = _setKey.TableRID;                                
                            }
                            _rt.pAgentList.ForEach(fe => fe.PokerTranAgentRollRID = _setKey.PokerTranAgentRollRID);
                            _rt.pAgentList.ForEach(fe => fe.PokerAgentRollRID = _setKey.PokerAgentRollRID);
                            _rt.pAgentList.ForEach(fe => fe.AgentCodeIn = _setKey.AgentCodeIn);
                            _rt.pAgentList.ForEach(fe => fe.AuthAgentCodeIn = _setKey.AgentCodeIn);
                            _rt.pAgentList.ForEach(fe => fe.StartDT = DateTime.Now);
                            _rt.pAgentList.ForEach(fe => fe.UpdDT = DateTime.Now);
                            SetProcessPokerTranAgent(_t, _rt, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetRollingV2" && _setKey.PokerTranRID > 0 && _isContinue) {
                            SetRollingBatchRt _rt = JsonConvert.DeserializeObject<SetRollingBatchRt>(_t.wParams);
                            List<SetRollingV2Result> _rp = new List<SetRollingV2Result>();
                            _rt.pBatchGuid = _setKey.RollingCentreBatchGuid;
                            _rt.pAgentCodeIn = _setKey.AgentCodeIn;
                            _rt.pRollingModel.RollingHdr.ForEach(fe => fe.wAgentCodeIn = _setKey.AgentCodeIn);
                            _rt.pRollingModel.RollingHdr.ForEach(fe => fe.wBatchGuid = _setKey.RollingCentreBatchGuid);
                            _rt.pRollingModel.RollingDtl.ForEach(fe => fe.wAgentCodeIn = _setKey.AgentCodeIn);
                          
                            if (!string.IsNullOrEmpty(_setKey.RollTranNo)) {
                                _rt.pRollingModel.RollingDtl.ForEach(fe => fe.wTranRowID = Convert.ToInt64(_setKey.RollTranNo));
                                _rt.pRollingModel.RollingDtl.ForEach(fe => fe.wTranNo = _setKey.RollTranNo);
                                //_setKey.RollTranNo = "";
                            }
                            
                            SetRollingV2(_t, _rt, ref _rp, ref _rtnList, ref _rtnMsg);

                        } else if (_t.wAction == "Get" && _t.wMethod == "GetRollTranDtl_ByGuid" && _setKey.AgentCodeIn != "" && _isContinue) {
                            GetRollTranDtl_ByGuidRt _rt = JsonConvert.DeserializeObject<GetRollTranDtl_ByGuidRt>(_t.wParams);
                            List<GetRollTranDtl_ByGuidResult> _rp = new List<GetRollTranDtl_ByGuidResult>();
                            if (string.IsNullOrEmpty(_rt.pGuid) && !string.IsNullOrEmpty(_setKey.RollingGuid)) {
                                _rt.pGuid = _setKey.RollingGuid;
                                _setKey.RollingGuid = "";
                            }
                            GetRollTranDtl_ByGuid(_t, _rt, ref _rp, ref _rtnList, ref _rtnMsg);
                            if (_rp != null && _rp.Count > 0 && string.IsNullOrEmpty(_setKey.RollTranNo)) {
                                GetRollTranDtl_ByGuidResult _rc = _rp.FirstOrDefault();
                                _setKey.RollTranNo = _rc.wTranNo;
                            }
                            if (_rp != null && _rp.Count > 0) {
                                GetRollTranDtl_ByGuidResult _rc = _rp.FirstOrDefault();
                                _setKey.RollingRID = _rc.RowID;
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetRollingCentrePoker" && _setKey.RollTranNo != "" && _isContinue) {
                            SetRollingCentrePokerRt _rt = JsonConvert.DeserializeObject<SetRollingCentrePokerRt>(_t.wParams);
                            List<SetRollingCentrePokerResult> _rp = new List<SetRollingCentrePokerResult>();                            
                            _rt.pRollingXML.ForEach(fe => fe.wBatchGuid = _setKey.RollingCentreBatchGuid);
                            _rt.pRollingXML.ForEach(fe => fe.wRollTranNo = _setKey.RollTranNo);
                            _rt.pRollingXML.ForEach(fe => fe.wAgentCodeIn = _setKey.AgentCodeIn);
                            string _guid = "";
                            SetRollingCentrePoker(_t, _rt, ref _rp, ref _guid, ref _rtnList, ref _rtnMsg);
                            if (_rtnMsg == "OK" && _rp != null && _rp.Count > 0 && _guid !="") {
                                _setKey.RollingGuid = _guid;
                            } else {
                                _setKey.RollingGuid = "";
                            }

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetTransferSMS" && _isContinue) {
                            SetTransferSMSRt _rt = JsonConvert.DeserializeObject<SetTransferSMSRt>(_t.wParams);
                            List<Share.Models.SMS.SMSResultModel> _rp = new List<Share.Models.SMS.SMSResultModel>();
                            if (_setKey.RollingRID > 0) {
                                _rt.pRowID = _setKey.RollingRID;                                
                                SetTransferSMS(_t, _rt, ref _rp, ref _rtnList, ref _rtnMsg);
                            } else {                                
                                _rtnMsg = "Missing RowID";
                                _rtnList = _rtnMsg;
                                _t.wRtnErrCode = 999;
                                _t.wRtnMsg = _rtnMsg;
                            }
                            _setKey.RollingRID = 0;

                        } else if (_t.wAction == "Set" && _t.wMethod == "SetRollingCentreExchange" && _setKey.RollTranNo != "" && _isContinue) {
                            SetRollingCentreExchangeRt _rt = JsonConvert.DeserializeObject<SetRollingCentreExchangeRt>(_t.wParams);
                            List<SetRollingCentreExchangeResult> _rp = new List<SetRollingCentreExchangeResult>();
                            _rt.pRollingXML.ForEach(fe => fe.wBatchGuid = _setKey.RollingCentreBatchGuid);
                            _rt.pRollingXML.ForEach(fe => fe.wRollTranNo = _setKey.RollTranNo);
                            _rt.pRollingXML.ForEach(fe => fe.wAgentCodeIn = _setKey.AgentCodeIn);
                            SetRollingCentreExchange(_t, _rt, ref _rp, ref _rtnList, ref _rtnMsg);
                            if (_rtnMsg =="OK" && _rp != null && _rp.Count > 0) {
                                _setKey.RollingGuid = _rp.Select(s => s.wGUID).FirstOrDefault();
                            } else {
                                _setKey.RollingGuid = "";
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

        private void SetPokerReserveWithPokerNickName(TestFlowCaseModel pTestCase, ref string pRefKey, ref long pRefRID, ref object pRtnList, ref string pRtnMsg) {
            int? _rtnErrorCode = 0;
            string _rtnMsg = "";
            SetPokerReserveWithPokerNickNameRt _rt = JsonConvert.DeserializeObject<SetPokerReserveWithPokerNickNameRt>(pTestCase.wParams);
            string _rp = __pokerInfo.SetPokerReserveWithPokerNickName(_rt, ref _rtnErrorCode, ref _rtnMsg);

            if (_rtnErrorCode == 0) {
                pRefKey = _rt.PokerAgentCodeIn;
                if (_rt.pLst.Count > 0) {
                    pRefRID = _rt.pLst.Select(s => s.PokerTranRID).FirstOrDefault();
                }
                pRtnList = _rp;
                pTestCase.wRtnErrCode = 0;
                pTestCase.wRtnMsg = "OK";
            } else {
                pTestCase.wRtnErrCode = _rtnErrorCode;
                pTestCase.wRtnMsg = _rtnMsg;
            }
            pRtnMsg = pTestCase.wRtnMsg;
        }

        private void SetProcessPokerAddCapitalRequest(TestFlowCaseModel pTestCase, SetProcessPokerAddCapitalRequestRt pRt, ref long pRefRID, ref object pRtnList, ref string pRtnMsg) {
            int? _rtnErrorCode = 0;
            string _rtnMsg = "";
            List<DataContext.SetProcessPokerAddCapitalRequestResult> _rp = __pokerInfo.SetProcessPokerAddCapitalRequest(pRt, ref _rtnErrorCode, ref _rtnMsg);

            if (_rtnErrorCode == 0) {
                pRtnList = _rp;
                pRefRID = (long)_rp.Select(s => s.RowID).FirstOrDefault();
                pTestCase.wRtnErrCode = 0;
                pTestCase.wRtnMsg = "OK";
            } else {
                pTestCase.wRtnErrCode = _rtnErrorCode;
                pTestCase.wRtnMsg = _rtnMsg;
            }
            pRtnMsg = pTestCase.wRtnMsg;
        }

        private void SetPokerTranCentreApproval(TestFlowCaseModel pTestCase, SetPokerTranCentreApprovalRt pRt, ref string pRefNo, ref object pRtnList, ref string pRtnMsg) {
            int? _rtnErrorCode = 0;
            string _rtnMsg = "";
            string _rp = __pokerInfo.SetPokerTranCentreApproval(pRt, ref _rtnErrorCode, ref _rtnMsg);

            if (_rtnErrorCode == 0) {
                pRtnList = _rp;
                pRefNo = _rp;
                pTestCase.wRtnErrCode = 0;
                pTestCase.wRtnMsg = "OK";
            } else {
                pTestCase.wRtnErrCode = _rtnErrorCode;
                pTestCase.wRtnMsg = _rtnMsg;
            }
            pRtnMsg = pTestCase.wRtnMsg;
        }

        private void SetProcessPokerTranAgent(TestFlowCaseModel pTestCase, SetProcessPokerTranAgentRt pRt, ref object pRtnList, ref string pRtnMsg) {
            int? _rtnErrorCode = 0;
            string _rtnMsg = "";
            string _rp = __pokerInfo.SetProcessPokerTranAgent(pRt, ref _rtnErrorCode, ref _rtnMsg);

            if (_rtnErrorCode == 0) {
                pRtnList = _rp;
                pTestCase.wRtnErrCode = 0;
                pTestCase.wRtnMsg = "OK";
            } else {
                pTestCase.wRtnErrCode = _rtnErrorCode;
                pTestCase.wRtnMsg = _rtnMsg;
            }
            pRtnMsg = pTestCase.wRtnMsg;
        }

        private void SetRollingV2(TestFlowCaseModel pTestCase, SetRollingBatchRt pRt, ref List<SetRollingV2Result> pRp, ref object pRtnList, ref string pRtnMsg) {
            int? _rtnErrorCode = 0;
            string _rtnMsg = "";
            pRp = __rollingInfo.SetRollingV2(pRt, ref _rtnErrorCode, ref _rtnMsg);

            if (_rtnErrorCode == 0) {
                pRtnList = pRp;
                pTestCase.wRtnErrCode = 0;
                pTestCase.wRtnMsg = "OK";
            } else {
                pTestCase.wRtnErrCode = _rtnErrorCode;
                pTestCase.wRtnMsg = _rtnMsg;
            }
            pRtnMsg = pTestCase.wRtnMsg;
        }
        private void SetRollingCentrePoker(TestFlowCaseModel pTestCase, SetRollingCentrePokerRt pRt, ref List<SetRollingCentrePokerResult> pRp, ref string pGuid, ref object pRtnList, ref string pRtnMsg) {
            int? _rtnErrorCode = 0;
            string _rtnMsg = "";        
            pRp = __rollingInfo.SetRollingCentrePoker(pRt, ref pGuid, ref _rtnErrorCode, ref _rtnMsg);

            if (_rtnErrorCode == 0) {
                pRtnList = pRp;
                pTestCase.wRtnErrCode = 0;
                pTestCase.wRtnMsg = "OK";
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

        private void SetRollingCentreExchange(TestFlowCaseModel pTestCase, SetRollingCentreExchangeRt pRt, ref List<SetRollingCentreExchangeResult> pRp, ref object pRtnList, ref string pRtnMsg) {
            int? _rtnErrorCode = 0;
            string _rtnMsg = "";
            string _guid = "";
            XElement _transferXml = null;
            pRp = __rollingInfo.SetRollingCentreExchange(pRt, ref _transferXml, ref _guid, ref _rtnErrorCode, ref _rtnMsg);

            if (_rtnErrorCode == 0) {
                pRtnList = pRp;
                pTestCase.wRtnErrCode = 0;
                pTestCase.wRtnMsg = "OK";
            } else {
                pTestCase.wRtnErrCode = _rtnErrorCode;
                pTestCase.wRtnMsg = _rtnMsg;
            }
            pRtnMsg = pTestCase.wRtnMsg;
        }

        private void GetPokerTranLst(TestFlowCaseModel pTestCase, GetPokerTranLstRt pRt, ref List<GetPokerTranLstResult> pRp, ref object pRtnList, ref string pRtnMsg) {
            string _rtnMsg = "";
            List<GetPokerTranLstResult> _rp = __pokerInfo.GetPokerTranLst(pRt, ref _rtnMsg);

            if (_rtnMsg == "OK") {
                pRtnList = _rp;
                pRp = _rp;
                pTestCase.wRtnErrCode = 0;
                pTestCase.wRtnMsg = _rtnMsg;
            } else {
                pTestCase.wRtnErrCode = 999;
                pTestCase.wRtnMsg = _rtnMsg;
            }
            pRtnMsg = pTestCase.wRtnMsg;
        }

        private void GetPokerTranCentreRequest(TestFlowCaseModel pTestCase, GetPokerTranCentreRequestRt pRt, ref List<GetPokerTranCentreRequestResult> pRp, ref object pRtnList, ref string pRtnMsg) {
            string _rtnMsg = "";
            List<GetPokerTranCentreRequestResult> _rp = __pokerInfo.GetPokerTranCentreRequest(pRt, ref _rtnMsg);

            if (_rtnMsg == "OK") {
                pRtnList = _rp;
                pRp = _rp;
                pTestCase.wRtnErrCode = 0;
                pTestCase.wRtnMsg = _rtnMsg;
            } else {
                pTestCase.wRtnErrCode = 999;
                pTestCase.wRtnMsg = _rtnMsg;
            }
            pRtnMsg = pTestCase.wRtnMsg;
        }

        private void GetPokerTranAgentLst(TestFlowCaseModel pTestCase, GetPokerTranAgentLstRt pRt, ref List<GetPokerTranAgentLstResult> pRp, ref object pRtnList, ref string pRtnMsg) {
            string _rtnMsg = "";
            List<GetPokerTranAgentLstResult> _rp = __pokerInfo.GetPokerTranAgentLst(pRt, ref _rtnMsg);

            if (_rtnMsg == "OK") {
                pRtnList = _rp;
                pRp = _rp;
                pTestCase.wRtnErrCode = 0;
                pTestCase.wRtnMsg = _rtnMsg;
            } else {
                pTestCase.wRtnErrCode = 999;
                pTestCase.wRtnMsg = _rtnMsg;
            }
            pRtnMsg = pTestCase.wRtnMsg;
        }
        private void GetRollTranDtl_ByGuid(TestFlowCaseModel pTestCase, GetRollTranDtl_ByGuidRt pRt, ref List<GetRollTranDtl_ByGuidResult> pRp, ref object pRtnList, ref string pRtnMsg) {
            string _rtnMsg = "";
            List<GetRollTranDtl_ByGuidResult> _rp = __rollingInfo.GetRollTranDtl_ByGuid(pRt, ref _rtnMsg);

            if (_rtnMsg == "OK") {
                pRtnList = _rp;
                pRp = _rp;
                pTestCase.wRtnErrCode = 0;
                pTestCase.wRtnMsg = _rtnMsg;
            } else {
                pTestCase.wRtnErrCode = 999;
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
