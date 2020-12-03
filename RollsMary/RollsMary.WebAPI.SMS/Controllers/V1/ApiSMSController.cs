using Newtonsoft.Json;
using RollsMary.WebAPI.SMS.DataContext;
using RollsMary.WebAPI.SMS.Models;
using RollsMary.WebAPI.SMS.Models.RequestModels;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Threading.Tasks;
using System.Web.Http;

namespace RollsMary.WebAPI.SMS.Controllers.V1 {

    public class ApiSMSController : ApiController {
        public static string __cs_api = ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"].ConnectionString;

        public SMSDataContext _dc_api = new SMSDataContext(__cs_api);

        [HttpPost]
        public string GetVersion() {
            return "v1";
        }

        [HttpPost]
        public AgentSMSByPhoneNoBySequenceAllGrpLst GetAgentSMSByPhoneNoBySequenceAllGrp(string pData) {
            AgentSMSByPhoneNoBySequenceAllGrpLst _rtn = new AgentSMSByPhoneNoBySequenceAllGrpLst();
            List<AgentSMSByPhoneNoBySequenceAllGrp> _list = new List<AgentSMSByPhoneNoBySequenceAllGrp>();
            List<AgentSMSByPhoneNoBySequence> _dataList = new List<AgentSMSByPhoneNoBySequence>();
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
                    List<SMS_GetAgentSMSByPhoneNoBySequenceAllGrpResult> _resultLst_SMS_GRP =  _dc_api.SMS_GetAgentSMSByPhoneNoBySequenceAllGrp(_rp.dial_code, _rp.phone_no, _rp.datetime_from, _rp.top).ToList();

                    if (_resultLst_SMS_GRP == null || _resultLst_SMS_GRP.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }

                    int sIndexStartM;
                    int sIndexEndM;
                    int sIndexStartUM;
                    int sIndexEndUM;
                    string sMaskMessage;
                    string sUnMaskMessage;
                    string sMaskNameTag;
                    string sMaskName;
                    string sUnMaskNameTag;
                    string sUnMaskName;
                    foreach (SMS_GetAgentSMSByPhoneNoBySequenceAllGrpResult _m in _resultLst_SMS_GRP) {
                        sUnMaskMessage = _m.wMessage;
                        sMaskMessage = _m.wMessage;
                        while (sUnMaskMessage.Contains("&#&") || sUnMaskMessage.Contains("&*&")) {
                            sMaskNameTag = "";
                            sMaskName = "";
                            sUnMaskNameTag = "";
                            sUnMaskName = "";

                            if (sUnMaskMessage.Contains("&*&")) {
                                sIndexStartM = sMaskMessage.IndexOf("&*&");

                                sIndexEndM = sMaskMessage.IndexOf("&*&", sIndexStartM + 3);

                                sMaskNameTag = sMaskMessage.Substring(sIndexStartM, ((sIndexEndM + 3) - sIndexStartM));

                                sMaskName = sMaskMessage.Substring(sIndexStartM + 3, (sIndexEndM - (sIndexStartM + 3)));
                            }

                            if (sUnMaskMessage.Contains("&#&")) {
                                sIndexStartUM = sUnMaskMessage.IndexOf("&#&");

                                sIndexEndUM = sUnMaskMessage.IndexOf("&#&", sIndexStartUM + 3);

                                sUnMaskNameTag = sUnMaskMessage.Substring(sIndexStartUM, ((sIndexEndUM + 3) - sIndexStartUM));

                                sUnMaskName = sUnMaskMessage.Substring(sIndexStartUM + 3, (sIndexEndUM - (sIndexStartUM + 3)));

                            }

                            if (!string.IsNullOrEmpty(sMaskNameTag)) {
                                sMaskMessage = sMaskMessage.Replace(sMaskNameTag, sMaskName);
                                sUnMaskMessage = sUnMaskMessage.Replace(sMaskNameTag, "");
                            }
                            if (!string.IsNullOrEmpty(sUnMaskNameTag)) {
                                sUnMaskMessage = sUnMaskMessage.Replace(sUnMaskNameTag, sUnMaskName);
                                sMaskMessage = sMaskMessage.Replace(sUnMaskNameTag, "");
                            }
                        }

                        _m.wMessage = sUnMaskMessage;
                        //_list.Add(new AgentSMSByPhoneNoBySequence() {
                        //    agent_codein = _m.wAgentCodeIn,
                        //    datetime = _m.wSendDateTime,
                        //    sms_type_TT = _m.wSMSType_TT,
                        //    sms_type = _m.wSMSType,
                        //    sms_grp_TT = _m.wSMSGrp_TT,
                        //    sms_grp = _m.wSMSGrp,
                        //    company_no_TT = _m.wCompNo_TT,
                        //    company_no = _m.wCompNo.GetValueOrDefault(),
                        //    messageid = _m.wMessageId.GetValueOrDefault(),
                        //    company_name = _m.wCompCName,
                        //    sms_message = sUnMaskMessage
                        //});
                    }

                    if (_resultLst_SMS_GRP.Where(s => s.wSMSGrp == "SMS_GRP_ACCOUNT").Any()) {
                        int smsCount = 0;
                        _dataList = new List<AgentSMSByPhoneNoBySequence>();
                        foreach (SMS_GetAgentSMSByPhoneNoBySequenceAllGrpResult _m in _resultLst_SMS_GRP.Where(s => s.wSMSGrp == "SMS_GRP_ACCOUNT")) {
                            _dataList.Add(new AgentSMSByPhoneNoBySequence() {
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
                            smsCount = _m.wCount??0;
                        }
                        _list.Add(new AgentSMSByPhoneNoBySequenceAllGrp() {
                            sms_grp = "SMS_GRP_ACCOUNT",
                            sms_count = smsCount,
                            sms_data = _dataList
                        });
                    }

                    if (_resultLst_SMS_GRP.Where(s => s.wSMSGrp == "SMS_GRP_AGENTUPD").Any()) {
                        int smsCount = 0;
                        _dataList = new List<AgentSMSByPhoneNoBySequence>();
                        foreach (SMS_GetAgentSMSByPhoneNoBySequenceAllGrpResult _m in _resultLst_SMS_GRP.Where(s => s.wSMSGrp == "SMS_GRP_AGENTUPD")) {
                            _dataList.Add(new AgentSMSByPhoneNoBySequence() {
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
                            smsCount = _m.wCount ?? 0;
                        }
                        _list.Add(new AgentSMSByPhoneNoBySequenceAllGrp() {
                            sms_grp = "SMS_GRP_AGENTUPD",
                            sms_count = smsCount,
                            sms_data = _dataList
                        });
                    }

                    if (_resultLst_SMS_GRP.Where(s => s.wSMSGrp == "SMS_GRP_COMMISSION").Any()) {
                        int smsCount = 0;
                        _dataList = new List<AgentSMSByPhoneNoBySequence>();
                        foreach (SMS_GetAgentSMSByPhoneNoBySequenceAllGrpResult _m in _resultLst_SMS_GRP.Where(s => s.wSMSGrp == "SMS_GRP_COMMISSION")) {
                            _dataList.Add(new AgentSMSByPhoneNoBySequence() {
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
                            smsCount = _m.wCount ?? 0;
                        }
                        _list.Add(new AgentSMSByPhoneNoBySequenceAllGrp() {
                            sms_grp = "SMS_GRP_COMMISSION",
                            sms_count = smsCount,
                            sms_data = _dataList
                        });
                    }

                    if (_resultLst_SMS_GRP.Where(s => s.wSMSGrp == "SMS_GRP_EXPENSE").Any()) {
                        int smsCount = 0;
                        _dataList = new List<AgentSMSByPhoneNoBySequence>();
                        foreach (SMS_GetAgentSMSByPhoneNoBySequenceAllGrpResult _m in _resultLst_SMS_GRP.Where(s => s.wSMSGrp == "SMS_GRP_EXPENSE")) {
                            _dataList.Add(new AgentSMSByPhoneNoBySequence() {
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
                            smsCount = _m.wCount ?? 0;
                        }
                        _list.Add(new AgentSMSByPhoneNoBySequenceAllGrp() {
                            sms_grp = "SMS_GRP_EXPENSE",
                            sms_count = smsCount,
                            sms_data = _dataList
                        });
                    }

                    if (_resultLst_SMS_GRP.Where(s => s.wSMSGrp == "SMS_GRP_IOU").Any()) {
                        int smsCount = 0;
                        _dataList = new List<AgentSMSByPhoneNoBySequence>();
                        foreach (SMS_GetAgentSMSByPhoneNoBySequenceAllGrpResult _m in _resultLst_SMS_GRP.Where(s => s.wSMSGrp == "SMS_GRP_IOU")) {
                            _dataList.Add(new AgentSMSByPhoneNoBySequence() {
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
                            smsCount = _m.wCount ?? 0;
                        }
                        _list.Add(new AgentSMSByPhoneNoBySequenceAllGrp() {
                            sms_grp = "SMS_GRP_IOU",
                            sms_count = smsCount,
                            sms_data = _dataList
                        });
                    }

                    if (_resultLst_SMS_GRP.Where(s => s.wSMSGrp == "SMS_GRP_OTHER").Any()) {
                        int smsCount = 0;
                        _dataList = new List<AgentSMSByPhoneNoBySequence>();
                        foreach (SMS_GetAgentSMSByPhoneNoBySequenceAllGrpResult _m in _resultLst_SMS_GRP.Where(s => s.wSMSGrp == "SMS_GRP_OTHER")) {
                            _dataList.Add(new AgentSMSByPhoneNoBySequence() {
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
                            smsCount = _m.wCount ?? 0;
                        }
                        _list.Add(new AgentSMSByPhoneNoBySequenceAllGrp() {
                            sms_grp = "SMS_GRP_OTHER",
                            sms_count = smsCount,
                            sms_data = _dataList
                        });
                    }

                    if (_resultLst_SMS_GRP.Where(s => s.wSMSGrp == "SMS_GRP_PROMO").Any()) {
                        int smsCount = 0;
                        _dataList = new List<AgentSMSByPhoneNoBySequence>();
                        foreach (SMS_GetAgentSMSByPhoneNoBySequenceAllGrpResult _m in _resultLst_SMS_GRP.Where(s => s.wSMSGrp == "SMS_GRP_PROMO")) {
                            _dataList.Add(new AgentSMSByPhoneNoBySequence() {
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
                            smsCount = _m.wCount ?? 0;
                        }
                        _list.Add(new AgentSMSByPhoneNoBySequenceAllGrp() {
                            sms_grp = "SMS_GRP_PROMO",
                            sms_count = smsCount,
                            sms_data = _dataList
                        });
                    }

                    if (_resultLst_SMS_GRP.Where(s => s.wSMSGrp == "SMS_GRP_ROLLING").Any()) {
                        int smsCount = 0;
                        _dataList = new List<AgentSMSByPhoneNoBySequence>();
                        foreach (SMS_GetAgentSMSByPhoneNoBySequenceAllGrpResult _m in _resultLst_SMS_GRP.Where(s => s.wSMSGrp == "SMS_GRP_ROLLING")) {
                            _dataList.Add(new AgentSMSByPhoneNoBySequence() {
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
                            smsCount = _m.wCount ?? 0;
                        }
                        _list.Add(new AgentSMSByPhoneNoBySequenceAllGrp() {
                            sms_grp = "SMS_GRP_ROLLING",
                            sms_count = smsCount,
                            sms_data = _dataList
                        });
                    }

                    if (_resultLst_SMS_GRP.Where(s => s.wSMSGrp == "SMS_GRP_STORE").Any()) {
                        int smsCount = 0;
                        _dataList = new List<AgentSMSByPhoneNoBySequence>();
                        foreach (SMS_GetAgentSMSByPhoneNoBySequenceAllGrpResult _m in _resultLst_SMS_GRP.Where(s => s.wSMSGrp == "SMS_GRP_STORE")) {
                            _dataList.Add(new AgentSMSByPhoneNoBySequence() {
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
                            smsCount = _m.wCount ?? 0;
                        }
                        _list.Add(new AgentSMSByPhoneNoBySequenceAllGrp() {
                            sms_grp = "SMS_GRP_STORE",
                            sms_count = smsCount,
                            sms_data = _dataList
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
                    List<SUN_GetAgentSMSByPhoneNoBySequenceResult> _resultLst = _dc_api.SUN_GetAgentSMSByPhoneNoBySequence(_rp.dial_code, _rp.phone_no, _rp.datetime_from, _rp.datetime_to, _rp.top, _rp.sms_type, _rp.sms_group, _rp.company_no, _rp.message_contain).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    int sIndexStartM;
                    int sIndexEndM;
                    int sIndexStartUM;
                    int sIndexEndUM;
                    string sMaskMessage;
                    string sUnMaskMessage;
                    string sMaskNameTag;
                    string sMaskName;
                    string sUnMaskNameTag;
                    string sUnMaskName;
                    foreach (SUN_GetAgentSMSByPhoneNoBySequenceResult _m in _resultLst) {
                        sUnMaskMessage = _m.wMessage;
                        sMaskMessage = _m.wMessage;
                        while (sUnMaskMessage.Contains("&#&") || sUnMaskMessage.Contains("&*&")) {
                            sMaskNameTag = "";
                            sMaskName = "";
                            sUnMaskNameTag = "";
                            sUnMaskName = "";

                            if (sUnMaskMessage.Contains("&*&")) {
                                sIndexStartM = sMaskMessage.IndexOf("&*&");

                                sIndexEndM = sMaskMessage.IndexOf("&*&", sIndexStartM + 3);

                                sMaskNameTag = sMaskMessage.Substring(sIndexStartM, ((sIndexEndM + 3) - sIndexStartM));

                                sMaskName = sMaskMessage.Substring(sIndexStartM + 3, (sIndexEndM - (sIndexStartM + 3)));
                            }

                            if (sUnMaskMessage.Contains("&#&")) {
                                sIndexStartUM = sUnMaskMessage.IndexOf("&#&");

                                sIndexEndUM = sUnMaskMessage.IndexOf("&#&", sIndexStartUM + 3);

                                sUnMaskNameTag = sUnMaskMessage.Substring(sIndexStartUM, ((sIndexEndUM + 3) - sIndexStartUM));

                                sUnMaskName = sUnMaskMessage.Substring(sIndexStartUM + 3, (sIndexEndUM - (sIndexStartUM + 3)));

                            }

                            if (!string.IsNullOrEmpty(sMaskNameTag)) {
                                sMaskMessage = sMaskMessage.Replace(sMaskNameTag, sMaskName);
                                sUnMaskMessage = sUnMaskMessage.Replace(sMaskNameTag, "");
                            }
                            if (!string.IsNullOrEmpty(sUnMaskNameTag)) {
                                sUnMaskMessage = sUnMaskMessage.Replace(sUnMaskNameTag, sUnMaskName);
                                sMaskMessage = sMaskMessage.Replace(sUnMaskNameTag, "");
                            }
                        }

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
                            sms_message = sUnMaskMessage
                        });
                    }
                    //foreach (SUN_GetAgentSMSByPhoneNoBySequenceResult _m in _resultLst) {
                    //    _list.Add(new AgentSMSByPhoneNoBySequence() {
                    //        agent_codein = _m.wAgentCodeIn,
                    //        datetime = _m.wSendDateTime,
                    //        sms_type_TT = _m.wSMSType_TT,
                    //        sms_type = _m.wSMSType,
                    //        sms_grp_TT = _m.wSMSGrp_TT,
                    //        sms_grp = _m.wSMSGrp,
                    //        company_no_TT = _m.wCompNo_TT,
                    //        company_no = _m.wCompNo.GetValueOrDefault(),
                    //        messageid = _m.wMessageId.GetValueOrDefault(),
                    //        company_name = _m.wCompCName,
                    //        sms_message = _m.wMessage
                    //    });
                    //}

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
