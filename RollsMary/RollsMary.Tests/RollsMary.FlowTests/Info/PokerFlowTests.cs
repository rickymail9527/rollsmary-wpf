using Newtonsoft.Json;
using NUnit.Framework;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;

using RollsMary.UnitTest.Models;

using RollsMary.Data.DataContext;
using RollsMary.Data.DataContext.RollingContext;
using RollsMary.Data.FlowTests.Models;
using RollsMary.Data.RequestModels.Poker;
using RollsMary.Data.RequestModels.Rolling;
using RollsMary.Data.RequestModels.SMS;

using RollsMaryPokerInfo = RollsMary.Data.Infos.Poker.PokerInfo;
using RollsMaryRollingInfo = RollsMary.Data.Infos.Rolling.RollingInfo;
using RollsMarySMSInfo = RollsMary.Data.Infos.SMS.SMSInfo;

namespace RollsMary.Data.FlowTests {

    [TestFixture()]
    public class PokerFlowTests : FlowTestCore {

        private class TestController : TestControllerCore {

            private RollsMaryPokerInfo _pokerInfo = null;
            private RollsMaryRollingInfo _rollingInfo = null;
            private RollsMarySMSInfo _smsInfo = null;

            private TestSetKeyModel_Poker _setKey = null;

            private long _refTestRID = 0;
            private string _refRtnKey = "";

            public TestController(string p_processGrp, string p_projectName, string p_sGUIDForTestBatchNo, string p_testLogConnection)
                : base(p_processGrp, p_projectName, p_sGUIDForTestBatchNo, p_testLogConnection) {
                ;
            }

            protected override void onSetCaseList() {
                _pokerInfo = new RollsMaryPokerInfo();
                _rollingInfo = new RollsMaryRollingInfo();
                _smsInfo = new RollsMarySMSInfo();
                _setKey = new TestSetKeyModel_Poker {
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
                    TestStartDatetime = DateTime.Now
                };
            }

            protected override string getSetKeyJsonStr() {
                return JsonConvert.SerializeObject(_setKey);
            }

            protected override bool onRunStep(string p_key, ref TestFlowCaseModel p_t, ref object p_rtnList, ref string p_rtnMsg) {

                string tmpStr = "";

                if (p_key == "Get:GetPokerTranAgentLst".ToLower()) {
                    if (_isContinue && _setKey.AgentCodeIn != "") {
                        GetPokerTranAgentLstRt rt = JsonConvert.DeserializeObject<GetPokerTranAgentLstRt>(p_t.wParams);
                        List<GetPokerTranAgentLstResult> rp = new List<GetPokerTranAgentLstResult>();
                        rt.pPokerTranRID = _setKey.PokerTranRID;
                        GetPokerTranAgentLst(p_t, rt, ref rp, ref p_rtnList, ref p_rtnMsg);
                        if (rp != null) {
                            GetPokerTranAgentLstResult rc = rp.Where(s => s.AgentCodeIn == _setKey.AgentCodeIn).FirstOrDefault();
                            _setKey.PokerTranAgentRollRID = (long)rc.PokerTranAgentRollRID;
                            _setKey.PokerAgentRollRID = (long)rc.PokerAgentRollRID;
                            _setKey.RollingCentreBatchGuid = rc.RollingCentreBatchGuid;
                            _setKey.RollingCentreRefNo = rc.RollingCentreRefNo;
                        }
                    }
                } else if (p_key == "Get:GetPokerTranCentreRequest".ToLower()) {
                    if (_isContinue && _setKey.AgentCodeIn != "") {
                        GetPokerTranCentreRequestRt rt = JsonConvert.DeserializeObject<GetPokerTranCentreRequestRt>(p_t.wParams);
                        List<GetPokerTranCentreRequestResult> rp = new List<GetPokerTranCentreRequestResult>();
                        GetPokerTranCentreRequest(p_t, rt, ref rp, ref p_rtnList, ref p_rtnMsg);
                        if (rp != null) {
                            GetPokerTranCentreRequestResult rc = rp.Where(s => s.AgentCodeIn == _setKey.AgentCodeIn && s.PokerTranRID == _setKey.PokerTranRID).FirstOrDefault();
                            _setKey.CentreApprRID = (long)rc.RowID;
                        }
                    }
                } else if (p_key == "Get:GetPokerTranLst".ToLower()) {
                    if (_isContinue && _setKey.AgentCodeIn != "") {
                        GetPokerTranLstRt rt = JsonConvert.DeserializeObject<GetPokerTranLstRt>(p_t.wParams);
                        List<GetPokerTranLstResult> rp = new List<GetPokerTranLstResult>();
                        rt.pAgentCodeIn = _setKey.AgentCodeIn;
                        GetPokerTranLst(p_t, rt, ref rp, ref p_rtnList, ref p_rtnMsg);
                        if (rp != null) {
                            GetPokerTranLstResult rc = rp.FirstOrDefault();
                            _setKey.PokaiAppRID = rc.PokaiAppRID;
                            _setKey.TableRID = rc.TableRID;
                        }
                    }
                } else if (p_key == "Get:GetRollTranDtl_ByGuid".ToLower()) {
                    if (_isContinue && _setKey.AgentCodeIn != "") {
                        GetRollTranDtl_ByGuidRt rt = JsonConvert.DeserializeObject<GetRollTranDtl_ByGuidRt>(p_t.wParams);
                        List<GetRollTranDtl_ByGuidResult> rp = new List<GetRollTranDtl_ByGuidResult>();
                        if (string.IsNullOrEmpty(rt.pGuid) && !string.IsNullOrEmpty(_setKey.RollingGuid)) {
                            rt.pGuid = _setKey.RollingGuid;
                            _setKey.RollingGuid = "";
                        }
                        GetRollTranDtl_ByGuid(p_t, rt, ref rp, ref p_rtnList, ref p_rtnMsg);
                        if (rp != null && rp.Count > 0 && string.IsNullOrEmpty(_setKey.RollTranNo)) {
                            GetRollTranDtl_ByGuidResult rc = rp.FirstOrDefault();
                            _setKey.RollTranNo = rc.wTranNo;
                        }
                        if (rp != null && rp.Count > 0) {
                            GetRollTranDtl_ByGuidResult rc = rp.FirstOrDefault();
                            _setKey.RollingRID = rc.RowID;
                        }
                    }
                } else if (p_key == "Set:SetPokerReserveWithPokerNickName".ToLower()) {
                    if (_isContinue) {
                        SetPokerReserveWithPokerNickName(p_t, ref _refRtnKey, ref _refTestRID, ref p_rtnList, ref p_rtnMsg);
                    }
                } else if (p_key == "Set:SetPokerTranCentreApproval".ToLower()) {
                    if (_isContinue && _setKey.CentreApprRID > 0) {
                        SetPokerTranCentreApprovalRt rt = JsonConvert.DeserializeObject<SetPokerTranCentreApprovalRt>(p_t.wParams);
                        rt.pRowid = _setKey.CentreApprRID;
                        SetPokerTranCentreApproval(p_t, rt, ref tmpStr, ref p_rtnList, ref p_rtnMsg);
                    }
                } else if (p_key == "Set:SetProcessPokerAddCapitalRequest".ToLower()) {
                    if (_isContinue) {
                        SetProcessPokerAddCapitalRequestRt rt = JsonConvert.DeserializeObject<SetProcessPokerAddCapitalRequestRt>(p_t.wParams);
                        _setKey.AgentCodeIn = rt.PokerAddCapitalList.Select(s => s.AgentCodeIn).FirstOrDefault();
                        _setKey.PokerTranRID = rt.PokerAddCapitalList.Select(s => s.PokerTranRID).FirstOrDefault();
                        SetProcessPokerAddCapitalRequest(p_t, rt, ref _refTestRID, ref p_rtnList, ref p_rtnMsg);
                    }
                } else if (p_key == "Set:SetProcessPokerTranAgent".ToLower()) {
                    if (_isContinue && _setKey.PokerTranRID > 0) {
                        SetProcessPokerTranAgentRt rt = JsonConvert.DeserializeObject<SetProcessPokerTranAgentRt>(p_t.wParams);
                        rt.PokerTranRID = _setKey.PokerTranRID;
                        if (rt.pTableRID == 0) {
                            rt.PokaiAppRID = _setKey.PokaiAppRID;
                            rt.pTableRID = _setKey.TableRID;
                        }
                        rt.pAgentList.ForEach(fe => fe.PokerTranAgentRollRID = _setKey.PokerTranAgentRollRID);
                        rt.pAgentList.ForEach(fe => fe.PokerAgentRollRID = _setKey.PokerAgentRollRID);
                        rt.pAgentList.ForEach(fe => fe.AgentCodeIn = _setKey.AgentCodeIn);
                        rt.pAgentList.ForEach(fe => fe.AuthAgentCodeIn = _setKey.AgentCodeIn);
                        rt.pAgentList.ForEach(fe => fe.StartDT = DateTime.Now);
                        rt.pAgentList.ForEach(fe => fe.UpdDT = DateTime.Now);
                        SetProcessPokerTranAgent(p_t, rt, ref p_rtnList, ref p_rtnMsg);
                    }
                } else if (p_key == "Set:SetRollingCentreExchange".ToLower()) {
                    if (_isContinue && _setKey.RollTranNo != "") {
                        SetRollingCentreExchangeRt rt = JsonConvert.DeserializeObject<SetRollingCentreExchangeRt>(p_t.wParams);
                        List<SetRollingCentreExchangeResult> rp = new List<SetRollingCentreExchangeResult>();
                        rt.pRollingXML.ForEach(fe => fe.wBatchGuid = _setKey.RollingCentreBatchGuid);
                        rt.pRollingXML.ForEach(fe => fe.wRollTranNo = _setKey.RollTranNo);
                        rt.pRollingXML.ForEach(fe => fe.wAgentCodeIn = _setKey.AgentCodeIn);
                        SetRollingCentreExchange(p_t, rt, ref rp, ref p_rtnList, ref p_rtnMsg);
                        if (p_rtnMsg == "OK" && rp != null && rp.Count > 0) {
                            _setKey.RollingGuid = rp.Select(s => s.wGUID).FirstOrDefault();
                        } else {
                            _setKey.RollingGuid = "";
                        }
                    }
                } else if (p_key == "Set:SetRollingCentrePoker".ToLower()) {
                    if (_isContinue && _setKey.RollTranNo != "") {
                        SetRollingCentrePokerRt rt = JsonConvert.DeserializeObject<SetRollingCentrePokerRt>(p_t.wParams);
                        List<SetRollingCentrePokerResult> rp = new List<SetRollingCentrePokerResult>();
                        rt.pRollingXML.ForEach(fe => fe.wBatchGuid = _setKey.RollingCentreBatchGuid);
                        rt.pRollingXML.ForEach(fe => fe.wRollTranNo = _setKey.RollTranNo);
                        rt.pRollingXML.ForEach(fe => fe.wAgentCodeIn = _setKey.AgentCodeIn);
                        string guid = "";
                        SetRollingCentrePoker(p_t, rt, ref rp, ref guid, ref p_rtnList, ref p_rtnMsg);
                        if (p_rtnMsg == "OK" && rp != null && rp.Count > 0 && guid != "") {
                            _setKey.RollingGuid = guid;
                        } else {
                            _setKey.RollingGuid = "";
                        }
                    }
                } else if (p_key == "Set:SetRollingV2".ToLower()) {
                    if (_isContinue && _setKey.PokerTranRID > 0) {
                        SetRollingBatchRt rt = JsonConvert.DeserializeObject<SetRollingBatchRt>(p_t.wParams);
                        List<SetRollingV2Result> rp = new List<SetRollingV2Result>();
                        rt.pBatchGuid = _setKey.RollingCentreBatchGuid;
                        rt.pAgentCodeIn = _setKey.AgentCodeIn;
                        rt.pRollingModel.RollingHdr.ForEach(fe => fe.wAgentCodeIn = _setKey.AgentCodeIn);
                        rt.pRollingModel.RollingHdr.ForEach(fe => fe.wBatchGuid = _setKey.RollingCentreBatchGuid);
                        rt.pRollingModel.RollingDtl.ForEach(fe => fe.wAgentCodeIn = _setKey.AgentCodeIn);

                        if (!string.IsNullOrEmpty(_setKey.RollTranNo)) {
                            rt.pRollingModel.RollingDtl.ForEach(fe => fe.wTranRowID = Convert.ToInt64(_setKey.RollTranNo));
                            rt.pRollingModel.RollingDtl.ForEach(fe => fe.wTranNo = _setKey.RollTranNo);
                        }

                        SetRollingV2(p_t, rt, ref rp, ref p_rtnList, ref p_rtnMsg);
                    }
                } else if (p_key == "Set:SetTransferSMS".ToLower()) {
                    if (_isContinue) {
                        SetTransferSMSRt rt = JsonConvert.DeserializeObject<SetTransferSMSRt>(p_t.wParams);
                        List<Share.Models.SMS.SMSResultModel> rp = new List<Share.Models.SMS.SMSResultModel>();
                        if (_setKey.RollingRID > 0) {
                            rt.pRowID = _setKey.RollingRID;
                            SetTransferSMS(p_t, rt, ref rp, ref p_rtnList, ref p_rtnMsg);
                        } else {
                            p_rtnMsg = "Missing RowID";
                            p_rtnList = p_rtnMsg;
                            p_t.wRtnErrCode = 999;
                            p_t.wRtnMsg = p_rtnMsg;
                        }
                        _setKey.RollingRID = 0;
                    }
                } else {
                    return false;
                }

                return true;
            }

            public bool stepGetPokerTranAgentLst() { return runStep("Get", "GetPokerTranAgentLst", 0); }

            public bool stepGetPokerTranCentreRequest() { return runStep("Get", "GetPokerTranCentreRequest", 0); }

            public bool stepGetPokerTranLst() { return runStep("Get", "GetPokerTranLst", 0); }

            public bool stepGetRollTranDtl_ByGuid(int p_step) { return runStep("Get", "GetRollTranDtl_ByGuid", p_step); }

            public bool stepSetPokerTranCentreApproval() { return runStep("Set", "SetPokerTranCentreApproval", 0); }

            public bool stepSetProcessPokerAddCapitalRequest() { return runStep("Set", "SetProcessPokerAddCapitalRequest", 0); }

            public bool stepSetProcessPokerTranAgent(int p_step) { return runStep("Set", "SetProcessPokerTranAgent", p_step); }

            public bool stepSetRollingCentreExchange() { return runStep("Set", "SetRollingCentreExchange", 0); }

            public bool stepSetRollingCentrePoker() { return runStep("Set", "SetRollingCentrePoker", 0); }

            public bool stepSetRollingV2(int p_step) { return runStep("Set", "SetRollingV2", p_step); }

            public bool stepSetTransferSMS(int p_step) { return runStep("Set", "SetTransferSMS", p_step); }

            private void SetPokerReserveWithPokerNickName(TestFlowCaseModel pTestCase, ref string pRefKey, ref long pRefRID, ref object pRtnList, ref string pRtnMsg) {
                int? _rtnErrorCode = 0;
                string _rtnMsg = "";
                SetPokerReserveWithPokerNickNameRt _rt = JsonConvert.DeserializeObject<SetPokerReserveWithPokerNickNameRt>(pTestCase.wParams);
                string _rp = _pokerInfo.SetPokerReserveWithPokerNickName(_rt, ref _rtnErrorCode, ref _rtnMsg);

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
                List<DataContext.SetProcessPokerAddCapitalRequestResult> _rp = _pokerInfo.SetProcessPokerAddCapitalRequest(pRt, ref _rtnErrorCode, ref _rtnMsg);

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
                string _rp = _pokerInfo.SetPokerTranCentreApproval(pRt, ref _rtnErrorCode, ref _rtnMsg);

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
                string _rp = _pokerInfo.SetProcessPokerTranAgent(pRt, ref _rtnErrorCode, ref _rtnMsg);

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
                pRp = _rollingInfo.SetRollingV2(pRt, ref _rtnErrorCode, ref _rtnMsg);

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
                pRp = _rollingInfo.SetRollingCentrePoker(pRt, ref pGuid, ref _rtnErrorCode, ref _rtnMsg);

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
                pRp = _smsInfo.SetTransferSMS(pRt, ref _rtnMsg);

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
                pRp = _rollingInfo.SetRollingCentreExchange(pRt, ref _transferXml, ref _guid, ref _rtnErrorCode, ref _rtnMsg);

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
                List<GetPokerTranLstResult> _rp = _pokerInfo.GetPokerTranLst(pRt, ref _rtnMsg);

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
                List<GetPokerTranCentreRequestResult> _rp = _pokerInfo.GetPokerTranCentreRequest(pRt, ref _rtnMsg);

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
                List<GetPokerTranAgentLstResult> _rp = _pokerInfo.GetPokerTranAgentLst(pRt, ref _rtnMsg);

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
                List<GetRollTranDtl_ByGuidResult> _rp = _rollingInfo.GetRollTranDtl_ByGuid(pRt, ref _rtnMsg);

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

        }

        protected override void onSetup() {
            __projectName = "RollsMary";

            UnitTest.Data.Repository.InitRepository("ROLLSMARY");
            UnitTest.Data.Repository.InitRepository("ROLLSMARYRPT");
            UnitTest.Data.Repository.InitRepository("SUNERP");

            if (__testCaseList == null)
                __testCaseList = UnitTest.Data.Repository.GetFlowTestQueryList("ROLLSMARY");
        }

        protected override ITestController createCtrl() {
            return new TestController(_processGrp, __projectName, __sGUIDForTestBatchNo, __testLogConnection);
        }

        //  [Test()]
        public void TestSetTestFlowTranDel() {
            runSetTestFlowTranDel("SetProcessPokerTran", "a713d28d-8b75-4970-95a4-a9b58cab912d");
        }

        //  [Test()]
        public void SetProcessPokerTranTest() {
            SetFlowTest("SetProcessPokerTran");
        }

        public bool stepGetPokerTranAgentLst() { return safeStep(((TestController)_ctrl).stepGetPokerTranAgentLst()); }

        public bool stepGetPokerTranCentreRequest() { return safeStep(((TestController)_ctrl).stepGetPokerTranCentreRequest()); }

        public bool stepGetPokerTranLst() { return safeStep(((TestController)_ctrl).stepGetPokerTranLst()); }

        public bool stepGetRollTranDtl_ByGuid(int p_step) { return safeStep(((TestController)_ctrl).stepGetRollTranDtl_ByGuid(p_step)); }

        public bool stepSetPokerTranCentreApproval() { return safeStep(((TestController)_ctrl).stepSetPokerTranCentreApproval()); }

        public bool stepSetProcessPokerAddCapitalRequest() { return safeStep(((TestController)_ctrl).stepSetProcessPokerAddCapitalRequest()); }

        public bool stepSetProcessPokerTranAgent(int p_step) { return safeStep(((TestController)_ctrl).stepSetProcessPokerTranAgent(p_step)); }

        public bool stepSetRollingCentreExchange() { return safeStep(((TestController)_ctrl).stepSetRollingCentreExchange()); }

        public bool stepSetRollingCentrePoker() { return safeStep(((TestController)_ctrl).stepSetRollingCentrePoker()); }

        public bool stepSetRollingV2(int p_step) { return safeStep(((TestController)_ctrl).stepSetRollingV2(p_step)); }

        public bool stepSetTransferSMS(int p_step) { return safeStep(((TestController)_ctrl).stepSetTransferSMS(p_step)); }

    }

}
