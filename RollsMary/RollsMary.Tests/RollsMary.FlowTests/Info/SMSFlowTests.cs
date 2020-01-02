using Newtonsoft.Json;
using NUnit.Framework;
using System;
using System.Collections.Generic;
using System.Linq;

using RollsMary.UnitTest.Models;

using RollsMary.Data.DataContext.BaseContext;
using RollsMary.Data.FlowTests.Models;
using RollsMary.Data.RequestModels.SMS;
using RollsMary.Data.RequestModels.Base;

using RollsMaryPokerInfo = RollsMary.Data.Infos.Poker.PokerInfo;
using RollsMaryRollingInfo = RollsMary.Data.Infos.Rolling.RollingInfo;
using RollsMarySMSInfo = RollsMary.Data.Infos.SMS.SMSInfo;
using RollsMaryBaseInfo = RollsMary.Data.Infos.Base.BaseInfo;

namespace RollsMary.Data.FlowTests {
    [TestFixture()]
    public class SMSFlowTests : FlowTestCore {

        private class TestController : TestControllerCore {

            private RollsMaryBaseInfo _baseInfo = null;
            private RollsMaryPokerInfo _pokerInfo = null;
            private RollsMaryRollingInfo _rollingInfo = null;
            private RollsMarySMSInfo _smsInfo = null;

            private TestSetKeyModel_Sms _setKey = null;

            private long _agentLockRID = 0;
            private long _refRID = 0;
            private string _agentLockToken = "";
            private string _guid = "";
            private string _refKey = "";

            public TestController(string p_processGrp, string p_projectName, string p_sGUIDForTestBatchNo, string p_testLogConnection)
                : base(p_processGrp, p_projectName, p_sGUIDForTestBatchNo, p_testLogConnection) {
                ;
            }

            protected override void onSetCaseList() {
                _baseInfo = new RollsMaryBaseInfo();
                _pokerInfo = new RollsMaryPokerInfo();
                _rollingInfo = new RollsMaryRollingInfo();
                _smsInfo = new RollsMarySMSInfo();
                _setKey = new TestSetKeyModel_Sms {
                    RefRID = 0,
                    CentreGuid = ""
                };
            }

            protected override string getSetKeyJsonStr() {
                return JsonConvert.SerializeObject(_setKey);
            }

            protected override bool onRunStep(string p_key, ref TestFlowCaseModel p_t, ref object p_rtnList, ref string p_rtnMsg) {

                if (p_key == "Set:SetAgentLock".ToLower()) {
                    if (true) {
                        SetAgentLock(p_t, ref _agentLockToken, ref _agentLockRID, ref p_rtnList, ref p_rtnMsg);
                    }
                } else if (p_key == "Set:SetTransferCentre".ToLower()) {
                    if (true) {
                        SetTransferCentre(p_t, ref _refKey, ref _refRID, ref _guid, ref p_rtnList, ref p_rtnMsg);
                        if (p_rtnMsg == "OK") {
                            _setKey.RefRID = _refRID;
                            _setKey.CentreGuid = _guid;
                        } else {
                            _isContinue = false;
                        }
                    }
                } else if (p_key == "Set:SetTransferSMS".ToLower()) {
                    if (_isContinue) {
                        SetTransferSMSRt rt = JsonConvert.DeserializeObject<SetTransferSMSRt>(p_t.wParams);
                        List<Share.Models.SMS.SMSResultModel> rp = new List<Share.Models.SMS.SMSResultModel>();

                        rt.pRowID = _setKey.RefRID;
                        rt.pGuid = _setKey.CentreGuid;

                        if (rt.pRowID > 0) {
                            SetTransferSMS(p_t, rt, ref rp, ref p_rtnList, ref p_rtnMsg);
                            if (p_rtnMsg == "OK") {
                                _setKey.RefRID = _refRID;
                            } else {
                                p_t.wRtnErrCode = 999;
                                p_t.wRtnMsg = p_rtnMsg;
                                _isContinue = false;
                            }
                        } else {
                            p_rtnMsg = "Missing RowID";
                            p_rtnList = p_rtnMsg;
                            p_t.wRtnErrCode = 999;
                            p_t.wRtnMsg = p_rtnMsg;
                            _isContinue = false;
                        }
                    }
                } else {
                    return false;
                }

                return true;
            }

            public bool stepSetAgentLock(int p_step) { return runStep("Set", "SetAgentLock", p_step); }

            public bool stepSetTransferCentre() { return runStep("Set", "SetTransferCentre", 0); }

            public bool stepSetTransferSMS() { return runStep("Set", "SetTransferSMS", 0); }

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

                List<SetAgentLockResult> _rp = _baseInfo.SetAgentLock(_rt, ref _rtnErrorCode, ref _rtnMsg);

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
                List<SetTransferCentreResult> _rp = _baseInfo.SetTransferCentre(_rt, ref pGuid, ref _rtnErrorCode, ref _rtnMsg);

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
            runSetTestFlowTranDel("SetSmsIOUTran", "6cdcb808-905f-47c6-804f-bb09a3f0a32d");
        }

        //  [Test()]
        public void SetSmsIOUTranTest() {
            SetFlowTest("SetSmsIOUTran");
        }

        public bool stepSetAgentLock(int p_step) { return safeStep(((TestController)_ctrl).stepSetAgentLock(p_step)); }

        public bool stepSetTransferCentre() { return safeStep(((TestController)_ctrl).stepSetTransferCentre()); }

        public bool stepSetTransferSMS() { return safeStep(((TestController)_ctrl).stepSetTransferSMS()); }

    }

}
