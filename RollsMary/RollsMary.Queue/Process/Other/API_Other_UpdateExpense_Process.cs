using RollsMary.Queue.DataContext;
using System;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessOtherUpdateExpense(object data) {
            var _apiLog = data as GetApiLogQueueResult;
            string __res = string.Empty;
            string __postData = string.Empty;
            try {
                GetExpTran_QueueResult _data = __info.GetExpTran_Queue(_apiLog.wReferRID).FirstOrDefault();
                //pDb.Entry(_data).Reload();
                if (_data == null) {
                    //_apiLog.wStatus = "C";
                    _apiLog.wFailCnt += 1;
                    _apiLog.wResponse = "eExpTran return nothing";
                }
                else {
                    XElement _xml = new XElement("updateExpense",
                                        new XElement("RollexID", _data.RowID.ToString()),
                                        new XElement("RecordKey", _data.wAgentCodeIn),
                                                new XElement("Casino", _data.wCompNo.ToString()),
                                                new XElement("Date", _data.wCurDateTime.HasValue ? _data.wCurDateTime.Value.ToString("yyyy-MM-ddTHH:mm:ss") : DateTime.MinValue.ToString("yyyy-MM-ddTHH:mm:ss")),
                                                new XElement("Amount", _data.wAmount.HasValue ? _data.wAmount.Value.ToString() : "0"),
                                                new XElement("Description", _data.wRemark),
                                                new XElement("ReferenceNo", "")
                                        );
                    __postData = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>" + _xml.ToString();
                    _apiLog.wPostData = __postData;
                    //assume response OK, as the crm service is not ready
                    __res += __wsCrm.UpdateExpense(__postData + Environment.NewLine);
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
