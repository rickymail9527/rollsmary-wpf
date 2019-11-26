using AcsFabric.Data.Helper;
using Newtonsoft.Json;
using RollsMary.Share;
using RollsMary.WebAPI.YEALINK.DataContext;
using RollsMary.WebAPI.YEALINK.Models;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Text;
using System.Web.Http;
using System.Web.Http.Results;
using System.Xml.Linq;

namespace RollsMary.WebAPI.YEALINK.Controllers.V1 {

    public class MainController : ApiController {
        public string __cs = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        public string __csAPI = ConfigurationManager.ConnectionStrings["RollsMaryAPIConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryAPIConnectionString"].ConnectionString;

        [HttpPost]
        public string GetVersion() {

            return "v1";

        }

        [ActionName("get_caller_info")]
        [HttpPost]
        public JsonResult<GetCallerInfoResultModel> GetCallerInfo([FromBody] GetCallerInfoModel model) {
            GetCallerInfoResultModel _rtn = new GetCallerInfoResultModel();
            bool _isValid = true;
            try {
                using (CoreDataContext _dc = new CoreDataContext(__csAPI)) {
                    string _yealinkKey = _dc.GetSysTable_ByItemCode("YEALINK_LICENSE_KEY").Select(s => s.wValue).FirstOrDefault() ?? "";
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
                        } else if (model.wLicenseKey != _yealinkKey) {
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
                                wStaffExtNo = "",
                                wStaffTitle = _resultStaff.Title,
                                wStaffDept = _resultStaff.Department,
                                wLang = _resultStaff.Language,
                                wSex = _resultStaff.Gender,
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
                                    wAgent_identity = Share.Global.OptionLst.AgentIdentifyLst.Options.Where(p => p.Key.Equals(_result.wAgent_identity)).Select(x => x.Title).FirstOrDefault() ?? "",
                                    wAgentIdentityRemark = _result.wAgentIdentityRemark,
                                    wStaffCName = "",
                                    wStaffExtNo = "",
                                    wStaffTitle = "",
                                    wStaffDept = "",
                                    wLang = _result.wLang,
                                    wSex = _result.wSex.ToString(),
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
            return Json(_rtn, GlobalConfiguration.Configuration.Formatters.JsonFormatter.SerializerSettings, Encoding.UTF8);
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

        [ActionName("set_app_sip")]
        [HttpPost]
        public Share.Helper.APIMsg SetAppSIP([FromBody] SetAppSIPModel pRt) {
            Share.Helper.APIMsg _rtn = new Share.Helper.APIMsg();
            bool _isValid = true;
            string _msg = "";
            int? _errCode = 0;
            try {

                if (pRt != null) {
                    if (pRt.wData == null ||
                        string.IsNullOrEmpty(pRt.wData.wAgentCodeIn) ||
                        string.IsNullOrEmpty(pRt.wData.wDialCode) ||
                        string.IsNullOrEmpty(pRt.wData.wTel) ||
                        string.IsNullOrEmpty(pRt.wData.wAppCode)) {
                        _rtn.code = "50001";
                        _rtn.msg += "Invalid Parameter(s)";
                        _isValid = false;
                    }
                }

                if (_isValid) {
                    List<AppSIPModel> _wLst = new List<AppSIPModel>();
                    _wLst.Add(pRt.wData);

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<AppSIPModel>(_wLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    using (CoreDataContext _dc = new CoreDataContext(__cs)) {
                        _dc.YEALINK_SetProcessAppSIP(pXML, 0, "", ref _errCode, ref _msg);
                    }
                    if (IsOutputMessageOK(_msg, _errCode)) {
                        _rtn.code = "0";
                        _rtn.msg = "";
                    } else {
                        _rtn.code = (_errCode ?? 70001).ToString();//不確定的error默認70001
                        _rtn.msg = _msg;
                    }

                }

            } catch (Exception _ex) {
                _rtn.code = "70001";
                _rtn.msg = _ex.Message;
            }
            return _rtn;
        }

        /// <summary>
        /// 返回值pErrCode 正確，並且pMsg IS NULL Or = "OK",return true  else return false
        /// </summary>
        public static bool IsOutputMessageOK(string pMsg, int? pErrCode = 0) {
            if (pErrCode == null || pErrCode == 0) {
                if (string.IsNullOrEmpty(pMsg)) {
                    return true;
                } else if (pMsg.ToUpper() == "OK") {
                    return true;
                }
            }

            return false;
        }
    }
}