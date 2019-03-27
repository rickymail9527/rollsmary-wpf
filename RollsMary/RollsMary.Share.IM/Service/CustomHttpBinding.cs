using System.ServiceModel.Channels;

namespace RollsMary.Share.IM.Service {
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
