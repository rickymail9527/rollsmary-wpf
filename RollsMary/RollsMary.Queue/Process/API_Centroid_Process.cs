using Newtonsoft.Json;
using RollsMary.Queue.DataContext;
using RollsMary.Queue.Helper;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net;
using System.Security.Cryptography;
using System.Text;

namespace RollsMary.Queue {

    public partial class ApiProcess {

        public void ProcessCentroidApi(object data) {
            var _apiLog = data as GetApiLogQueueResult;
            string __response = string.Empty;
            try {
                string _apiFunctionName = _apiLog.wApiName.Split('/').ToList().Last();
                Int64 _iouRid = _apiLog.wReferRID ?? 0;
                switch (_apiFunctionName) {
                    case "issue_marker":
                        CEN_GetIOUIssueJsonStrResult _iouData = __info.GetIOUIssueJsonStr(_iouRid, _apiLog.wPostData);
                        if (_iouData != null)
                            _apiLog.wPostData = _iouData.wJsonStr;
                        __response = PostHttpsRequest(_apiLog.wQueryStr + "/" + _apiLog.wApiName, _iouData.wJsonStr);
                        break;

                    case "settle_marker":
                        CEN_GetIOUSettleJsonStrResult _settleIOUData = __info.GetIOUSettleJsonStr(_iouRid, _apiLog.wPostData);
                        if (_settleIOUData != null)
                            _apiLog.wPostData = _settleIOUData.wJsonStr;
                        __response = PostHttpsRequest(_apiLog.wQueryStr + "/" + _apiLog.wApiName, _settleIOUData.wJsonStr);
                        break;

                    case "daily_marker_audit":
                        CEN_GetIOUAuditJsonStrResult _auditData = __info.GetIOUAuditJsonStr();
                        if (_auditData != null) {
                            _apiLog.wPostData = _auditData.wJsonStr;
                            __response = PostHttpsRequest(_apiLog.wQueryStr + "/" + _apiLog.wApiName, _auditData.wJsonStr);
                        }

                        //Check response, see if any marker need to resync
                        IOUAuditRespond _iouRespJson = new IOUAuditRespond();
                        try {
                            _iouRespJson = JsonConvert.DeserializeObject<IOUAuditRespond>(__response);
                            if (_iouRespJson.code == "0" && !string.IsNullOrEmpty(_iouRespJson.resync_refno_csv)) {
                                List<CEN_GetIOUResyncResult> _resyncIouData = __info.GetIOUResync(_iouRespJson.resync_refno_csv);
                                IOUResyncRequestModel _requestModel = new IOUResyncRequestModel() {
                                    junket_code = __info.GetSysTableValue_ByItemCode("CENTROID_JUNKET_CODE"),
                                    marker = _resyncIouData
                                };

                                string _postJson = JsonConvert.SerializeObject(_requestModel);
                                __info.WriteApiLog(99, "V1/resync_marker_detail", _apiLog.wQueryStr, _postJson, "O", null, null, "");
                            }
                        } catch (Exception _ex) {
                            __response = _ex.Message;
                        }
                        break;

                    case "resync_marker_detail":
                        __response = PostHttpsRequest(_apiLog.wQueryStr + "/" + _apiLog.wApiName, _apiLog.wPostData);
                        break;

                    default:
                        break;
                }

                _apiLog.wResponse = __response;

                CentroidRespond _respJson = new CentroidRespond();
                try {
                    _respJson = JsonConvert.DeserializeObject<CentroidRespond>(__response);
                } catch (Exception _ex) {
                    _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                }

                if (_respJson is CentroidRespond) {
                    if (_respJson.code == "0") {
                        _apiLog.wStatus = "C";
                    }

                    if (_apiLog.wStatus != "C") {
                        _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                    }
                }

                _apiLog.wResponse = __response;
                _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);
            } catch (Exception ex) {
                _apiLog.wFailCnt = _apiLog.wFailCnt + 1;

                _apiLog.wResponse = (string.IsNullOrEmpty(__response) ? "" : __response + Environment.NewLine + Environment.NewLine) +
                    ex.Message + Environment.NewLine + Environment.NewLine +
                    (ex.InnerException == null ? "" : ex.InnerException.ToString()) + Environment.NewLine + Environment.NewLine +
                    ex.StackTrace;

                //WriteEventLog("Enhandled Exception: [" + _apiLog.wApiName + "]" + _apiLog.wResponse);
            }

            __info.UpdateApiLog(_apiLog);
        }

        public string PostHttpsRequest(string pEndPoint, string pContent) {
            // Create a request using a URL that can receive a post.
            //pEndPoint = pEndPoint.Replace("http://192.168.0.117", "https://uatapi.lyncson.com:8443/Centroid.WebAPI/");
            string _RSAPublicKey = __info.GetSysTableValue_ByItemCode("CENTROID_PUBLIC_KEY");
            string _identityCode = __info.GetSysTableValue_ByItemCode("CENTROID_JUNKET_CODE");

            HttpWebResponse _response = null;
            string _responseFromServer = string.Empty;
            HttpWebRequest _http = HttpWebRequest.CreateHttp(pEndPoint);
            if (pEndPoint.ToUpper().StartsWith("HTTPS")) {
            }

            _http.Accept = "application/json";
            _http.ContentType = "application/json";
            _http.Method = "POST";
            _http.Headers.Add("Cache-Control", "no-cache");
            using (RSACryptoServiceProvider _rsa = new RSACryptoServiceProvider()) {
                _rsa.FromXmlString(_RSAPublicKey);
                _http.Headers.Add("Identity", _identityCode + ", " + Convert.ToBase64String(_rsa.Encrypt(Encoding.Unicode.GetBytes(DateTime.UtcNow.ToString("yyyy-MM-dd HH:mm")), false)));
            }

            Byte[] _bytes = Encoding.UTF8.GetBytes(pContent);
            Stream _requestStream = _http.GetRequestStream();
            _requestStream.Write(_bytes, 0, _bytes.Length);
            _requestStream.Close();

            try {
                _response = (HttpWebResponse)_http.GetResponse();
            } catch (Exception ex) {
                LogUtil.Log(LogType.Error, ex, @"GetResponse Fail.");
                throw ex;
            }
            if (_response != null) {
                Stream _responseStream = _response.GetResponseStream();
                StreamReader sr = new StreamReader(_responseStream);
                _responseFromServer = sr.ReadToEnd();
                _responseStream.Close();
                sr.Close();
            }
            return _responseFromServer;
        }
    }

    public class CentroidRespond {
        public string code { get; set; }
    }

    public class IOUAuditRespond : CentroidRespond {
        public string datetime { get; set; }
        public string msg { get; set; }
        public string machine_name { get; set; }
        public string resync_refno_csv { get; set; }
    }

    public class IOUResyncRequestModel {
        public string junket_code { get; set; }
        public List<CEN_GetIOUResyncResult> marker { get; set; }
    }
}