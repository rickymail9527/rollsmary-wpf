using RollsMary.Queue.DataContext;
using System;
using System.Linq;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessOtherInsertMAgent(object data) {
            var _apiLog = data as GetApiLogQueueResult;
            string __res = string.Empty;
            string __postData = string.Empty;
            try {
                GetCRM_Agent_ByRowID_QueueResult _agent = __info.GetCRM_Agent_ByRowID(_apiLog.wReferRID).FirstOrDefault();
                if (_agent == null) {
                    _apiLog.wStatus = "C";
                    _apiLog.wResponse = "CRM_vwAgent return nothing";
                }
                else {
                    //PBX
                    string _accountTypeNAuthIdentity = string.Empty;
                    if (_agent.wType == "AGENT") {
                        if (_agent.wAccountType != "NORMAL")
                            _accountTypeNAuthIdentity = _agent.wAccountType;
                    }
                    else {
                        switch (_agent.wAuthIdentity) {
                            case "BOSS":
                                _accountTypeNAuthIdentity = "老闆";
                                break;
                            case "STAFF":
                                _accountTypeNAuthIdentity = "伙記";
                                break;
                            case "AUTH":
                                _accountTypeNAuthIdentity = "授權人";
                                break;
                        }
                    }
                    /* pdx已經停用，所以comment
                    SuncityPbx.ArrayOfString _rtn = new SuncityPbx.ArrayOfString();
                    if (_agent.wType == "AGENT") {
                        try {
                            string[] _TelAry = getTrimTelArray(_agent.wTel);
                            _rtn = __wsPbx.addCustomerInfo(_agent.wAgentCode, _agent.wCName, _agent.wAddress, "", "",
                                (_TelAry.Length >= 1 ? _TelAry[0] : ""), (_TelAry.Length >= 2 ? _TelAry[1] : ""),
                                (_TelAry.Length >= 3 ? _TelAry[2] : ""), (_TelAry.Length >= 4 ? _TelAry[3] : ""),
                                (_TelAry.Length >= 5 ? _TelAry[4] : ""), (_TelAry.Length >= 6 ? _TelAry[5] : ""),
                                (_TelAry.Length >= 7 ? _TelAry[6] : ""), (_TelAry.Length >= 8 ? _TelAry[7] : ""),
                                "", _accountTypeNAuthIdentity, _agent.wSex == 'M' ? "男" : "女", _agent.wLang1);
                            if (_rtn != null && _rtn[0] == "NONE") {
                                _apiLog.wStatus = "C";
                            }
                            else {
                                _apiLog.wFailCnt += 1;
                                _apiLog.wResponse = _rtn[0] + ", " + _rtn[1];
                            }
                        }
                        catch (Exception ex) {
                            _apiLog.wFailCnt += 1;
                            _apiLog.wResponse = ex.Message;
                        }
                    }
                    else if (_agent.wType == "AUTH") {
                        _apiLog.wStatus = "C";
                    }
                    */
                    //CRM
                    updateCRMContact(_agent, ref __postData, ref __res);
                    _apiLog.wPostData = __postData;
                    _apiLog.wStatus = getApiSucessOrNot(__res, _apiLog.wApiName);
                    if (_apiLog.wStatus == "O") _apiLog.wFailCnt += 1;
                }

                if (!string.IsNullOrEmpty(__postData))
                    _apiLog.wPostData = __postData;

                _apiLog.wResponse = __res;
                _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
            }
            catch (Exception ex) {
                _apiLog.wFailCnt = _apiLog.wFailCnt + 1;

                _apiLog.wResponse = (string.IsNullOrEmpty(__res) ? "" : __res + Environment.NewLine + Environment.NewLine) +
                    ex.Message + Environment.NewLine + Environment.NewLine +
                    (ex.InnerException == null ? "" : ex.InnerException.ToString()) + Environment.NewLine + Environment.NewLine +
                    ex.StackTrace;

                //WriteEventLog("Enhandled Exception: [" + _apiLog.wApiName + "]" + _apiLog.wResponse);
            }

            __info.UpdateApiLog(_apiLog);
        }
    }
}
