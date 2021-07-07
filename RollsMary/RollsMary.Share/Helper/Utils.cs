using ImageProcessor;
using ImageProcessor.Imaging;
using ImageProcessor.Imaging.Formats;
using Newtonsoft.Json;
using NLog;
using QRCoder;
using RestSharp;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Data.OleDb;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Mail;
using System.Reflection;
using System.Resources;
using System.Security.AccessControl;
using System.Security.Principal;
using System.ServiceModel;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;
using System.Web;
using System.Windows;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Xml.Serialization;

namespace RollsMary.Share {
    public static class Utils {
        public static bool HasTouchInput() {
            foreach (TabletDevice tabletDevice in Tablet.TabletDevices) {
                //Only detect if it is a touch Screen not how many touches (i.e. Single touch or Multi-touch)
                if (tabletDevice.Type == TabletDeviceType.Touch) {
                    return true;
                }
            }

            return false;
        }

        /// <summary>
        /// =DateTime.UtcNow.AddHours(8)
        /// </summary>
        public static DateTime Now {
            get { return DateTime.UtcNow.AddHours(8); }
        }

        public static object CloneObject(object source) {
            if (source == null)
                return null;
            Type type = source.GetType();
            if (type.IsValueType || type == typeof(string)) {
                return source;
            }

            if (source.GetType().FullName == "MS.Internal.NamedObject"
           || source.ToString() == "{DisconnectedObject}")
                return null;

            object destination = Activator.CreateInstance(type);

            PropertyInfo[] pi = type.GetProperties(BindingFlags.Public | BindingFlags.Instance);
            foreach (PropertyInfo p in pi) {
                MethodInfo info = p.GetSetMethod(false);
                if (info != null) {
                    object propertyValue = p.GetValue(source, null);
                    p.SetValue(destination, propertyValue, null);
                }
            }

            return destination;
        }

        public static decimal AmtBase() {
            return 10000;
        }

        public static decimal GetValueByBase(decimal? pValue, int pBase = 10000) {
            decimal _result = (pValue ?? 0) / pBase;
            return _result;
        }

        //would perform recursive operation
        //Members that are copied are fields - no need to copy properties since behind every property, there is a field. A property itself cannot hold any value.
        private static object ProcessDeepCopy(object source) {
            if (source == null)
                return null;
            Type type = source.GetType();
            if (type.IsValueType || type == typeof(string)) {
                return source;
            } else if (type.IsArray) {
                string typeNoArray = type.FullName.Replace("[]", string.Empty);
                Type elementType = Type.GetType(typeNoArray + ", " + type.Assembly.FullName);
                var array = source as Array;
                Array copied = Array.CreateInstance(elementType, array.Length);
                for (int i = 0; i < array.Length; i++) {
                    copied.SetValue(ProcessDeepCopy(array.GetValue(i)), i);
                }

                return Convert.ChangeType(copied, source.GetType(), CultureInfo.InvariantCulture);
            } else if (type.IsClass) {
                object destination = Activator.CreateInstance(source.GetType());
                FieldInfo[] fields = type.GetFields(BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Instance);
                foreach (FieldInfo field in fields) {
                    object fieldValue = field.GetValue(source);
                    if (fieldValue == null)
                        continue;
                    field.SetValue(destination, ProcessDeepCopy(fieldValue));
                }
                return destination;
            }
            return null;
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

        public static Dictionary<string, string> CastDicionaryWithPropertyNames<T>(this Object myobj) {
            Dictionary<string, string> dic = new Dictionary<string, string>();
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
            object value;
            foreach (var memberInfo in members) {
                if (myobj.GetType().GetProperty(memberInfo.Name) == null)
                    continue;
                value = myobj.GetType().GetProperty(memberInfo.Name).GetValue(myobj, null);
                if (value == null) {
                    continue;
                }

                if (dic.ContainsKey(memberInfo.Name)) {
                    dic[memberInfo.Name] = value == null ? "" : value.ToString();
                } else {
                    dic.Add(memberInfo.Name, value == null ? "" : value.ToString());
                }
            }
            return dic;
        }

        public static void CopyClassProperties(object CopyFrom, ref object CopyTo) {
            PropertyInfo[] _properties = CopyTo.GetType().GetProperties();
            object _value;
            foreach (PropertyInfo _prop in _properties) {
                if (_prop.Name != "SearchDisplayText" && _prop.Name != "EntityKey" && _prop.Name != "EntityState" && _prop.Name != "EntityConflict" && CopyFrom.GetType().GetProperty(_prop.Name) != null) {
                    if (_prop.GetType() == CopyFrom.GetType().GetProperty(_prop.Name).GetType()) {
                        try {
                            Type _t = Nullable.GetUnderlyingType(_prop.PropertyType) ?? _prop.PropertyType;
                            _value = CopyFrom.GetType().GetProperty(_prop.Name).GetValue(CopyFrom, null);
                            object _safeValue = (_value == null) ? null : Convert.ChangeType(_value, _t, null);
                            _prop.SetValue(CopyTo, _safeValue, null);
                        } catch {
                        };
                    } else {
                    }
                }
            }
        }

        public static void CopyClassProperties<T, E>(T CopyFrom, ref E CopyTo) {
            PropertyInfo[] _properties = CopyTo.GetType().GetProperties();
            object _value;
            foreach (PropertyInfo _prop in _properties) {
                if (_prop.Name != "SearchDisplayText" && _prop.Name != "EntityKey" && _prop.Name != "EntityState" && _prop.Name != "EntityConflict" && CopyFrom.GetType().GetProperty(_prop.Name) != null) {
                    if (_prop.GetType() == CopyFrom.GetType().GetProperty(_prop.Name).GetType()) {
                        try {
                            Type _t = Nullable.GetUnderlyingType(_prop.PropertyType) ?? _prop.PropertyType;
                            _value = CopyFrom.GetType().GetProperty(_prop.Name).GetValue(CopyFrom, null);
                            object _safeValue = (_value == null) ? null : Convert.ChangeType(_value, _t, null);
                            _prop.SetValue(CopyTo, _safeValue, null);
                        } catch {
                        };
                    } else {
                    }
                }
            }
        }

        public static string ClassPropertiesToString(object CopyFrom) {
            string _rtn = string.Empty;
            PropertyInfo[] _properties = CopyFrom.GetType().GetProperties();
            foreach (PropertyInfo _prop in _properties) {
                if (_prop.Name != "SearchDisplayText" && _prop.Name != "EntityKey" && _prop.Name != "EntityState" && _prop.Name != "EntityConflict") {
                    try {
                        object value = CopyFrom.GetType().GetProperty(_prop.Name).GetValue(CopyFrom, null);
                        if (!(value is DateTime)) {
                            _rtn += _prop.Name + ": " + _prop.GetValue(CopyFrom, null).ToString() + "\r\n";
                        } else {
                            _rtn += _prop.Name + ": " + ((DateTime)_prop.GetValue(CopyFrom, null)).ToString(ConstantString.STR_DATETIME) + "\r\n";
                        }
                    } catch { };
                }
            }
            return _rtn;
        }

        public static BitmapFrame CreateResizedImage(System.Windows.Media.ImageSource source, int width, int height, int margin) {
            var rect = new Rect(margin, margin, width - margin * 2, height - margin * 2);

            var group = new DrawingGroup();
            RenderOptions.SetBitmapScalingMode(group, BitmapScalingMode.HighQuality);
            group.Children.Add(new ImageDrawing(source, rect));

            var drawingVisual = new DrawingVisual();
            using (var drawingContext = drawingVisual.RenderOpen())
                drawingContext.DrawDrawing(group);

            var resizedImage = new RenderTargetBitmap(
                width, height, // Resized dimensions
                96, 96, // Default DPI values
                PixelFormats.Default); // Default pixel format
            resizedImage.Render(drawingVisual);

            return BitmapFrame.Create(resizedImage);
        }

        public static byte[] BitmapSourceToJpegByteArray(BitmapSource image) {
            using (var stream = new System.IO.MemoryStream()) {
                var encoder = new JpegBitmapEncoder(); // or some other encoder
                encoder.Frames.Add(BitmapFrame.Create(image));
                encoder.Save(stream);

                //sumtest
                //JpegBitmapEncoder testencoder = new JpegBitmapEncoder();
                //Guid photoID = System.Guid.NewGuid();
                //String photolocation = "c:\\Test.jpg";  //file name

                //testencoder.Frames.Add(BitmapFrame.Create(image));

                //using (var filestream = new System.IO.FileStream(photolocation, System.IO.FileMode.Create))
                //    testencoder.Save(filestream);
                //endsumtest
                return stream.ToArray();
            }
        }

        public const string XmlTableListName = "List";
        public const string XmlTableName = "Item";

        //public static void WriteEvtLog(string pType, string pSrc, Exception ex, string pParam)
        //{
        //    try
        //    {
        //        using (spCruisesHKDataContext _spDbCtx = new spCruisesHKDataContext())
        //        {
        //            _spDbCtx.spzLogEvt(pType, pSrc, ex.Message, pParam + "\r\n" + ex.StackTrace + "\r\n" + ex.Message, "SYSTEM");
        //        }
        //    }
        //    catch
        //    {// can not wirte data to database
        //    }
        //}

        public static string GetLastStr(string str, int length) {
            if (string.IsNullOrEmpty(str)) return str;

            str = str.Trim();
            if (str.Length < length) {
                return str;
            }
            return str.Substring(str.Length - length, length);
        }

        public static string GetReadCardCheckCode(string _cardId, string _cardNum, string _pMemIdType) {
            int _cardAsc = GetAsc(_cardId);
            int _cardNoAsc = GetAsc(_cardNum + _pMemIdType);

            string _code = string.Format("Rolling{0}{1}", _cardAsc, _cardNoAsc);
            if (_code.Length > 16) return _code.Substring(0, 15);
            return _code;
        }

        private static int GetAsc(string str) {
            int _total = 0;
            if (string.IsNullOrEmpty(str)) return _total;
            foreach (char item in str) {
                _total += (int)Convert.ToChar(item);
            }

            return _total;
        }

        public static string FormatDate(DateTime? _date) {
            if (_date == null) {
                return string.Empty;
            } else {
                return string.Format("{0:MM/dd/yy}", _date);
            }
        }

        public static DateTime? StringToDateTime(string pDateTimeStr) {
            string[] _formats = { ConstantString.STR_DATE, ConstantString.STR_DATETIME, ConstantString.STR_DATETIME_LONG };
            DateTime _d;
            bool _s = DateTime.TryParseExact(pDateTimeStr, _formats, null, System.Globalization.DateTimeStyles.None, out _d);
            return _s ? _d : (DateTime?)null;
        }

        public static string DateTimeToString(DateTime? pDateTime, string format = ConstantString.STR_DATETIME) {
            return (pDateTime == null) ? "" : ((DateTime)pDateTime).ToString(format);
        }

        public static decimal StringToDecimal(object pDecimalStr) {
            decimal result = 0;
            decimal.TryParse(pDecimalStr == null ? "" : pDecimalStr.ToString(), out result);
            return result;
        }

        /// <summary>
        /// Convert a string to an enum
        /// </summary>
        /// <typeparam name="T"></typeparam>
        /// <param name="value"></param>
        /// <returns></returns>
        public static T ParseEnum<T>(string value) {
            return (T)Enum.Parse(typeof(T), value, true);
        }

        /// <summary>
        /// 標準化Xml的命名，如果Array，則等于"/List/Item"，如果是一般的table，則等於"/Item"
        /// </summary>
        /// <param name="result"></param>
        /// <param name="tableName"></param>
        /// <returns></returns>
        public static string StandardXmlTableName(string result, string tableName) {
            string _pre = "<" + tableName;
            string _last = "</" + tableName + ">";
            string _lstPre = "<ArrayOf" + tableName;
            string _lstLast = "</ArrayOf" + tableName + ">"; ;
            if (result.ToLower().Contains(_lstPre.ToLower())) {
                result = VBReplace(result, _lstPre, "<" + XmlTableListName, 1, -1, StringCompareMethod.Text);
                result = VBReplace(result, _lstLast, "</" + XmlTableListName + ">", 1, -1, StringCompareMethod.Text);
            }

            result = VBReplace(result, _pre, "<" + XmlTableName, 1, -1, StringCompareMethod.Text);
            result = VBReplace(result, _last, "</" + XmlTableName + ">", 1, -1, StringCompareMethod.Text);
            return result;
        }

        public static string GetExceptionMsg(Exception ex) {
            string _errMsg = string.Empty;
            try {
                _errMsg = ex.Message + Environment.NewLine + "-------" + Environment.NewLine + ex.StackTrace;
                if (ex.InnerException != null) {
                    _errMsg += ex.InnerException.Message;
                    if (ex.InnerException.InnerException != null) {
                        _errMsg += ex.InnerException.InnerException.Message;
                        if (ex.InnerException.InnerException.InnerException != null) {
                            _errMsg += ex.InnerException.InnerException.InnerException.Message;
                        }
                    }
                }
            } catch (Exception subEx) {
                _errMsg = subEx.Message;
            }

            return _errMsg;
        }

        #region sendEmail

        public static void sendEmailByGmail(string pUsername, string pPassword, string pTo, string pSubject, string pBody) {
            MailAddress _fromAddress = new MailAddress(pUsername, "No-Reply-Rollex System");

            SmtpClient smtp = new SmtpClient {
                Host = "smtp.gmail.com",
                Port = 587,
                EnableSsl = true,
                DeliveryMethod = SmtpDeliveryMethod.Network,
                UseDefaultCredentials = false,
                Credentials = new NetworkCredential(pUsername, pPassword)
            };

            MailMessage _message = new MailMessage() {
                Subject = pSubject,
                Body = pBody,
                From = _fromAddress
            };

            try {
                if (pTo.IndexOf(",") >= 0) {
                    _message.To.Add(new MailAddress(pTo));
                } else {
                    foreach (string _to in pTo.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries)) {
                        _message.To.Add(new MailAddress(_to));
                    }
                }
            } catch { }
            if (_message.To.Count > 0) {
                smtp.Send(_message);
            }
        }

        public static void sendEmailBySmtp(string pSmtpHost, string pPassword, string pFrom, string pTo, string pSubject, string pBody) {
            MailAddress _fromAddress = new MailAddress(pFrom, "No-Reply-Rollex System");

            SmtpClient smtp = new SmtpClient {
                Host = pSmtpHost,
                Port = 25,
                EnableSsl = false,
                DeliveryMethod = SmtpDeliveryMethod.Network,
                UseDefaultCredentials = false
            };

            if (!string.IsNullOrEmpty(pPassword)) {
                smtp.Credentials = new NetworkCredential(pFrom, pPassword);
            }

            MailMessage _message = new MailMessage() {
                Subject = pSubject,
                Body = pBody,
                From = _fromAddress
            };

            try {
                if (pTo.IndexOf(",") >= 0) {
                    _message.To.Add(new MailAddress(pTo));
                } else {
                    foreach (string _to in pTo.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries)) {
                        _message.To.Add(new MailAddress(_to));
                    }
                }
            } catch { }

            if (_message.To.Count > 0) {
                smtp.Send(_message);
            }
        }

        public static void sendEmailByLocalHost(string pUsername, string pPassword, string pTo, string pSubject, string pBody) {
            MailAddress _fromAddress = new MailAddress(pUsername, "No-Reply-Rollex System");

            SmtpClient smtp = new SmtpClient();
            smtp.UseDefaultCredentials = true;

            MailMessage _message = new MailMessage() {
                Subject = pSubject,
                Body = pBody,
                From = _fromAddress
            };

            try {
                if (pTo.IndexOf(",") >= 0) {
                    _message.To.Add(new MailAddress(pTo));
                } else {
                    foreach (string _to in pTo.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries)) {
                        _message.To.Add(new MailAddress(_to));
                    }
                }

                if (_message.To.Count > 0) {
                    smtp.Send(_message);
                }
            } catch { }
        }

        #endregion sendEmail

        #region HTTP Post method

        public enum CallApiMethod {
            GET = 0,
            POST = 1,
            PUT = 2,
            DELETE = 3,
            HEAD = 4,
            OPTIONS = 5,
            PATCH = 6,
            MERGE = 7,
            COPY = 8,
        }

        public static T CallApi<T>(string pBaseUrl, string pAction, Object reqParam, int pTimeout = 5000, CallApiMethod pMethod = CallApiMethod.POST) where T : new() {
            DateTime _utcNow = DateTime.UtcNow;
            IRestResponse<T> _response = null;

            var _client = new RestClient(pBaseUrl) {
                Timeout = pTimeout
            };

            var _request = new RestRequest(pAction, (Method)pMethod);
            if (pMethod == CallApiMethod.GET) {//因為Get的話，暫時只有Key-value的形式，所以改用下面的方式
                if (reqParam != null) {
                    Dictionary<string, string> _dictParam = JsonConvert.DeserializeObject<Dictionary<string, string>>(JsonConvert.SerializeObject(reqParam));
                    foreach (var param in _dictParam) {
                        _request.AddQueryParameter(param.Key, param.Value);
                    }
                }
            } else {
                _request.AddJsonBody(reqParam);
            }
            _response = _client.Execute<T>(_request);

            // Logging

            string _elasticIndexName = "rollsmary-callout-" + DateTime.Now.ToString("yyyyMMdd");

            APICallLoggingModel _log = new APICallLoggingModel() {
                RequestTimeUTC = _utcNow,
                ClientIP = Environment.MachineName,
                App = "rollsmary",
                Direction = LoggingDirection.OUT,
                ApiName = pAction,
                ClientRequestTime = new DateTime(1990, 1, 1),
                ResponseTimeUTC = DateTime.UtcNow,
                RequestBody = JsonConvert.SerializeObject(reqParam),
                ResponseStatus = _response.StatusCode.ToString(),
                ResponseBody = _response.Data == null ? _response.ErrorMessage : JsonConvert.SerializeObject(_response.Data),
                UserRID = 0
            };

            LoggingApiCall(_elasticIndexName, _log);

            if (_response.StatusCode != HttpStatusCode.OK) {
                if (_response.Data != null) {
                    PropertyInfo _propCode = _response.Data.GetType().GetProperty("code");
                    PropertyInfo _propMsg = _response.Data.GetType().GetProperty("message");
                    object _objCode = _propCode.GetValue(_response.Data);
                    object _objMsg = _propMsg.GetValue(_response.Data);
                    if (_objCode == null || _objMsg == null) {
                        if (string.IsNullOrEmpty(_response.ErrorMessage)) {
                            throw new Exception();
                        } else {
                            throw new Exception(_response.ErrorMessage);
                        }
                    } else {
                        //這裡不做處理，因為_response已經有code和message了,所以可以直接判斷
                    }
                } else {
                    if (string.IsNullOrEmpty(_response.ErrorMessage)) {
                        throw new Exception();
                    } else {
                        throw new Exception(_response.ErrorMessage);
                    }
                }
            }

            return _response.Data;
        }

        public static T CallApi_JsonStr<T>(string pBaseUrl, string pAction, Object reqParam, int pTimeout = 5000, CallApiMethod pMethod = CallApiMethod.POST) where T : new() {
            DateTime _utcNow = DateTime.UtcNow;
            IRestResponse<T> _response = null;

            var _client = new RestClient(pBaseUrl) {
                Timeout = pTimeout
            };

            var _request = new RestRequest(pAction, (Method)pMethod);
            if (pMethod == CallApiMethod.GET) {//因為Get的話，暫時只有Key-value的形式，所以改用下面的方式
                if (reqParam != null) {
                    Dictionary<string, string> _dictParam = JsonConvert.DeserializeObject<Dictionary<string, string>>(JsonConvert.SerializeObject(reqParam));
                    foreach (var param in _dictParam) {
                        _request.AddQueryParameter(param.Key, param.Value);
                    }
                }
            } else {
                _request.AddParameter("application/json", reqParam, ParameterType.RequestBody);
            }
            _response = _client.Execute<T>(_request);

            // Logging

            string _elasticIndexName = "rollsmary-callout-" + DateTime.Now.ToString("yyyyMMdd");

            APICallLoggingModel _log = new APICallLoggingModel() {
                RequestTimeUTC = _utcNow,
                ClientIP = Environment.MachineName,
                App = "rollsmary",
                Direction = LoggingDirection.OUT,
                ApiName = pAction,
                ClientRequestTime = new DateTime(1990, 1, 1),
                ResponseTimeUTC = DateTime.UtcNow,
                RequestBody = JsonConvert.SerializeObject(reqParam),
                ResponseStatus = _response.StatusCode.ToString(),
                ResponseBody = _response.Data == null ? _response.ErrorMessage : JsonConvert.SerializeObject(_response.Data),
                UserRID = 0
            };

            LoggingApiCall(_elasticIndexName, _log);

            if (_response.StatusCode != HttpStatusCode.OK) {
                if (_response.Data != null) {
                    PropertyInfo _propCode = _response.Data.GetType().GetProperty("code");
                    PropertyInfo _propMsg = _response.Data.GetType().GetProperty("message");
                    object _objCode = _propCode.GetValue(_response.Data);
                    object _objMsg = _propMsg.GetValue(_response.Data);
                    if (_objCode == null || _objMsg == null) {
                        if (string.IsNullOrEmpty(_response.ErrorMessage)) {
                            throw new Exception();
                        } else {
                            throw new Exception(_response.ErrorMessage);
                        }
                    } else {
                        //這裡不做處理，因為_response已經有code和message了,所以可以直接判斷
                    }
                } else {
                    if (string.IsNullOrEmpty(_response.ErrorMessage)) {
                        throw new Exception();
                    } else {
                        throw new Exception(_response.ErrorMessage);
                    }
                }
            }

            return _response.Data;
        }

        public static bool CallApi(string pBaseUrl, string pAction, Object reqParam, int pTimeout = 5000, CallApiMethod pMethod = CallApiMethod.POST) {
            DateTime _utcNow = DateTime.UtcNow;

            var _client = new RestClient(pBaseUrl) {
                Timeout = pTimeout
            };

            var _request = new RestRequest(pAction, (Method)pMethod);
            if (pMethod == CallApiMethod.GET) {//因為Get的話，暫時只有Key-value的形式，所以改用下面的方式
                if (reqParam != null) {
                    Dictionary<string, string> _dictParam = JsonConvert.DeserializeObject<Dictionary<string, string>>(JsonConvert.SerializeObject(reqParam));
                    foreach (var param in _dictParam) {
                        _request.AddQueryParameter(param.Key, param.Value);
                    }
                }
            } else {
                _request.AddJsonBody(reqParam);
            }
            var _response = _client.Execute(_request);

            // Logging

            string _elasticIndexName = "rollsmary-callout-" + DateTime.Now.ToString("yyyyMMdd");

            APICallLoggingModel _log = new APICallLoggingModel() {
                RequestTimeUTC = _utcNow,
                ClientIP = Environment.MachineName,
                App = "rollsmary",
                EndPoint = pBaseUrl,
                Direction = LoggingDirection.OUT,
                ApiName = pAction,
                ClientRequestTime = new DateTime(1990, 1, 1),
                ResponseTimeUTC = DateTime.UtcNow,
                RequestBody = JsonConvert.SerializeObject(reqParam),
                ResponseStatus = _response.StatusCode.ToString(),
                ResponseBody = string.Empty,
                UserRID = 0
            };

            LoggingApiCall(_elasticIndexName, _log);

            return _response.StatusCode == HttpStatusCode.OK;
        }

        public static string GetDataFromRESTSimple(string endPoint, int pTimeout = 5000) {
            string _responseStr = string.Empty;
            HttpWebRequest request = CreateGetWebRequest(endPoint, pTimeout);
            DateTime _utcNow = DateTime.UtcNow;
            try {
                var webResponse = request.GetResponse();
                var webStream = webResponse.GetResponseStream();
                using (var responseReader = new StreamReader(webStream)) {
                    return responseReader.ReadToEnd();
                }
            } catch (WebException ex) {
                using (WebResponse response = ex.Response) {
                    if (response != null) {
                        var httpResponse = (HttpWebResponse)response;

                        using (Stream data = response.GetResponseStream()) {
                            StreamReader sr = new StreamReader(data);

                            string _hostName = Dns.GetHostName();
                            IPHostEntry _heserver = Dns.GetHostEntry(_hostName);
                            IPAddress _curAdd = _heserver.AddressList[0];
                            string _ip = _curAdd.ToString();

                            _responseStr = "[Err]" + _hostName + " " + _ip + Environment.NewLine + sr.ReadToEnd() + "\r\n" + _responseStr;
                        }
                    } else {
                        _responseStr = "[Err]" + ex.Message + "\r\n" + "\r\n" + _responseStr + pTimeout.ToString();
                    }
                }
            } catch (Exception ex) {
                string _hostName = Dns.GetHostName();
                IPHostEntry _heserver = Dns.GetHostEntry(_hostName);
                IPAddress _curAdd = _heserver.AddressList[0];
                string _ip = _curAdd.ToString();

                _responseStr = "[Err]" + _hostName + " " + _ip + Environment.NewLine + ex.Message + "\r\n" + ex.StackTrace + "\r\n" + _responseStr;
            }
            return _responseStr;
        }

        public static string PostDataToRESTSimple(string endPoint, string paramters, string pHeaderType = "BASE", int pTimeout = 5000, bool pIsNLog = false, string operationName = "PostDataToRESTSimple") {
            string _responseStr = string.Empty;
            DateTime _utcNow = DateTime.UtcNow;
            DateTime _startCall = DateTime.Now;
            DateTime _endCall = DateTime.Now;
            HttpWebResponse _response = null;

            byte[] bytes = Encoding.UTF8.GetBytes(paramters);
            int _timeout = 0;
            _timeout = pTimeout;

            HttpWebRequest request = CreateWebRequest(endPoint, bytes.Length);

            try {
                if (pHeaderType == "LIMO") {
                    request = CreateWebRequest_LIMO(endPoint, bytes.Length);
                } else if (pHeaderType == "SetIVRAction") {
                    request = CreateWebRequest_JSON(endPoint, bytes.Length);
                    request.Accept = "application/vnd.suncitygroup.v1.0+json";
                } else if (pHeaderType == "JSON") {
                    request = CreateWebRequest_JSON(endPoint, bytes.Length);
                } else if (pHeaderType == "JSON2") {
                    request = CreateWebRequest_JSON2(endPoint, bytes.Length, pTimeout);
                } else if (pHeaderType == "AgentSunAppsAuthAccess") {
                    request = CreateWebRequest_JSON(endPoint, bytes.Length);
                    request.Accept = "application/vnd.suncitygroup.v1.0+json";
                } else if (pHeaderType == "PokerAgentRollSMSPreview") {
                    request = CreateWebRequest_JSON(endPoint, bytes.Length);
                } else if (pHeaderType == "PokerAgentRollSendSMSResult" || pHeaderType == "SendSunERPSMSResult") {
                    request = CreateWebRequest_JSON(endPoint, bytes.Length);
                }


                request.Timeout = _timeout;
                if (endPoint.StartsWith("https")) {
                    ServicePointManager.ServerCertificateValidationCallback = delegate { return true; };
                    ServicePointManager.SecurityProtocol = SecurityProtocolType.Ssl3 | SecurityProtocolType.Tls | SecurityProtocolType.Tls11 | SecurityProtocolType.Tls12;
                    request.ProtocolVersion = HttpVersion.Version10;
                }

                using (var requestStream = request.GetRequestStream()) {
                    requestStream.Write(bytes, 0, bytes.Length);
                }

                _startCall = DateTime.Now;//為了記錄響應時間
                _response = (HttpWebResponse)request.GetResponse();
                _responseStr = new StreamReader(_response.GetResponseStream()).ReadToEnd().ToString();
                _response.Close();
                _endCall = DateTime.Now;//為了記錄響應時間
            } catch (WebException ex) {
                using (WebResponse response = ex.Response) {
                    if (response != null) {
                        var httpResponse = (HttpWebResponse)response;

                        using (Stream data = response.GetResponseStream()) {
                            StreamReader sr = new StreamReader(data);

                            string _hostName = Dns.GetHostName();
                            IPHostEntry _heserver = Dns.GetHostEntry(_hostName);
                            IPAddress _curAdd = _heserver.AddressList[0];
                            string _ip = _curAdd.ToString();

                            _responseStr = "[Err]" + _hostName + " " + _ip + Environment.NewLine + sr.ReadToEnd() + "\r\n" + _responseStr;
                        }
                    } else {
                        _responseStr = "[Err]" + ex.Message + "\r\n" + "\r\n" + _responseStr + pTimeout.ToString();
                    }
                }
            } catch (Exception ex) {
                string _hostName = Dns.GetHostName();
                IPHostEntry _heserver = Dns.GetHostEntry(_hostName);
                IPAddress _curAdd = _heserver.AddressList[0];
                string _ip = _curAdd.ToString();

                _responseStr = "[Err]" + _hostName + " " + _ip + Environment.NewLine + ex.Message + "\r\n" + ex.StackTrace + "\r\n" + _responseStr;
            }

            if (pIsNLog) {
                string _elasticIndexName = "rollsmary-callout-" + DateTime.Now.ToString("yyyyMMdd");

                APICallLoggingModel _log = new APICallLoggingModel() {
                    RequestTimeUTC = _utcNow,
                    ClientIP = Environment.MachineName,
                    App = "rollsmary",
                    EndPoint = endPoint,
                    Direction = LoggingDirection.OUT,
                    ApiName = operationName,
                    ClientRequestTime = new DateTime(1990, 1, 1),
                    ResponseTimeUTC = DateTime.UtcNow,
                    RequestBody = paramters,
                    ResponseStatus = _response == null ? "" : _response.StatusCode.ToString(),
                    ResponseBody = _responseStr,
                    UserRID = 0
                };

                LoggingApiCall(_elasticIndexName, _log);

                //LogEventInfo theEvent = new LogEventInfo(NLog.LogLevel.Trace, "", "");
                //theEvent.Properties["operationName"] = operationName;
                //theEvent.Properties["type"] = "RESPONSE";
                //theEvent.Properties["endpoint"] = endPoint;
                //theEvent.Properties["queryParams"] = paramters;
                //theEvent.Properties["durationMS"] = _endCall.Subtract(_startCall).Milliseconds;
                //theEvent.Properties["reponse"] = _responseStr;

                ////NLog
                //Logger _log = LogManager.GetLogger("requestApiLogger");
                //_log.Log(theEvent);
            }

            return _responseStr;
        }

        public static string PostDataToRESTSimple2(string endPoint, string paramters, int pTimeout = 5000) {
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

        public static string SendPostRequest_SUNAPP(string endPoint, string paramters) {
            string _responseStr = string.Empty;

            byte[] bytes = Encoding.UTF8.GetBytes(paramters);
            try {
                HttpWebRequest request = CreateWebRequest(endPoint, bytes.Length);
                request.Accept = "application/vnd.suncitygroup.v1.0+json";

                if (endPoint.StartsWith("https")) {
                    ServicePointManager.ServerCertificateValidationCallback = delegate { return true; };
                    ServicePointManager.SecurityProtocol = SecurityProtocolType.Ssl3;
                    request.ProtocolVersion = HttpVersion.Version10;
                }

                using (var requestStream = request.GetRequestStream()) {
                    requestStream.Write(bytes, 0, bytes.Length);
                }

                HttpWebResponse _response = (HttpWebResponse)request.GetResponse();
                _responseStr = new StreamReader(_response.GetResponseStream()).ReadToEnd().ToString();
            } catch (Exception ex) {
                _responseStr = JsonConvert.SerializeObject(new SUNAppResultModel() { code = "02", message = "[Err]" + ex.Message + "\r\n" + ex.StackTrace + "\r\n" + _responseStr });
            }

            return _responseStr;
        }

        public static string GetResponse(string endPoint, string paramters, int pTimeout = 5000) {
            string _responseStr = string.Empty;
            //byte[] bytes = Encoding.UTF8.GetBytes(paramters);
            int _timeout = 0;
            _timeout = pTimeout;
            //int _cnt = 0;
            try {
                //_cnt++;
                HttpWebRequest request = CreateGetRequest(endPoint + "?" + paramters);
                request.Timeout = _timeout;
                if (endPoint.StartsWith("https")) {
                    ServicePointManager.ServerCertificateValidationCallback = delegate { return true; };
                    //ServicePointManager.SecurityProtocol = SecurityProtocolType.Ssl3;
                    ServicePointManager.SecurityProtocol = SecurityProtocolType.Ssl3 | SecurityProtocolType.Tls | SecurityProtocolType.Tls11 | SecurityProtocolType.Tls12;
                    request.ProtocolVersion = HttpVersion.Version10;
                }

                //using (var requestStream = request.GetRequestStream()) {
                //    requestStream.Write(bytes, 0, bytes.Length);
                //}

                HttpWebResponse _response = (HttpWebResponse)request.GetResponse();
                _responseStr = new StreamReader(_response.GetResponseStream()).ReadToEnd().ToString();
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

        public static HttpWebRequest CreateGetWebRequest(string endPoint, int pTimeout = 5000) {
            var request = (HttpWebRequest)WebRequest.Create(endPoint);

            request.Method = "GET";
            request.KeepAlive = true;
            request.Timeout = pTimeout;

            return request;
        }

        public static HttpWebRequest CreateWebRequest_LIMO(string endPoint, Int32 contentLength) {
            var request = (HttpWebRequest)WebRequest.Create(endPoint);

            request.Method = "POST";
            request.Accept = "application/json";
            request.ContentType = "application/json";
            request.Headers.Add("appId", "INTERNAL");
            request.Headers.Add("version", "1.0");

            return request;
        }

        public static HttpWebRequest CreateWebRequest_JSON(string endPoint, Int32 contentLength) {
            var request = (HttpWebRequest)WebRequest.Create(endPoint);

            request.Method = "POST";
            request.Accept = "application/json";
            request.ContentType = "application/json";
            request.Headers.Add("appId", "INTERNAL");
            request.Headers.Add("version", "1.0");

            return request;
        }

        public static HttpWebRequest CreateWebRequest_JSON2(string endPoint, Int32 contentLength, int pTimeout = 5000) {
            var request = (HttpWebRequest)WebRequest.Create(endPoint);

            request.Method = "POST";
            request.ContentLength = contentLength;
            request.ContentType = "application/json";
            request.Timeout = pTimeout;
            return request;
        }

        public static HttpWebRequest CreateGetRequest(string endPoint) {
            var request = (HttpWebRequest)WebRequest.Create(endPoint);

            request.Method = "GET";
            request.KeepAlive = true;
            request.Timeout = 5000;

            return request;
        }

        public static string CreateFormattedPostRequest(ICollection<KeyValuePair<string, string>> values, bool bValueContent = true) {
            var paramterBuilder = new StringBuilder();
            var counter = 0;
            foreach (var value in values) {
                paramterBuilder.AppendFormat("{0}={1}", value.Key, bValueContent ? HttpUtility.UrlEncode(value.Value, Encoding.UTF8) : value.Value);

                if (counter != values.Count - 1) {
                    paramterBuilder.Append("&");
                }

                counter++;
            }

            return paramterBuilder.ToString();
        }

        public static string CreateFormattedPostRequest2(ICollection<KeyValuePair<string, string>> values) {
            var paramterBuilder = new StringBuilder();
            var counter = 0;
            foreach (var value in values) {
                paramterBuilder.AppendFormat("\"{0}\":\"{1}\"", value.Key, HttpUtility.UrlEncode(value.Value, Encoding.UTF8));

                if (counter != values.Count - 1) {
                    paramterBuilder.Append(",");
                }

                counter++;
            }

            return "{" + paramterBuilder.ToString() + "}";
        }



        public static string PostDataToRESTSimpleUrl(string url, int pTimeout = 5000, bool pIsNLog = false, string operationName = "PostDataToRESTSimpleUrl") {
            string _responseStr = string.Empty;
            string _responseStatus = string.Empty;
            DateTime _utcNow = DateTime.UtcNow;
            DateTime _startCall = DateTime.Now;
            DateTime _endCall = DateTime.Now;
            try {
                HttpWebRequest request = (HttpWebRequest)WebRequest.Create(url);
                request.Timeout = pTimeout;
                using (HttpWebResponse response = (HttpWebResponse)request.GetResponse()) {
                    using (Stream stream = response.GetResponseStream()) {
                        using (StreamReader reader = new StreamReader(stream)) {
                            _responseStr = reader.ReadToEnd();
                            _responseStatus = response.StatusCode.ToString();
                            _endCall = DateTime.Now;
                        }
                    }
                }
            } catch (WebException ex) {
                using (WebResponse response = ex.Response) {
                    if (response != null) {
                        var httpResponse = (HttpWebResponse)response;

                        using (Stream data = response.GetResponseStream()) {
                            StreamReader sr = new StreamReader(data);

                            string _hostName = Dns.GetHostName();
                            IPHostEntry _heserver = Dns.GetHostEntry(_hostName);
                            IPAddress _curAdd = _heserver.AddressList[0];
                            string _ip = _curAdd.ToString();

                            _responseStr = "[Err]" + _hostName + " " + _ip + Environment.NewLine + sr.ReadToEnd() + "\r\n" + _responseStr;
                        }
                    } else {
                        _responseStr = "[Err]" + ex.Message + "\r\n" + "\r\n" + _responseStr + pTimeout.ToString();
                    }
                }
            } catch (Exception ex) {
                string _hostName = Dns.GetHostName();
                IPHostEntry _heserver = Dns.GetHostEntry(_hostName);
                IPAddress _curAdd = _heserver.AddressList[0];
                string _ip = _curAdd.ToString();

                _responseStr = "[Err]" + _hostName + " " + _ip + Environment.NewLine + ex.Message + "\r\n" + ex.StackTrace + "\r\n" + _responseStr;
            }

            if (pIsNLog) {
                string _elasticIndexName = "rollsmary-callout-" + DateTime.Now.ToString("yyyyMMdd");

                APICallLoggingModel _log = new APICallLoggingModel() {
                    RequestTimeUTC = _utcNow,
                    ClientIP = Environment.MachineName,
                    App = "rollsmary",
                    EndPoint = url,
                    Direction = LoggingDirection.OUT,
                    ApiName = operationName,
                    ClientRequestTime = new DateTime(1990, 1, 1),
                    ResponseTimeUTC = DateTime.UtcNow,
                    RequestBody = url,
                    ResponseStatus = _responseStatus,
                    ResponseBody = _responseStr,
                    UserRID = 0
                };

                LoggingApiCall(_elasticIndexName, _log);
            }

            return _responseStr;
        }

        #endregion HTTP Post method

        #region "VBReplace"

        public enum StringCompareMethod {
            // Fields
            Binary = 0,

            Text = 1
        }

        internal static readonly CompareInfo m_InvariantCompareInfo = CultureInfo.InvariantCulture.CompareInfo;

        /// <summary>
        /// 使用 VB 的replace 方法進行字符串的不區分大小寫的替換功能
        /// </summary>
        /// <param name="Expression">原字符串表達式</param>
        /// <param name="Find">需要被替換的字符串</param>
        /// <param name="Replacement"></param>
        /// <param name="Start">開始查找的位置，默認為 1</param>
        /// <param name="Count">查找的字符串長度，默認為 -1</param>
        /// <param name="Compare">StringCompareMethod.Text </param>
        /// <returns></returns>
        public static string VBReplace(string Expression, string Find, string Replacement, int Start /* = 1 */, int Count /* = -1 */, StringCompareMethod Compare /* = 0 */) {
            string text1;
            try {
                if (Count < -1) {
                    throw new ArgumentException("Count 0", "Replace");
                }

                if (Start <= 0) {
                    throw new ArgumentException("Start 0", "Replace");
                }

                if ((Expression == null) || (Start > Expression.Length)) {
                    return null;
                }

                if (Start != 1) {
                    Expression = Expression.Substring(Start - 1);
                }

                if (((Find == null) || (Find.Length == 0)) || (Count == 0)) {
                    return Expression;
                }

                if (Count == -1) {
                    Count = Expression.Length;
                }

                text1 = Join(Split(Expression, Find, Count + 1, Compare), Replacement);
            } catch (Exception exception1) {
                throw exception1;
            }

            return text1;
        }

        public static string Join(string[] SourceArray, string Delimiter /* = " " */) {
            string text1;
            try {
                if (IsArrayEmpty(SourceArray)) {
                    return null;
                }

                if (SourceArray.Rank != 1) {
                    throw new ArgumentException("Rank not 1");
                }

                text1 = string.Join(Delimiter, SourceArray);
            } catch (Exception exception1) {
                throw exception1;
            }

            return text1;
        }

        private static bool IsArrayEmpty(Array ary) {
            if (ary == null) {
                return true;
            }

            return (ary.Length == 0);
        }

        public static string[] Split(string Expression, string Delimiter /* = " " */, int Limit /* = -1 */, StringCompareMethod Compare /* = 0 */) {
            string[] textArray1;
            try {
                int num2;
                if ((Expression == null) || (Expression.Length == 0)) {
                    return new string[1] { "" };
                }

                if (Limit == -1) {
                    Limit = Expression.Length + 1;
                }

                if (Delimiter == null) {
                    num2 = 0;
                } else {
                    num2 = Delimiter.Length;
                }

                if (num2 == 0) {
                    return new string[1] { Expression };
                }

                textArray1 = SplitHelper(Expression, Delimiter, Limit, (int)Compare);
            } catch (Exception exception1) {
                throw exception1;
            }

            return textArray1;
        }

        private static string[] SplitHelper(string sSrc, string sFind, int cMaxSubStrings, int Compare) {
            CompareInfo info1;
            int num2 = 0;
            CompareOptions options1;
            int num3;
            int num5 = 0;
            int num6 = 0;
            if (sFind == null) {
                num3 = 0;
            } else {
                num3 = sFind.Length;
            }

            if (sSrc == null) {
                num6 = 0;
            } else {
                num6 = sSrc.Length;
            }

            if (num3 == 0) {
                return new string[1] { sSrc };
            }

            if (num6 == 0) {
                return new string[1] { sSrc };
            }

            int num1 = 20;
            if (num1 > cMaxSubStrings) {
                num1 = cMaxSubStrings;
            }

            string[] textArray1 = new string[num1 + 1];
            if (Compare == 0) {
                options1 = CompareOptions.Ordinal;
                info1 = m_InvariantCompareInfo;
            } else {
                info1 = Thread.CurrentThread.CurrentCulture.CompareInfo;
                options1 = CompareOptions.IgnoreWidth | (CompareOptions.IgnoreKanaType | CompareOptions.IgnoreCase);
            }

            while (num5 < num6) {
                string text1;
                int num4 = info1.IndexOf(sSrc, sFind, num5, (int)(num6 - num5), options1);
                if ((num4 == -1) || ((num2 + 1) == cMaxSubStrings)) {
                    text1 = sSrc.Substring(num5);
                    if (text1 == null) {
                        text1 = "";
                    }

                    textArray1[num2] = text1;
                    break;
                }

                text1 = sSrc.Substring(num5, num4 - num5);
                if (text1 == null) {
                    text1 = "";
                }

                textArray1[num2] = text1;
                num5 = num4 + num3;
                num2++;
                if (num2 > num1) {
                    num1 += 20;
                    if (num1 > cMaxSubStrings) {
                        num1 = cMaxSubStrings + 1;
                    }

                    textArray1 = (string[])CopyArray((Array)textArray1, new string[num1 + 1]);
                }

                textArray1[num2] = "";
                if (num2 == cMaxSubStrings) {
                    text1 = sSrc.Substring(num5);
                    if (text1 == null) {
                        text1 = "";
                    }

                    textArray1[num2] = text1;
                    break;
                }
            }

            if ((num2 + 1) == textArray1.Length) {
                return textArray1;
            }

            return (string[])CopyArray((Array)textArray1, new string[num2 + 1]);
        }

        public static Array CopyArray(Array arySrc, Array aryDest) {
            if (arySrc != null) {
                int num2 = arySrc.Length;
                if (num2 == 0) {
                    return aryDest;
                }

                if (aryDest.Rank != arySrc.Rank) {
                    throw new InvalidCastException("");
                }

                int num9 = aryDest.Rank - 2;
                for (int num1 = 0; num1 <= num9; num1++) {
                    if (aryDest.GetUpperBound(num1) != arySrc.GetUpperBound(num1)) {
                        throw new ArrayTypeMismatchException("");
                    }
                }

                if (num2 > aryDest.Length) {
                    num2 = aryDest.Length;
                }

                if (arySrc.Rank > 1) {
                    int num4 = arySrc.Rank;
                    int num7 = arySrc.GetLength(num4 - 1);
                    int num6 = aryDest.GetLength(num4 - 1);
                    if (num6 != 0) {
                        int num5 = Math.Min(num7, num6);
                        int num8 = (arySrc.Length / num7) - 1;
                        for (int num3 = 0; num3 <= num8; num3++) {
                            Array.Copy(arySrc, (int)(num3 * num7), aryDest, (int)(num3 * num6), num5);
                        }
                    }

                    return aryDest;
                }

                Array.Copy(arySrc, aryDest, num2);
            }

            return aryDest;
        }

        #endregion "VBReplace"

        private static ResourceManager __manager;

        public static ResourceManager GetResourceManager() {
            if (__manager != null) return __manager;

            if (SysInfo.IsTelB) {
                string _appLang = "zh-SG";
                Thread.CurrentThread.CurrentCulture = CultureInfo.CreateSpecificCulture(_appLang);
                Thread.CurrentThread.CurrentUICulture = CultureInfo.CreateSpecificCulture(_appLang);
            }

            __manager = new ResourceManager(typeof(Resources.Lang)) { IgnoreCase = true };
            return __manager;
        }

        public static string GetLangByKey(string key) {
            return GetResourceManager().GetString(key) ?? key;
        }

        /// <summary>
        /// wFieldName如果沒有找到，會轉為txtFieldName再找
        /// </summary>
        /// <param name="key"></param>
        /// <returns></returns>
        public static string GetLangBySimilarKey(string key) {
            string _lang = GetResourceManager().GetString(key);
            if (_lang == null && key.StartsWith("w")) {
                string _txtKey = "txt" + key.Substring(1, key.Length - 1);
                _lang = GetResourceManager().GetString(_txtKey) ?? key;
            }
            return _lang;
        }

        //from AgentDtl
        public static string GetLoginInfoCtrlParam(string pItemCode, string pLineGrp) {
            if (!string.IsNullOrEmpty(pLineGrp)) {
                pItemCode = pItemCode + "_" + pLineGrp;
            }

            if (!CompControlDict.Keys.Contains(pItemCode))
                return "";
            else
                return CompControlDict[pItemCode].ToString();
        }

        private static Dictionary<string, string> _compControlDict = new Dictionary<string, string>();

        public static Dictionary<string, string> CompControlDict {
            get { return _compControlDict; }
            set {
                _compControlDict = value;
            }
        }

        /// <summary>
        /// 獲取對象的屬性值
        /// </summary>
        /// <param name="obj">被獲取的對象</param>
        /// <param name="propertyName">屬性名稱</param>
        /// <returns>返回屬性</returns>
        public static object GetObjProperty(object obj, string propertyName) {
            try {
                return obj.GetType().GetProperty(propertyName).GetValue(obj, null);
            } catch (Exception) {
                return null;
            }
        }

        public static void GetPeriodCodeInYearMth(string pPeriodCodeIn, ref string pYear, ref string pMonth) {
            string[] _ary = pPeriodCodeIn.Trim().Split("_".ToArray(), StringSplitOptions.RemoveEmptyEntries);
            if (_ary.Count() == 3) {
                pYear = _ary[1].Substring(0, 4);
                pMonth = _ary[1].Substring(4, 2);
            }
        }

        public static string GetPeriodCodeInYearMth(string pPeriodCodeIn) {
            string _year = string.Empty;
            string _month = string.Empty;
            GetPeriodCodeInYearMth(pPeriodCodeIn, ref _year, ref _month);
            return _year + _month;
        }

        public static string GetConfigValue(string pName) {
            string _rtn = string.Empty;
            if (System.Configuration.ConfigurationManager.AppSettings[pName] != null) {
                _rtn = System.Configuration.ConfigurationManager.AppSettings[pName].ToString();
            }
            return _rtn;
        }

        public static WPFClientSetting GetClientSetting(string pEndPointAddress) {
            string __settingFilePath = AppDomain.CurrentDomain.BaseDirectory + "setting.xml";
            WPFClientSetting _rtn = new WPFClientSetting();

            XmlSerializer serializer = new XmlSerializer(typeof(SettingLst));
            if (!System.IO.File.Exists(__settingFilePath)) {
                SetClientSetting(_rtn);
                return _rtn;
            }

            string _settingXML = System.IO.File.ReadAllText(__settingFilePath);
            using (StringReader reader = new StringReader(_settingXML)) {
                SettingLst _settingLst = (SettingLst)(serializer.Deserialize(reader));
                _rtn.TelExtNo = _settingLst.Items.Select(s => s.TelExtNo).FirstOrDefault();
                var _qEndPoint = _settingLst.Items.Where(q => q.WCFEndPoint == pEndPointAddress);
                if (_qEndPoint.Any()) {
                    _rtn = _qEndPoint.FirstOrDefault();
                } else {
                    _rtn.WCFEndPoint = pEndPointAddress;
                    _rtn.IsCounter = "N";
                }
            }
            return _rtn;
        }

        public static void SetClientSetting(WPFClientSetting pSetting) {
            string __settingFilePath = AppDomain.CurrentDomain.BaseDirectory + "setting.xml";
            SettingLst _settingLst = new SettingLst();

            XmlSerializer serializer = new XmlSerializer(typeof(SettingLst));

            if (!File.Exists(__settingFilePath)) {
                FileStream _fsCreate = File.Create(__settingFilePath);
                _fsCreate.Close();
            } else {
                string _settingXML = File.ReadAllText(__settingFilePath);
                using (StringReader reader = new StringReader(_settingXML)) {
                    _settingLst = (SettingLst)(serializer.Deserialize(reader));
                    var _qEndPoint = _settingLst.Items.Where(q => q.WCFEndPoint == pSetting.WCFEndPoint);
                    if (_qEndPoint.Any()) {
                        int _indexExists = _settingLst.Items.IndexOf(_qEndPoint.FirstOrDefault());
                        if (_indexExists != -1)
                            _settingLst.Items[_indexExists] = pSetting;
                    } else {
                        _settingLst.Items.Add(pSetting);
                    }
                }
            }

            // clean up text file before save
            File.WriteAllText(__settingFilePath, String.Empty);

            FileStream _xmlFile = File.OpenWrite(__settingFilePath);
            serializer.Serialize(_xmlFile, _settingLst);
            _xmlFile.Close();

            //grant setting.xml to everyone
            DirectoryInfo dInfo = new DirectoryInfo(__settingFilePath);
            DirectorySecurity dSecurity = dInfo.GetAccessControl();
            dSecurity.AddAccessRule(new FileSystemAccessRule(new SecurityIdentifier(WellKnownSidType.WorldSid, null), FileSystemRights.FullControl, InheritanceFlags.ObjectInherit | InheritanceFlags.ContainerInherit, PropagationFlags.NoPropagateInherit, AccessControlType.Allow));
            dInfo.SetAccessControl(dSecurity);
        }

        static public IEnumerable<T> GetVisualDescendants<T>(this DependencyObject pItem) where T : DependencyObject {
            for (int i = 0; i < VisualTreeHelper.GetChildrenCount(pItem); ++i) {
                DependencyObject child = VisualTreeHelper.GetChild(pItem, i);
                if (typeof(T) == (child.GetType())) {
                    yield return (T)child;
                }

                foreach (T descendant in GetVisualDescendants<T>(child)) {
                    yield return descendant;
                }
            }
        }

        public static IEnumerable<T> FindVisualChildren<T>(DependencyObject depObj) where T : DependencyObject {
            if (depObj != null) {
                for (int i = 0; i < VisualTreeHelper.GetChildrenCount(depObj); i++) {
                    DependencyObject child = VisualTreeHelper.GetChild(depObj, i);
                    if (child != null && child is T) {
                        yield return (T)child;
                    }

                    foreach (T childOfChild in FindVisualChildren<T>(child)) {
                        yield return childOfChild;
                    }
                }
            }
        }

        public static char ParseActionType(Global.Constants.ActionType type) {
            return type.ToString().ToCharArray()[0];
        }

        public static System.Drawing.Size GetImageSize(byte[] bytes) {
            using (var stream = new MemoryStream(bytes)) {
                var image = System.Drawing.Image.FromStream(stream);
                return image.Size;
            }
        }

        public static System.Drawing.Image ScaleImage(System.Drawing.Image image, int maxWidth, int maxHeight) {
            var ratioX = (double)maxWidth / image.Width;
            var ratioY = (double)maxHeight / image.Height;
            var ratio = Math.Min(ratioX, ratioY);

            var newWidth = (int)(image.Width * ratio);
            var newHeight = (int)(image.Height * ratio);

            var newImage = new System.Drawing.Bitmap(newWidth, newHeight);

            using (var graphics = System.Drawing.Graphics.FromImage(newImage))
                graphics.DrawImage(image, 0, 0, newWidth, newHeight);

            return newImage;
        }

        public static System.Drawing.Image GetImageFrmByte(byte[] bytes) {
            System.Drawing.Image img;
            using (MemoryStream ms = new MemoryStream(bytes)) {
                img = System.Drawing.Image.FromStream(ms, true);
            }
            return img;
        }
        public static byte[] ImageToByteArray(System.Drawing.Image imageIn) {
            MemoryStream ms = new MemoryStream();
            imageIn.Save(ms, System.Drawing.Imaging.ImageFormat.Jpeg);
            return ms.ToArray();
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



        public static byte[] ResampleJPG2(byte[] jpgByteAry, double maxHeight, double maxWidth) {
            byte[] _rtn = jpgByteAry;
            // Format is automatically detected though can be changed.
            ISupportedImageFormat _format = new JpegFormat { Quality = 70 };
            ResizeLayer _sizeLayer = new ResizeLayer(new System.Drawing.Size((int)maxWidth, (int)maxHeight));
            _sizeLayer.ResizeMode = ImageProcessor.Imaging.ResizeMode.Stretch;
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


        public static Tuple<int, int> GetImageInfoForRendering(string imageFilePath) {
            try {
                using (var s = File.OpenRead(imageFilePath)) {
                    JpegBitmapDecoder decoder = new JpegBitmapDecoder(s, BitmapCreateOptions.None, BitmapCacheOption.None);
                    var frame = decoder.Frames.First();

                    // Store image width and height for following rendering
                    return new Tuple<int, int>(frame.PixelWidth, frame.PixelHeight);
                }
            } catch {
                return new Tuple<int, int>(0, 0);
            }
        }

        public static BitmapSource AddWatermark(BitmapSource image, string watermarkText, Color? pColor) {
            if (pColor == null) pColor = Color.FromArgb(30, 0, 0, 0);
            Brush _textColor = new SolidColorBrush(pColor.Value);

            // 計算斜邊長, 用作計算font size, 行距, repeat watermark 長度
            double _lineLenght = Math.Sqrt(Math.Pow(image.Width, 2) + Math.Pow(image.Height, 2));
            double _emSize = (_lineLenght / 48) * (96.0 / 72.0);
            double _interval = _lineLenght / 8;

            // 用作計算單一watermark text lenght
            var _orgText = new FormattedText(
                watermarkText,
                CultureInfo.InvariantCulture,
                FlowDirection.LeftToRight,
                new Typeface("微軟正黑體"),
                _emSize,
                _textColor);

            var _rtnStr = watermarkText;
            var _visual = new DrawingVisual();
            var _rt = new RotateTransform(45.0, image.Width / 2, image.Height / 2);

            // 產生repeat watermark內容
            for (double i = 0; i <= _lineLenght; i = i + _orgText.Width) {
                _rtnStr += " " + watermarkText;
            }

            // repeated content watermark
            var _fullText = new FormattedText(
                _rtnStr,
                CultureInfo.InvariantCulture,
                FlowDirection.LeftToRight,
                new Typeface("微軟正黑體"),
                _emSize,
                _textColor);

            // 開始位置為Image以外, 以便在45度時cover 全張Image
            var _startLocation = new Point(-_orgText.Width, -_interval);

            using (var drawingContext = _visual.RenderOpen()) {
                drawingContext.DrawImage(image, new Rect(0, 0, image.Width, image.Height));
                drawingContext.PushTransform(_rt);

                // 產生多行watermark
                for (double h = 0; h <= _lineLenght; h = h + _interval) {
                    drawingContext.DrawText(_fullText, _startLocation);

                    _startLocation.Y += _interval;
                }
            }

            var _bitmap = new RenderTargetBitmap(image.PixelWidth, image.PixelHeight,
                                                image.DpiX, image.DpiY, PixelFormats.Default);
            _bitmap.Render(_visual);
            return _bitmap;
        }

        public static QRCode StringToQRCode(string str) {
            QRCodeGenerator qrGenerator = new QRCodeGenerator();
            QRCodeData qrCodeData = qrGenerator.CreateQrCode(str, QRCodeGenerator.ECCLevel.Q);
            return new QRCode(qrCodeData);
        }

        public static string GetLocalIPAddress() {
            string _IPv4Pattern = @"\A(25[0-5]|2[0-4]\d|[0-1]?\d?\d)(\.(25[0-5]|2[0-4]\d|[0-1]?\d?\d)){3}\z";
            // prefer local are connection ip first
            var _niLst = System.Net.NetworkInformation.NetworkInterface.GetAllNetworkInterfaces().Where(q => q.NetworkInterfaceType == System.Net.NetworkInformation.NetworkInterfaceType.Ethernet).ToList();

            var _localAreaNetworkLst = _niLst.Where(q => q.Name.Equals("Local Area Connection") || q.Name.Equals(Resources.Lang.txtLocalAreaNetwork));
            if (_localAreaNetworkLst.Any()) {
                _niLst = _localAreaNetworkLst.ToList();
            }

            foreach (var i in _niLst) {
                foreach (var a in i.GetIPProperties().UnicastAddresses) {
                    if (Regex.IsMatch(a.Address.ToString(), _IPv4Pattern)) {
                        return a.Address.ToString();
                    }
                }
            }

            throw new Exception("No network adapters with an IPv4 address in the system!");
        }

        public static List<T> ImportFromExcelWithModelDesc<T>(string file) {
            List<T> _rtnLst = new List<T>();

            try {
                string strConn = "Provider=Microsoft.ACE.OLEDB.12.0;Data Source=" + file + "; Extended Properties=\"Excel 12.0;HDR=YES;IMEX=0\"";
                //OleDbConnection conn = new OleDbConnection(strConn);
                using (OleDbConnection conn = new OleDbConnection(strConn)) {

                    conn.Open();
                    string sheet1 = conn.GetSchema("Tables").Rows[0]["TABLE_NAME"].ToString();
                    OleDbCommand oconn = new OleDbCommand("select * from [" + sheet1 + "]", conn);

                    OleDbDataReader myReader = oconn.ExecuteReader(CommandBehavior.CloseConnection);

                    Type target = typeof(T);

                    var d = from source in target.GetMembers().ToList()
                            where source.MemberType == MemberTypes.Property
                            select source;

                    List<MemberInfo> members = d.Where(memberInfo => d.Select(c => c.Name).ToList().Contains(memberInfo.Name)).ToList();

                    PropertyInfo propertyInfo;
                    object value;

                    var cols = myReader.GetSchemaTable().Rows.OfType<DataRow>().Select(row => row["ColumnName"].ToString()).ToList();

                    while (myReader.Read()) {
                        var obj = Activator.CreateInstance(target, false);

                        foreach (var memberInfo in members) {
                            propertyInfo = typeof(T).GetProperty(memberInfo.Name);

                            var attributeArr = propertyInfo.GetCustomAttributes(typeof(DescriptionAttribute), true);
                            if (attributeArr == null || attributeArr.Length == 0) continue;

                            var attribute = attributeArr[0];
                            var description = (DescriptionAttribute)attribute;
                            var text = description.Description;

                            if (string.IsNullOrEmpty(text)) continue;

                            if (!cols.Contains(text)) {
                                throw new Exception(string.Format("The Column Name \"{0}\" does not match any of the Property's Description", text));
                            }

                            if (DBNull.Value == myReader[text] || myReader[text] == null) {
                                propertyInfo.SetValue(obj, null, null);
                            } else {
                                value = Convert.ChangeType(myReader[text], propertyInfo.PropertyType);
                                propertyInfo.SetValue(obj, value, null);
                            }
                        }

                        _rtnLst.Add((T)obj);
                    }

                    conn.Close();
                }
            } catch (Exception) {
                throw;
            }

            return _rtnLst;

        }

        private static readonly Dummy _dummy = new Dummy();

        private class Dummy : DependencyObject {
            public static readonly DependencyProperty ValueProperty =
                DependencyProperty.Register("Value", typeof(object), typeof(Dummy), new UIPropertyMetadata(null));
        }

        public static void GetCalendarDate(DateTime datetime, ref DateTime startDateTime, ref DateTime endDateTime) {
            if (datetime == null) {
                return;
            }

            DateTime _dateBegin = new DateTime(datetime.Year, datetime.Month, 1);
            DateTime _dateEnd = _dateBegin.AddMonths(1).AddDays(-1);
            startDateTime = _dateBegin;
            endDateTime = _dateEnd;

            int _dayOfWeekBegin = Convert.ToInt32(_dateBegin.DayOfWeek);
            int _dayOfWeekEnd = Convert.ToInt32(_dateEnd.DayOfWeek);

            if (_dayOfWeekBegin > 0) {
                startDateTime = _dateBegin.AddDays(-Convert.ToInt32(_dateBegin.DayOfWeek));
            }

            if (_dayOfWeekEnd < 6) {
                endDateTime = _dateEnd.AddDays(6 - Convert.ToInt32(_dateEnd.DayOfWeek));
            }
        }

        public static void GetCalendarWeekDate(DateTime datetime, ref DateTime startDateTime, ref DateTime endDateTime) {
            if (datetime == null) {
                return;
            }

            startDateTime = datetime.AddDays(-Convert.ToInt32(datetime.DayOfWeek));
            endDateTime = startDateTime.AddDays(6 - Convert.ToInt32(startDateTime.DayOfWeek));
        }

        public static void ConfigureCustomBinding<T>(ClientBase<T> client) where T : class {
            client.ClientCredentials.UserName.UserName = SysInfo.WCF_USERNAME;
            client.ClientCredentials.UserName.Password = SysInfo.WCF_PASSWORD;
        }

        public static void LoggingApiCall(string pIndexName, APICallLoggingModel pLog) {
            //if (System.Configuration.ConfigurationManager.AppSettings["ElasticSearchEndPoint"] != null) {
            //    string _elasticEndpoint = System.Configuration.ConfigurationManager.AppSettings["ElasticSearchEndPoint"].ToString();
            //    pIndexName = pIndexName.ToLower();

            //    //Sync to ElasticSearch Directly
            //    try {
            //        var _connectionPool = new SingleNodeConnectionPool(new Uri(_elasticEndpoint));
            //        var _connectionSettings = new ConnectionSettings(_connectionPool);
            //        _connectionSettings.RequestTimeout(new TimeSpan(0, 0, 0, 0, 300));
            //        var _client = new ElasticClient(_connectionSettings);
            //        var _rp = _client.IndexExists(pIndexName);

            //        if (_rp.IsValid && !_rp.Exists) {
            //            _client.CreateIndex(pIndexName);
            //        }

            //        _client.IndexAsync(pLog, i => i.Index(pIndexName));
            //    } catch (Exception ex) {
            //        Console.WriteLine(ex.Message);
            //    }
            //} else {
            //NLog
            Logger _logger = LogManager.GetLogger("requestApiLogger");

            LogEventInfo _thisEvent = new LogEventInfo(NLog.LogLevel.Trace, "", "");
            //_thisEvent.Properties["datetime"] = Utils.Now;
            _thisEvent.Properties["App"] = pLog.App;
            _thisEvent.Properties["ApiName"] = pLog.ApiName;
            _thisEvent.Properties["ClientIP"] = pLog.ClientIP;
            _thisEvent.Properties["ClientRequestTime"] = pLog.ClientRequestTime;
            _thisEvent.Properties["EndPoint"] = pLog.EndPoint;
            _thisEvent.Properties["RequestTime"] = pLog.RequestTimeUTC;
            _thisEvent.Properties["RequestBody"] = pLog.RequestBody;
            _thisEvent.Properties["ResponseStatus"] = pLog.ResponseStatus;
            _thisEvent.Properties["ResponseTime"] = pLog.ResponseTimeUTC;
            _thisEvent.Properties["ResponseBody"] = pLog.ResponseBody;
            _thisEvent.Properties["UserRID"] = pLog.UserRID;
            _thisEvent.Properties["Direction"] = pLog.Direction;
            _thisEvent.Properties["DurationMS"] = pLog.DurationMS;

            _logger.Log(_thisEvent);
            //}
        }

        public static string ToSMSLvl3Tag(this string str, string format = "<wtxt{0}>") {
            return string.Format(format, str);
        }

        public static string GetSMSMaskClientName(string pName, bool pIsCust = false) {
            string rtn = "";
            string replaceStr = "";
            int _SpaceInt = 0;
            if (string.IsNullOrEmpty(pName)) {
                pName = "";
                return pName;
            }
            if (pName.Contains("&#&")) {
                return pName;
            } else {
                //if (Regex.IsMatch(pName, "^[a-zA-Z0-9]*$")) {
                if (pName.Contains(" ")) {
                    _SpaceInt = pName.IndexOf(" ");
                } else if (pIsCust) {
                    _SpaceInt = pName.Length - 1;
                } else {
                    _SpaceInt = 1;
                }
                if (_SpaceInt > 0) {
                    rtn = pName.Substring(0, _SpaceInt);

                    char[] replaceStrAr = pName.Substring(_SpaceInt).ToArray();
                    foreach (char str in replaceStrAr) {
                        replaceStr += str != ' ' ? "*" : " ";
                    }
                } else {
                    rtn = pName;
                }

                rtn += replaceStr;
                return "&#&" + pName + "&#&&*&" + rtn + "&*&";
            }
        }

        public static string GetSMSMaskTransferRemark(string pRemark) {
            string rtn = "";
            int indexOfGroup = 0;
            int indexOfNameStart = 0;
            int NameLength = 0;
            int startSearchIndex = 0;
            int lastSearchIndex = 0;
            string OrgName = "";
            string maskName = "";

            if (!string.IsNullOrEmpty(pRemark)) {
                if (pRemark.Contains("轉帳至")) {
                    pRemark = pRemark.Replace("]", "$]");
                    pRemark = pRemark.Replace("[", "[$");
                    while (pRemark.Contains("[$")) {
                        startSearchIndex = pRemark.LastIndexOf("[$");
                        lastSearchIndex = pRemark.LastIndexOf("$]");
                        indexOfNameStart = pRemark.LastIndexOfAny("0123456789".ToCharArray(), lastSearchIndex) + 1;
                        NameLength = lastSearchIndex - indexOfNameStart;
                        OrgName = pRemark.Substring(indexOfNameStart, NameLength);
                        maskName = GetSMSMaskClientName(OrgName);
                        pRemark = pRemark.Remove(lastSearchIndex, 1);
                        pRemark = pRemark.Remove(startSearchIndex + 1, 1);
                        if (OrgName.Length > 0) {
                            pRemark = pRemark.Replace(OrgName, maskName);
                        }
                    }
                    rtn = pRemark;
                } else if (pRemark.Contains("轉入")) {
                    indexOfNameStart = pRemark.LastIndexOfAny("0123456789".ToCharArray()) + 2;
                    NameLength = pRemark.LastIndexOf("]") - indexOfNameStart;
                    OrgName = pRemark.Substring(indexOfNameStart, NameLength);
                    maskName = GetSMSMaskClientName(OrgName);
                    rtn = pRemark.Replace(OrgName, maskName);
                } else {
                    rtn = pRemark;
                }
            }
            return rtn;
        }
    }
}
