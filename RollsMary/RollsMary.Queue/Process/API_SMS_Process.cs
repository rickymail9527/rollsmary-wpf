using RollsMary.Queue.DataContext;
using RollsMary.Queue.Helper;
using System;
using System.Linq;
using System.Text;
using System.Web;
using System.Xml;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessSMS(object data) {
            var _apiLog = data as GetApiLogQueueResult;
            string __res = string.Empty;
            //foreach (var _apiLog in list) {
            try {
                string _sendPostData = "";
                if (_apiLog.wApiName == ENUM_API_NAME.sms.ToString() && _apiLog.wPostData.IndexOf("&FromSQL=1") > 0) {
                    string strPost = _apiLog.wPostData;
                    string strContent;
                    string strContentEncode;
                    string strTel;
                    string strTelEnCode;
                    strPost = strPost.Substring(strPost.IndexOf("&number="));
                    strTel = strPost.Substring(strPost.IndexOf("&number=") + 8, strPost.IndexOf("&content=") - 8).ToString();
                    strPost = strPost.Substring(strPost.IndexOf("&content="));
                    strContent = strPost.Substring(strPost.IndexOf("&content=") + 9, strPost.IndexOf("&roomId=") - 9).ToString();
                    strContentEncode = HttpUtility.UrlEncode(strContent, Encoding.UTF8);
                    strTelEnCode = HttpUtility.UrlEncode(strTel, Encoding.UTF8);

                    //_apiLog.wPostData = _apiLog.wPostData.Replace("&number=" + strTel, "&number=" + strTelEnCode);
                    //_apiLog.wPostData = _apiLog.wPostData.Replace("&content=" + strContent, "&content=" + strContentEncode);
                    _sendPostData = _apiLog.wPostData.Replace("&number=" + strTel, "&number=" + strTelEnCode);
                    _sendPostData = _sendPostData.Replace("&content=" + strContent, "&content=" + strContentEncode);
                }

                __res = PostDataToRESTSimple(_apiLog.wQueryStr, _sendPostData + (string.IsNullOrEmpty(_sendPostData) ? "" : "&fromRollexSVC=1&" + "actionDatetime=" + _apiLog.wCurDateTime.Value.ToString("yyyy-MM-dd HH:mm:ss")));
                _apiLog.wResponse = __res;
                if (_apiLog.wApiName == ENUM_API_NAME.sms_TelbRequest.ToString() && _apiLog.wResponse.Contains("Success")) {
                    _apiLog.wStatus = "C";
                    _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                    QueueInfo.AddApiLogDone(_apiLog.RowID, __res);
                }

                XmlDocument _xml = new XmlDocument();
                try {
                    _xml.LoadXml(__res);
                } catch {
                    _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                    _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                }

                var _smsDtl = __info.GetSMSDtl(_apiLog.wReferRID).FirstOrDefault();
                ////eSMSDtl _smsDtl = pDb.eSMSDtl.Where(q => q.RowID == _apiLog.wReferRID).FirstOrDefault();
                if (_xml.GetElementsByTagName("ResponseCode").Count == 1) {
                    if (_xml.GetElementsByTagName("ResponseCode").Item(0).InnerText.Equals("1")) {
                        if (_smsDtl != null) {
                            _smsDtl.wStatus = "C1";
                            _smsDtl.wTranID = _xml.GetElementsByTagName("MessageId").Item(0).InnerText;
                            __info.SetSMSDtl(_smsDtl.RowID, _smsDtl.wTranID, _smsDtl.wStatus);
                            //pDb.SaveChanges();
                        }

                        _apiLog.wStatus = "C";
                        _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                        QueueInfo.AddApiLogDone(_apiLog.RowID, __res);
                    } else if (_xml.GetElementsByTagName("ErrorCode").Item(0).InnerText.Equals("0105")) {
                        //電話有問題
                        if (_smsDtl != null) {
                            _smsDtl.wStatus = "T";
                            __info.SetSMSDtl(_smsDtl.RowID, _smsDtl.wTranID, _smsDtl.wStatus);
                            _apiLog.wStatus = "C";
                            //pDb.SaveChanges();
                        }

                        //_apiLog.wStatus = "C";
                        _apiLog.wFailCnt = 50;
                        _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                        //QueueInfo.AddApiLogDone(_apiLog.RowID, __res);
                    } else {
                        //WriteEventLog("sms error: " + _xml.ToString());
                        _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                        _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                    }
                } else {
                    //WriteEventLog("sms error: " + _xml.ToString());
                    _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                    _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                }

                if (_apiLog.wFailCnt >= 50 && _smsDtl != null) {
                    _smsDtl.wStatus = "T";
                }

                ////if (!string.IsNullOrEmpty(__postData))
                ////    _apiLog.wPostData = __postData;

                _apiLog.wResponse = __res;
                _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);


            } catch (Exception ex) {
                _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                //if (!string.IsNullOrEmpty(__postData))
                //    _apiLog.wPostData = __postData;
                _apiLog.wResponse = (string.IsNullOrEmpty(__res) ? "" : __res + Environment.NewLine + Environment.NewLine) +
                    ex.Message + Environment.NewLine + Environment.NewLine +
                    (ex.InnerException == null ? "" : ex.InnerException.ToString()) + Environment.NewLine + Environment.NewLine +
                    ex.StackTrace;
                LogUtil.Log(LogType.Error, ex, _apiLog, "Error To Call SMS");
                //WriteEventLog("Enhandled Exception: [" + _apiLog.wApiName + "]" + _apiLog.wResponse);
            }
            __info.UpdateApiLog(_apiLog);
            //}
        }
    }
}
