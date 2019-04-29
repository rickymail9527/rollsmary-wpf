using Newtonsoft.Json;
using RollsMary.Queue.DataContext;
using RollsMary.Queue.Helper;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization.Json;
using System.Text;
using System.Xml;
using System.Xml.Linq;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessSUNApp(object data) {
            var _apiLog = data as GetApiLogQueueResult;
            string __res = string.Empty;
            string _postData = string.Empty;
            //foreach (var _apiLog in list) {
            try {
                if (_apiLog.wApiName == ENUM_API_NAME.SUNAppAgent.ToString()) {
                    if (string.IsNullOrEmpty(_apiLog.wPostData)) {
                        var _uoAgent = __info.GetSUNAPP_Agent_ByRowID(_apiLog.wReferRID).FirstOrDefault();
                        if (_uoAgent != null) {
                            string _tel_code = string.Empty;
                            string _tel = string.Empty;
                            //AGENT 會有電話, 授權人要pass null
                            if (_uoAgent.wType == "AGENT") {
                                //取得tel
                                //格式telCode : 86,853
                                //tel: 87654321,87654322
                                __info.GetUsrSMSTel_ForMAgent(_uoAgent.wAgentCodeIn, ref _tel_code, ref _tel);
                            }

                            Dictionary<string, string> _dict = new Dictionary<string, string>() {
                                            {"action", "create"},
                                            {"acsid", _uoAgent.wAgentCodeIn},
                                            {"agent_type", _uoAgent.wType},
                                            {"agent_code_in", _uoAgent.wAgentCodeIn},
                                            {"old_agent_code", _uoAgent.wAgentCode_Old},
                                            {"agent_code", _uoAgent.wAgentCode},
                                            {"agent_cn_name", _uoAgent.wCName},
                                            {"agent_en_name", _uoAgent.wEName},
                                            {"sex", _uoAgent.wSex.ToString()},
                                            {"account_type_name", AgentAccountTypeLst.Options_All.Where(w => w.Key == _uoAgent.wAccountType).Select(s => s.Title).FirstOrDefault() ?? ""},
                                            {"nationality", _uoAgent.wNationality},
                                            {"birth_date", _uoAgent.wBirthDate == null? "":_uoAgent.wBirthDate.Value.ToString(ConstantString.STR_DATE)},
                                            {"id_card_no", _uoAgent.wIDNo},
                                            {"id_card_type", _uoAgent.wIDType},
                                            {"action_type", "I"},
                                            //{"tel_code", string.Empty},
                                            //{"tel", _uoAgent.wTel},
                                            {"tel_code", _tel_code},
                                            {"tel", _tel}
                                        };

                            _apiLog.wPostData = CreateFormattedPostRequest(_dict);
                        }
                    }
                }

                // if the data is json format, then DeserializeObject to dictionary and chanage to postformat
                if ((_apiLog.wPostData.Trim().StartsWith("{") && _apiLog.wPostData.Trim().EndsWith("}")) || (_apiLog.wPostData.Trim().StartsWith("[") && _apiLog.wPostData.Trim().EndsWith("]"))) {
                    Dictionary<string, string> _tmpDict = JsonConvert.DeserializeObject<Dictionary<string, string>>(_apiLog.wPostData);
                    _postData = CreateFormattedPostRequest(_tmpDict);
                    //_apiLog.wPostData = CreateFormattedPostRequest(_tmpDict);
                } else {
                    _postData = _apiLog.wPostData;
                }

                __res = PostDataToRESTSimple(_apiLog.wQueryStr, _postData + (string.IsNullOrEmpty(_postData) ? "" : "&fromRollexSVC=1&" + "actionDatetime=" + _apiLog.wCurDateTime.Value.ToString("yyyy-MM-dd HH:mm:ss")), false, "", null, QueueType.SUNApp);
                _apiLog.wResponse = __res;

                XmlDocument _xml = new XmlDocument();
                try {
                    //_xml.LoadXml(__res);
                    _xml = JsonToXML(__res);

                } catch {
                    _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                    _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                }

                if (_xml != new XmlDocument()) {
                    if (_apiLog.wApiName.StartsWith("v") || _apiLog.wApiName.StartsWith("SUN")) {
                        //這裡用status_code的原因看文檔： http://apidoc.qiji.tech
                        if (_xml.GetElementsByTagName("status_code").Count == 1) {
                            if (_xml.GetElementsByTagName("status_code").Item(0).InnerText.Equals("200")) {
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

        public XmlDocument JsonToXML(string json) {
            XmlDocument doc = new XmlDocument();

            using (var reader = JsonReaderWriterFactory.CreateJsonReader(Encoding.UTF8.GetBytes(json), XmlDictionaryReaderQuotas.Max)) {
                XElement xml = XElement.Load(reader);
                doc.LoadXml(xml.ToString());
            }

            return doc;
        }
    }
}
