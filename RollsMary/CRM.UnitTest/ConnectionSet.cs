using System;
using System.Xml;
using System.ServiceModel;

namespace CRM.UnitTest
{
    public class ConnectionSet
    {
        public const int sanebutusablelimit = 2147483647;
        public static XmlDictionaryReaderQuotas myReaderQuotas = new XmlDictionaryReaderQuotas()
        {
            MaxDepth = sanebutusablelimit,
            MaxStringContentLength = sanebutusablelimit,
            MaxArrayLength = sanebutusablelimit,
            MaxBytesPerRead = sanebutusablelimit,
            MaxNameTableCharCount = sanebutusablelimit
        };
        public static WSHttpBinding CertBaseBinding = new WSHttpBinding(SecurityMode.Message)
        {
            MaxReceivedMessageSize = sanebutusablelimit,
            MaxBufferPoolSize = sanebutusablelimit,
            SendTimeout = new TimeSpan(0, 10, 0),
            OpenTimeout = new TimeSpan(0, 10, 0),
            CloseTimeout = new TimeSpan(0, 10, 0),
            TextEncoding = System.Text.Encoding.UTF8,
            MessageEncoding = WSMessageEncoding.Mtom,
            ReaderQuotas = myReaderQuotas
        };
        public static EndpointAddress CRM_MasterEndpointAddress { get { return new EndpointAddress("http://localhost/CRM.Wcf/services/MasterService.svc"); } }
        public static EndpointAddress CRM_BookingEndpointAddress { get { return new EndpointAddress("http://localhost/CRM.Wcf/services/BookingService.svc"); } }
        public static EndpointAddress CRM_ShareEndpointAddress { get { return new EndpointAddress("http://localhost/CRM.Wcf/services/ShareService.svc"); } }
        public static EndpointAddress RollsMary_BaseEndpointAddress { get { return new EndpointAddress("http://localhost/RollsMary.Wcf/Services/BaseService.svc"); } }

        public static string CertEncode = "AwAAAAEAAAAUAAAAD5ds3wO/O/D/qXDb2d8uSC/50LUgAAAAAQAAAAADAAAwggL8MIIB6KADAgECAhAyBX5RvhDZu0xU/iU1Sr30MAkGBSsOAwIdBQAwFzEVMBMGA1UEAxMMUm9sbHNNYXJ5V2NmMB4XDTE0MTIzMTE2MDAwMFoXDTQ5MTIzMTE2MDAwMFowFzEVMBMGA1UEAxMMUm9sbHNNYXJ5V2NmMIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAwvhWL99VFoZ/V7g1u70KMwmi5JkKFe59cg0uIPldB5xyfycxba2rEZpXBSfux6Jx/W0ehuUCR7zHP771h961tCqBqqa2pHdu7Cf6oqr3QEsjXX94CiET6Wln8s8MA0kRMDJSPZrrBb3uigubbkq09NdFW+NMxwraLNixz6SJ7lH3+g/taCPqVUJWGUWKBsrN7WSF6w70ByVND2CAxmhId7D9JxWsR1E5Qn73+Ql4+Gji4K8s3+JaPqAypmFJK8zRs3r5QrWbWjn2odohJG9TgiiIBPijkHQy8PXUhyFoGWO6xZJqwqrrFYjkxmZX/1EuvAwP2tQ8BfAL1wVLMgyFDwIDAQABo0wwSjBIBgNVHQEEQTA/gBBW7WD3R71CWmBNfWHKLh9NoRkwFzEVMBMGA1UEAxMMUm9sbHNNYXJ5V2NmghAyBX5RvhDZu0xU/iU1Sr30MAkGBSsOAwIdBQADggEBAJBUxjl7FBpvdEKORgRzGEaFbkZI+DTho0pJdKwZ9qbYt2qtXxuJoWk8w1ceCgheZDmLt3LWLqf0cO5C6Ij0qITG59PBHanQY9yTbTq8TugMbfjTfIdLr6gycicdvVjGPOXqanLdAJaJP7XTvJOQMGBdOVBvO1K6cttduV0iA7nmh53vxNAiLH6hnevXjwQm4MDetzOd9TABUTkQDLUTK3qH0GaD22IejOX9dxf8AEvPAyTIPTuDLJMDy+wqEPfAFF2due6cXZnJ9Av9tHFNhnitrukpgdGAeKz20fsLV6VrYG6hvADr3XtdhmbzUVkSXllYb7JImomGHeYDvSmRW9w=";

    }
}
