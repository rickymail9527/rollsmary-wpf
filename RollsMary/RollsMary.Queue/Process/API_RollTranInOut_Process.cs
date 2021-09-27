using RollsMary.Queue.DataContext;
using RollsMary.Queue.Helper;
using RollsMary.Share.Global.Constants;
using System;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessRollTranInOut(object data) {
            GetApiLogQueueResult _apiLog = data as GetApiLogQueueResult;
            string __res = string.Empty;
            try {
                GetCRM_RollTran_QueueResult _data = __info.GetCRM_RollTran_Queue(_apiLog.wApiName, _apiLog.wReferRID, _apiLog.wQueryStr).FirstOrDefault();
                if (_data == null) {
                    _apiLog.wStatus = ApiLogStatus.C.ToString();
                    _apiLog.wResponse = "eRollTran return nothing";
                } else {
                    string _checkInOutTimeStr = string.Empty;
                    DateTime? _checkInOutTime = (_data.wStatus == 'O' ? _data.wInDateTime : _data.wOutDateTime);
                    if (_checkInOutTime != null) {
                        _checkInOutTimeStr = _checkInOutTime.Value.ToString(ConstantString.STR_DATETIME);
                    }
                    XElement _xml = new XElement("checkInOut",
                                                            new XElement("recordKey", _data.wAgentCodeIn),
                                                            new XElement("shareHolder", _data.wShareHolder ?? string.Empty),
                                                            new XElement("casino", _data.wCompName ?? string.Empty),
                                                            new XElement("checkInAmount", _data.wCapitalAmt ?? 0),
                                                            new XElement("currency", _data.wCurrCode ?? string.Empty),
                                                            new XElement("checkInOut", _apiLog.wQueryStr ?? string.Empty),
                                                            new XElement("checkInOutTime", _checkInOutTimeStr)
                                                        );
                    _apiLog.wPostData = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>" + _xml.ToString();
                    __res += __wsCrm.VIPShareHolderCheckInOut(_apiLog.wPostData) + Environment.NewLine; 
                    _apiLog.wStatus = getApiSucessOrNot(__res, _apiLog.wApiName);
                    if (_apiLog.wStatus == "O") _apiLog.wFailCnt += 1;
                }
            } catch (Exception _ex) {
                _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                _apiLog.wResponse = QueueUtil.GetPostExceptionResponse(__res, _ex);
                WriteTestLog("Enhandled Exception: [" + _apiLog.wApiName + "]" + _apiLog.wResponse);
            }

            __info.UpdateApiLog(_apiLog);

        }
    }
}
