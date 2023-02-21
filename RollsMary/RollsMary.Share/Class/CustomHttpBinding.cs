using System.ServiceModel.Channels;

namespace RollsMary.Share.Class {
    public class CustomHttpBinding : CustomBinding {
        private readonly bool useHttps;
        //private readonly bool useBinaryEncoding;
        //private readonly bool useCompression;
        private readonly HttpTransportBindingElement transport;
        private readonly HttpsTransportBindingElement secureTransport;
        private readonly System.Xml.XmlDictionaryReaderQuotas readerQuotas;

        public CustomHttpBinding(bool isHttps) {
            useHttps = isHttps;
            var size = 2147483647;
            if (isHttps) {
                secureTransport = new HttpsTransportBindingElement();
                secureTransport.MaxReceivedMessageSize = size;
                secureTransport.MaxBufferSize = (int)size;
                secureTransport.MaxBufferPoolSize = size;
            } else {
                transport = new HttpTransportBindingElement();
                transport.MaxReceivedMessageSize = size;
                transport.MaxBufferSize = (int)size;
                transport.MaxBufferPoolSize = size;
            }


            readerQuotas = new System.Xml.XmlDictionaryReaderQuotas() {
                MaxArrayLength = size,
                MaxBytesPerRead = size,
                MaxDepth = size,
                MaxNameTableCharCount = size,
                MaxStringContentLength = size
            };
            //Fix 壓縮ZIP后,  頁面Client  Call Wcf連接超1 Min時 TimeOut的Error 2018-04-17
            SendTimeout = new System.TimeSpan(0, 10, 0);
            OpenTimeout = new System.TimeSpan(0, 10, 0);
            CloseTimeout = new System.TimeSpan(0, 10, 0);

            //MaxMessageSize = size;// 65536 * 64;
        }

        //public long MaxMessageSize {
        //    set {
        //        transport.MaxReceivedMessageSize = value;
        //        transport.MaxBufferSize = (int)value;
        //        transport.MaxBufferPoolSize = value;
        //    }
        //}

        public override BindingElementCollection CreateBindingElements() {
            BindingElement security;
            var bec = new BindingElementCollection();
            var encoding = new BinaryMessageEncodingBindingElement();
            encoding.CompressionFormat = CompressionFormat.GZip;
            encoding.ReaderQuotas = readerQuotas;
            if (useHttps) {
                security = SecurityBindingElement.CreateUserNameOverTransportBindingElement();
                bec.Add(security);
                bec.Add(encoding);
                bec.Add(secureTransport);
            } else {
                security = null;
                bec.Add(encoding);
                bec.Add(transport);
            }

            return bec;
            //return new BindingElementCollection(new[]
            //    {
            //    encoding,
            //    useHttps ? secureTransport: transport,
            //});
        }
    }
}
