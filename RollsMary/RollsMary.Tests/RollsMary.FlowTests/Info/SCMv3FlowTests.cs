using Newtonsoft.Json;
using NUnit.Framework;
using System;
using System.Collections.Generic;
using System.Linq;

using RollsMary.UnitTest;
using RollsMary.UnitTest.Models;

using RollsMary.Data.DataContext.BaseContext;
using RollsMary.Data.FlowTests.Models;
using RollsMary.Data.RequestModels.Base;

using RollsMary.Data.DataContext.RollingContext;
using RollsMary.Data.DataContext.SUNERP.TelebetContext;
using RollsMary.Data.DataContext.TelebetContext;
using RollsMary.Data.RequestModels.Rolling;
using RollsMary.Data.RequestModels.Telebet;
using RollsMary.Share.WebAPI.Helper;
using RollsMary.Share.WebAPI.Resources;
using RollsMary.WebAPI.SCM.Models.RequestModels.V3;
using RollsMary.WebAPI.SCM.Models.ResponseModels.V3;

using RollsMarySCMWebApiInfo = RollsMary.WebAPI.SCM.Info.DataAccessObject;
using RollsMaryTelebetInfo = RollsMary.Data.Infos.Telebet.TelebetInfo;
using RollsMaryBaseInfo = RollsMary.Data.Infos.Base.BaseInfo;
using RollsMaryStoreInfo = RollsMary.Data.Infos.Store.StoreInfo;
using RollsMaryRollingInfo = RollsMary.Data.Infos.Rolling.RollingInfo;

namespace RollsMary.Data.FlowTests {
    [TestFixture()]
    public class SCMv3FlowTests : FlowTestCore {

        private class TestController : TestControllerCore {

            private string __SUNERPConnection = "";

            private RollsMarySCMWebApiInfo _scmWebApiInfo = null;
            private RollsMaryTelebetInfo _telebetInfo = null;
            private RollsMaryBaseInfo _baseInfo = null;
            private RollsMaryStoreInfo _storeInfo = null;
            private RollsMaryRollingInfo _rollingInfo = null;

            private TestSetKeyModel_Scm _setKey = null;

            private decimal _curPointBal = 0;
            private decimal _requestAmt = 0;
            private long? _rtnRollTranDtlRID = 0;
            private long? _rtnRollTranRID = 0;
            private long _admissionID = 0;
            private long _admissionIDTo = 0;
            private long _admissionID_Member = 0;
            private long _chipRID_Wallet = -999;
            private long _chipTranRID = 0;
            private long _customerRID_Chip = 0;
            private long _dtlRtn = 0;
            private long _easyBetFundInRID = 0;
            private long _easyBetFundInRID_Member = 0;
            private long _propsChipTranRID = 0;
            private long _refFundInRID = 1;
            private long _scm_AssignRID = 0;
            private long _walletRID = 0;
            private long _walletTranRID = 0;
            private string _agentCodeIn = "";
            private string _guid = "";
            private string _guid_Member = "";
            private string _refKey = "";
            private string _rollGuid = "";
            private string _scm_AssignRID_str = "";

            private SetTransferCentreRt _transferCentreRt = new SetTransferCentreRt();
            private List<SetTransferCentreResult> _transferCentreRp = new List<SetTransferCentreResult>();

            public TestController(string p_processGrp, string p_projectName, string p_sGUIDForTestBatchNo, string p_testLogConnection)
                : base(p_processGrp, p_projectName, p_sGUIDForTestBatchNo, p_testLogConnection) {
                ;
            }

            protected override void onSetCaseList() {

                __SUNERPConnection = System.Configuration.ConfigurationManager.ConnectionStrings["SUNERPConnectionString"].ConnectionString;

                _scmWebApiInfo = new RollsMarySCMWebApiInfo();
                _telebetInfo = new RollsMaryTelebetInfo();
                _baseInfo = new RollsMaryBaseInfo();
                _storeInfo = new RollsMaryStoreInfo();
                _rollingInfo = new RollsMaryRollingInfo();
                _setKey = new TestSetKeyModel_Scm {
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
            }

            protected override string getSetKeyJsonStr() {
                return JsonConvert.SerializeObject(_setKey);
            }

            protected override bool onRunStep(string p_key, ref TestFlowCaseModel p_t, ref object p_rtnList, ref string p_rtnMsg) {

                long dummyValue = 0;
                string tmpStr = "";

                if (p_key == "Set:NewTelebetCustomer".ToLower()) {
                    if (_isContinue) {
                        NewTelebetCustomer(p_t, ref _refKey, ref p_rtnList, ref p_rtnMsg);
                        _setKey.wCustomerRID = (_refKey == "") ? -1 : Convert.ToInt64(_refKey);
                    }
                } else if (p_key == "Set:EditCustPoint".ToLower()) {
                    if (_isContinue && _refKey != "") {
                        if (HasKVMapValue("EditCustPoint:Amount")) {
                            int value = GetKVMapInt("EditCustPoint:Amount");
                            EditCustPointWithAmount(p_t, _refKey, value, ref p_rtnList, ref _curPointBal, ref p_rtnMsg);
                        } else {
                            EditCustPoint(p_t, _refKey, ref p_rtnList, ref _curPointBal, ref p_rtnMsg);
                        }
                    }
                } else if (p_key == "Set:SetCustomerLoginPw".ToLower()) {
                    if (_isContinue && _refKey != "") {
                        SetCustomerLoginPw(p_t, ref _refKey, ref p_rtnList, ref p_rtnMsg);
                    }
                } else if (p_key == "Set:SetPropsChipTran".ToLower()) {
                    if (_isContinue && _refKey != "") {
                        SetPropsChipTran_Telebet(p_t, ref _propsChipTranRID, ref p_rtnList, ref p_rtnMsg);
                        _setKey.wPropsChipTranRID = _propsChipTranRID;
                    }
                } else if (p_key == "Set:SetProcessTelebetWalletTran".ToLower()) {
                    if (_isContinue && _refKey != "" && _processGrp != "SetCustomerFundInEasyBet") {
                        SetProcessTelebetWalletTran(p_t, "", "", 0, ref _agentCodeIn, ref _walletTranRID, ref p_rtnList, ref p_rtnMsg);
                        _setKey.wAgentCodeIn = _agentCodeIn;
                        if (p_rtnMsg != "OK") {
                            p_t.wRtnMsg = p_rtnMsg;
                        }
                    }
                    if (_isContinue && _refKey != "" && _processGrp == "SetCustomerFundInEasyBet") {
                        SetProcessTelebetWalletTran(p_t, "", "", _easyBetFundInRID_Member, ref tmpStr, ref _walletRID, ref p_rtnList, ref p_rtnMsg);
                        if (p_rtnMsg != "OK") {
                            p_t.wRtnMsg = p_rtnMsg;
                        }
                    }
                } else if (p_key == "Set:TelebetFundInRequest".ToLower()) {
                    if (_isContinue && _refKey != "") {
                        TelebetFundInRequest(p_t, Convert.ToInt64(_refKey), ref _admissionID, ref _requestAmt, ref _agentCodeIn, ref _scm_AssignRID, ref _refFundInRID, ref _dtlRtn, ref p_rtnList, ref p_rtnMsg);
                        _setKey.wAgentCodeIn = _agentCodeIn;
                        _setKey.wAdmissionID = _admissionID;
                        _setKey.wSCM_AssignRID = _scm_AssignRID.ToString();
                    }
                } else if (p_key == "Set:SetTransferCentre".ToLower()) {
                    if (_isContinue && _refKey != "" && _propsChipTranRID > 0) {
                        SetTransferCentre(p_t, _refKey, 0, ref _guid, ref _transferCentreRt, ref dummyValue, ref dummyValue, ref dummyValue, ref _chipTranRID, ref p_rtnList, ref p_rtnMsg);
                    } else if (_isContinue && _refKey != "" && (_refFundInRID > 0 || _walletTranRID > 0)) {
                        SetTransferCentre(p_t, _refKey, _dtlRtn, ref _guid, ref _transferCentreRt, ref _walletTranRID, ref dummyValue, ref _customerRID_Chip, ref dummyValue, ref p_rtnList, ref p_rtnMsg);
                        _setKey.wCustomerRID_Chip = _customerRID_Chip.ToString();
                    }
                } else if (p_key == "Set:SetPropsChipTranUpdate".ToLower()) {
                    if (_isContinue && _guid != "" && _propsChipTranRID > 0 && _chipTranRID > 0) {
                        SetPropsChipTran(p_t, _propsChipTranRID, _chipTranRID, ref p_rtnList, ref p_rtnMsg);
                    }
                } else if (p_key == "Set:ERollTranRecordInsertXML".ToLower()) {
                    if (_isContinue && _guid != "" && _propsChipTranRID > 0 && _chipTranRID > 0) {
                        ERollTranRecordInsertXML(p_t, ref _rollGuid, ref _rtnRollTranDtlRID, ref _rtnRollTranRID, ref p_rtnList, ref p_rtnMsg);
                        _setKey.wRollGuid = _rollGuid;
                    }
                } else if (p_key == "Set:SetAgentFollowForMDClient".ToLower()) {
                    if (_isContinue && _rtnRollTranRID > 0) {
                        SetAgentFollowForMDClient(p_t, ref p_rtnList, ref p_rtnMsg);
                    }
                } else if (p_key == "Set:PropsChipFundIn".ToLower()) {
                    if (_isContinue && _rtnRollTranRID > 0) {
                        PropsChipFundIn(p_t, _propsChipTranRID, (long)_rtnRollTranRID, ref p_rtnList, ref p_rtnMsg);
                    }
                } else if (p_key == "Set:EasybetFundInRequest".ToLower()) {
                    if (_isContinue && _refKey != "") {
                        EasybetFundInRequest(p_t, Convert.ToInt64(_refKey), ref _admissionID_Member, ref _scm_AssignRID_str, ref _agentCodeIn, ref _easyBetFundInRID_Member, ref p_rtnList, ref p_rtnMsg);
                        _setKey.wAdmissionID = _admissionID_Member;
                        _setKey.wAgentCodeIn = _agentCodeIn;
                        _setKey.wSCM_AssignRID = _scm_AssignRID_str;
                    }
                } else if (p_key == "Set:SetTransferCentreMember".ToLower()) {
                    if (_isContinue && _refKey != "" && _easyBetFundInRID_Member > 0 && _walletRID > 0) {
                        SetTransferCentre(p_t, _refKey, 0, ref _guid_Member, ref _transferCentreRt, ref _walletRID, ref _easyBetFundInRID_Member, ref dummyValue, ref _chipTranRID, ref p_rtnList, ref p_rtnMsg);
                    }
                } else if (p_key == "Set:TeleBetApprovalFundInComplete".ToLower()) {
                    if (_isContinue && _easyBetFundInRID_Member > 0) {
                        TeleBetApprovalFundInComplete(p_t, _easyBetFundInRID_Member, ref p_rtnList, _transferCentreRt, ref p_rtnMsg);
                    } else if (_isContinue && _refFundInRID > 0 && _dtlRtn > 0 && _transferCentreRt != null) {
                        TeleBetApprovalFundInComplete(p_t, _refFundInRID, ref p_rtnList, _transferCentreRt, ref p_rtnMsg);
                    }
                } else if (p_key == "Set:TelebetExit".ToLower()) {
                    if (_isContinue && _easyBetFundInRID_Member > 0 && _admissionID_Member > 0) {
                        TelebetExit(p_t, _admissionID_Member, ref p_rtnList, ref p_rtnMsg);
                    } else if (_isContinue && _refFundInRID > 0 && _admissionIDTo <= 0) {
                        TelebetExit(p_t, _admissionID, ref p_rtnList, ref p_rtnMsg);
                    } else if (_isContinue && _refFundInRID > 0 && _admissionIDTo > 0) {
                        TelebetExit(p_t, _admissionIDTo, ref p_rtnList, ref p_rtnMsg);
                    }
                } else if (p_key == "Set:SetProcessTelebetWalletTranUpdate".ToLower()) {
                    if (_isContinue && _guid != "" && _walletTranRID > 0) {
                        SetProcessTelebetWalletTranUpdate(p_t, _guid, ref _walletTranRID, ref p_rtnList, ref p_rtnMsg);
                        if (p_rtnMsg != "OK") {
                            p_t.wRtnMsg = p_rtnMsg;
                        }
                    }
                } else if (p_key == "Set:telebetAssignPoint".ToLower()) {
                    if (_isContinue && _refKey != "") {
                        TelebetAssignPoint(p_t, Convert.ToInt64(_refKey), ref _admissionID, ref _scm_AssignRID, ref _refFundInRID, ref p_rtnList, ref p_rtnMsg);
                        _setKey.wAdmissionID = _admissionID;
                        _setKey.wSCM_AssignRID = _scm_AssignRID.ToString();
                    }
                } else if (p_key == "Set:syncGameHistory".ToLower()) {
                    if (_isContinue && _refKey != "" && _easyBetFundInRID_Member > 0 && _admissionID_Member > 0) {
                        SyncGameHistory(p_t, _admissionID_Member, _refFundInRID, 0, _easyBetFundInRID_Member, ref p_rtnList, ref p_rtnMsg);
                    } else if (_isContinue && _refKey != "" && _refFundInRID > 0 && _admissionID > 0 && _processGrp == "SetCustomerFundInWallet") {
                        SyncGameHistory(p_t, 0, _refFundInRID, 0, 0, ref p_rtnList, ref p_rtnMsg);
                    } else if (_isContinue && _processGrp != "SetCustomerFundInWallet") {
                        SyncGameHistory(p_t, _admissionID, _refFundInRID, _requestAmt, 0, ref p_rtnList, ref p_rtnMsg);
                    }
                } else if (p_key == "Set:syncGameHistoryOnBet".ToLower()) {
                    if (_isContinue && _processGrp != "SetCustomerFundInWallet") {
                        SyncGameHistory(p_t, _admissionID, _refFundInRID, _requestAmt, 0, ref p_rtnList, ref p_rtnMsg);
                    } else if (_isContinue && _refKey != "" && _easyBetFundInRID > 0 && _admissionIDTo > 0) {
                        SyncGameHistory(p_t, 0, _easyBetFundInRID, 0, 0, ref p_rtnList, ref p_rtnMsg);
                    }
                } else if (p_key == "Set:syncGameHistoryOther".ToLower()) {
                    if (_isContinue && _refKey != "" && _refFundInRID > 0 && _admissionID > 0) {
                        SyncGameHistory(p_t, 0, _easyBetFundInRID, 0, 0, ref p_rtnList, ref p_rtnMsg);
                    }
                } else if (p_key == "Set:telebetFundInFromEasyBet".ToLower()) {
                    if (_isContinue && _refKey != "" && _refFundInRID > 0) {
                        telebetFundInFromEasyBet(p_t, ref _admissionIDTo, ref _easyBetFundInRID, ref p_rtnList, ref p_rtnMsg);
                        _setKey.wAdmissionIDAssign = _admissionIDTo.ToString();
                    }
                } else if (p_key == "Set:SetTelebetWalletCashout".ToLower()) {
                    if (_isContinue && _walletTranRID > 0) {
                        SetTelebetWalletCashout(p_t, ref _chipRID_Wallet, ref p_rtnList, ref p_rtnMsg);
                        _setKey.wChipRID_Wallet = _chipRID_Wallet.ToString();
                    }
                } else {
                    return false;
                }

                return true;
            }

            public bool stepEasybetFundInRequest() { return runStep("Set", "EasybetFundInRequest", 0); }

            public bool stepEditCustPoint() { return runStep("Set", "EditCustPoint", 0); }

            public bool stepEditCustPointWithAmount(int p_value) {
                SetKVMapInt("EditCustPoint:Amount", p_value);
                return runStep("Set", "EditCustPoint", 0);
            }

            public bool stepERollTranRecordInsertXML() { return runStep("Set", "ERollTranRecordInsertXML", 0); }

            public bool stepNewTelebetCustomer() { return runStep("Set", "NewTelebetCustomer", 0); }

            public bool stepPropsChipFundIn() { return runStep("Set", "PropsChipFundIn", 0); }

            public bool stepSetAgentFollowForMDClient() { return runStep("Set", "SetAgentFollowForMDClient", 0); }

            public bool stepSetCustomerLoginPw() { return runStep("Set", "SetCustomerLoginPw", 0); }

            public bool stepSetProcessTelebetWalletTran() { return runStep("Set", "SetProcessTelebetWalletTran", 0); }

            public bool stepSetProcessTelebetWalletTranUpdate() { return runStep("Set", "SetProcessTelebetWalletTranUpdate", 0); }

            public bool stepSetPropsChipTran() { return runStep("Set", "SetPropsChipTran", 0); }

            public bool stepSetPropsChipTranUpdate() { return runStep("Set", "SetPropsChipTranUpdate", 0); }

            public bool stepSetTelebetWalletCashout() { return runStep("Set", "SetTelebetWalletCashout", 0); }

            public bool stepSetTransferCentre() { return runStep("Set", "SetTransferCentre", 0); }

            public bool stepSetTransferCentreMember() { return runStep("Set", "SetTransferCentreMember", 0); }

            public bool stepSyncGameHistory() { return runStep("Set", "SyncGameHistory", 0); }

            public bool stepSyncGameHistoryOnBet() { return runStep("Set", "SyncGameHistoryOnBet", 0); }

            public bool stepSyncGameHistoryOther() { return runStep("Set", "SyncGameHistoryOther", 0); }

            public bool stepTeleBetApprovalFundInComplete() { return runStep("Set", "TeleBetApprovalFundInComplete", 0); }

            public bool stepTelebetAssignPoint() { return runStep("Set", "TelebetAssignPoint", 0); }

            public bool stepTelebetExit() { return runStep("Set", "TelebetExit", 0); }

            public bool stepTelebetFundInFromEasyBet() { return runStep("Set", "TelebetFundInFromEasyBet", 0); }

            public bool stepTelebetFundInRequest() { return runStep("Set", "TelebetFundInRequest", 0); }

            /* Create New Telebet Customer */
            private void NewTelebetCustomer(TestFlowCaseModel pTestCase, ref string pRefKey, ref object pRtnList, ref string pRtnMsg) {
                NewTelebetCustomerRp _newTelebetCustomerRp = null;
                _newTelebetCustomerRp = _scmWebApiInfo.NewTelebetCustomer(JsonConvert.DeserializeObject<NewTelebetCustomerRt>(pTestCase.wParams));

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

                _rtnLst = _telebetInfo.GetCustomer_ByRowID_Telebet(_rt, ref _rtnMsg);

                // decryst password
                _oldPw = _symCrpt.Decrypt(_rtnLst.wTelbPw);

                SetCustomerLoginPwRt _chgPwRt = JsonConvert.DeserializeObject<SetCustomerLoginPwRt>(pTestCase.wParams);


                _chgPwRt.pCustomerRID = _rt.RowID;
                _chgPwRt.pOldPassword = _oldPw;
                _chgPwRtn = _scmWebApiInfo.SetCustomerLoginPw(_chgPwRt);

                if (_chgPwRtn != null) {
                    _rtnLst = _telebetInfo.GetCustomer_ByRowID_Telebet(_rt, ref _rtnMsg);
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
                pRtnList = _scmWebApiInfo.EditCustPoint(_rt);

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

            /* Edit Customer Point or Assign Credit */
            private void EditCustPointWithAmount(TestFlowCaseModel pTestCase, string pRefKey, decimal pPointAmt, ref object pRtnList, ref decimal pCurPointBal, ref string pRtnMsg) {
                EditCustPointRt _rt = JsonConvert.DeserializeObject<EditCustPointRt>(pTestCase.wParams);
                _rt.pCustomerRID = Convert.ToInt64(pRefKey);
                _rt.pCustPointAmt = pPointAmt;
                pCurPointBal = _rt.pCustPointAmt;
                pRtnList = _scmWebApiInfo.EditCustPoint(_rt);

                if (pRtnList != null) {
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
                _rp = _telebetInfo.SetTelebetWalletCashout(_rt, ref _rtnErrorCode, ref _rtnMsg, ref _cashoutGuid);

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


                _baseInfo.SCMv3TeleBetApprovalFundInComplete(_rt, ref _rtnErrCode, ref pRtnMsg);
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
                pRtnList = _scmWebApiInfo.SyncGameHistory(_rt);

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

            // 賭客按提取(離場)
            private void TelebetExit(TestFlowCaseModel pTestCase, long pAdmissionID, ref object pRtnList, ref string pRtnMsg) {
                TelebetExitRt _rt = JsonConvert.DeserializeObject<TelebetExitRt>(pTestCase.wParams);
                _rt.pAdmissionID = pAdmissionID;
                _rt.pRefRID = 0;

                TelebetExitRp _rp = null;
                _rp = _scmWebApiInfo.TelebetExit(_rt);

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
                pWalletTranRID = _telebetInfo.SetProcessTelebetWalletTran(_rt, ref _rtnErrCode, ref _rtnErrMsg);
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
                _rp = _telebetInfo.GetTelebetWalletTranByRowID(pRt, ref pRtnErrMsg);
                return _rp;
            }

            // 替Member存入點數$$萬
            private void TelebetAssignPoint(TestFlowCaseModel pTestCase, long pRefKey, ref long pAdmissionID, ref long pScm_AssignRID, ref long pRefFundInRID, ref object pRtnList, ref string pRtnMsg) {
                TelebetAssignPointRp _rp = new TelebetAssignPointRp();
                TelebetAssignPointRt _rt = JsonConvert.DeserializeObject<TelebetAssignPointRt>(pTestCase.wParams);
                _rt.pCustomerRID = pRefKey;
                pAdmissionID = _rt.pAdmissionID;
                pScm_AssignRID = _rt.pRefRID;

                _rp = _scmWebApiInfo.TelebetAssignPoint(_rt);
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
                TelebetFundInFromEasyBetRp _rp = _scmWebApiInfo.TelebetFundInFromEasyBet(_rt);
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
                _rollingInfo.ERollTranRecordInsertXML(_rt, ref _rtnErrCode, ref _rRtnErrMsg, ref pTranDtlRID, ref pTranRID, ref _rtnAgentMsg);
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
                _rollingInfo.PropsChipFundIn(_rt, ref _rtnErrCode, ref _rtnErrMsg);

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
                List<SetAgentFollowForMDClientResult> _rp = _rollingInfo.SetAgentFollowForMDClient(_rt, ref _rtnErrCode, ref _rtnErrMsg);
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

                EasybetFundInRequestRp _rp = _scmWebApiInfo.EasybetFundInRequest(_rt);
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

                long _rp = _telebetInfo.SetPropsChipTran(_rt, ref _rtnCode, ref _rtnErrMsg);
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

                _rp = _storeInfo.SetPropsChipTran(_rt, ref _rtnErrCode, ref _rtnErrMsg);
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

                TelebetFundInRequestRp _rtn = _scmWebApiInfo.TelebetFundInRequest(_rt);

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

                        pDtlRID = _telebetInfo.SCMv3_SetTelebetTranDtl(_setTelebetTranDtlRt, ref _rtnErrCode, ref _rtnErrMsg);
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

                List<SetTransferCentreResult> _transferCentreRp = _baseInfo.SetTransferCentre(_transferCentreRt, ref pGuid, ref _rtnErrCode, ref _rtnErrMsg);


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
        public void SetCustomerFundInTest() {
            SetFlowTest("SetCustomerFundIn");
        }

        //  [Test()]
        public void SetCustomerFundInWalletTest() {
            SetFlowTest("SetCustomerFundInWallet");
        }

        //  [Test()]
        public void SetCustomerFundInEasyBetTest() {
            SetFlowTest("SetCustomerFundInEasyBet");
        }

        //  [Test()]
        public void SetCustomerFundInWalletEasyBetTest() {
            SetFlowTest("SetCustomerFundInWalletEasyBet");
        }

        public bool stepEasybetFundInRequest() { return safeStep(((TestController)_ctrl).stepEasybetFundInRequest()); }

        public bool stepEditCustPoint() { return safeStep(((TestController)_ctrl).stepEditCustPoint()); }

        public bool stepEditCustPointWithAmount(int p_value) { return safeStep(((TestController)_ctrl).stepEditCustPointWithAmount(p_value)); }

        public bool stepERollTranRecordInsertXML() { return safeStep(((TestController)_ctrl).stepERollTranRecordInsertXML()); }

        public bool stepNewTelebetCustomer() { return safeStep(((TestController)_ctrl).stepNewTelebetCustomer()); }

        public bool stepPropsChipFundIn() { return safeStep(((TestController)_ctrl).stepPropsChipFundIn()); }

        public bool stepSetAgentFollowForMDClient() { return safeStep(((TestController)_ctrl).stepSetAgentFollowForMDClient()); }

        public bool stepSetCustomerLoginPw() { return safeStep(((TestController)_ctrl).stepSetCustomerLoginPw()); }

        public bool stepSetProcessTelebetWalletTran() { return safeStep(((TestController)_ctrl).stepSetProcessTelebetWalletTran()); }

        public bool stepSetProcessTelebetWalletTranUpdate() { return safeStep(((TestController)_ctrl).stepSetProcessTelebetWalletTranUpdate()); }

        public bool stepSetPropsChipTran() { return safeStep(((TestController)_ctrl).stepSetPropsChipTran()); }

        public bool stepSetPropsChipTranUpdate() { return safeStep(((TestController)_ctrl).stepSetPropsChipTranUpdate()); }

        public bool stepSetTelebetWalletCashout() { return safeStep(((TestController)_ctrl).stepSetTelebetWalletCashout()); }

        public bool stepSetTransferCentre() { return safeStep(((TestController)_ctrl).stepSetTransferCentre()); }

        public bool stepSetTransferCentreMember() { return safeStep(((TestController)_ctrl).stepSetTransferCentreMember()); }

        public bool stepSyncGameHistory() { return safeStep(((TestController)_ctrl).stepSyncGameHistory()); }

        public bool stepSyncGameHistoryOnBet() { return safeStep(((TestController)_ctrl).stepSyncGameHistoryOnBet()); }

        public bool stepSyncGameHistoryOther() { return safeStep(((TestController)_ctrl).stepSyncGameHistoryOther()); }

        public bool stepTeleBetApprovalFundInComplete() { return safeStep(((TestController)_ctrl).stepTeleBetApprovalFundInComplete()); }

        public bool stepTelebetAssignPoint() { return safeStep(((TestController)_ctrl).stepTelebetAssignPoint()); }

        public bool stepTelebetExit() { return safeStep(((TestController)_ctrl).stepTelebetExit()); }

        public bool stepTelebetFundInFromEasyBet() { return safeStep(((TestController)_ctrl).stepTelebetFundInFromEasyBet()); }

        public bool stepTelebetFundInRequest() { return safeStep(((TestController)_ctrl).stepTelebetFundInRequest()); }

    }

}
