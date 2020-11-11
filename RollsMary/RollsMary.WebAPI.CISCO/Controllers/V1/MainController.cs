using AcsFabric.Data.Helper;
using Newtonsoft.Json;
using RollsMary.Data.Infos.IVR;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.WebAPI.CISCO.DataContext;
using RollsMary.WebAPI.CISCO.Models;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using System.Threading;
using System.Threading.Tasks;
using System.Web.Http;
using System.Web.Http.Results;
using System.Xml.Linq;
using static RollsMary.Share.Global.Variable;

namespace RollsMary.WebAPI.CISCO.Controllers.V1 {

    public class MainController : ApiController {
        IVRInfo _IVRInfo = new IVRInfo();

        public string __cs = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        public string __csAPI = ConfigurationManager.ConnectionStrings["RollsMaryAPIConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryAPIConnectionString"].ConnectionString;
        public string __csAPI_SunERP = ConfigurationManager.ConnectionStrings["SUNERPConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["SUNERPConnectionString"].ConnectionString;

        [HttpPost]
        public string GetVersion() {

            return "v1";

        }

        [ActionName("device_notice")]
        [HttpPost]
        public JsonResult<PushDataResultModel> ActionPushDeviceNotice([FromBody] PushDataModel model) {
            PushDataResultModel _rslt = new PushDataResultModel();

            try {
                using (CoreDataContext _dc = new CoreDataContext(__cs)) {
                    _dc.CommandTimeout = 15;
                    string _ciscoKey = _dc.GetSysTable_ByItemCode("CISCO_LICENSE_KEY").Select(s => s.wValue).FirstOrDefault() ?? "";

                    if (model.license_key != _ciscoKey) {
                        _rslt.msg = "Authentication failed";
                        _rslt.code = "50001";
                        return Json(_rslt);
                    }

                    //Set eTelRequest
                    XElement pXML = null;

                    List<GetTelRequestResult> _tqLst = new List<GetTelRequestResult>();
                    _tqLst.Add(new GetTelRequestResult() {
                        RowID = 0,
                        wDuration = 0,
                        wKey = model.guid,
                        wAgentCodeIn = "",
                        wTelExt_In = model.tel_ext ?? "",
                        wTelExt_Out = model.tel_ext ?? "",
                        wTelNo = model.tel_no ?? "",
                        wType = "CALLER_DISPLAY",
                        wStatus = "",
                        wHasIVR = 'N'
                    });

                    // 昆哥搞既電話系統, 如果係昆哥 call A&J 來既 call, 要跳過eTelRequest
                    int? _code = -1;
                    string _msg = "";
                    long? _rsltRID = -1;

                    if ((model.country_code ?? "") == "891" && model.tel_no.Length == 10) {
                        _rslt.code = "0";
                        _rslt.msg = "";
                    } else {
                        string _pXMLStr = Transform.ToXML(_tqLst).InnerXml;
                        pXML = XElement.Parse(_pXMLStr);

                        _dc.SetTelRequest(pXML, 'I', 0, "", ref _code, ref _msg, ref _rsltRID);

                        //Set ePushData
                        List<PushDataDBModel> _pdLst = new List<PushDataDBModel>();
                        PushDataDBModel _data = model.GetInsertData();
                        _data.wDetails = Newtonsoft.Json.JsonConvert.SerializeObject(model);
                        _data.wStatusCode = "1200";
                        _pdLst.Add(_data);
                        _pXMLStr = Transform.ToXML(_pdLst).InnerXml;
                        pXML = XElement.Parse(_pXMLStr);

                        _dc.SetPushData(pXML, 'I', 0, "", ref _code, ref _msg, ref _rsltRID);
                    }

                    _rslt.agent_list = _dc.GetAgentByTelNo(model.tel_no, model.country_code).Select(s => s.wCName + "(" + s.wAgentCode_Display + ")").ToList();

                    _rslt.code = (_code ?? 0).ToString();
                    _rslt.msg = _msg ?? "";
                }

                return Json(_rslt);
            } catch (Exception _ex) {
                _rslt.code = _ex.Data.Contains("HelpLink.EvtID") ? _ex.Data["HelpLink.EvtID"].ToString() : "70001";
                _rslt.msg = _ex.Message;
            }

            return Json(_rslt);
        }

        [ActionName("update_status")]
        [HttpPost]
        public JsonResult<UpdateStatusResultModel> ActionUpdateStatus([FromBody] UpdateStatusModel model) {
            UpdateStatusResultModel _rslt = new UpdateStatusResultModel();
            _rslt.result = "0";

            if (model.status == "0007") {
                _rslt.msg = "IVR result should not be set directly";
                _rslt.code = "50001";

                return Json(_rslt);
            }

            _rslt.result = "0";

            XElement _XML = null;
            string _XMLStr = "";
            int? _code = -1;
            string _msg = "";

            try {
                using (CoreDataContext _dc = new CoreDataContext(__cs)) {
                    _dc.CommandTimeout = 15;
                    string _ciscoKey = _dc.GetSysTable_ByItemCode("CISCO_LICENSE_KEY").Select(s => s.wValue).FirstOrDefault() ?? "";

                    if (model.license_key != _ciscoKey) {
                        _rslt.msg = "Authentication failed";
                        _rslt.code = "50001";

                        return Json(_rslt);
                    }

                    GetTelRequestResult _tr = _dc.GetTelRequest(model.guid).FirstOrDefault();

                    string _agentCodeIn = _tr == null ? model.agent_code_in : _tr.wAgentCodeIn;
                    //accept request providing agentCodeIn without guid as the guid may generated by other parties
                    if (string.IsNullOrEmpty(_agentCodeIn)) {
                        _rslt.msg = "Invalid GUID or Agent ID";
                        _rslt.code = "50001";

                        return Json(_rslt);
                    }

                    if (model.status == "0000") {
                        GetAgent_ByKeyResult _a = _dc.GetAgent_ByKey(_agentCodeIn).FirstOrDefault();

                        if (_a != null) {
                            string _decryptedPIN = "";
                            using (RSACryptoServiceProvider _rsa = new RSACryptoServiceProvider()) {
                                try {
                                    string _pk = "<RSAKeyValue><Modulus>vGGfdELNZ2zGYzyOlkEGw5FDie02Zxw9h1RRKudgZqSK67Ksfol29EmPM2CYqZgyYajpzVn7Tn1tD8CpZ8fkiHzWdfUqFw5Je01eVZSMpWmiXcHlxx54FnKxI1AEyFrnde9owFY2FOy3vuE/EFB7BbE+zzBVtG1w5mm1CmKq+eM=</Modulus><Exponent>AQAB</Exponent><P>3XuvxANCuUJg0dMHoKekqiXqCrAK1AfSwn+NPYxUs8lTWUAbZ1SzLvWcCcOa/r53qJluSBHOmkIL9hCpOLuxMw==</P><Q>2b1NnVwClgiHXVNt0haTzNVDzsyALFOoBCSDfkDUHPCUq2mIDkoiLR+eWuj6lDzpQfWzsp1/aFlNMhkR9K30kQ==</Q><DP>a/4KFsYMO66c7NI7zt7PEFOKSYnKzdW+sy1kXdVV24/XvxXeBsUq1UPWwIAKzBls2N1vA18DYP3BPUqkaFBENw==</DP><DQ>edGZbOKfZ8VZxnL4zENpaX4fs8FiLGqZY8fx8V7fzVkkNEqUnjoHqOs5s28JUopJjmeio9nOAFmGAPNZwmTYoQ==</DQ><InverseQ>xjwFRIHx500KJpSyM9AlxErOlnJgW3T61y9FY/9b741b3jhPmqrMb0Gxp9q3Jd8bbogcO1pwKbMJjy0cUsbSWA==</InverseQ><D>GE5gTJfx+M5IKrW9kBWD0egEVt+MjXFPXw66ClcgUR4Z7p93Mjx6ZLq5B2AHUpqYpZEt2Zkqm84DLG0nboSUL+9/ifdHzBhgsIrNmtXB1LzaZYwPR/p6pntklGkbZDJn/k+zqP4xhbobvgx0ufGJbrFUKX0qozxVoYw7dVThwQE=</D></RSAKeyValue>";
                                    _rsa.FromXmlString(_pk);
                                    byte[] _decryptedArray = _rsa.Decrypt(Convert.FromBase64String(model.pwd), false);
                                    _decryptedPIN = Encoding.Unicode.GetString(_decryptedArray);

                                    //test encryption
                                    //string _publicKey = "<RSAKeyValue><Modulus>vGGfdELNZ2zGYzyOlkEGw5FDie02Zxw9h1RRKudgZqSK67Ksfol29EmPM2CYqZgyYajpzVn7Tn1tD8CpZ8fkiHzWdfUqFw5Je01eVZSMpWmiXcHlxx54FnKxI1AEyFrnde9owFY2FOy3vuE/EFB7BbE+zzBVtG1w5mm1CmKq+eM=</Modulus><Exponent>AQAB</Exponent></RSAKeyValue>";
                                    //_rsa.FromXmlString(_publicKey);
                                    //byte[] _encryptedArray = _rsa.Encrypt(Encoding.Unicode.GetBytes("123456"), false);
                                    //string _encryptedPIN = Convert.ToBase64String(_encryptedArray);
                                } catch (Exception ex) {
                                    model.status = "0006";
                                    _rslt.result = "6";
                                    _rslt.code = "50002";
                                    _rslt.msg = "Data Error: PIN decryption failed";

                                    return Json(_rslt);
                                }
                            }

                            Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
                            _symCrpt.Salt = Share.Resources.DbLang.wSalt;

                            if ((_a.wIVRPwd ?? "") == _symCrpt.Encrypt(_decryptedPIN)) {
                                model.status = "0007";
                                _rslt.result = "7";
                                _rslt.code = "0";
                                _rslt.msg = "";

                                try {
                                    Task.Run(() => SetApiAuthDone(model.guid));
                                } catch (Exception) {

                                }

                            } else {
                                model.status = "0006";
                                _rslt.result = "6";
                                _rslt.code = "50001";
                                _rslt.msg = "Invalid PIN";

                                SetPushData(model, _tr, _dc, ref _code);

                                return Json(_rslt);
                            }
                        } else {
                            model.status = "0006";
                            _rslt.result = "6";
                            _rslt.code = "50001";
                            _rslt.msg = "Invalid Agent";

                            SetPushData(model, _tr, _dc, ref _code);

                            return Json(_rslt);
                        }
                    } else if (model.status == "0001") {
                        string _decryptedPIN = "";
                        using (RSACryptoServiceProvider _rsa = new RSACryptoServiceProvider()) {
                            try {
                                string _pk = "<RSAKeyValue><Modulus>vGGfdELNZ2zGYzyOlkEGw5FDie02Zxw9h1RRKudgZqSK67Ksfol29EmPM2CYqZgyYajpzVn7Tn1tD8CpZ8fkiHzWdfUqFw5Je01eVZSMpWmiXcHlxx54FnKxI1AEyFrnde9owFY2FOy3vuE/EFB7BbE+zzBVtG1w5mm1CmKq+eM=</Modulus><Exponent>AQAB</Exponent><P>3XuvxANCuUJg0dMHoKekqiXqCrAK1AfSwn+NPYxUs8lTWUAbZ1SzLvWcCcOa/r53qJluSBHOmkIL9hCpOLuxMw==</P><Q>2b1NnVwClgiHXVNt0haTzNVDzsyALFOoBCSDfkDUHPCUq2mIDkoiLR+eWuj6lDzpQfWzsp1/aFlNMhkR9K30kQ==</Q><DP>a/4KFsYMO66c7NI7zt7PEFOKSYnKzdW+sy1kXdVV24/XvxXeBsUq1UPWwIAKzBls2N1vA18DYP3BPUqkaFBENw==</DP><DQ>edGZbOKfZ8VZxnL4zENpaX4fs8FiLGqZY8fx8V7fzVkkNEqUnjoHqOs5s28JUopJjmeio9nOAFmGAPNZwmTYoQ==</DQ><InverseQ>xjwFRIHx500KJpSyM9AlxErOlnJgW3T61y9FY/9b741b3jhPmqrMb0Gxp9q3Jd8bbogcO1pwKbMJjy0cUsbSWA==</InverseQ><D>GE5gTJfx+M5IKrW9kBWD0egEVt+MjXFPXw66ClcgUR4Z7p93Mjx6ZLq5B2AHUpqYpZEt2Zkqm84DLG0nboSUL+9/ifdHzBhgsIrNmtXB1LzaZYwPR/p6pntklGkbZDJn/k+zqP4xhbobvgx0ufGJbrFUKX0qozxVoYw7dVThwQE=</D></RSAKeyValue>";
                                _rsa.FromXmlString(_pk);
                                byte[] _decryptedArray = _rsa.Decrypt(Convert.FromBase64String(model.pwd), false);
                                _decryptedPIN = Encoding.Unicode.GetString(_decryptedArray);
                            } catch (Exception ex) {
                                model.status = "0004";
                                _rslt.result = "6";
                                _rslt.code = "50002";
                                _rslt.msg = "Data Error: PIN decryption failed";

                                SetPushData(model, _tr, _dc, ref _code);
                                return Json(_rslt);
                            }
                        }

                        if (string.IsNullOrEmpty(_decryptedPIN)) {
                            model.status = "0004";
                            _rslt.result = "6";
                            _rslt.code = "50001";
                            _rslt.msg = "PIN cannot be null or empty";

                            SetPushData(model, _tr, _dc, ref _code);
                            return Json(_rslt);
                        }

                        ENUM_PWD_FORMAT_RESULT _formatRslt = Func.Check_PWDFormat(_decryptedPIN);
                        if (_formatRslt != ENUM_PWD_FORMAT_RESULT.PWD_OK) {
                            model.status = _formatRslt == ENUM_PWD_FORMAT_RESULT.PWD_TOO_LONG ? "2005" : _formatRslt == ENUM_PWD_FORMAT_RESULT.PWD_TOO_SHORT ? "2004" : "0004";
                            _rslt.result = "6";
                            _rslt.code = "50001";
                            _rslt.msg = "PIN should be 4 to 6 number";

                            SetPushData(model, _tr, _dc, ref _code);
                            return Json(_rslt);
                        }

                        GetAgent_ByKeyResult _a = _dc.GetAgent_ByKey(_tr.wAgentCodeIn).FirstOrDefault();

                        if (_a != null) {
                            Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
                            _symCrpt.Salt = DbLang.wSalt;

                            _a.wIVRPwd = _symCrpt.Encrypt(_decryptedPIN);
                            _a.wUpdBy = _tr.wUpdBy;

                            List<GetAgent_ByKeyResult> _aList = new List<GetAgent_ByKeyResult>();
                            _aList.Add(_a);

                            _XMLStr = Transform.ToXML<GetAgent_ByKeyResult>(_aList).InnerXml;
                            _XML = XElement.Parse(_XMLStr);

                            _code = -1;
                            _msg = "";

                            _dc.SetAgent(_XML, 'U', null, "", ref _code, ref _msg);

                            if (_code == 0) {
                                model.status = "0005";
                                _rslt.code = "0";
                                _rslt.msg = "";
                            } else {
                                model.status = "0004";
                                _rslt.result = "6";
                                _rslt.code = "70001";
                                _rslt.msg = "Cannot save PIN";

                                SetPushData(model, _tr, _dc, ref _code);
                                return Json(_rslt);
                            }
                        } else {
                            model.status = "0004";
                            _rslt.result = "6";
                            _rslt.code = "50001";
                            _rslt.msg = "Invalid Agent";

                            SetPushData(model, _tr, _dc, ref _code);
                            return Json(_rslt);
                        }
                    } else if (model.status == "0008") {
                        GetAgent_ByKeyResult _a = _dc.GetAgent_ByKey(_tr.wAgentCodeIn).FirstOrDefault();

                        if (_a != null) {
                            string _decryptedPIN = "";
                            using (RSACryptoServiceProvider _rsa = new RSACryptoServiceProvider()) {
                                try {
                                    string _pk = "<RSAKeyValue><Modulus>vGGfdELNZ2zGYzyOlkEGw5FDie02Zxw9h1RRKudgZqSK67Ksfol29EmPM2CYqZgyYajpzVn7Tn1tD8CpZ8fkiHzWdfUqFw5Je01eVZSMpWmiXcHlxx54FnKxI1AEyFrnde9owFY2FOy3vuE/EFB7BbE+zzBVtG1w5mm1CmKq+eM=</Modulus><Exponent>AQAB</Exponent><P>3XuvxANCuUJg0dMHoKekqiXqCrAK1AfSwn+NPYxUs8lTWUAbZ1SzLvWcCcOa/r53qJluSBHOmkIL9hCpOLuxMw==</P><Q>2b1NnVwClgiHXVNt0haTzNVDzsyALFOoBCSDfkDUHPCUq2mIDkoiLR+eWuj6lDzpQfWzsp1/aFlNMhkR9K30kQ==</Q><DP>a/4KFsYMO66c7NI7zt7PEFOKSYnKzdW+sy1kXdVV24/XvxXeBsUq1UPWwIAKzBls2N1vA18DYP3BPUqkaFBENw==</DP><DQ>edGZbOKfZ8VZxnL4zENpaX4fs8FiLGqZY8fx8V7fzVkkNEqUnjoHqOs5s28JUopJjmeio9nOAFmGAPNZwmTYoQ==</DQ><InverseQ>xjwFRIHx500KJpSyM9AlxErOlnJgW3T61y9FY/9b741b3jhPmqrMb0Gxp9q3Jd8bbogcO1pwKbMJjy0cUsbSWA==</InverseQ><D>GE5gTJfx+M5IKrW9kBWD0egEVt+MjXFPXw66ClcgUR4Z7p93Mjx6ZLq5B2AHUpqYpZEt2Zkqm84DLG0nboSUL+9/ifdHzBhgsIrNmtXB1LzaZYwPR/p6pntklGkbZDJn/k+zqP4xhbobvgx0ufGJbrFUKX0qozxVoYw7dVThwQE=</D></RSAKeyValue>";
                                    _rsa.FromXmlString(_pk);
                                    byte[] _decryptedArray = _rsa.Decrypt(Convert.FromBase64String(model.pwd), false);
                                    _decryptedPIN = Encoding.Unicode.GetString(_decryptedArray);
                                } catch (Exception ex) {
                                    model.status = "0012";
                                    _rslt.result = "6";
                                    _rslt.code = "50002";
                                    _rslt.msg = "Data Error: PIN decryption failed";

                                    return Json(_rslt);
                                }
                            }

                            Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
                            _symCrpt.Salt = Share.Resources.DbLang.wSalt;

                            if ((_a.wIVRPwd ?? "") == _symCrpt.Encrypt(_decryptedPIN)) {
                                model.status = "0011";
                                _rslt.result = "7";
                                _rslt.code = "0";
                                _rslt.msg = "";
                            } else {
                                model.status = "0012";
                                _rslt.result = "6";
                                _rslt.code = "50001";
                                _rslt.msg = "Invalid PIN";

                                SetPushData(model, _tr, _dc, ref _code);

                                return Json(_rslt);
                            }
                        } else {
                            model.status = "0012";
                            _rslt.result = "6";
                            _rslt.code = "50001";
                            _rslt.msg = "Invalid Agent";

                            SetPushData(model, _tr, _dc, ref _code);

                            return Json(_rslt);
                        }
                    } else if (model.status == "0009") {
                        string _decryptedPIN = "";
                        using (RSACryptoServiceProvider _rsa = new RSACryptoServiceProvider()) {
                            try {
                                string _pk = "<RSAKeyValue><Modulus>vGGfdELNZ2zGYzyOlkEGw5FDie02Zxw9h1RRKudgZqSK67Ksfol29EmPM2CYqZgyYajpzVn7Tn1tD8CpZ8fkiHzWdfUqFw5Je01eVZSMpWmiXcHlxx54FnKxI1AEyFrnde9owFY2FOy3vuE/EFB7BbE+zzBVtG1w5mm1CmKq+eM=</Modulus><Exponent>AQAB</Exponent><P>3XuvxANCuUJg0dMHoKekqiXqCrAK1AfSwn+NPYxUs8lTWUAbZ1SzLvWcCcOa/r53qJluSBHOmkIL9hCpOLuxMw==</P><Q>2b1NnVwClgiHXVNt0haTzNVDzsyALFOoBCSDfkDUHPCUq2mIDkoiLR+eWuj6lDzpQfWzsp1/aFlNMhkR9K30kQ==</Q><DP>a/4KFsYMO66c7NI7zt7PEFOKSYnKzdW+sy1kXdVV24/XvxXeBsUq1UPWwIAKzBls2N1vA18DYP3BPUqkaFBENw==</DP><DQ>edGZbOKfZ8VZxnL4zENpaX4fs8FiLGqZY8fx8V7fzVkkNEqUnjoHqOs5s28JUopJjmeio9nOAFmGAPNZwmTYoQ==</DQ><InverseQ>xjwFRIHx500KJpSyM9AlxErOlnJgW3T61y9FY/9b741b3jhPmqrMb0Gxp9q3Jd8bbogcO1pwKbMJjy0cUsbSWA==</InverseQ><D>GE5gTJfx+M5IKrW9kBWD0egEVt+MjXFPXw66ClcgUR4Z7p93Mjx6ZLq5B2AHUpqYpZEt2Zkqm84DLG0nboSUL+9/ifdHzBhgsIrNmtXB1LzaZYwPR/p6pntklGkbZDJn/k+zqP4xhbobvgx0ufGJbrFUKX0qozxVoYw7dVThwQE=</D></RSAKeyValue>";
                                _rsa.FromXmlString(_pk);
                                byte[] _decryptedArray = _rsa.Decrypt(Convert.FromBase64String(model.pwd), false);
                                _decryptedPIN = Encoding.Unicode.GetString(_decryptedArray);
                            } catch (Exception ex) {
                                model.status = "0014";
                                _rslt.result = "6";
                                _rslt.code = "50002";
                                _rslt.msg = "Data Error: PIN decryption failed";

                                SetPushData(model, _tr, _dc, ref _code);
                                return Json(_rslt);
                            }
                        }

                        if (string.IsNullOrEmpty(_decryptedPIN)) {
                            model.status = "0014";
                            _rslt.result = "6";
                            _rslt.code = "50001";
                            _rslt.msg = "PIN cannot be null or empty";

                            SetPushData(model, _tr, _dc, ref _code);
                            return Json(_rslt);
                        }

                        ENUM_PWD_FORMAT_RESULT _formatRslt = Func.Check_PWDFormat(_decryptedPIN);
                        if (_formatRslt != ENUM_PWD_FORMAT_RESULT.PWD_OK) {
                            model.status = _formatRslt == ENUM_PWD_FORMAT_RESULT.PWD_TOO_LONG ? "2005" : _formatRslt == ENUM_PWD_FORMAT_RESULT.PWD_TOO_SHORT ? "2004" : "0014";
                            _rslt.result = "6";
                            _rslt.code = "50001";
                            _rslt.msg = "PIN should be 6 to 10 number";

                            SetPushData(model, _tr, _dc, ref _code);
                            return Json(_rslt);
                        }

                        GetAgent_ByKeyResult _a = _dc.GetAgent_ByKey(_tr.wAgentCodeIn).FirstOrDefault();

                        if (_a != null) {
                            Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
                            _symCrpt.Salt = DbLang.wSalt;

                            _a.wIVRPwd = _symCrpt.Encrypt(_decryptedPIN);
                            _a.wUpdBy = _tr.wUpdBy;

                            List<GetAgent_ByKeyResult> _aList = new List<GetAgent_ByKeyResult>();
                            _aList.Add(_a);

                            _XMLStr = Transform.ToXML<GetAgent_ByKeyResult>(_aList).InnerXml;
                            _XML = XElement.Parse(_XMLStr);

                            _code = -1;
                            _msg = "";

                            _dc.SetAgent(_XML, 'U', null, "", ref _code, ref _msg);

                            if (_code == 0) {
                                model.status = "0015";
                                _rslt.code = "0";
                                _rslt.msg = "";
                            } else {
                                model.status = "0014";
                                _rslt.result = "6";
                                _rslt.code = "70001";
                                _rslt.msg = "Cannot save PIN";

                                SetPushData(model, _tr, _dc, ref _code);
                                return Json(_rslt);
                            }
                        } else {
                            model.status = "0014";
                            _rslt.result = "6";
                            _rslt.code = "50001";
                            _rslt.msg = "Invalid Agent";

                            SetPushData(model, _tr, _dc, ref _code);
                            return Json(_rslt);
                        }
                    }

                    //Set ePushData
                    SetPushData(model, _tr, _dc, ref _code);

                    _rslt.code = (_code ?? 0).ToString();
                    _rslt.msg = _msg ?? "";
                }
            } catch (Exception _ex) {
                _rslt.result = "0";
                _rslt.code = _ex.Data.Contains("HelpLink.EvtID") ? _ex.Data["HelpLink.EvtID"].ToString() : "70001";
                _rslt.msg = _ex.Message;
            }

            if (_rslt.result == "7")
                Thread.Sleep(100);

            return Json(_rslt);
        }

        [ActionName("cisco_action_history")]
        [HttpPost]
        public JsonResult<GetCiscoActionHistoryResultModel> GetCiscoActionHistory([FromBody] GetCiscoActionHistoryModel model) {
            GetCiscoActionHistoryResultModel _rslt = new GetCiscoActionHistoryResultModel();

            try {
                using (CoreDataContext _dc = new CoreDataContext(__cs)) {
                    _dc.CommandTimeout = 15;
                    string _ciscoKey = _dc.GetSysTable_ByItemCode("CISCO_LICENSE_KEY").Select(s => s.wValue).FirstOrDefault() ?? "";

                    if (model.license_key != _ciscoKey) {
                        _rslt.msg = "Authentication failed";
                        _rslt.code = "50001";
                        return Json(_rslt);
                    }

                    _rslt.data_list = _dc.GetCiscoActionHistory(model.agent_code, model.tel_ext_in, model.is_success, model.date_from, model.date_to, "", model.page_num, model.page_size).ToList();

                    _rslt.code = "0";
                    _rslt.msg = "";
                }

                return Json(_rslt);
            } catch (Exception _ex) {
                _rslt.code = _ex.Data.Contains("HelpLink.EvtID") ? _ex.Data["HelpLink.EvtID"].ToString() : "70001";
                _rslt.msg = _ex.Message;
            }

            return Json(_rslt);
        }



        private void SetPushData(UpdateStatusModel model, GetTelRequestResult pTelRequest, CoreDataContext pDc, ref int? pErrCode) {
            XElement _XML = null;
            string _XMLStr = "";

            //Set ePushData
            List<PushDataDBModel> _lst = new List<PushDataDBModel>();
            PushDataDBModel _data = model.GetInsertData();
            _data.wTarget = pTelRequest?.wTelExt_In ?? "";
            _data.wKey = model.guid;
            _data.wDetails = Newtonsoft.Json.JsonConvert.SerializeObject(model);
            _data.wStatusCode = model.status;
            _data.wValue = "STATUS" + "|" + model.guid + "|" + (pTelRequest?.wTelExt_In ?? "") + "|" + model.status + "|" + model.pwd + "|" + (pDc.CISCO_GetLookUpLang("CISCO_STATUS", model.status, "zh-TW").Select(s => s.wTitle).FirstOrDefault() ?? "") + "|" + DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss.fff");

            _lst.Add(_data);

            _XMLStr = Transform.ToXML(_lst).InnerXml;
            _XML = XElement.Parse(_XMLStr);

            string _msg = "";
            long? _rsltRID = -1;

            pDc.SetPushData(_XML, 'I', 0, "", ref pErrCode, ref _msg, ref _rsltRID);
        }

        private void SetApiAuthDone(string pGuid) {
            try {
                using (CoreDataContext _dc = new CoreDataContext(__cs)) {
                    int? _setApiErrCode = 0;
                    string _setApiErrMsg = "";
                    SetApiAuthDone(pGuid, _dc, ref _setApiErrCode, ref _setApiErrMsg);

                    List<SC_GetRequest_ReferGuidResult> _equest = _dc.SC_GetRequest_ReferGuid(pGuid).ToList();

                    if (_equest.Count() > 0) {
                        SetRequest _OtherrequestQueryData = JsonConvert.DeserializeObject<SetRequest>(_equest.First().wQueryStr);

                        string _sunlicenseKey = _dc.GetSysTable_ByItemCode("APPIVR_TOKEN").Select(s => s.wValue).FirstOrDefault();

                        SetIVRAction _Sunpostrt = new SetIVRAction();

                        _Sunpostrt.token = _sunlicenseKey;
                        _Sunpostrt.request_id = _equest.First().wRequestID;
                        _Sunpostrt.GUID = _OtherrequestQueryData.guid;
                        _Sunpostrt.agent_codein = String.IsNullOrEmpty(_OtherrequestQueryData.agentcodein_auth) ? _OtherrequestQueryData.agentcodein : _OtherrequestQueryData.agentcodein_auth;
                        _Sunpostrt.SMS_number = _equest.First().wRequestID.ToString().Substring(6, 8);
                        _Sunpostrt.action = "T";
                        _Sunpostrt.verify_digits = _OtherrequestQueryData.verify_digits;
                        _Sunpostrt.Tel_code = _OtherrequestQueryData.dial_code;
                        _Sunpostrt.Tel = _OtherrequestQueryData.tel;

                        _IVRInfo.SetIVRAction(_Sunpostrt);

                    }
                }

            } catch (Exception ex) {
                ex.ToString();
            }
        }



        private void SetApiAuthDone(string pGuid, CoreDataContext pDc, ref int? pErrCode, ref string pErrMsg) {
            pDc.SetApiAuthDone_ReferGuid(pGuid, "", 'Y', "", ref pErrCode, ref pErrMsg);
        }

        [ActionName("get_caller_info")]
        [HttpPost]
        public JsonResult<GetCallerInfoResultModel> GetCallerInfo([FromBody] GetCallerInfoModel model) {
            GetCallerInfoResultModel _rtn = new GetCallerInfoResultModel();
            bool _isValid = true;
            try {
                using (CoreDataContext _dc = new CoreDataContext(__csAPI)) {
                    string _ciscoKey = _dc.GetSysTable_ByItemCode("CISCO_LICENSE_KEY").Select(s => s.wValue).FirstOrDefault() ?? "";
                    //Data.RequestModels.WebApi.SC_GetCallerInfoRt _rp = JsonConvert.DeserializeObject<Data.RequestModels.WebApi.SC_GetCallerInfoRt>(pData);

                    //checking parameters
                    if (model != null) {
                        //if (string.IsNullOrEmpty(_rp.pDialCode)) {
                        //    _rtn.wCode = "50001";
                        //    _rtn.wMsg += "Missing parameter: DialCode";
                        //    _isValid = false;
                        //}
                        if (string.IsNullOrEmpty(model.wTel)) {
                            _rtn.wCode = "50001";
                            _rtn.wMsg += "Missing parameter: Tel";
                            _isValid = false;
                        }

                        if (string.IsNullOrEmpty(model.wLicenseKey)) {
                            _rtn.wCode = "50001";
                            _rtn.wMsg += "Missing parameter: license_key";
                            _isValid = false;
                        } else if (model.wLicenseKey != _ciscoKey) {
                            _rtn.wCode = "50001";
                            _rtn.wMsg += "license_key not match";
                            _isValid = false;
                        }
                    } else if (model == null) {
                        _rtn.wCode = "50001";
                        _rtn.wMsg += "Missing All parameters;";
                        _isValid = false;
                    }
                    if (_isValid) {
                        //data_list
                        List<CallerInfoDataLst> rtnLst = new List<CallerInfoDataLst>();

                        int? _errCode = 0;
                        string _errMsg = "";

                        GetCallerInfo_StaffResultModel _resultStaff = GetCallerStaffInfo(new GetCallerInfo_StaffModel { pNumber = model.wDialCode + model.wTel }, ref _errCode, ref _errMsg).FirstOrDefault();
                        if (_resultStaff != null) {
                            rtnLst.Add(new CallerInfoDataLst {

                                wType = "staff",
                                wTel = _resultStaff.Number,
                                wAgentCode = "",
                                wCName = "",
                                wAgent_identity = "",
                                wAgentIdentityRemark = "",
                                wStaffCName = _resultStaff.Name,
                                //wStaffExtNo = _rp.pDialCode,
                                wStaffTitle = _resultStaff.Title,
                                wStaffDept = _resultStaff.Department,
                                wLang = _resultStaff.Language,
                                wSex = _resultStaff.Gender,
                                wAccountType = string.Empty,
                                wAccountTypeName = string.Empty,
                                wIsHighlyValued = "N",
                                wIsAuCar = "N",
                                wIsFreezeService = "N",
                                wRecordCount = 1
                            });

                            _rtn.GetCallerInfoDataLst = rtnLst;

                        } else {
                            List<SC_GetCallerInfoResult> _resultLst = _dc.SC_GetCallerInfo(model.wDialCode, model.wTel).ToList();

                            if (_resultLst != null && _resultLst.Count() > 0) {

                                SC_GetCallerInfoResult _result = _resultLst.FirstOrDefault();

                                rtnLst.Add(new CallerInfoDataLst {

                                    wType = _result.wType,
                                    wTel = _result.wTel,
                                    wAgentCode = _result.wAgentCode,
                                    wCName = _result.wCName,
                                    wAgent_identity = Share.Global.OptionLst.AgentIdentifyLst.OptionsV2.Where(p => p.Key.Equals(_result.wAgent_identity)).Select(x => x.Title).FirstOrDefault().ToString(),
                                    wAgentIdentityRemark = _result.wAgentIdentityRemark,
                                    wStaffCName = "",
                                    wStaffExtNo = "",
                                    wStaffTitle = "",
                                    wStaffDept = "",
                                    wLang = _result.wLang,
                                    wSex = _result.wSex.ToString(),
                                    wAccountType = _result.wAccountType,
                                    wAccountTypeName = _result.wAccountTypeName,
                                    wIsHighlyValued = _result.wIsHighlyValued,
                                    wIsAuCar = _result.wIsAuCar,
                                    wIsFreezeService = _result.wIsFreezeService,
                                    wRecordCount = 1
                                });

                                //result
                                _rtn.GetCallerInfoDataLst = rtnLst;
                            }

                        }

                        if (_rtn.GetCallerInfoDataLst != null) {
                            _rtn.wCode = "0";
                            _rtn.wMsg = "Success";
                        } else {
                            _rtn.wCode = "51002";
                            _rtn.wMsg += "No record found";
                        }
                    }
                }
            } catch (Exception ex) {
                _rtn.wCode = "70001";
                _rtn.wMsg += ex.Message;
            }
            return Json(_rtn);
        }

        public List<GetCallerInfo_StaffResultModel> GetCallerStaffInfo(GetCallerInfo_StaffModel _request, ref int? pErrCode, ref string pErrMsg) {
            List<GetCallerInfo_StaffResultModel> _resObj = new List<GetCallerInfo_StaffResultModel>();

            string _res = string.Empty;
            string _syncURL = string.Empty;
            pErrCode = 0;
            pErrMsg = "";


            Dictionary<string, string> _dict = JsonConvert.DeserializeObject<Dictionary<string, string>>(JsonConvert.SerializeObject(_request));

            try {
                using (CoreDataContext _dc = new CoreDataContext(__cs)) {
                    _syncURL = _dc.GetSysTable_ByItemCode("STAFF_URL_GET_CALLER_INFO").Select(s => s.wValue).FirstOrDefault();

                    _res = Utils.GetResponse(_syncURL, Utils.CreateFormattedPostRequest(_dict));


                    if (!_res.StartsWith("[Err]")) {

                        _resObj = JsonConvert.DeserializeObject<List<GetCallerInfo_StaffResultModel>>(_res);
                        if (_resObj != null) {
                            pErrCode = 0;
                            pErrMsg = "success";
                        } else {
                            pErrCode = 999;
                            pErrMsg = _res;
                        }
                    } else {
                        pErrCode = 999;

                    }

                    return _resObj;
                }
            } catch (System.Exception _ex) {

                throw new Exception("Cannot connect to get staff info " + _syncURL);
            }
        }


        [ActionName("cisco_get_translate_pwd")]
        [HttpPost]
        public JsonResult<GetTranslatePwdResultModel> GetTranslatePwd([FromBody] GetTranslatePwdModel model) {
            GetTranslatePwdResultModel _rtn = new GetTranslatePwdResultModel();
            _rtn.code = "0";
            _rtn.msg = "";

            try {
                if (model != null) {
                    using (CoreDataContext _dc = new CoreDataContext(__cs)) {
                        if (_dc.GetSysTable_ByItemCode("IS_ENABLE_CISCO_TRANSLATE_PWD").Select(s => s.wValue).FirstOrDefault() == "Y" && model != null) {
                            if (!string.IsNullOrEmpty(model.wAgentEncryptPwd)) {
                                Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
                                _symCrpt.Salt = DbLang.wSalt;

                                _rtn.agent_decrypt_pwd = _symCrpt.Decrypt(model.wAgentEncryptPwd);
                            }


                            if (!string.IsNullOrEmpty(model.wCiscoEncryptPwd)) {
                                using (RSACryptoServiceProvider _rsa = new RSACryptoServiceProvider()) {
                                    try {
                                        string _pk = "<RSAKeyValue><Modulus>vGGfdELNZ2zGYzyOlkEGw5FDie02Zxw9h1RRKudgZqSK67Ksfol29EmPM2CYqZgyYajpzVn7Tn1tD8CpZ8fkiHzWdfUqFw5Je01eVZSMpWmiXcHlxx54FnKxI1AEyFrnde9owFY2FOy3vuE/EFB7BbE+zzBVtG1w5mm1CmKq+eM=</Modulus><Exponent>AQAB</Exponent><P>3XuvxANCuUJg0dMHoKekqiXqCrAK1AfSwn+NPYxUs8lTWUAbZ1SzLvWcCcOa/r53qJluSBHOmkIL9hCpOLuxMw==</P><Q>2b1NnVwClgiHXVNt0haTzNVDzsyALFOoBCSDfkDUHPCUq2mIDkoiLR+eWuj6lDzpQfWzsp1/aFlNMhkR9K30kQ==</Q><DP>a/4KFsYMO66c7NI7zt7PEFOKSYnKzdW+sy1kXdVV24/XvxXeBsUq1UPWwIAKzBls2N1vA18DYP3BPUqkaFBENw==</DP><DQ>edGZbOKfZ8VZxnL4zENpaX4fs8FiLGqZY8fx8V7fzVkkNEqUnjoHqOs5s28JUopJjmeio9nOAFmGAPNZwmTYoQ==</DQ><InverseQ>xjwFRIHx500KJpSyM9AlxErOlnJgW3T61y9FY/9b741b3jhPmqrMb0Gxp9q3Jd8bbogcO1pwKbMJjy0cUsbSWA==</InverseQ><D>GE5gTJfx+M5IKrW9kBWD0egEVt+MjXFPXw66ClcgUR4Z7p93Mjx6ZLq5B2AHUpqYpZEt2Zkqm84DLG0nboSUL+9/ifdHzBhgsIrNmtXB1LzaZYwPR/p6pntklGkbZDJn/k+zqP4xhbobvgx0ufGJbrFUKX0qozxVoYw7dVThwQE=</D></RSAKeyValue>";
                                        _rsa.FromXmlString(_pk);
                                        byte[] _decryptedArray = _rsa.Decrypt(Convert.FromBase64String(model.wCiscoEncryptPwd), false);
                                        _rtn.cisco_decrypt_pwd = Encoding.Unicode.GetString(_decryptedArray);
                                    } catch (Exception ex) {
                                        _rtn.code = "50002";
                                        _rtn.msg = "Data Error: cisco decrtpt failed";

                                        return Json(_rtn);
                                    }
                                }
                            }
                        }


                    }
                } else {
                    _rtn.code = "5001";
                    _rtn.msg = "Missing All parameters";
                }
            } catch (Exception _ex) {
                _rtn.code = "70001";
                _rtn.msg = _ex.Message;
            }

            return Json(_rtn);
        }

        [ActionName("get_agent_by_tel")]
        [HttpPost]
        public JsonResult<GetAgentByTelNoRp> GetAgentByTel([FromBody] GetAgentByTelNoRt requestModel) {
            GetAgentByTelNoRp _rtn = new GetAgentByTelNoRp();
            bool _isValid = true;

            try {
                using (CoreDataContext _dc = new CoreDataContext(__csAPI)) {
                    string _ciscoKey = _dc.GetSysTable_ByItemCode("CISCO_LICENSE_KEY").Select(s => s.wValue).FirstOrDefault() ?? "";

                    if (requestModel != null) {
                        if (string.IsNullOrEmpty(requestModel.DialCode)) {
                            _rtn.Code = "50001";
                            _rtn.Msg += "Missing parameter: country_code";
                            _isValid = false;
                        }

                        if (string.IsNullOrEmpty(requestModel.Tel)) {
                            _rtn.Code = "50001";
                            _rtn.Msg += "Missing parameter: tel_no";
                            _isValid = false;
                        }

                        if (string.IsNullOrEmpty(requestModel.LicenseKey)) {
                            _rtn.Code = "50001";
                            _rtn.Msg += "Missing parameter: license_key";
                            _isValid = false;
                        } else if (requestModel.LicenseKey != _ciscoKey) {
                            _rtn.Code = "50001";
                            _rtn.Msg += "license_key not match";
                            _isValid = false;
                        }
                    } else if (requestModel == null) {
                        _rtn.Code = "50001";
                        _rtn.Msg += "Missing All parameters";
                        _isValid = false;
                    }

                    if (_isValid) {
                        _dc.CommandTimeout = 15;
                        _rtn.DataList = _dc.GetAgentByTelNo(requestModel.Tel, requestModel.DialCode).Select(s => s.CastWithPropertyNames<GetAgentByTelNoModel>()).ToList();

                        _rtn.Code = "0";
                        _rtn.Msg = "";
                    }
                }
            } catch (Exception ex) {
                _rtn.Code = "70001";
                _rtn.Msg += ex.Message;
            }

            return Json(_rtn);
        }

        [ActionName("get_agent_otp")]
        [HttpPost]
        public JsonResult<GetAgentOtpRp> GetAgentOtp([FromBody] GetAgentOtpRt requestModel) {
            GetAgentOtpRp _rtn = new GetAgentOtpRp();
            bool _isValid = true;

            try {
                using (CoreDataContext _dc = new CoreDataContext(__csAPI)) {
                    string _ciscoKey = _dc.GetSysTable_ByItemCode("CISCO_LICENSE_KEY").Select(s => s.wValue).FirstOrDefault() ?? "";

                    if (requestModel != null) {
                        if (string.IsNullOrEmpty(requestModel.DialCode)) {
                            _rtn.Code = "50001";
                            _rtn.Msg += "Missing parameter: country_code";
                            _isValid = false;
                        }

                        if (string.IsNullOrEmpty(requestModel.Tel)) {
                            _rtn.Code = "50001";
                            _rtn.Msg += "Missing parameter: tel_no";
                            _isValid = false;
                        }

                        if (string.IsNullOrEmpty(requestModel.LicenseKey)) {
                            _rtn.Code = "50001";
                            _rtn.Msg += "Missing parameter: license_key";
                            _isValid = false;
                        } else if (requestModel.LicenseKey != _ciscoKey) {
                            _rtn.Code = "50001";
                            _rtn.Msg += "license_key not match";
                            _isValid = false;
                        }
                    } else if (requestModel == null) {
                        _rtn.Code = "50001";
                        _rtn.Msg += "Missing All parameters";
                        _isValid = false;
                    }
                }

                if (_isValid) {
                    using (Core_SunERPDataContext _dc = new Core_SunERPDataContext(__csAPI_SunERP)) {
                        _dc.CommandTimeout = 15;

                        DateTime _now = DateTime.UtcNow;
                        int? _errCode = 0;
                        string _errMsg = string.Empty;

                        _dc.CommandTimeout = 45;

                        Models.BaseJsonModel _baseJsonModel = new Models.BaseJsonModel() {
                            TestMode = 0,
                            NonceToken = "",
                            LastUpdDT = DateTime.UtcNow
                        };

                        string _guid = Guid.NewGuid().ToString();
                        _rtn.ReferGuid = _guid;

                        SetRequestIdModel _setRequestIdModel = new SetRequestIdModel() {
                            LicenseKey = "90693E75-1D37-4411-832A-9BE00D20D178", // license key for called started from PBX Api
                            RecType = "PBX_API",
                            ProcessType = "APPS_FORGOT_PASSWORD",
                            AppsId = "",
                            DialCode = requestModel.DialCode,
                            Tel = requestModel.Tel,
                            AgentCodeIn = requestModel.AgentCodeIn,
                            AgentCodeIn_Auth = "",
                            ReferGuid = _guid,
                            PasswordType = "",
                            QueryStr = JsonConvert.SerializeObject(requestModel),
                        };

                        List<Finance_SetRequestIdResult> _lst = _dc.Finance_SetRequestId(JsonConvert.SerializeObject(_baseJsonModel), JsonConvert.SerializeObject(_setRequestIdModel), 0, 'Y', ref _errCode, ref _errMsg).ToList();

                        if (_lst != null && _lst.Any() && _errCode == 0) {
                            long _requestId = _lst.Select(s => s.RequestId ?? 0).FirstOrDefault();
                            _rtn.FinanceAppsApiAuthTranRID = _requestId;

                            if (_requestId > 0) {
                                var _otp = _dc.CISCO_GetOTP(_requestId).Select(s => s.OneTimePassword)?.FirstOrDefault() ?? "";
                                _rtn.OTP = _otp;
                            }
                        }

                        _rtn.Code = "0";
                        _rtn.Msg = "";
                        //}
                    }
                }
            } catch (Exception ex) {
                _rtn.Code = "70001";
                _rtn.Msg += ex.Message;
            }

            return Json(_rtn);
        }
    }
}