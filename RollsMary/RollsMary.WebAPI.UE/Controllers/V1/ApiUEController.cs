using Newtonsoft.Json;
using RollsMary.WebAPI.UE.DataContext;
using RollsMary.WebAPI.UE.Models;
using RollsMary.WebAPI.UE.Models.RequestModels;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Web.Http;

namespace RollsMary.WebAPI.UE.Controllers.V1 {

    public class ApiUEController : ApiController {
        public static string __cs_api = ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"].ConnectionString;

        public UEDataContext _dc_api = new UEDataContext(__cs_api);

        [HttpPost]
        public string GetVersion() {
            return "v1";
        }

        //1. Get Agent(一熊戶口同步后獲取戶口資料)
        [HttpPost]
        public AgentInfoLst GetAgent(string pData) {
            AgentInfoLst _rtn = new AgentInfoLst();
            List<AgentInfo> _list = new List<AgentInfo>();
            bool _isValid = true;
            try {
                SUN_GetAgentRt _rp = JsonConvert.DeserializeObject<SUN_GetAgentRt>(pData);

                //checking parameters
                //if (_rp != null) {
                //    if (String.IsNullOrEmpty(_rp.agentcodein)) {
                //        _rtn.wSuccess = false;
                //        _rtn.wMsg += "Missing parameter: agentcodein; ";
                //        _isValid = false;
                //    }
                //}
                if (_isValid) {
                    List<SUN_GetAgentResult> _resultLst = _dc_api.SUN_GetAgent(_rp.agentcodein, _rp.agentcode, _rp.StartDatetime).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    //foreach (SUN_GetAgentResult _m in _resultLst) {
                    //    _list.Add(new AgentInfo() {
                    //        acsid = _m.wAgentCodeIn,
                    //        agent_type = _m.wType,
                    //        agent_code_in = _m.wAgentCodeIn,
                    //        old_agent_code = _m.wAgentCode_Old,
                    //        agent_code = _m.wAgentCode,
                    //        agent_cn_name = _m.wCName,
                    //        agent_en_name = _m.wEName,
                    //        sex = _m.wSex.ToString(),
                    //        account_type_name = AgentAccountTypeLst.Options.Where(w => w.Key == _m.wAccountType).Select(s => s.Title).FirstOrDefault() ?? "",
                    //        nationality = _m.wNationality,
                    //        birth_date = _m.wBirthDate,
                    //        id_card_no = _m.wIDNo,
                    //        id_card_type = _m.wIDType,
                    //        // R#24861 一熊戶口同步  取得tel和telCode  From  dbo.eUsrSMSTel eust WHERE eust.wSMSGrp IN('TEL_GRP_OTHERS', 'TEL_GRP_TEL')
                    //        tel_code = Share.Global.Func.GetStringRemoveLastStr(_m.wDialCode, ",") ?? "", //去掉Tel_cole后面的","號
                    //        tel = Share.Global.Func.GetStringRemoveLastStr(_m.wTel, ",") ?? ""    //去掉Tel后面的","號
                    //    });
                    //}

                    _list = _resultLst.Select(_m => new AgentInfo() {
                        acsid = _m.wAgentCodeIn,
                        agent_type = _m.wType,
                        agent_code_in = _m.wAgentCodeIn,
                        old_agent_code = _m.wAgentCode_Old,
                        account_type_code = _m.wAccountType,
                        agent_code = _m.wAgentCode,
                        agent_cn_name = _m.wCName,
                        agent_en_name = _m.wEName,
                        sex = _m.wSex.ToString(),
                        account_type_name = _m.wAccountTypeName,//AgentAccountTypeLst.Options_All.Where(w => w.Key == _m.wAccountType).Select(s => s.Title).FirstOrDefault() ?? "",
                        account_subtype_name = _m.wAccountSubTypeName,
                        highly_valued = _m.wHighlyValued ?? 'N',
                        card_no = _m.wCardNo,
                        nationality = _m.wNationality,
                        birth_date = _m.wBirthDate,
                        id_card_no = _m.wIDNo,
                        id_card_type = _m.wIDType,
                        // R#24861 一熊戶口同步  取得tel和telCode  From  dbo.eUsrSMSTel eust WHERE eust.wSMSGrp IN('TEL_GRP_OTHERS', 'TEL_GRP_TEL')
                        tel_code = Share.Global.Func.GetStringRemoveLastStr(_m.wDialCode, ",") ?? "", //去掉Tel_cole后面的","號
                        tel = Share.Global.Func.GetStringRemoveLastStr(_m.wTel, ",") ?? "",    //去掉Tel后面的","號
                        bindingSunApp = Share.Global.Func.GetStringRemoveLastStr(_m.wSunBinding, ",") ?? "",
                        sms_language = Share.Global.Func.CountryCodeToLangCode(_m.wWrittenLang),
                        status = _m.wStatus.ToString(),
                        location = _m.wLocation,
                        company_no = _m.wCompNo ?? 0,
                        company_name = _m.wCompCName,
                        agent_tiers = _m.wAgentTiers,
                        is_activate_poker = _m.wIsActivatePoker ?? 'N'

                    }).ToList();

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        // 2   Get Agent SMS By Phone No By Sequence. (SMS 查詢 依 Phone No.)
        [HttpPost]
        public AgentSMSByPhoneNoBySequenceLst GetAgentSMSByPhoneNoBySequence(string pData) {
            AgentSMSByPhoneNoBySequenceLst _rtn = new AgentSMSByPhoneNoBySequenceLst();
            List<AgentSMSByPhoneNoBySequence> _list = new List<AgentSMSByPhoneNoBySequence>();
            bool _isValid = true;
            try {
                SUN_GetAgentSMSByPhoneNoBySequenceRt _rp = JsonConvert.DeserializeObject<SUN_GetAgentSMSByPhoneNoBySequenceRt>(pData);

                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.dial_code)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: dial_code; ";
                        _isValid = false;
                    } else if (String.IsNullOrEmpty(_rp.phone_no)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: phone_no; ";
                        _isValid = false;
                    }
                    if (_rp.top <= 0) {
                        _rp.top = 50;
                    }
                }
                if (_isValid) {
                    List<SUN_GetAgentSMSByPhoneNoBySequenceResult> _resultLst = _dc_api.SUN_GetAgentSMSByPhoneNoBySequence(_rp.dial_code, _rp.phone_no, _rp.datetime_from, _rp.datetime_to, _rp.top, _rp.sms_type, _rp.sms_grp, _rp.company_no, _rp.message_contain).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetAgentSMSByPhoneNoBySequenceResult _m in _resultLst) {
                        _list.Add(new AgentSMSByPhoneNoBySequence() {
                            agent_codein = _m.wAgentCodeIn,
                            datetime = _m.wSendDateTime,
                            sms_type_TT = _m.wSMSType_TT,
                            sms_type = _m.wSMSType,
                            sms_grp_TT = _m.wSMSGrp_TT,
                            sms_grp = _m.wSMSGrp,
                            company_no_TT = _m.wCompNo_TT,
                            company_no = _m.wCompNo.GetValueOrDefault(),
                            messageid = _m.wMessageId.GetValueOrDefault(),
                            company_name = _m.wCompCName,
                            sms_message = _m.wMessage
                        });
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        [ActionName("GetCodeDict")]
        [HttpPost]
        //3   Get Code Dict(API for code 語言)
        public LookUpLangLst GetCodeDict(string pData) {
            LookUpLangLst _rtn = new LookUpLangLst();
            List<LookUpLang> _list = new List<LookUpLang>();
            bool _isValid = true;
            try {
                SUN_GetCodeDictRt _rp = JsonConvert.DeserializeObject<SUN_GetCodeDictRt>(pData);
                //Checking parameters
                if (_rp != null) {
                    if (string.IsNullOrEmpty(_rp.key)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: key; ";
                        _isValid = false;
                    }
                    if (string.IsNullOrEmpty(_rp.lang)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: lang; ";
                        _isValid = false;
                    }
                }
                if (_isValid) {
                    List<SUN_GetCodeDictResult> _resultLst = _dc_api.SUN_GetCodeDict(_rp.key, _rp.lang).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }

                    foreach (SUN_GetCodeDictResult _m in _resultLst) {
                        _list.Add(new LookUpLang() {
                            Key = _m.wType,
                            Code = _m.wCode,
                            Lang = _m.wLang,
                            Value = _m.wTitle
                        });
                    }
                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }
    }
}
