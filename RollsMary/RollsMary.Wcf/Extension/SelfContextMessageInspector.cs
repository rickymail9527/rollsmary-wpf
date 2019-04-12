using RollsMary.Data;
using RollsMary.Data.Helpers;
using System;
using System.IO;
using System.Runtime.Serialization.Json;
using System.ServiceModel;
using System.ServiceModel.Channels;
using System.ServiceModel.Dispatcher;
using System.Text;
using System.Xml;

namespace RollsMary.Wcf.Extension {

    public class SelfContextMessageInspector : IDispatchMessageInspector {

        public object AfterReceiveRequest(ref Message request, IClientChannel channel, InstanceContext instanceContext) {
            Uri requestUri = request.Headers.To;
            SelfContext _slefContext = new SelfContext();
            RemoteEndpointMessageProperty _remotEndpoint = request.Properties[RemoteEndpointMessageProperty.Name] as RemoteEndpointMessageProperty;
            HttpRequestMessageProperty httpReq = (HttpRequestMessageProperty)request.Properties[HttpRequestMessageProperty.Name];

            string isCheckIp = System.Configuration.ConfigurationManager.AppSettings["isCheckIp"];
            string ipAddress = System.Configuration.ConfigurationManager.AppSettings["ipAddress"];

            string _clientIp = httpReq.Headers["X-Forwarded-For"];
            if (string.IsNullOrEmpty(_clientIp))
                _clientIp = _remotEndpoint.Address;

            string[] _splits = _clientIp.Split(':');
            if (_splits.Length > 0)
                _clientIp = _splits[0];

            string _urlPathQuery = String.Empty;
            _splits = requestUri.ToString().Split('/');
            if (_splits.Length > 0)
                _urlPathQuery = _splits[_splits.Length - 1];
            string _jsonMessage = String.Empty;

            /// request function has no parameter then request will be empty.
            if (!request.IsEmpty)
                _jsonMessage = this.MessageToString(ref request);

            string _returnMessage = DvnApiSec.CheckRequest(httpReq, _jsonMessage, _urlPathQuery);

            _slefContext.CheckRequest = false;
            _slefContext.Ip = _clientIp;
            if (_returnMessage.Equals(ResultMsg.OK.ToString())) {
                if (isCheckIp.ToLower().Equals(true.ToString().ToLower())) {
                    if (ipAddress.Contains(_clientIp))
                        _slefContext.CheckRequest = true;
                }
                else
                    _slefContext.CheckRequest = true;
            }

            OperationContext.Current.Extensions.Add(_slefContext);

            if (DvnApiSec.ISTEST.ToLower().Equals(true.ToString().ToLower())) {
                //string messageFileName = string.Format("{0}Logserver{1:000}_Incoming.txt", "C:/", "1");
                //using (StreamWriter sw = File.CreateText(messageFileName))
                //{
                //    sw.WriteLine("{0} {1} {2}", httpReq.Method, _remotEndpoint.Address, requestUri);
                //    foreach (var header in httpReq.Headers.AllKeys)
                //    {
                //        sw.WriteLine("{0}: {1}", header, httpReq.Headers[header]);
                //    }
                //    sw.WriteLine();
                //    sw.WriteLine("{0}: {1}", "_urlPathQuery", _urlPathQuery);

                //    sw.WriteLine();
                //    sw.WriteLine(_jsonMessage);
                //}
                _slefContext.CheckRequest = true;
            }

            string _message = httpReq.Method + " " + requestUri.ToString();

            foreach (var header in httpReq.Headers.AllKeys) {
                _message += " " + header + httpReq.Headers[header];
            }

            _message += " " + _jsonMessage;
            _message += " " + AcsUtils.getMD5Hash(_jsonMessage);
            _message += " " + AcsUtils.getSignature(string.Format("{0},{1},{2}", httpReq.Headers["If-Modified-Since"], _urlPathQuery, AcsUtils.getMD5Hash(_jsonMessage)), "dvnpassword");
            _slefContext.Ip += "|| " + _message;

            return requestUri;
        }

        public void BeforeSendReply(ref Message reply, object correlationState) {
            OperationContext.Current.Extensions.Remove(SelfContext.Current);
        }

        private string MessageToString(ref Message message) {
            WebContentFormat messageFormat = this.GetMessageContentFormat(message);
            MemoryStream ms = new MemoryStream();
            XmlDictionaryWriter writer = null;
            switch (messageFormat) {
                case WebContentFormat.Default:
                case WebContentFormat.Xml:
                    writer = XmlDictionaryWriter.CreateTextWriter(ms);
                    break;

                case WebContentFormat.Json:
                    writer = JsonReaderWriterFactory.CreateJsonWriter(ms);
                    break;

                case WebContentFormat.Raw:
                    // special case for raw, easier implemented separately
                    return this.ReadRawBody(ref message);
            }

            message.WriteMessage(writer);
            writer.Flush();
            string messageBody = Encoding.UTF8.GetString(ms.ToArray());

            // Here would be a good place to change the message body, if so desired.
            // now that the message was read, it needs to be recreated.
            ms.Position = 0;

            // if the message body was modified, needs to reencode it, as show below
            // ms = new MemoryStream(Encoding.UTF8.GetBytes(messageBody));

            XmlDictionaryReader reader;
            if (messageFormat == WebContentFormat.Json) {
                reader = JsonReaderWriterFactory.CreateJsonReader(ms, XmlDictionaryReaderQuotas.Max);
            }
            else {
                reader = XmlDictionaryReader.CreateTextReader(ms, XmlDictionaryReaderQuotas.Max);
            }

            Message newMessage = Message.CreateMessage(reader, int.MaxValue, message.Version);
            newMessage.Properties.CopyProperties(message.Properties);
            message = newMessage;

            return messageBody;
        }

        private string ReadRawBody(ref Message message) {
            XmlDictionaryReader bodyReader = message.GetReaderAtBodyContents();
            bodyReader.ReadStartElement("Binary");
            byte[] bodyBytes = bodyReader.ReadContentAsBase64();
            string messageBody = Encoding.UTF8.GetString(bodyBytes);

            // Now to recreate the message
            MemoryStream ms = new MemoryStream();
            XmlDictionaryWriter writer = XmlDictionaryWriter.CreateBinaryWriter(ms);
            writer.WriteStartElement("Binary");
            writer.WriteBase64(bodyBytes, 0, bodyBytes.Length);
            writer.WriteEndElement();
            writer.Flush();
            ms.Position = 0;
            XmlDictionaryReader reader = XmlDictionaryReader.CreateBinaryReader(ms, XmlDictionaryReaderQuotas.Max);
            Message newMessage = Message.CreateMessage(reader, int.MaxValue, message.Version);
            newMessage.Properties.CopyProperties(message.Properties);
            message = newMessage;

            return messageBody;
        }

        private WebContentFormat GetMessageContentFormat(Message message) {
            WebContentFormat format = WebContentFormat.Default;
            if (message.Properties.ContainsKey(WebBodyFormatMessageProperty.Name)) {
                WebBodyFormatMessageProperty bodyFormat;
                bodyFormat = (WebBodyFormatMessageProperty)message.Properties[WebBodyFormatMessageProperty.Name];
                format = bodyFormat.Format;
            }
            return format;
        }
    }
}