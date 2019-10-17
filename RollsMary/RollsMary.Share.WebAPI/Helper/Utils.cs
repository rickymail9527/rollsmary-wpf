using Elasticsearch.Net;
using ImageProcessor;
using ImageProcessor.Imaging;
using ImageProcessor.Imaging.Formats;
using Nest;
using RestSharp;
using RollsMary.Share.WebAPI.Global.Constants;
using RollsMary.Share.WebAPI.Models;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net;
using System.Reflection;
using System.Text;
using System.Web;

namespace RollsMary.Share.WebAPI.Helper {
    public static class Utils {

        public static T CallApi<T>(string pBaseUrl, string pAction, Object reqParam, int pTimeout = 5000) where T : new() {
            IRestResponse<T> _response = null;

            var _client = new RestClient(pBaseUrl) {
                Timeout = pTimeout
            };

            var _request = new RestRequest(pAction);
            _request.AddJsonBody(reqParam);
            _response = _client.Execute<T>(_request);

            if (_response.StatusCode != HttpStatusCode.OK) {
                throw new Exception();
            }

            return _response.Data;
        }

        public static bool CallApi(string pBaseUrl, string pAction, Object reqParam, int pTimeout = 5000) {
            var _client = new RestClient(pBaseUrl) {
                Timeout = pTimeout
            };

            var _request = new RestRequest(pAction, Method.POST);
            _request.AddJsonBody(reqParam);
            var _response = _client.Execute(_request);

            return _response.StatusCode == HttpStatusCode.OK;
        }


        public static string CreateFormattedPostRequest(ICollection<KeyValuePair<string, string>> values) {
            var paramterBuilder = new StringBuilder();
            var counter = 0;
            foreach (var value in values) {
                paramterBuilder.AppendFormat("{0}={1}", value.Key, HttpUtility.UrlEncode(value.Value, Encoding.UTF8));

                if (counter != values.Count - 1) {
                    paramterBuilder.Append("&");
                }

                counter++;
            }

            return paramterBuilder.ToString();
        }

        public static string PostDataToREST_SCMV2(string endPoint, string paramters, int pTimeout = 5000) {
            string _responseStr = string.Empty;
            byte[] bytes = Encoding.UTF8.GetBytes(paramters);
            int _timeout = 0;
            _timeout = pTimeout;
            //int _cnt = 0;
            try {
                //_cnt++;
                HttpWebRequest request = CreateWebRequest(endPoint, bytes.Length);
                request.Timeout = _timeout;
                if (endPoint.StartsWith("https")) {
                    ServicePointManager.ServerCertificateValidationCallback = delegate { return true; };
                    //ServicePointManager.SecurityProtocol = SecurityProtocolType.Ssl3;
                    ServicePointManager.SecurityProtocol = SecurityProtocolType.Ssl3 | SecurityProtocolType.Tls | SecurityProtocolType.Tls11 | SecurityProtocolType.Tls12;
                    request.ProtocolVersion = HttpVersion.Version10;
                }

                using (var requestStream = request.GetRequestStream()) {
                    requestStream.Write(bytes, 0, bytes.Length);
                }

                HttpWebResponse _response = (HttpWebResponse)request.GetResponse();
                _responseStr = new StreamReader(_response.GetResponseStream()).ReadToEnd().ToString();
            } catch (WebException e) {
                using (WebResponse response = e.Response) {
                    HttpWebResponse httpResponse = (HttpWebResponse)response;
                    using (Stream data = response.GetResponseStream())
                    using (var reader = new StreamReader(data)) {
                        _responseStr = reader.ReadToEnd();
                    }
                }
            } catch (Exception ex) {
                string _hostName = Dns.GetHostName();
                IPHostEntry _heserver = Dns.GetHostEntry(_hostName);
                IPAddress _curAdd = _heserver.AddressList[0];
                string _ip = _curAdd.ToString();

                _responseStr = "[Err]" + _hostName + " " + _ip + Environment.NewLine + ex.Message + "\r\n" + ex.StackTrace + "\r\n" + _responseStr;
                //Add_ErrorLog(GetCompMainNo(), GetCompNo(), "Telebet_PostData", "endPoint:" + endPoint + ", paramters: " + paramters + ", " + _responseStr);
            }

            return _responseStr;
        }

        public static HttpWebRequest CreateWebRequest(string endPoint, Int32 contentLength) {
            var request = (HttpWebRequest)WebRequest.Create(endPoint);

            request.Method = "POST";
            request.ContentLength = contentLength;
            request.ContentType = "application/x-www-form-urlencoded";
            request.KeepAlive = true;
            request.Timeout = 5000;

            return request;
        }

        public static T CastWithPropertyNames<T>(this Object myobj) {
            Type objectType = myobj.GetType();
            Type target = typeof(T);
            var x = Activator.CreateInstance(target, false);
            var z = from source in objectType.GetMembers().ToList()
                    where source.MemberType == MemberTypes.Property
                    select source;
            var d = from source in target.GetMembers().ToList()
                    where source.MemberType == MemberTypes.Property
                    select source;
            List<MemberInfo> members = d.Where(memberInfo => d.Select(c => c.Name)
               .ToList().Contains(memberInfo.Name)).ToList();
            PropertyInfo propertyInfo;
            object value;
            foreach (var memberInfo in members) {
                propertyInfo = typeof(T).GetProperty(memberInfo.Name);
                if (myobj.GetType().GetProperty(memberInfo.Name) == null)
                    continue;
                value = myobj.GetType().GetProperty(memberInfo.Name).GetValue(myobj, null);
                propertyInfo.SetValue(x, value, null);
            }
            return (T)x;
        }

        public static DateTime Now {
            get { return DateTime.UtcNow.AddHours(8); }
        }

        public static void ElasticLogging(string elasticEndSearchPoint, string appName, string indexName, 
                                          string pApiName, DateTime pRequestTimeUTC, string pRequestBody, string pResponseBody, 
                                          decimal pResponseStatus, long pUserRid, HttpContext httpContext, 
                                          LoggingDirection loggingDirection = LoggingDirection.IN,
                                          DateTime clientRequestTime = default(DateTime)) {
            if (!string.IsNullOrEmpty(elasticEndSearchPoint)) {
                //ConfigurationManager.AppSettings["ElasticSearchEndPoint"] != null) {
                //string _elasticEndpoint = ConfigurationManager.AppSettings["ElasticSearchEndPoint"].ToString();
                //string _indexName = "rollsmary-webapi-poker-" + Utils.Now.ToString("yyyyMMdd");
               
                string _indexName= indexName + Utils.Now.ToString("yyyyMMdd");
                Share.WebAPI.Models.APICallLoggingModel _log = new Share.WebAPI.Models.APICallLoggingModel() {
                    RequestTimeUTC = pRequestTimeUTC,
                    ClientIP = httpContext != null ? httpContext.Request.UserHostAddress : "",
                    App = appName,
                    Direction = loggingDirection,
                    ApiName = pApiName,
                    ClientRequestTime = clientRequestTime == null ? new DateTime(1990, 1, 1): clientRequestTime,
                    ResponseTimeUTC = DateTime.UtcNow,
                    RequestBody = pRequestBody,
                    ResponseStatus = pResponseStatus,
                    ResponseBody = pResponseBody,
                    UserRID = pUserRid
                };

                ElasticLoggingApiCall(elasticEndSearchPoint, _indexName, _log);
            }
        }

        public static void ElasticLoggingApiCall(string pElasticEndPoint, string pIndexName, APICallLoggingModel pLog) {
            pIndexName = pIndexName.ToLower();
            //// Text log and using filebeat
            //NLog.Logger _logger = NLog.LogManager.GetLogger("UserEnquiry");

            //NLog.LogEventInfo _thisEvent = new NLog.LogEventInfo(NLog.LogLevel.Trace, "", "");
            ////_thisEvent.Properties["datetime"] = Utils.Now;
            //_thisEvent.Properties["App"] = pLog.App;
            //_thisEvent.Properties["ApiName"] = pLog.ApiName;
            //_thisEvent.Properties["ClientIP"] = pLog.ClientIP;
            //_thisEvent.Properties["ClientRequestTime"] = pLog.ClientRequestTime;
            //_thisEvent.Properties["RequestTime"] = pLog.RequestTime;
            //_thisEvent.Properties["RequestBody"] = pLog.RequestBody;
            //_thisEvent.Properties["ResponseStatus"] = pLog.ResponseStatus;
            //_thisEvent.Properties["ResponseTime"] = pLog.ResponseTime;
            //_thisEvent.Properties["ResponseBody"] = pLog.ResponseBody;
            //_thisEvent.Properties["UserRID"] = pLog.UserRID;
            //_thisEvent.Properties["CustomerRID"] = pLog.CustomerRID;
            //_thisEvent.Properties["Direction"] = pLog.Direction;
            //_thisEvent.Properties["DurationMS"] = pLog.DurationMS;

            //_logger.Log(_thisEvent);

            //Sync to ElasticSearch Directly
            try {
                var _connectionPool = new SingleNodeConnectionPool(new Uri(pElasticEndPoint));
                var _connectionSettings = new ConnectionSettings(_connectionPool);
                _connectionSettings.RequestTimeout(new TimeSpan(0, 0, 0, 0, 300));
                var _client = new ElasticClient(_connectionSettings);
                var _rp = _client.IndexExists(pIndexName);

                if (_rp.IsValid && !_rp.Exists) {
                    _client.CreateIndex(pIndexName);
                }

                _client.IndexAsync(pLog, i => i.Index(pIndexName));
            } catch (Exception ex) {
                Console.WriteLine(ex.Message);
            }
        }

        public static Dictionary<string, object> ToDictionary(object pObj) {
            return pObj.GetType().GetProperties(BindingFlags.Instance | BindingFlags.Public).ToDictionary(prop => prop.Name, prop => prop.GetValue(pObj, null));
        }

        public static byte[] ResampleJPG(byte[] jpgByteAry, double maxSize = ConstantString.IMAGERESOLUTION) {
            byte[] _rtn = jpgByteAry;
            // Format is automatically detected though can be changed.
            ISupportedImageFormat _format = new JpegFormat { Quality = 70 };
            ResizeLayer _sizeLayer = new ResizeLayer(new System.Drawing.Size((int)maxSize, (int)maxSize));
            _sizeLayer.ResizeMode = ImageProcessor.Imaging.ResizeMode.Max;
            _sizeLayer.Upscale = false;

            using (MemoryStream inStream = new MemoryStream(jpgByteAry)) {
                using (MemoryStream outStream = new MemoryStream()) {
                    // Initialize the ImageFactory using the overload to preserve EXIF metadata.
                    using (ImageFactory imageFactory = new ImageFactory(preserveExifData: true)) {
                        // Load, resize, set the format and quality and save an image.
                        imageFactory.Load(inStream)
                                    .Resize(_sizeLayer)
                                    .Format(_format)
                                    .Save(outStream);
                    }

                    _rtn = outStream.ToArray();
                }
            }
            return _rtn;
        }
    }
}
