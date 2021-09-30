using NLog;
using System;
using System.Diagnostics;
using System.Linq;
using System.Net.Http;
using System.Text;
using System.Threading;
using System.Threading.Tasks;
using System.Web.Configuration;

namespace RollsMary.WebAPI.SUNKitchen {

    public abstract class MessageHandler : DelegatingHandler {

        protected override async Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken) {
            HttpResponseMessage _response = new HttpResponseMessage();

            string _serverURL = request.GetRequestContext().VirtualPathRoot;
            string _requestBody = "";
            DateTime _requestTime = DateTime.UtcNow.AddHours(8);
            string _responseStr = "";
            string _requestHeaderStr = "";

            double _durationInMS = 0;

            try {
                DateTime _startTime = DateTime.UtcNow.AddHours(8);
                string _logResponseAPI = WebConfigurationManager.AppSettings["MonitorAPIResponse"];
                var _corrId = string.Format("{0}{1}", DateTime.UtcNow.AddHours(8).Ticks, Thread.CurrentThread.ManagedThreadId);
                var _requestInfo = string.Format("{0} {1}", request.Method, request.RequestUri);

                var _requestMessage = await request.Content.ReadAsByteArrayAsync();

                await IncommingMessageAsync(_corrId, _requestInfo, _requestMessage);

                _response = await base.SendAsync(request, cancellationToken);

                byte[] responseMessage;

                if (_response.IsSuccessStatusCode && _response.Content != null)
                    responseMessage = await _response.Content.ReadAsByteArrayAsync();
                else
                    responseMessage = Encoding.UTF8.GetBytes(_response.ReasonPhrase);

                _responseStr = Encoding.UTF8.GetString(responseMessage);

                await OutgoingMessageAsync(_corrId, _requestInfo, responseMessage);

                Logger _logger = LogManager.GetLogger("requestLogger");
                LogEventInfo _thisEvent = new LogEventInfo(LogLevel.Trace, "", "");
                _thisEvent.Properties["start_datetime"] = _startTime;
                _thisEvent.Properties["end_datetime"] = DateTime.UtcNow.AddHours(8);
                _thisEvent.Properties["duration_ms"] = _durationInMS = DateTime.UtcNow.AddHours(8).Subtract(_startTime).TotalMilliseconds;
                _thisEvent.Properties["method"] = request.Method.Method;
                _thisEvent.Properties["url"] = request.RequestUri;
                _thisEvent.Properties["api_name"] = getApiName(request.RequestUri);
                _thisEvent.Properties["post_data"] = _requestBody = Encoding.UTF8.GetString(_requestMessage);

                var _headers = request.Headers;
                var _prefix = "";
                string[] _headersKeyArr = { "jwt", "Identity" };

                foreach (string _key in _headersKeyArr) {
                    if (_headers.Contains(_key)) {
                        _requestHeaderStr += _prefix + _key + ": " + _headers.GetValues(_key).First();
                        _prefix = "\r\n";
                    }
                }

                if (!string.IsNullOrEmpty(_logResponseAPI)) {
                    string[] _aryApiName = _logResponseAPI.Split(',');
                    foreach (string _a in _aryApiName) {
                        if (request.RequestUri.ToString().Contains(_a)) {
                            _thisEvent.Properties["response"] = Encoding.UTF8.GetString(responseMessage);
                            break;
                        }
                    }
                }

                _logger.Log(_thisEvent);
            } catch (Exception _ex) {
                _responseStr += "(" + _ex == null ? "" : ((_ex.Message == null ? "" : _ex.Message) + (_ex.InnerException == null ? "" : _ex.InnerException.Message == null ? "" : _ex.InnerException.Message)) + ")";
            } finally {
                // Log somewhere 
            }
            return _response;
        }

        protected abstract Task IncommingMessageAsync(string correlationId, string requestInfo, byte[] message);

        protected abstract Task OutgoingMessageAsync(string correlationId, string requestInfo, byte[] message);

        private string getApiName(Uri pUri) {
            string _rtnApiName = string.Empty;
            _rtnApiName = pUri.ToString() ?? "";
            if (_rtnApiName.IndexOf("?") >= 0) {
                _rtnApiName = _rtnApiName.Substring(0, _rtnApiName.IndexOf("?"));
            }
            _rtnApiName = _rtnApiName.Split('/').Last();

            return _rtnApiName;
        }
    }

    public class MessageLoggingHandler : MessageHandler {

        protected override async Task IncommingMessageAsync(string correlationId, string requestInfo, byte[] message) {
            await Task.Run(() =>
                Debug.WriteLine(string.Format("{0} - Request: {1}\r\n{2}", correlationId, requestInfo, Encoding.UTF8.GetString(message))));
        }

        protected override async Task OutgoingMessageAsync(string correlationId, string requestInfo, byte[] message) {
            await Task.Run(() =>
                Debug.WriteLine(string.Format("{0} - Response: {1}\r\n{2}", correlationId, requestInfo, Encoding.UTF8.GetString(message))));
        }
    }
}