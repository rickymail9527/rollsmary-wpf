using Newtonsoft.Json;
using RollsMary.Queue.DataContext;
using RollsMary.Queue.Helper;
using RollsMary.Queue.Model;
using System;
using System.Collections.Specialized;
using System.IO;
using System.Linq;
using System.Net;
using System.Text;
using System.Web;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessSunPeopleSMS(object data) {
            var _apiLog = data as GetApiLogQueueResult;
            string __res = string.Empty;
            //foreach (var _apiLog in list) {
            try {
                var _rtn = PostDataToSunPeopleSMS(_apiLog);
                __res = _rtn.wResponse;

                //update eSMSDtl status
                GetSMSDtl_QueueResult _smsDtl = __info.GetSMSDtl(_apiLog.wReferRID).FirstOrDefault();
                _smsDtl.wStatus = _rtn.wStatus == "C" ? "A1" : "F";
                __info.SetSMSDtl(_smsDtl.RowID, _smsDtl.wTranID, _smsDtl.wStatus);

                _apiLog.wStatus = _rtn.wStatus;

                _apiLog.wResponse = __res;
                _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                if (_rtn.wStatus == "C") {
                    QueueInfo.AddApiLogDone(_apiLog.RowID, __res);
                }
            } catch (Exception ex) {
                _apiLog.wFailCnt = _apiLog.wFailCnt + 1;

                _apiLog.wResponse = "Catch " + (string.IsNullOrEmpty(__res) ? "" : __res + Environment.NewLine + Environment.NewLine) +
                    ex.Message + Environment.NewLine + Environment.NewLine +
                    (ex.InnerException == null ? "" : ex.InnerException.ToString()) + Environment.NewLine + Environment.NewLine +
                    ex.StackTrace;
                LogUtil.Log(LogType.Error, ex, _apiLog, "Error To Call SunPeopleSMS");

                //WriteEventLog("Enhandled Exception: [" + _apiLog.wApiName + "]" + _apiLog.wResponse);
            }

            __info.UpdateApiLog(_apiLog);
            //}
        }

        public void ProcessSunPeopleSMSWithOutSMSDtl(object data) {
            var _apiLog = data as GetApiLogQueueResult;
            string __res = string.Empty;
            //foreach (var _apiLog in list) {
            try {
                var _rtn = PostDataToSunPeopleSMS(_apiLog);
                __res = _rtn.wResponse;

                _apiLog.wStatus = _rtn.wStatus;

                _apiLog.wResponse = __res;
                _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
                if (_rtn.wStatus == "C") {
                    QueueInfo.AddApiLogDone(_apiLog.RowID, __res);
                }
            } catch (Exception ex) {
                _apiLog.wFailCnt = _apiLog.wFailCnt + 1;

                _apiLog.wResponse = "Catch " + (string.IsNullOrEmpty(__res) ? "" : __res + Environment.NewLine + Environment.NewLine) +
                    ex.Message + Environment.NewLine + Environment.NewLine +
                    (ex.InnerException == null ? "" : ex.InnerException.ToString()) + Environment.NewLine + Environment.NewLine +
                    ex.StackTrace;
                LogUtil.Log(LogType.Error, ex, _apiLog, "Error To Call ProcessSunPeopleSMSWithOutSMSDtl");

                //WriteEventLog("Enhandled Exception: [" + _apiLog.wApiName + "]" + _apiLog.wResponse);
            }

            __info.UpdateApiLog(_apiLog);
            //}
        }

        private GetApiLogQueueResult PostDataToSunPeopleSMS(GetApiLogQueueResult pApiLog) {
            // this is what we are sending
            string _postData = pApiLog.wPostData;
            string _responseStr = string.Empty;
            NameValueCollection _postDataCollection = HttpUtility.ParseQueryString(_postData, Encoding.UTF8);
            if (_postDataCollection["text"] != null && _postDataCollection["FromSQL"] != null) {
                _postDataCollection["text"] = HttpUtility.UrlEncode(_postDataCollection["Text"]);
            }
            // create a request
            HttpWebRequest request = (HttpWebRequest)
            WebRequest.Create(pApiLog.wQueryStr);
            request.KeepAlive = false;
            //request.ProtocolVersion = HttpVersion.Version10;
            request.Method = "POST";
            //20160130_1500 UrlEncode
            string urlEncodePostData = "";
            //urlEncodePostData = HttpUtility.UrlEncode(_postData, Encoding.UTF8);
            string _message = _postData.Substring(
                _postData.IndexOf("text=") + 5, _postData.IndexOf("&group_id=") - 5
                );
            _message = HttpUtility.UrlEncode(_message, Encoding.UTF8);
            string _otherInfo = _postData.Substring(_postData.IndexOf("&group_id="));
            //_otherInfo = _otherInfo.Replace("+", "%2b");
            urlEncodePostData = "text=" + _message + _otherInfo;

            // turn our request string into a byte stream
            byte[] postBytes = Encoding.UTF8.GetBytes(urlEncodePostData);

            // this is important - make sure you specify type this way
            request.ContentType = "application/x-www-form-urlencoded";
            request.ContentLength = postBytes.Length;
            Stream requestStream = request.GetRequestStream();

            // now send it
            requestStream.Write(postBytes, 0, postBytes.Length);
            requestStream.Close();

            ////////////////////////
            // Get the response.
            WebResponse response = request.GetResponse();
            _responseStr = new StreamReader(response.GetResponseStream()).ReadToEnd().ToString();
            ApiSunPeopleResult _resResult = JsonConvert.DeserializeObject<ApiSunPeopleResult>(_responseStr);
            response.Close();

            if (_resResult != null) {
                if (_resResult.code.Trim() == "0") {
                    pApiLog.wStatus = "C";
                    pApiLog.wResponse = "Push Success.";
                    QueueInfo.AddApiLogDone(pApiLog.RowID, _responseStr);
                    //} else if (_resResult.Code.Trim() == "11") {
                    //    pApiLog.wStatus = "C";
                    //    pApiLog.wResponse = "Invalid Phone List." + Environment.NewLine + _responseStr;
                    //    QueueInfo.AddApiLogDone(pApiLog.RowID, _responseStr);
                } else {
                    pApiLog.wFailCnt++;
                    pApiLog.wResponse = _responseStr;
                }
            } else {
                pApiLog.wFailCnt++;
                pApiLog.wResponse = "Push Failed /wo return.";
            }


            return pApiLog;
        }
    }
}
