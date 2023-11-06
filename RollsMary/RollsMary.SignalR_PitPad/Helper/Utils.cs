using System;
using System.Collections.Generic;
using System.Data;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Mail;
using System.Reflection;
using System.Text;
using System.Web;

namespace RollsMary.SignalR_PitPad.Helper {
    public static class Utils {
        public static void SendEmail(string pUsername, string pPassword) {
            //send email
            try {
                SendEmailByGmail(
                    pUsername,
                    pPassword,
                    "mark.yau@acsdev.net,rollex.support@acsdev.net,marco@alliance.hk",
                    "SignalR Error",
                    "Query notification last record idle 60 mins.");
            } catch (Exception ex) {
            }
        }

        public static void SendEmailByGmail(string pUsername, string pPassword, string pTo, string pSubject, string pBody) {
            MailAddress _fromAddress = new MailAddress(pUsername, "No-Reply-Rolling System");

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
                if (_message.To.Count > 0) {
                    smtp.Send(_message);

                    // WriteEventLog2(LogSourceType.Error, "Send msg"+_message);
                }
            } catch (Exception ex) {
                //WriteEventLog(LogSourceType.Error, "Outer Layer Enhandled Exception: " + ex.Message + Environment.NewLine + ex.StackTrace);
            }
        }

        public static List<T> DataTableToList<T>(this DataTable table) where T : class, new() {
            try {
                List<T> list = new List<T>();

                foreach (var row in table.AsEnumerable()) {
                    T obj = new T();

                    foreach (var prop in obj.GetType().GetProperties()) {
                        try {
                            PropertyInfo propertyInfo = obj.GetType().GetProperty(prop.Name);

                            Type _t = Nullable.GetUnderlyingType(propertyInfo.PropertyType) ?? propertyInfo.PropertyType;

                            if (row.Table.Columns.Contains(prop.Name)) {
                                object _safeValue = (row[prop.Name] == DBNull.Value) ? null : Convert.ChangeType(row[prop.Name], _t);
                                propertyInfo.SetValue(obj, _safeValue, null);
                            }
                        } catch {
                            continue;
                        }
                    }

                    list.Add(obj);
                }

                return list;
            } catch {
                return null;
            }
        }

        public static string PostDataToRESTSimple2(string endPoint, string paramters, int pTimeout = 5000) {
            string _responseStr = string.Empty;
            byte[] bytes = Encoding.UTF8.GetBytes(paramters);
            int _timeout = 0;
            _timeout = pTimeout;
            //int _cnt = 0;
            try {
                //_cnt++;
                HttpWebRequest request = CreateWebRequest_JSON(endPoint, bytes.Length);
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

        public static HttpWebRequest CreateWebRequest_JSON(string endPoint, Int32 contentLength) {
            var request = (HttpWebRequest)WebRequest.Create(endPoint);

            request.Method = "POST";
            request.ContentLength = contentLength;
            request.ContentType = "application/json";
            request.KeepAlive = true;
            request.Timeout = 5000;

            return request;
        }

        public static string CreateFormattedPostRequest(ICollection<KeyValuePair<string, string>> values) {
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
    }
}
