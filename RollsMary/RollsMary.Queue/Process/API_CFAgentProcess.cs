using Newtonsoft.Json;
using RollsMary.Data.Infos.Agent;
using RollsMary.Data.Infos.SMS;
using RollsMary.Data.RequestModels.Agent;
using RollsMary.Data.RequestModels.SMS;
using RollsMary.Queue.DataContext;
using RollsMary.Queue.Model;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessCFAgent(long pAccountInfoApplicationRid, ref int? pErrCode, ref string pErrMsg) {
            long? _RecRowID = 0;
            GetAccountInfoApplicationByRowIDResult _data = __info.GetAccountInfoApplicationByRowID(pAccountInfoApplicationRid);

            if (_data != null) {
                AgentInfo _agentInfo = new AgentInfo();
                var _agentData = new Data.DataContext.AgentContext.GetAgent_ByKeyResult();

                if (!string.IsNullOrEmpty(_data.AgentUpdateJson)) {
                    //Data Update 
                    SetAgentRt _setAgentRt = new SetAgentRt();
                    _setAgentRt = JsonConvert.DeserializeObject<SetAgentRt>(_data.AgentUpdateJson);

                    GetAgent_ByKeyResult _agent = new GetAgent_ByKeyResult();
                    RollsMary.Data.DataContext.AgentContext.GetAgent_ByKeyResult _agentOld = new RollsMary.Data.DataContext.AgentContext.GetAgent_ByKeyResult();
                    //.Select(s => s.CastWithPropertyNames<Share.Models.SMS.ChipTranStoreModel>()).FirstOrDefault();
                    _agent = _setAgentRt.pAgentLstData.Select(s => s.CastWithPropertyNames<GetAgent_ByKeyResult>()).FirstOrDefault();
                    GetAgentByKeyRt _agentByKeyRt = new GetAgentByKeyRt { RowID = 0, AgentCodeIn = _agent.wAgentCodeIn };

                    _agentOld = _agentInfo.GetAgent_ByKey(_agentByKeyRt, ref pErrMsg);

                    //udpate ivr incase agent reset ivrpw when application... OP#43957
                    if (_agentOld != null) {
                        _setAgentRt.pAgentLstData.FirstOrDefault().wIVRPwd = _agentOld.wIVRPwd;
                    }

                    //_agentInfo.SetAgent(_setAgentRt, ref pErrCode, ref pErrMsg);
                    _agentData = _agentInfo.SetAgent(_setAgentRt, ref pErrCode, ref pErrMsg);


                    if (pErrMsg == "OK") {
                        //__info.SUN_SetAgentApplication(_data.AgentAppRowID, "ACCTINFO_APP", "ACCTINFO_APP", _data.ExaminedBy, _data.AgentCodeIn, 'M', null, null, "", 'U', false, 95, null, null, false, 0, ref pErrCode, ref pErrMsg);
                        if (_agentOld != null) {
                            if (_agent.wType == "AGENT") {
                                //可負數卡Send Email
                                if (_agentOld.wStoreNegativeAmt != _agent.wStoreNegativeAmt) {
                                    //可負數卡Send Email
                                    SetNegativeStoreSendEmailRt _rt = new SetNegativeStoreSendEmailRt {
                                        wStoreNegativeAmt_Orign = _agentOld.wStoreNegative == 'N' ? 0 : _agentOld.wStoreNegativeAmt ?? 0,
                                        wStoreNegativeAmt = _agent.wStoreNegative == 'N' ? 0 : _agent.wStoreNegativeAmt ?? 0,
                                        pAgentCode_Display = _agent.wAgentCode_Display,
                                        pCName = _agent.wCName,
                                        pUpdBy = _agent.wUpdBy,
                                        pAuthoize = _agent.wAuthBy,
                                    };
                                    string msg = _agentInfo.SetNegativeStoreSendEmail(_rt, ref pErrMsg);
                                }
                            }


                            //SMS - SMS_AGENTUPD
                            SMSInfo _smsInfo = new SMSInfo();
                            RollsMary.Data.DataContext.SMSContext.GetSMSCompanyLineGrpResult smsCompanyLineGrp = new RollsMary.Data.DataContext.SMSContext.GetSMSCompanyLineGrpResult();
                            smsCompanyLineGrp = _smsInfo.GetSMSCompanyLineGrp(_data.CompNo, _data.CageCodeIn, "");

                            SetTransferSMSRt pRt = new SetTransferSMSRt();

                            if (!string.IsNullOrEmpty(_data.AllAlteredStr)) {
                                GetUsrSMSRt UsrSMSRt = new GetUsrSMSRt() {
                                    pAgentCodeIn = _agent.wAgentCodeIn
                                };
                                string UsrSMSMsg = "";
                                List<RollsMary.Data.DataContext.AgentContext.GetUsrSMSTel_ByUserResult> _usrSMSList = _agentInfo.GetUsrSMSTel_ByUser(UsrSMSRt, ref UsrSMSMsg);

                                List<RollsMary.Data.DataContext.AgentContext.GetUsrSMSTel_ByUserResult> OrgUsrSMSTel_ByUser = new List<RollsMary.Data.DataContext.AgentContext.GetUsrSMSTel_ByUserResult>(_usrSMSList.Where(w => w.wSMSGrp.StartsWith("SMS_")).ToList());

                                pRt = new SetTransferSMSRt();
                                pRt.pAgentCodeIn = _agent.wAgentCodeIn;
                                pRt.pSMSType = SMSTemplateType.SMS_AGENTUPD;
                                pRt.bMainCompNo = _data.CompNo;
                                pRt.pCompNo = _data.CompNo;
                                pRt.pCageCodeIn = _data.CageCodeIn;
                                pRt.bActionType = 'I';
                                pRt.pCageCName = smsCompanyLineGrp.wLineGrpCompCName;// "太陽城中央賬房";
                                pRt.pCageEName = smsCompanyLineGrp.wLineGrpCompEName;// "Suncity Macau Centre";

                                Share.Models.SMS.SMSAgentUpdateModel _smsTmp = new Share.Models.SMS.SMSAgentUpdateModel();
                                _smsTmp.wAgentCode = _agent.wAgentCode;
                                _smsTmp.wAgentCName = _agent.wCName;
                                _smsTmp.wAgentEName = _agent.wEName;
                                _smsTmp.wType = _agent.wType;
                                _smsTmp.wChangedContent = _data.AllAlteredStr;
                                _smsTmp.wCageCName = smsCompanyLineGrp.wLineGrpCompCName;// "太陽城中央賬房";
                                _smsTmp.wCageEName = smsCompanyLineGrp.wLineGrpCompEName;// "Suncity Macau Centre";
                                _smsTmp.wCurDateTime = _agent.wUpdDt ?? DateTime.UtcNow.AddHours(8);
                                pRt.pAgentUpdateModel = _smsTmp;
                                pRt.pUpdBy = _agent.wUpdBy;

                                pRt.pOrgSMSTel = new List<string>();
                                pRt.pOrgSMSTel = OrgUsrSMSTel_ByUser.Where(m => m.wSMSGrp == "SMS_GRP_ACCOUNT").Select(s => "+" + s.wDialCode + "-" + s.wTel).ToList();

                                _smsInfo.SetTransferSMS(pRt, ref pErrMsg);
                            }

                            //SMS - SMS_AGENTUPD_MANAGE
                            if (!string.IsNullOrEmpty(_data.AllAlteredManageStr)) {
                                pRt = new SetTransferSMSRt();
                                pRt.pAgentCodeIn = _agent.wAgentCodeIn;
                                pRt.pSMSType = SMSTemplateType.SMS_AGENTUPD_MANAGE;
                                pRt.bMainCompNo = _data.CompNo;
                                pRt.pCompNo = _data.CompNo;
                                pRt.pCageCodeIn = _data.CageCodeIn;
                                pRt.bActionType = 'I';
                                pRt.pCageCName = smsCompanyLineGrp.wLineGrpCompCName;// "太陽城中央賬房";
                                pRt.pCageEName = smsCompanyLineGrp.wLineGrpCompEName;// "Suncity Macau Centre";

                                Share.Models.SMS.SMSAgentUpdateModel _smsTmp = new Share.Models.SMS.SMSAgentUpdateModel();
                                _smsTmp.wAgentCode = _agent.wAgentCode;
                                _smsTmp.wAgentCName = _agent.wCName;
                                _smsTmp.wAgentEName = _agent.wEName;
                                _smsTmp.wType = _agent.wType;
                                _smsTmp.wChangedContent = _data.AllAlteredManageStr;
                                _smsTmp.wCageCName = smsCompanyLineGrp.wLineGrpCompCName;// "太陽城中央賬房";
                                _smsTmp.wCageEName = smsCompanyLineGrp.wLineGrpCompEName;// "Suncity Macau Centre";
                                _smsTmp.wCurDateTime = _agent.wUpdDt ?? DateTime.UtcNow.AddHours(8);
                                pRt.pAgentUpdateModel = _smsTmp;
                                pRt.pUpdBy = _agent.wUpdBy;

                                _smsInfo.SetTransferSMS(pRt, ref pErrMsg);
                            }

                            //SMS - 可負數帳戶監控 SMS
                            if (_agent.wType == "AGENT") {
                                if ((_agentOld.wStoreNegative != _agent.wStoreNegative || (_agent.wStoreNegative == 'Y' && _agentOld.wStoreNegativeAmt != _agent.wStoreNegativeAmt))) {
                                    pRt = new SetTransferSMSRt();
                                    pRt.pAgentCodeIn = _agent.wAgentCodeIn;
                                    pRt.pSMSType = SMSTemplateType.SMS_STORE_NEGATIVE;
                                    pRt.bMainCompNo = _data.CompNo;
                                    pRt.pCageCodeIn = _data.CageCodeIn;
                                    pRt.bActionType = 'I';
                                    pRt.pCageCName = smsCompanyLineGrp.wLineGrpCompCName;// "太陽城中央賬房";
                                    pRt.pCageEName = smsCompanyLineGrp.wLineGrpCompEName;// "Suncity Macau Centre";

                                    Share.Models.SMS.SMSAgentUpdateModel _smsTmp = new Share.Models.SMS.SMSAgentUpdateModel();
                                    _smsTmp.wAgentCode = _agent.wAgentCode;
                                    _smsTmp.wAgentCName = _agent.wCName;
                                    _smsTmp.wAgentEName = _agent.wEName;
                                    _smsTmp.wType = _agent.wType;
                                    _smsTmp.wPrevStoreNegativeAmt = _agentOld.wStoreNegative == 'N' ? 0 : _agentOld.wStoreNegativeAmt ?? 0;
                                    _smsTmp.wNewStoreNegativeAmt = _agent.wStoreNegative == 'N' ? 0 : _agent.wStoreNegativeAmt ?? 0;
                                    _smsTmp.wCageCName = smsCompanyLineGrp.wLineGrpCompCName;// "太陽城中央賬房";
                                    _smsTmp.wCageEName = smsCompanyLineGrp.wLineGrpCompEName; //"Suncity Macau Centre";
                                    _smsTmp.wCurDateTime = _agent.wUpdDt ?? DateTime.UtcNow.AddHours(8);
                                    pRt.pAgentUpdateModel = _smsTmp;
                                    pRt.pUpdBy = _agent.wUpdBy;
                                    _smsInfo.SetTransferSMS(pRt, ref pErrMsg);
                                }
                            }
                        }
                    }
                }
                if (!string.IsNullOrEmpty(_data.AgentTelUpdateJson)) {
                    //Data Update
                    long? _uptBy = 0;
                    BaseJsonModel _baseJsonModel = new BaseJsonModel() {
                        TestMode = 0,
                        NonceToken = "",
                        LastUpdDT = DateTime.UtcNow
                    };
                    //Get UpdBy
                    AgentUpdateTelList _agentTelUpdList = new AgentUpdateTelList();
                    _agentTelUpdList = JsonConvert.DeserializeObject<AgentUpdateTelList>(_data.AgentTelUpdateJson);
                    _uptBy = _agentTelUpdList.data.FirstOrDefault().UpdBy;
                    //Refine Agent Tel List
                    List<UpdateTelList> _agentTelList = new List<UpdateTelList>();
                    _agentTelUpdList.data.ForEach(s => _agentTelList.Add(s.CastWithPropertyNames<UpdateTelList>()));
                    string _updateAgentTel = _agentTelList == null ? "[]" : JsonConvert.SerializeObject(_agentTelList);
                    //Set request body
                    FinAppSetAgentTelRt pRt = new FinAppSetAgentTelRt();
                    pRt.BaseJson = JsonConvert.SerializeObject(_baseJsonModel);
                    pRt.AgenttelList = _updateAgentTel;
                    pRt.UpdBy = _uptBy;
                    //Update Agent Tel
                    _agentInfo.SetAgentTel(pRt, ref pErrCode, ref pErrMsg);
                    if (pErrMsg == "OK") {
                        FinAppSetRocketChatLogoutRt rclogoutpRt = new FinAppSetRocketChatLogoutRt();
                        rclogoutpRt.data = _agentTelList;
                        _agentInfo.SetRocketChatLogout(rclogoutpRt, ref pErrCode, ref pErrMsg);
                    }

                }
                if (!string.IsNullOrEmpty(_data.AgentExtUpdateJson)) {
                    //Data Update 
                    SetAgentExtRt _setAgentExtRt = new SetAgentExtRt();
                    _setAgentExtRt = JsonConvert.DeserializeObject<SetAgentExtRt>(_data.AgentExtUpdateJson);

                    _agentInfo.SetAgentExt(_setAgentExtRt, ref _RecRowID, ref pErrCode, ref pErrMsg);

                    //__info.SUN_SetAgentApplication(_data.AgentAppRowID, "ACCTINFO_APP", "ACCTINFO_APP", _data.ExaminedBy, _data.AgentCodeIn, 'M', null, null, "", 'U', false, 95, null, null, false, 0, ref pErrCode, ref pErrMsg);

                }
                if (pErrMsg == "OK") {
                    if (!string.IsNullOrEmpty(_data.AgentAuthAccessJson)) {
                        if (_agentData != null && !string.IsNullOrEmpty(_agentData.wAgentCodeIn)) {
                            //Data Update 
                            SetAgentAuthAccessRt _setAgentAuthAccessRt = new SetAgentAuthAccessRt();
                            _setAgentAuthAccessRt = JsonConvert.DeserializeObject<SetAgentAuthAccessRt>(_data.AgentAuthAccessJson);

                            if (_setAgentAuthAccessRt != null && _setAgentAuthAccessRt.pData != null && _setAgentAuthAccessRt.pData.Count > 0) {

                                /* OP#42830 R#7043,客戶業務申請 - Handle New Auth */
                                foreach (var _authData in _setAgentAuthAccessRt.pData) {
                                    if (_authData.wAgentCodeIn != _agentData.wAgentCodeIn) {
                                        _authData.wAgentCodeIn = _agentData.wAgentCodeIn; //relplace "." as new auth agentcodein
                                    }
                                }
                                /* OP#42830 R#7043,客戶業務申請 - Handle New Auth END */

                                _agentInfo.SetAgentAuthAccess(_setAgentAuthAccessRt, ref pErrCode, ref pErrMsg);
                            }

                        }

                    }

                }
                if (pErrMsg == "OK") {
                    __info.SUN_SetAgentApplication(_data.AgentAppRowID, "ACCTINFO_APP", "ACCTINFO_APP", _data.ExaminedBy, _data.AgentCodeIn, 'M', null, null, "", 'U', false, 95, null, null, false, 0, ref pErrCode, ref pErrMsg);
                }
            }
        }
    }
}
