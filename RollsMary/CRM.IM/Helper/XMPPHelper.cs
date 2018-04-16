using CRM.IM.Service;
using Matrix;
using Matrix.Xmpp.Client;
using Matrix.Xmpp.Register;
using System.Collections;
using System.Configuration;
using System.Linq;

namespace CRM.IM.Helper {

    public class XMPPHelper {
        private static XmppClient __xmppClient = null;
        private static string __userid = null;
        private static string __server = "";
        private static int __port = 0;
        //private static TaskCompletionSource<bool> __tcs;
        private static readonly string __emailDomain = "acs.xmpp.com";

        private static Hashtable _chatForms = new Hashtable();

        /// <summary>
        /// 默認登錄密碼
        /// </summary>
        public static readonly string LoginKey = "123456";
        public static int Port {
            get { return __port; }
        }

        public static Hashtable ChatForms {
            get { return _chatForms; }
        }

        public static void SetLicense() {
            //            // request demo license here:
            //            // http://www.ag-software.net/matrix-xmpp-sdk/request-demo-license/
            //            string lic = @"eJxkkNtSwjAQhl/F8ZbR0qIWnDUjcmxBKQIeuIvNRgpNUtIEqE9vVTzf7Ozu
            //t4d/F4ZJjDLHg51IZX5xSJ+PcsXNlmo8Tz/QIYFIK2ZjEzAyMZYlCpzvDIwt
            //lSYxBXHB+fKhZXOjBGoCN1Qg6WxoaqlRGpz3GFpKZFQWnyBR8mAvBZxPBh1B
            //k5TkNMX88oeyY1YWfbCy+GvRLGPUYGeXJRrbpUe8qtuo1jwPnH8IgryNQhGj
            //bTlrH8Cb/d1fr5545V1/AEySZ0mN1Uiu15VFKs+eWtPWaoosicKwv/JxMNhO
            //2iz0lx6fb8LJbbPr6cJWZvahv2s0IzFGd82md7EtetxdiRquZVfV+SlX8S7Q
            //hX+1bd5ntXsZqgX3l1EneBg0VhEuRnzo+acbnDM5nlXGay/ein6dD7PwcWRf
            //7kR4gt2zAGM2zyLZCF3eM6NFjy8fh+z6Apxv3eDs301eBRA=";

            //            Matrix.License.LicenseManager.SetLicense(lic);


        }

        static XMPPHelper() {
            SetLicense();
            __server = GetWebConfigValue("XMPP_Server");
            __port = System.Convert.ToInt32(GetWebConfigValue("XMPP_Server_Port") == "" ? "5222" : GetWebConfigValue("XMPP_Server_Port"));
        }

        private static string GetWebConfigValue(string pName) {
            string _rtn = string.Empty;
            if (ConfigurationManager.AppSettings[pName] != null) {
                _rtn = ConfigurationManager.AppSettings[pName].ToString();
            }
            return _rtn;
        }

        public static Jid GetJid(string userid) {
            return new Jid(string.Format("{0}@{1}", userid, __server));
        }

        public static Jid GetRoomJid(string roomid) {
            return new Jid(string.Format("{0}@conference.{1}", roomid, __server));
        }

        public static string GetRoomStr(string roomid) {
            return string.Format("{0}@conference.{1}", roomid, __server);
        }


        /// <summary>
        /// 创建XMPP用户
        /// </summary>
        /// <param name="userid">建议用Mary的UserID</param>
        /// <param name="password">密码</param>
        public static void CreateUser(string userid, string password) {
            __xmppClient = new XmppClient();
            __xmppClient.OnRegisterInformation += __xmppClient_OnRegisterInformation;
            __xmppClient.OnRegister += __xmppClient_OnRegister;
            __xmppClient.OnRegisterError += __xmppClient_OnRegisterError;
            __userid = userid;
            Jid jid = new Jid(string.Format("{0}@{1}", userid, __server));
            __xmppClient.Password = password;
            //__xmppClient.Username = jid.User;
            __xmppClient.SetUsername(jid.User);
            __xmppClient.SetXmppDomain(jid.Server);
            __xmppClient.Port = XMPPHelper.Port;
            __xmppClient.RegisterNewAccount = true;
            // __tcs = new TaskCompletionSource<bool>();
            __xmppClient.Open();

            //__tcs.Task.Wait();

            //return true;
        }

        private static void __xmppClient_OnRegisterInformation(object sender, RegisterEventArgs e) {
            e.Register.RemoveAll<Matrix.Xmpp.XData.Data>();

            e.Register.Username = __xmppClient.Username;
            e.Register.Password = __xmppClient.Password;
            e.Register.Name = __xmppClient.Username;
            e.Register.Email = string.Format("{0}@{1}", __xmppClient.Username, __emailDomain);
        }

        private static void __xmppClient_OnRegisterError(object sender, IqEventArgs e) {
            ReleaseResource();
        }

        private static void __xmppClient_OnRegister(object sender, Matrix.EventArgs e) {
            ReleaseResource();
            System.Threading.Thread.Sleep(500);
            if (__userid != null) {
                var xmpp = XMPPChatService.GetSingleton();
                xmpp.Login(__userid, LoginKey);
                __userid = null;
            }
            //__tcs.SetResult(true);
        }

        public static XmppClient Login(string userid, string password) {
            Jid jid = new Jid(string.Format("{0}@{1}", userid, __server));
            __xmppClient = new XmppClient();
            __xmppClient.Password = password;
            //__xmppClient.Username = jid.User;
            __xmppClient.SetUsername(jid.User);
            __xmppClient.SetXmppDomain(jid.Server);
            __xmppClient.Port = XMPPHelper.Port;
            __xmppClient.Open();

            return __xmppClient;
        }

        private static string __userIdForSearch;
        public static bool CheckUserExist(string userid) {
            __userIdForSearch = userid;
            Jid jid = new Jid(string.Format("admin@{0}", __server));
            __xmppClient = new XmppClient();
            __xmppClient.OnLogin += __xmppClient_OnLogin;
            __xmppClient.Password = "cqn123456";
            //__xmppClient.Username = jid.User;
            __xmppClient.SetUsername(jid.User);
            __xmppClient.SetXmppDomain(jid.Server);
            __xmppClient.Port = XMPPHelper.Port;
            __xmppClient.Open();

            return true;
        }

        private static void __xmppClient_OnLogin(object sender, EventArgs e) {
            var iq = new Matrix.Xmpp.Client.SearchIq {
                Type = Matrix.Xmpp.IqType.Set,
                To = new Jid(string.Format("search.{0}", __server))
            };
            iq.Search.Email = __userIdForSearch;
            //iq.Search.First = "testxmpp";
            //iq.Search.Last = "testxmpp";
            //iq.Search.Name = "test";
            iq.GenerateId();
            __xmppClient.IqFilter.SendIq(iq, SearchData);
        }

        private static void SearchData(object sender, IqEventArgs e) {
            __userIdForSearch = "";
            var search = e.Iq.Query as Matrix.Xmpp.Search.Search;
            var items = search.GetItems();
            if (items == null || items.Count() == 0) {
                //CreateUser(__userIdForSearch, "123456");
            }
        }

        private static void ReleaseResource() {
            __xmppClient.OnRegisterInformation -= __xmppClient_OnRegisterInformation;
            __xmppClient.OnRegister -= __xmppClient_OnRegister;
            __xmppClient.OnRegisterError -= __xmppClient_OnRegisterError;
            __xmppClient.Close();
        }
    }
}
