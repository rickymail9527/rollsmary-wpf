using System;
using System.ServiceModel;
using System.Xml;

namespace RollsMary.Share.Global {

    public class Params {

        /// <summary>
        /// 最小, 一般為Get一條記錄,而database記錄數比較小,暫定20s(millisecondsDelay 毫秒為單位)
        /// </summary>
        public const int DelayTimeShort = 20000;

        /// <summary>
        /// 一般，數據量相對比較小的List/Save時間不需要太長, database記錄數也不多，暫定30s (millisecondsDelay 毫秒為單位)
        /// </summary>
        public const int DelayTime = 30000;

        /// <summary>
        /// 超過一般，數據量相對比較多，或需要Save的時間比較長,斬定300s (millisecondsDelay 毫秒為單位)
        /// </summary>
        public const int DelayTimeLong = 300000;

        /// <summary>
        /// 需要非常長的時間，暫定600s(millisecondsDelay 毫秒為單位)
        /// </summary>
        public const int DelayTimeMax = 600000;

        /// <summary>
        /// QueProcs 部份, 運行 db query的時間要加大到 30 mins(經試，CommandTimeout單位是s)
        /// </summary>
        public const int DelayTimeQueProcs = 1900;
    }

    public class ConnectionSet {
        public const int sanebutusablelimit = 2147483647;
        public static XmlDictionaryReaderQuotas myReaderQuotas = new XmlDictionaryReaderQuotas() {
            MaxDepth = sanebutusablelimit,
            MaxStringContentLength = sanebutusablelimit,
            MaxArrayLength = sanebutusablelimit,
            MaxBytesPerRead = sanebutusablelimit,
            MaxNameTableCharCount = sanebutusablelimit
        };

        //private static CustomBinding __baseBinding = null;
        public static WSHttpBinding BaseBinding = new WSHttpBinding(SecurityMode.None) {
            MaxReceivedMessageSize = sanebutusablelimit,
            MaxBufferPoolSize = sanebutusablelimit,
            SendTimeout = new TimeSpan(0, 10, 0),
            OpenTimeout = new TimeSpan(0, 10, 0),
            CloseTimeout = new TimeSpan(0, 10, 0),
            TextEncoding = System.Text.Encoding.UTF8,
            MessageEncoding = WSMessageEncoding.Mtom,
            ReaderQuotas = myReaderQuotas
        };

        public static WSHttpBinding CertBaseBinding = new WSHttpBinding(SecurityMode.Message) {
            MaxReceivedMessageSize = sanebutusablelimit,
            MaxBufferPoolSize = sanebutusablelimit,
            SendTimeout = new TimeSpan(0, 10, 0),
            OpenTimeout = new TimeSpan(0, 10, 0),
            CloseTimeout = new TimeSpan(0, 10, 0),
            TextEncoding = System.Text.Encoding.UTF8,
            MessageEncoding = WSMessageEncoding.Mtom,
            ReaderQuotas = myReaderQuotas
        };

        //public static CustomBinding BaseBinding {
        //    get {
        //        try {
        //            if (__baseBinding == null) {
        //                Binding binding = new System.ServiceModel.WSHttpBinding();

        //                __baseBinding = new CustomBinding(binding);

        //                var _transportElement = __baseBinding.Elements.Find<HttpTransportBindingElement>();
        //                _transportElement.KeepAliveEnabled = false;
        //                _transportElement.MaxBufferPoolSize = 2147483647;
        //                _transportElement.MaxBufferSize = 2147483647;
        //                _transportElement.MaxReceivedMessageSize = 2147483647;
        //            }
        //        }
        //        catch (System.Exception _ex) {
        //            throw _ex;
        //        }
        //        return __baseBinding;
        //    }
        //}

        /* 轉用 app.config 中設定 */
        public static EndpointAddress BaseEndpointAddress { get { return new EndpointAddress(Global.SysInfo.STR_ENDPOINT + "BaseService.svc"); } }
        public static EndpointAddress BaseOpDbEndpointAddress { get { return new EndpointAddress(Global.SysInfo.OP_STR_ENDPOINT + "BaseOpDbService.svc"); } }
        public static EndpointAddress UpdateClientEndpointAddress { get { return new EndpointAddress(Global.SysInfo.UPDATETOOLS_ENDPOINT + "UpdateClientService.svc"); } }
        public static EndpointAddress CoreEndpointAddress { get { return new EndpointAddress(Global.SysInfo.STR_ENDPOINT + "CoreService.svc"); } }
        //public static EndpointAddress AgentEndpointAddress = new EndpointAddress(new Uri("http://localhost/RollsMary.Wcf/Services/AgentService.svc"), EndpointIdentity.CreateRsaIdentity("AwAAAAEAAAAUAAAAD5ds3wO/O/D/qXDb2d8uSC/50LUgAAAAAQAAAAADAAAwggL8MIIB6KADAgECAhAyBX5RvhDZu0xU/iU1Sr30MAkGBSsOAwIdBQAwFzEVMBMGA1UEAxMMUm9sbHNNYXJ5V2NmMB4XDTE0MTIzMTE2MDAwMFoXDTQ5MTIzMTE2MDAwMFowFzEVMBMGA1UEAxMMUm9sbHNNYXJ5V2NmMIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAwvhWL99VFoZ/V7g1u70KMwmi5JkKFe59cg0uIPldB5xyfycxba2rEZpXBSfux6Jx/W0ehuUCR7zHP771h961tCqBqqa2pHdu7Cf6oqr3QEsjXX94CiET6Wln8s8MA0kRMDJSPZrrBb3uigubbkq09NdFW+NMxwraLNixz6SJ7lH3+g/taCPqVUJWGUWKBsrN7WSF6w70ByVND2CAxmhId7D9JxWsR1E5Qn73+Ql4+Gji4K8s3+JaPqAypmFJK8zRs3r5QrWbWjn2odohJG9TgiiIBPijkHQy8PXUhyFoGWO6xZJqwqrrFYjkxmZX/1EuvAwP2tQ8BfAL1wVLMgyFDwIDAQABo0wwSjBIBgNVHQEEQTA/gBBW7WD3R71CWmBNfWHKLh9NoRkwFzEVMBMGA1UEAxMMUm9sbHNNYXJ5V2NmghAyBX5RvhDZu0xU/iU1Sr30MAkGBSsOAwIdBQADggEBAJBUxjl7FBpvdEKORgRzGEaFbkZI+DTho0pJdKwZ9qbYt2qtXxuJoWk8w1ceCgheZDmLt3LWLqf0cO5C6Ij0qITG59PBHanQY9yTbTq8TugMbfjTfIdLr6gycicdvVjGPOXqanLdAJaJP7XTvJOQMGBdOVBvO1K6cttduV0iA7nmh53vxNAiLH6hnevXjwQm4MDetzOd9TABUTkQDLUTK3qH0GaD22IejOX9dxf8AEvPAyTIPTuDLJMDy+wqEPfAFF2due6cXZnJ9Av9tHFNhnitrukpgdGAeKz20fsLV6VrYG6hvADr3XtdhmbzUVkSXllYb7JImomGHeYDvSmRW9w="));
        public static EndpointAddress AccountingEndpointAddress { get { return new EndpointAddress(Global.SysInfo.STR_ENDPOINT + "AccountingService.svc"); } }
        public static EndpointAddress AgentEndpointAddress { get { return new EndpointAddress(Global.SysInfo.STR_ENDPOINT + "AgentService.svc"); } }
        public static EndpointAddress MasterEndpointAddress { get { return new EndpointAddress(Global.SysInfo.STR_ENDPOINT + "MasterService.svc"); } }
        public static EndpointAddress ExpenseEndpointAddress { get { return new EndpointAddress(Global.SysInfo.STR_ENDPOINT + "ExpenseService.svc"); } }
        public static EndpointAddress CreditControlEndpointAddress { get { return new EndpointAddress(Global.SysInfo.STR_ENDPOINT + "CreditControlService.svc"); } }
        public static EndpointAddress StoreEndpointAddress { get { return new EndpointAddress(Global.SysInfo.STR_ENDPOINT + "StoreService.svc"); } }
        public static EndpointAddress ReportEndpointAddress { get { return new EndpointAddress(Global.SysInfo.STR_ENDPOINT + "ReportService.svc"); } }
        public static EndpointAddress RollingEndpointAddress { get { return new EndpointAddress(Global.SysInfo.STR_ENDPOINT + "RollingService.svc"); } }
        public static EndpointAddress BPlayEndpointAddress { get { return new EndpointAddress(Global.SysInfo.STR_ENDPOINT + "BPlayService.svc"); } }
        public static EndpointAddress EnquiryEndpointAddress { get { return new EndpointAddress(Global.SysInfo.STR_ENDPOINT + "EnquiryService.svc"); } }
        public static EndpointAddress MarkerEndpointAddress { get { return new EndpointAddress(Global.SysInfo.STR_ENDPOINT + "MarkerService.svc"); } }
        public static EndpointAddress PlaceEndpointAddress { get { return new EndpointAddress(Global.SysInfo.STR_ENDPOINT + "PlaceService.svc"); } }
        public static EndpointAddress SettlementEndpointAddress { get { return new EndpointAddress(Global.SysInfo.STR_ENDPOINT + "SettlementService.svc"); } }
        public static EndpointAddress IVREndpointAddress { get { return new EndpointAddress(Global.SysInfo.STR_ENDPOINT + "IVRService.svc"); } }
        public static EndpointAddress CRMBarEndpointAddress { get { return new EndpointAddress(Global.SysInfo.STR_ENDPOINT + "CRMBarService.svc"); } }
        public static EndpointAddress OperateEndpointAddress { get { return new EndpointAddress(Global.SysInfo.STR_ENDPOINT + "OperateService.svc"); } }

        public static EndpointAddress OthersEndpointAddress { get { return new EndpointAddress(Global.SysInfo.STR_ENDPOINT + "OthersService.svc"); } }
        public static EndpointAddress SMSOperateDbEndpointAddress { get { return new EndpointAddress(Global.SysInfo.OP_STR_ENDPOINT + "SMSOperateDbService.svc"); } }
        public static EndpointAddress SMSEndpointAddress { get { return new EndpointAddress(Global.SysInfo.STR_ENDPOINT + "SMSService.svc"); } }
        public static EndpointAddress ForeignEndpointAddress { get { return new EndpointAddress(Global.SysInfo.STR_ENDPOINT + "ForeignService.svc"); } }
        public static EndpointAddress TelebetEndpointAddress { get { return new EndpointAddress(Global.SysInfo.STR_ENDPOINT + "TelebetService.svc"); } }
        public static EndpointAddress CRMEndpointAddress { get { return new EndpointAddress(Global.SysInfo.STR_ENDPOINT + "CRMService.svc"); } }
        public static EndpointAddress EMIEndpointAddress { get { return new EndpointAddress(Global.SysInfo.STR_ENDPOINT + "EMIService.svc"); } }

        public static EndpointAddress MarketingEndpointAddress { get { return new EndpointAddress(Global.SysInfo.STR_ENDPOINT + "MarketingService.svc"); } }

        public static EndpointAddress PokerEndpointAddress { get { return new EndpointAddress(Global.SysInfo.STR_ENDPOINT + "PokerService.svc"); } }
        public static EndpointAddress VIPEndpointAddress { get { return new EndpointAddress(Global.SysInfo.STR_ENDPOINT + "VIPService.svc"); } }

        #region Operate
        public static EndpointAddress OperateDb_EndpointAddress { get { return new EndpointAddress(Global.SysInfo.OP_STR_ENDPOINT + "OperateDbService.svc"); } }

        #endregion

        #region CRM
        public static EndpointAddress CRM_AgentEndpointAddress { get { return new EndpointAddress(Global.SysInfo.CRM_STR_ENDPOINT + "AgentService.svc"); } }
        public static EndpointAddress CRM_BookingEndpointAddress { get { return new EndpointAddress(Global.SysInfo.CRM_STR_ENDPOINT + "BookingService.svc"); } }
        public static EndpointAddress CRM_MarketingEndpointAddress { get { return new EndpointAddress(Global.SysInfo.CRM_STR_ENDPOINT + "MarketingService.svc"); } }
        public static EndpointAddress CRM_MasterEndpointAddress { get { return new EndpointAddress(Global.SysInfo.CRM_STR_ENDPOINT + "MasterService.svc"); } }
        public static EndpointAddress CRM_OtherEndpointAddress { get { return new EndpointAddress(Global.SysInfo.CRM_STR_ENDPOINT + "OtherService.svc"); } }
        public static EndpointAddress CRM_ReportEndpointAddress { get { return new EndpointAddress(Global.SysInfo.CRM_STR_ENDPOINT + "ReportService.svc"); } }
        public static EndpointAddress CRM_FerryEndpointAddress { get { return new EndpointAddress(Global.SysInfo.CRM_STR_ENDPOINT + "FerryService.svc"); } }
        public static EndpointAddress CRM_ShareEndpointAddress { get { return new EndpointAddress(Global.SysInfo.CRM_STR_ENDPOINT + "ShareService.svc"); } }
        public static EndpointAddress CRM_ManagementEndpointAddress { get { return new EndpointAddress(Global.SysInfo.CRM_STR_ENDPOINT + "ManagementService.svc"); } }
        public static EndpointAddress CRM_InventoryEndpointAddress { get { return new EndpointAddress(Global.SysInfo.CRM_STR_ENDPOINT + "InventoryService.svc"); } }
        public static EndpointAddress CRM_IMEndpointAddress { get { return new EndpointAddress(Global.SysInfo.CRM_STR_ENDPOINT + "IMService.svc"); } }
        #endregion
    }
}