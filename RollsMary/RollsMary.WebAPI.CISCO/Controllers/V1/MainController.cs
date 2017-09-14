using AcsFabric.Data.Helper;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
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
using System.Text.RegularExpressions;
using System.Threading;
using System.Web.Http;
using System.Web.Http.Results;
using System.Xml.Linq;
using static RollsMary.Share.Global.Variable;

namespace RollsMary.WebAPI.CISCO.Controllers.V1 {

    public class MainController : ApiController {
        public string __cs = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;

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
                        wTelNo = model.tel_no,
                        wType = "CALLER_DISPLAY",
                        wStatus = "",
                        wHasIVR = 'N'
                    });

                    string _pXMLStr = Transform.ToXML(_tqLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    int? _code = -1;
                    string _msg = "";
                    long? _rsltRID = -1;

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

                    if (_tr == null) {
                        _rslt.msg = "Invalid GUID";
                        _rslt.code = "50001";

                        return Json(_rslt);
                    }

                    if (model.status == "0000") {
                        GetAgent_ByKeyResult _a = _dc.GetAgent_ByKey(_tr.wAgentCodeIn).FirstOrDefault();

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
                            } else {
                                model.status = "0006";
                                _rslt.result = "6";
                                _rslt.code = "50001";
                                _rslt.msg = "Invalid PIN";

                                SetPushData(model, _tr, _dc);

                                return Json(_rslt);
                            }
                        } else {
                            model.status = "0006";
                            _rslt.result = "6";
                            _rslt.code = "50001";
                            _rslt.msg = "Invalid Agent";

                            SetPushData(model, _tr, _dc);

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

                                SetPushData(model, _tr, _dc);
                                return Json(_rslt);
                            }
                        }

                        if (string.IsNullOrEmpty(_decryptedPIN)) {
                            model.status = "0004";
                            _rslt.result = "6";
                            _rslt.code = "50001";
                            _rslt.msg = "PIN cannot be null or empty";

                            SetPushData(model, _tr, _dc);
                            return Json(_rslt);
                        }

                        ENUM_PWD_FORMAT_RESULT _formatRslt = Func.Check_PWDFormat(_decryptedPIN);
                        if (_formatRslt != ENUM_PWD_FORMAT_RESULT.PWD_OK) {
                            model.status = _formatRslt == ENUM_PWD_FORMAT_RESULT.PWD_TOO_LONG ? "2005" : _formatRslt == ENUM_PWD_FORMAT_RESULT.PWD_TOO_SHORT ? "2004" : "0004";
                            _rslt.result = "6";
                            _rslt.code = "50001";
                            _rslt.msg = "PIN should be 4 to 6 number";

                            SetPushData(model, _tr, _dc);
                            return Json(_rslt);
                        }

                        GetAgent_ByKeyResult _a = _dc.GetAgent_ByKey(_tr.wAgentCodeIn).FirstOrDefault();

                        if (_a != null) {
                            Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
                            _symCrpt.Salt = DbLang.wSalt;

                            _a.wIVRPwd = _symCrpt.Encrypt(_decryptedPIN);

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

                                SetPushData(model, _tr, _dc);
                                return Json(_rslt);
                            }
                        } else {
                            model.status = "0004";
                            _rslt.result = "6";
                            _rslt.code = "50001";
                            _rslt.msg = "Invalid Agent";

                            SetPushData(model, _tr, _dc);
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

                                SetPushData(model, _tr, _dc);

                                return Json(_rslt);
                            }
                        } else {
                            model.status = "0012";
                            _rslt.result = "6";
                            _rslt.code = "50001";
                            _rslt.msg = "Invalid Agent";

                            SetPushData(model, _tr, _dc);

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

                                SetPushData(model, _tr, _dc);
                                return Json(_rslt);
                            }
                        }

                        if (string.IsNullOrEmpty(_decryptedPIN)) {
                            model.status = "0014";
                            _rslt.result = "6";
                            _rslt.code = "50001";
                            _rslt.msg = "PIN cannot be null or empty";

                            SetPushData(model, _tr, _dc);
                            return Json(_rslt);
                        }

                        ENUM_PWD_FORMAT_RESULT _formatRslt = Func.Check_PWDFormat(_decryptedPIN);
                        if (_formatRslt != ENUM_PWD_FORMAT_RESULT.PWD_OK) {
                            model.status = _formatRslt == ENUM_PWD_FORMAT_RESULT.PWD_TOO_LONG ? "2005" : _formatRslt == ENUM_PWD_FORMAT_RESULT.PWD_TOO_SHORT ? "2004" : "0014";
                            _rslt.result = "6";
                            _rslt.code = "50001";
                            _rslt.msg = "PIN should be 6 to 10 number";

                            SetPushData(model, _tr, _dc);
                            return Json(_rslt);
                        }

                        GetAgent_ByKeyResult _a = _dc.GetAgent_ByKey(_tr.wAgentCodeIn).FirstOrDefault();

                        if (_a != null) {
                            Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
                            _symCrpt.Salt = DbLang.wSalt;

                            _a.wIVRPwd = _symCrpt.Encrypt(_decryptedPIN);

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

                                SetPushData(model, _tr, _dc);
                                return Json(_rslt);
                            }
                        } else {
                            model.status = "0014";
                            _rslt.result = "6";
                            _rslt.code = "50001";
                            _rslt.msg = "Invalid Agent";

                            SetPushData(model, _tr, _dc);
                            return Json(_rslt);
                        }
                    }

                    //Set ePushData
                    SetPushData(model, _tr, _dc);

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

        private void SetPushData(UpdateStatusModel model, GetTelRequestResult pTelRequest, CoreDataContext pDc) {
            XElement _XML = null;
            string _XMLStr = "";

            //Set ePushData
            List<PushDataDBModel> _lst = new List<PushDataDBModel>();
            PushDataDBModel _data = model.GetInsertData();
            _data.wTarget = pTelRequest.wTelExt_In;
            _data.wKey = model.guid;
            _data.wDetails = Newtonsoft.Json.JsonConvert.SerializeObject(model);
            _data.wStatusCode = model.status;
            _data.wValue = "STATUS" + "|" + model.guid + "|" + pTelRequest.wTelExt_In + "|" + model.status + "|" + model.pwd + "|" + (pDc.CISCO_GetLookUpLang("CISCO_STATUS", model.status, "zh-TW").Select(s => s.wTitle).FirstOrDefault() ?? "") + "|" + DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss.fff");

            _lst.Add(_data);

            _XMLStr = Transform.ToXML(_lst).InnerXml;
            _XML = XElement.Parse(_XMLStr);

            int? _code = -1;
            string _msg = "";
            long? _rsltRID = -1;

            pDc.SetPushData(_XML, 'I', 0, "", ref _code, ref _msg, ref _rsltRID);
        }               
    }
}