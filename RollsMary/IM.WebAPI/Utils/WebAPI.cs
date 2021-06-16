using System.Configuration;

namespace IM.WebAPI.Utils {
    public static class WebAPI {
        private static readonly string __sunapi = ConfigurationManager.AppSettings["SunApiAddress"];

        public static void SendSunPeopleIMMessage(string pRequestNo, string pSender) {
            try {
                Http.Post($"{__sunapi}/ApiSUNVIP/v1/SendSunPeopleIMMessage", $"{{\"requestNo\":\"{pRequestNo}\", \"sender\":\"{pSender}\"}}");
            } catch { }
        }
    }
}