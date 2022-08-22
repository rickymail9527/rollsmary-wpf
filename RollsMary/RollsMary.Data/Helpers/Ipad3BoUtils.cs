using Newtonsoft.Json;
using RollsMary.Data.DataContext.BaseContext;
using RollsMary.Share;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Data.Helpers {

    public class Ipad3BoUtils {

        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;

        public void Ipad3Bo_PostAgentPasswordAction(Ipad3Bo_PostAgentPasswordActionModel _request, ref int? pErrCode, ref string pErrMsg) {
            string _res = string.Empty;
            string _syncURL = string.Empty;
            pErrCode = 0;
            pErrMsg = "";

            int? __ApierrorCode = 0;
            string __ApierrMsg = "";


            _request.wLanguage = ConvertLang(_request.wLanguage);
            Dictionary<string, string> _dict = JsonConvert.DeserializeObject<Dictionary<string, string>>(JsonConvert.SerializeObject(_request));

            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _syncURL = _dc.GetSysTable_ByItemCode_Base("IPAD3BO_URL").Select(s => s.wValue).FirstOrDefault();
                    _syncURL += "/PostAgentPasswordAction";

                    _res = Utils.PostDataToRESTSimple(_syncURL, Utils.CreateFormattedPostRequest(_dict));

                    if (!_res.StartsWith("[Err]")) {
                        IPAD3BO_ApiResponseObj _resObj = JsonConvert.DeserializeObject<IPAD3BO_ApiResponseObj>(_res);
                        if (_resObj != null) {
                            pErrCode = _resObj.code == 1 ? 0 : 999;
                            pErrMsg = _resObj.message;
                        } else {
                            pErrCode = 999;
                            pErrMsg = _res;
                        }
                    } else {
                        pErrCode = 999;
                        pErrMsg = ConvertErrMsg(_res, _syncURL);
                    }

                    _dc.WriteApiLog(99, "Ipad3Bo", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, 0, "C", DateTime.UtcNow.AddHours(8), "", ref __ApierrorCode, ref __ApierrMsg);
                }
            } catch (System.Exception _ex) {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.WriteApiLog(99, "Ipad3Bo", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", "Ipad3bo " + _ex.Message, 0, 0, "C", DateTime.UtcNow.AddHours(8), "", ref __ApierrorCode, ref __ApierrMsg);
                }
                throw new Exception("Cannot connect to ipad3Bo " + _syncURL);
            }
        }
        public void Ipad3Bo_PostAgentRollingAction(Ipad3Bo_PostAgentRollingActionModel _request, ref int? pErrCode, ref string pErrMsg) {
            string _res = string.Empty;
            string _syncURL = string.Empty;
            pErrCode = 0;
            pErrMsg = "";

            int? __ApierrorCode = 0;
            string __ApierrMsg = "";

            _request.wLanguage = ConvertLang(_request.wLanguage);
            Dictionary<string, string> _dict = JsonConvert.DeserializeObject<Dictionary<string, string>>(JsonConvert.SerializeObject(_request));

            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _syncURL = _dc.GetSysTable_ByItemCode_Base("IPAD3BO_URL").Select(s => s.wValue).FirstOrDefault();
                    _syncURL += "/PostAgentRollingAction";

                    _res = Utils.PostDataToRESTSimple2(_syncURL, Utils.CreateFormattedPostRequest(_dict));

                    if (!_res.StartsWith("[Err]")) {
                        IPAD3BO_ApiResponseObj _resObj = JsonConvert.DeserializeObject<IPAD3BO_ApiResponseObj>(_res);
                        if (_resObj != null) {
                            pErrCode = _resObj.code == 1 ? 0 : 999;
                            pErrMsg = _resObj.message;
                        } else {
                            pErrCode = 999;
                            pErrMsg = _res;
                        }
                    } else {
                        pErrCode = 999;
                        pErrMsg = ConvertErrMsg(_res, _syncURL);
                    }

                    _dc.WriteApiLog(99, "Ipad3Bo", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, 0, "C", DateTime.UtcNow.AddHours(8), "", ref __ApierrorCode, ref __ApierrMsg);
                }
            } catch (System.Exception _ex) {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.WriteApiLog(99, "Ipad3Bo", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", "Ipad3bo " + _ex.Message, 0, 0, "C", DateTime.UtcNow.AddHours(8), "", ref __ApierrorCode, ref __ApierrMsg);
                }

                throw new Exception("Cannot connect to ipad3Bo " + _syncURL);
            }
        }
        public void Ipad3Bo_PostAgentCardAction(Ipad3Bo_PostAgentCardActionModel _request, ref int? pErrCode, ref string pErrMsg) {
            string _res = string.Empty;
            string _syncURL = string.Empty;
            pErrCode = 0;
            pErrMsg = "";

            int? __ApierrorCode = 0;
            string __ApierrMsg = "";

            _request.wLanguage = ConvertLang(_request.wLanguage);
            Dictionary<string, string> _dict = JsonConvert.DeserializeObject<Dictionary<string, string>>(JsonConvert.SerializeObject(_request));


            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _syncURL = _dc.GetSysTable_ByItemCode_Base("IPAD3BO_URL").Select(s => s.wValue).FirstOrDefault();
                    _syncURL += "/PostAgentCardAction";

                    _res = Utils.PostDataToRESTSimple2(_syncURL, Utils.CreateFormattedPostRequest(_dict));

                    if (!_res.StartsWith("[Err]")) {
                        IPAD3BO_ApiResponseObj _resObj = JsonConvert.DeserializeObject<IPAD3BO_ApiResponseObj>(_res);
                        if (_resObj != null) {
                            pErrCode = _resObj.code == 1 ? 0 : 999;
                            pErrMsg = _resObj.message;
                        } else {
                            pErrCode = 999;
                            pErrMsg = _res;
                        }
                    } else {
                        pErrCode = 999;
                        pErrMsg = ConvertErrMsg(_res, _syncURL);
                    }

                    _dc.WriteApiLog(99, "Ipad3Bo", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, 0, "C", DateTime.UtcNow.AddHours(8), "", ref __ApierrorCode, ref __ApierrMsg);
                }
            } catch (System.Exception _ex) {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.WriteApiLog(99, "Ipad3Bo", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", "Ipad3bo " + _ex.Message, 0, 0, "C", DateTime.UtcNow.AddHours(8), "", ref __ApierrorCode, ref __ApierrMsg);
                }

                throw new Exception("Cannot connect to ipad3Bo " + _syncURL);
            }
        }
        public void Ipad3Bo_PostAgentProfileAction(Ipad3Bo_PostAgentProfileActionModel _request, ref int? pErrCode, ref string pErrMsg) {
            string _res = string.Empty;
            string _syncURL = string.Empty;
            pErrCode = 0;
            pErrMsg = "";

            int? __ApierrorCode = 0;
            string __ApierrMsg = "";

            _request.wLanguage = ConvertLang(_request.wLanguage);
            _request.pGender = ConvertSex(_request.pGender);
            Dictionary<string, string> _dict = JsonConvert.DeserializeObject<Dictionary<string, string>>(JsonConvert.SerializeObject(_request));


            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _syncURL = _dc.GetSysTable_ByItemCode_Base("IPAD3BO_URL").Select(s => s.wValue).FirstOrDefault();
                    _syncURL += "/PostAgentProfileAction";

                    _res = Utils.PostDataToRESTSimple2(_syncURL, Utils.CreateFormattedPostRequest(_dict));

                    if (!_res.StartsWith("[Err]")) {
                        IPAD3BO_ApiResponseObj _resObj = JsonConvert.DeserializeObject<IPAD3BO_ApiResponseObj>(_res);
                        if (_resObj != null) {
                            pErrCode = _resObj.code == 1 ? 0 : 999;
                            pErrMsg = _resObj.message;
                        } else {
                            pErrCode = 999;
                            pErrMsg = _res;
                        }
                    } else {
                        pErrCode = 999;
                        pErrMsg = ConvertErrMsg(_res, _syncURL);
                    }

                    _dc.WriteApiLog(99, "Ipad3Bo", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, 0, "C", DateTime.UtcNow.AddHours(8), "", ref __ApierrorCode, ref __ApierrMsg);
                }
            } catch (System.Exception _ex) {

                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.WriteApiLog(99, "Ipad3Bo", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", "Ipad3bo " + _ex.Message, 0, 0, "C", DateTime.UtcNow.AddHours(8), "", ref __ApierrorCode, ref __ApierrMsg);
                }


                throw new Exception("Cannot connect to ipad3Bo " + _syncURL);
            }
        }

        public void SC_Ipad3Bo_PostAgentPasswordAction(Ipad3Bo_PostAgentPasswordActionModel _request, ref int? pErrCode, ref string pErrMsg) {
            string _res = string.Empty;
            string _syncURL = string.Empty;
            pErrCode = 0;
            pErrMsg = "";

            int? __ApierrorCode = 0;
            string __ApierrMsg = "";


            _request.wLanguage = ConvertLang(_request.wLanguage);
            Dictionary<string, string> _dict = JsonConvert.DeserializeObject<Dictionary<string, string>>(JsonConvert.SerializeObject(_request));

            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _syncURL = _dc.GetSysTable_ByItemCode_Base("IPAD3BO_URL_SC").Select(s => s.wValue).FirstOrDefault();
                    _syncURL += "/PostAgentPasswordAction";

                    _res = Utils.PostDataToRESTSimple(_syncURL, Utils.CreateFormattedPostRequest(_dict));

                    if (!_res.StartsWith("[Err]")) {
                        IPAD3BO_ApiResponseObj _resObj = JsonConvert.DeserializeObject<IPAD3BO_ApiResponseObj>(_res);
                        if (_resObj != null) {
                            pErrCode = _resObj.code == 1 ? 0 : 999;
                            pErrMsg = _resObj.message;
                        } else {
                            pErrCode = 999;
                            pErrMsg = _res;
                        }
                    } else {
                        pErrCode = 999;
                        pErrMsg = ConvertErrMsg(_res, _syncURL);
                    }

                    _dc.WriteApiLog(99, "Ipad3Bo", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, 0, "C", DateTime.UtcNow.AddHours(8), "", ref __ApierrorCode, ref __ApierrMsg);
                }
            } catch (System.Exception _ex) {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.WriteApiLog(99, "Ipad3Bo", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", "Ipad3bo " + _ex.Message, 0, 0, "C", DateTime.UtcNow.AddHours(8), "", ref __ApierrorCode, ref __ApierrMsg);
                }
                throw new Exception("Cannot connect to ipad3Bo " + _syncURL);
            }
        }
        public void SC_Ipad3Bo_PostAgentRollingAction(Ipad3Bo_PostAgentRollingActionModel _request, ref int? pErrCode, ref string pErrMsg) {
            string _res = string.Empty;
            string _syncURL = string.Empty;
            pErrCode = 0;
            pErrMsg = "";

            int? __ApierrorCode = 0;
            string __ApierrMsg = "";

            _request.wLanguage = ConvertLang(_request.wLanguage);
            Dictionary<string, string> _dict = JsonConvert.DeserializeObject<Dictionary<string, string>>(JsonConvert.SerializeObject(_request));

            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _syncURL = _dc.GetSysTable_ByItemCode_Base("IPAD3BO_URL_SC").Select(s => s.wValue).FirstOrDefault();
                    _syncURL += "/PostAgentRollingAction";

                    _res = Utils.PostDataToRESTSimple2(_syncURL, Utils.CreateFormattedPostRequest(_dict));

                    if (!_res.StartsWith("[Err]")) {
                        IPAD3BO_ApiResponseObj _resObj = JsonConvert.DeserializeObject<IPAD3BO_ApiResponseObj>(_res);
                        if (_resObj != null) {
                            pErrCode = _resObj.code == 1 ? 0 : 999;
                            pErrMsg = _resObj.message;
                        } else {
                            pErrCode = 999;
                            pErrMsg = _res;
                        }
                    } else {
                        pErrCode = 999;
                        pErrMsg = ConvertErrMsg(_res, _syncURL);
                    }

                    _dc.WriteApiLog(99, "Ipad3Bo", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, 0, "C", DateTime.UtcNow.AddHours(8), "", ref __ApierrorCode, ref __ApierrMsg);
                }
            } catch (System.Exception _ex) {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.WriteApiLog(99, "Ipad3Bo", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", "Ipad3bo " + _ex.Message, 0, 0, "C", DateTime.UtcNow.AddHours(8), "", ref __ApierrorCode, ref __ApierrMsg);
                }

                throw new Exception("Cannot connect to ipad3Bo " + _syncURL);
            }
        }
        public void SC_Ipad3Bo_PostAgentCardAction(Ipad3Bo_PostAgentCardActionModel _request, ref int? pErrCode, ref string pErrMsg) {
            string _res = string.Empty;
            string _syncURL = string.Empty;
            pErrCode = 0;
            pErrMsg = "";

            int? __ApierrorCode = 0;
            string __ApierrMsg = "";

            _request.wLanguage = ConvertLang(_request.wLanguage);
            Dictionary<string, string> _dict = JsonConvert.DeserializeObject<Dictionary<string, string>>(JsonConvert.SerializeObject(_request));


            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _syncURL = _dc.GetSysTable_ByItemCode_Base("IPAD3BO_URL_SC").Select(s => s.wValue).FirstOrDefault();
                    _syncURL += "/PostAgentCardAction";

                    _res = Utils.PostDataToRESTSimple2(_syncURL, Utils.CreateFormattedPostRequest(_dict));

                    if (!_res.StartsWith("[Err]")) {
                        IPAD3BO_ApiResponseObj _resObj = JsonConvert.DeserializeObject<IPAD3BO_ApiResponseObj>(_res);
                        if (_resObj != null) {
                            pErrCode = _resObj.code == 1 ? 0 : 999;
                            pErrMsg = _resObj.message;
                        } else {
                            pErrCode = 999;
                            pErrMsg = _res;
                        }
                    } else {
                        pErrCode = 999;
                        pErrMsg = ConvertErrMsg(_res, _syncURL);
                    }

                    _dc.WriteApiLog(99, "Ipad3Bo", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, 0, "C", DateTime.UtcNow.AddHours(8), "", ref __ApierrorCode, ref __ApierrMsg);
                }
            } catch (System.Exception _ex) {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.WriteApiLog(99, "Ipad3Bo", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", "Ipad3bo " + _ex.Message, 0, 0, "C", DateTime.UtcNow.AddHours(8), "", ref __ApierrorCode, ref __ApierrMsg);
                }

                throw new Exception("Cannot connect to ipad3Bo " + _syncURL);
            }
        }
        public void SC_Ipad3Bo_PostAgentProfileAction(Ipad3Bo_PostAgentProfileActionModel _request, ref int? pErrCode, ref string pErrMsg) {
            string _res = string.Empty;
            string _syncURL = string.Empty;
            pErrCode = 0;
            pErrMsg = "";

            int? __ApierrorCode = 0;
            string __ApierrMsg = "";

            _request.wLanguage = ConvertLang(_request.wLanguage);
            _request.pGender = ConvertSex(_request.pGender);
            Dictionary<string, string> _dict = JsonConvert.DeserializeObject<Dictionary<string, string>>(JsonConvert.SerializeObject(_request));


            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _syncURL = _dc.GetSysTable_ByItemCode_Base("IPAD3BO_URL_SC").Select(s => s.wValue).FirstOrDefault();
                    _syncURL += "/PostAgentProfileAction";

                    _res = Utils.PostDataToRESTSimple2(_syncURL, Utils.CreateFormattedPostRequest(_dict));

                    if (!_res.StartsWith("[Err]")) {
                        IPAD3BO_ApiResponseObj _resObj = JsonConvert.DeserializeObject<IPAD3BO_ApiResponseObj>(_res);
                        if (_resObj != null) {
                            pErrCode = _resObj.code == 1 ? 0 : 999;
                            pErrMsg = _resObj.message;
                        } else {
                            pErrCode = 999;
                            pErrMsg = _res;
                        }
                    } else {
                        pErrCode = 999;
                        pErrMsg = ConvertErrMsg(_res, _syncURL);
                    }

                    _dc.WriteApiLog(99, "Ipad3Bo", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, 0, "C", DateTime.UtcNow.AddHours(8), "", ref __ApierrorCode, ref __ApierrMsg);
                }
            } catch (System.Exception _ex) {

                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.WriteApiLog(99, "Ipad3Bo", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", "Ipad3bo " + _ex.Message, 0, 0, "C", DateTime.UtcNow.AddHours(8), "", ref __ApierrorCode, ref __ApierrMsg);
                }


                throw new Exception("Cannot connect to ipad3Bo " + _syncURL);
            }
        }

        public void SC_Ipad3Bo_PostAgentPasswordAction_Internal(Ipad3Bo_PostAgentPasswordActionModel _request, ref int? pErrCode, ref string pErrMsg) {
            string _res = string.Empty;
            string _syncURL = string.Empty;
            pErrCode = 0;
            pErrMsg = "";

            int? __ApierrorCode = 0;
            string __ApierrMsg = "";


            _request.wLanguage = ConvertLang(_request.wLanguage);
            Dictionary<string, string> _dict = JsonConvert.DeserializeObject<Dictionary<string, string>>(JsonConvert.SerializeObject(_request));

            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _syncURL = _dc.GetSysTable_ByItemCode_Base("IPAD3BO_URL_SC_INTERNAL").Select(s => s.wValue).FirstOrDefault();
                    _syncURL += "/PostAgentPasswordAction";

                    _res = Utils.PostDataToRESTSimple(_syncURL, Utils.CreateFormattedPostRequest(_dict));

                    if (!_res.StartsWith("[Err]")) {
                        IPAD3BO_ApiResponseObj _resObj = JsonConvert.DeserializeObject<IPAD3BO_ApiResponseObj>(_res);
                        if (_resObj != null) {
                            pErrCode = _resObj.code == 1 ? 0 : 999;
                            pErrMsg = _resObj.message;
                        } else {
                            pErrCode = 999;
                            pErrMsg = _res;
                        }
                    } else {
                        pErrCode = 999;
                        pErrMsg = ConvertErrMsg(_res, _syncURL);
                    }

                    _dc.WriteApiLog(99, "Ipad3Bo", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, 0, "C", DateTime.UtcNow.AddHours(8), "", ref __ApierrorCode, ref __ApierrMsg);
                }
            } catch (System.Exception _ex) {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.WriteApiLog(99, "Ipad3Bo", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", "Ipad3bo " + _ex.Message, 0, 0, "C", DateTime.UtcNow.AddHours(8), "", ref __ApierrorCode, ref __ApierrMsg);
                }
                throw new Exception("Cannot connect to ipad3Bo " + _syncURL);
            }
        }

        public class IPAD3BO_ApiResponseObj {
            public int code { get; set; }
            public string message { get; set; }
        }

        private string ConvertLang(string pLang) {

            string _rtn = pLang;
            //ZH = 繁體
            //CN = 簡體
            //EN = 英文
            //JP = 日文
            //KR = 韓文
            //TH = 泰文
            switch (pLang) {
                case "CN":
                    _rtn = "ZH";
                    break;
                case "EN":
                    _rtn = "EN";
                    break;
                case "MD":
                    _rtn = "CN";
                    break;
                case "VN":
                    _rtn = "EN";
                    break;
                case "TH":
                    _rtn = "TH";
                    break;
                case "JP":
                    _rtn = "JP";
                    break;
                case "KR":
                    _rtn = "KR";
                    break;
                default:
                    _rtn = "ZH";
                    break;
            }

            return _rtn;
        }

        private string ConvertSex(string pSex) {

            string _rtn = pSex;

            switch (pSex) {
                case "M":
                    _rtn = "0";
                    break;
                case "F":
                    _rtn = "1";
                    break;
                default:
                    _rtn = "0";
                    break;
            }

            return _rtn;
        }


        public string ConvertErrMsg(string pErrMsg, string pPath) {
            if (pErrMsg.Contains("The operation has timed") ||
                pErrMsg.Contains("Bad Gateway")) {
                return "Cannot connect to ipad3Bo \r\n\r\n" + pPath + "\r\n\r\n" + pErrMsg;
            } else {
                return pErrMsg;
            }

        }
    }
}
