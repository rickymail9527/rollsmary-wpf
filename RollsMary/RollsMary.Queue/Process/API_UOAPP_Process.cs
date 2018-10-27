using Newtonsoft.Json;
using RollsMary.Queue.DataContext;
using RollsMary.Queue.Helper;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessUOApp(object data) {
            var _apiLog = data as GetApiLogQueueResult;
            string __res = string.Empty;
            string _postData = string.Empty;
            //foreach (var _apiLog in list) {
            try {
                if (_apiLog.wApiName == ENUM_API_NAME.UOAppAgent.ToString()) {
                    if (string.IsNullOrEmpty(_apiLog.wPostData)) {
                        var _uoAgent = __info.GetUOAPP_Agent_ByRowID(_apiLog.wReferRID).FirstOrDefault();
                        if (_uoAgent != null) {
                            Dictionary<string, string> _dict = new Dictionary<string, string>() {
                                            {"acsid", _uoAgent.wAgentCodeIn},
                                            {"AgentType", _uoAgent.wType},
                                            {"AgentCode", _uoAgent.wAgentCode},
                                            {"CardNo", _uoAgent.wCardNo},
                                            {"AgentCName", _uoAgent.wCName},
                                            {"AgentEName", _uoAgent.wEName},
                                            {"Sex", _uoAgent.wSex.ToString()},
                                            {"Nationality", _uoAgent.wNationality},
                                            {"AccountTypeName", ""},
                                            {"BirthDate", _uoAgent.wBirthDate == null? "":_uoAgent.wBirthDate.Value.ToString(ConstantString.STR_DATE)},
                                            {"Tel", ""},
                                            {"IdCardNo", _uoAgent.wIDNo},
                                            {"IdCardType", _uoAgent.wIDType},
                                            {"ActionType", "I"},
                                            {"Status", _uoAgent.wStatus == 'A'?"A":"D"},
                                        };

                            _apiLog.wPostData = CreateFormattedPostRequest(_dict);
                        }
                    }
                } else if (_apiLog.wApiName == ENUM_API_NAME.UOAppInsUsr.ToString()) {
                    // Insert/Update User Info
                }
                // if the data is json format, then DeserializeObject to dictionary and chanage to postformat
                if ((_apiLog.wPostData.Trim().StartsWith("{") && _apiLog.wPostData.Trim().EndsWith("}")) || (_apiLog.wPostData.Trim().StartsWith("[") && _apiLog.wPostData.Trim().EndsWith("]"))) {
                    Dictionary<string, string> _tmpDict = JsonConvert.DeserializeObject<Dictionary<string, string>>(_apiLog.wPostData);
                    _postData = CreateFormattedPostRequest(_tmpDict);
                    //_apiLog.wPostData = CreateFormattedPostRequest(_tmpDict);
                } else {
                    _postData = _apiLog.wPostData;
                }

                __res = PostDataToRESTSimple(_apiLog.wQueryStr, _postData + (string.IsNullOrEmpty(_postData) ? "" : "&fromRollexSVC=1&" + "actionDatetime=" + _apiLog.wCurDateTime.Value.ToString("yyyy-MM-dd HH:mm:ss")));
                _apiLog.wResponse = __res;

                XmlDocument _xml = new XmlDocument();
                try {
                    _xml.LoadXml(__res);
                } catch {
                    _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                    _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                }

                if (_xml != new XmlDocument()) {
                    if (_apiLog.wApiName.StartsWith("v") || _apiLog.wApiName.StartsWith("UO")) {
                        if (_xml.GetElementsByTagName("ResponseCode").Count == 1) {
                            if (_xml.GetElementsByTagName("ResponseCode").Item(0).InnerText.Equals("0")) {
                                _apiLog.wStatus = "C";
                            }
                        }

                        if (_apiLog.wStatus != "C") {
                            _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                            _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                        }
                    } else {
                        if (_xml.GetElementsByTagName("ResponseCode").Count == 1) {
                            if (_xml.GetElementsByTagName("ResponseCode").Item(0).InnerText.Equals("1")) {
                                _apiLog.wStatus = "C";
                            }
                            // The member already exists.
                            else if (_xml.GetElementsByTagName("ResponseCode").Item(0).InnerText.Equals("1704")) {
                                _apiLog.wStatus = "C";
                            }
                        }


                        if (_apiLog.wStatus != "C") {
                            _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                            _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                        }
                    }
                }

                _apiLog.wResponse = __res;
                _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
            } catch (Exception ex) {
                _apiLog.wFailCnt = _apiLog.wFailCnt + 1;

                _apiLog.wResponse = (string.IsNullOrEmpty(__res) ? "" : __res + Environment.NewLine + Environment.NewLine) +
                    ex.Message + Environment.NewLine + Environment.NewLine +
                    (ex.InnerException == null ? "" : ex.InnerException.ToString()) + Environment.NewLine + Environment.NewLine +
                    ex.StackTrace;

                //WriteEventLog("Enhandled Exception: [" + _apiLog.wApiName + "]" + _apiLog.wResponse);
            }

            __info.UpdateApiLog(_apiLog);
            //}

        }
    }
}
