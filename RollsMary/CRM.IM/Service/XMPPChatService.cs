using CRM.IM.Helper;
using CRM.IM.IMChatService;
using CRM.IM.Model;
using Matrix;
using Matrix.Xmpp.Client;
using Matrix.Xmpp.XData;
using System;
using System.Collections.Generic;
using System.Linq;

namespace CRM.IM.Service {
    public class XMPPChatService {
        /// <summary>
        /// 收到讯息时，包括群组讯息
        /// </summary>
        public event Action<User, string, DateTime> NewMessage;
        /// <summary>
        /// 收到群组讯息时
        /// </summary>
        public event Action<User, string, DateTime> NewGroupChatMessage;
        /// <summary>
        /// 新用户进入群组时
        /// </summary>
        public event Action<User> NewUserEnterRoom;
        /// <summary>
        /// 有邀请时
        /// </summary>
        public event Action<string> NewInvitation;

        //public event Action<string> OnAuthError;

        private XmppClient __xmppClient = null;
        private MucManager __mm = null;
        private Jid __roomJid = null;
        private Jid __currentUser = null;
        private string __nickname = null;
        private string __userid = null;
        private bool __isInRoom = false;
        private bool __isAuth = false;
        private static XMPPChatService __instance = null;

        /// <summary>
        /// 是否登录成功
        /// </summary>
        public bool IsAuth {
            get {
                return __isAuth;
            }
        }

        private XMPPChatService() {
            XMPPHelper.SetLicense();
            __xmppClient = new XmppClient();


            __mm = new MucManager(__xmppClient);
            __mm.OnInvite += mm_OnInvite;
        }

        public static XMPPChatService GetSingleton() {
            if (__instance == null) {
                __instance = new XMPPChatService();
            }

            return __instance;
        }



        //public Task ConnectAsync() {
        //    throw new NotImplementedException();
        //}

        /// <summary>
        /// 登录XMPP service
        /// </summary>
        /// <param name="name"></param>
        /// <param name="password"></param>
        public void Login(string name, string password) {

            Jid jid = XMPPHelper.GetJid(name);
            __currentUser = jid;
            __xmppClient.Password = password;
            __xmppClient.SetUsername(jid.User);
            __xmppClient.SetXmppDomain(jid.Server);
            __xmppClient.Port = XMPPHelper.Port;
            __xmppClient.OnLogin += xmppClient_OnLogin;
            __xmppClient.OnAuthError += xmppClient_OnAuthError;
            __xmppClient.OnError += xmppClient_OnError;
            __xmppClient.OnMessage += xmppClient_OnMessage;

            __xmppClient.OnReceiveXml += __xmppClient_OnReceiveXml;
            __xmppClient.OnSendXml += __xmppClient_OnSendXml;
            __userid = name;
            __xmppClient.Open();

            Console.WriteLine("XMPP hashcode: " + __xmppClient.GetHashCode());
        }

        private void __xmppClient_OnSendXml(object sender, TextEventArgs e) {
            Console.WriteLine("SEND: " + e.Text);
        }

        private void __xmppClient_OnReceiveXml(object sender, TextEventArgs e) {
            Console.WriteLine("RECV: " + e.Text);
        }

        public void Logout() {
            __xmppClient.OnLogin -= xmppClient_OnLogin;
            __xmppClient.OnAuthError -= xmppClient_OnAuthError;
            __xmppClient.OnError -= xmppClient_OnError;
            __xmppClient.OnMessage -= xmppClient_OnMessage;
            __xmppClient.Close();
            __instance = null;

        }

        ///// <summary>
        ///// 创建聊天室并且进入
        ///// </summary>
        ///// <param name="roomid">roomid</param>
        ///// <param name="nickname">聊天室里使用的昵称</param>
        //public void CreateRoomAndEnter(string roomid, string nickname) {
        //    //__roomJid = XMPPHelper.GetRoomJid(roomid);
        //    //Console.WriteLine("XMPP hashcode: " + __xmppClient.GetHashCode());
        //    //__mm = new MucManager(__xmppClient);

        //    EnterRoom(nickname);

        //}

        /// <summary>
        /// 邀请一人加入聊天室，只能创建聊天室的人邀请
        /// </summary>
        /// <param name="userid"></param>
        public void Invite(string userid, string subject = "") {
            if (__roomJid != null) {
                __mm.Invite(XMPPHelper.GetJid(userid), __roomJid, subject);
            }
        }


        /// <summary>
        /// 邀请多人加入聊天室，只能创建聊天室的人邀请
        /// </summary>
        /// <param name="useridArray"></param>
        public void InviteMultiUser(string[] useridArray) {
            if (__roomJid != null && useridArray?.Length > 0) {
                var jids = new Jid[useridArray.Length];
                for (int i = 0; i < useridArray.Length; i++) {
                    jids[i] = XMPPHelper.GetJid(useridArray[i]);
                }
                __mm.Invite(jids, __roomJid, "");
            }
        }

        /// <summary>
        /// 进入聊天室
        /// </summary>
        /// <param name="nickname">聊天室里使用的昵称</param>
        /// <param name="roomid">roomid</param>
        public void EnterRoom(string nickname, string roomid = null) {
            if (roomid != null) {
                __roomJid = XMPPHelper.GetRoomJid(roomid);
            }
            if (__roomJid != null && !__isInRoom) {
                __nickname = nickname;

                __xmppClient.MessageFilter.Add(__roomJid, new BareJidComparer(), new EventHandler<MessageEventArgs>(MessageCallback));
                __xmppClient.PresenceFilter.Add(__roomJid, new BareJidComparer(), new EventHandler<PresenceEventArgs>(PresenceCallback));

                __mm.EnterRoom(__roomJid, nickname, true);

                __isInRoom = true;
            }
        }

        /// <summary>
        /// 离开现有聊天室
        /// </summary>
        public void ExitRoom() {
            if (__roomJid != null && __isInRoom) {
                __mm.ExitRoom(__roomJid, __nickname);
                __roomJid = null;
                __isInRoom = false;
            }
        }

        /// <summary>
        /// 单对单发信息
        /// </summary>
        /// <param name="recepient">收件人userid</param>
        /// <param name="msg">讯息</param>
        public void SendMessage(string recepient, string msg) {
            var message = new Matrix.Xmpp.Client.Message {
                Type = Matrix.Xmpp.MessageType.Chat,
                To = XMPPHelper.GetJid(recepient),
                Body = msg
            };

            __xmppClient.Send(message);
        }

        /// <summary>
        /// 进入聊天室后，发群组讯息
        /// </summary>
        /// <param name="msg">讯息</param>
        public void SendGroupChatMessage(string msg) {
            if (__roomJid != null) {
                var message = new Matrix.Xmpp.Client.Message {
                    Type = Matrix.Xmpp.MessageType.GroupChat,
                    To = __roomJid,
                    Body = msg
                };

                __xmppClient.Send(message);
            }
        }

        private void PresenceCallback(object sender, PresenceEventArgs e) {
            var mucX = e.Presence.MucUser;

            if (mucX != null && mucX.HasStatus(201))  // 201 =  room is awaiting configuration.
            {
                Matrix.Xmpp.XData.Data data = new Matrix.Xmpp.XData.Data();
                data.Type = Matrix.Xmpp.XData.FormType.Submit;
                data.AddField("FORM_TYPE", "roomconfig", FieldType.Hidden).SetValue("http://jabber.org/protocol/muc#roomconfig");
                data.AddField("muc#roomconfig_persistentroom", "persistentroom", FieldType.Boolean).SetValue("1");
                //data.AddField("muc#roomconfig_roomname", "roomname", FieldType.TextSingle).SetValue("TestRoom In 0409");
                //data.AddField("muc#roomconfig_roomdesc", "roomname", FieldType.TextSingle).SetValue("TestRoom In 0409");

                __mm.SubmitRoomConfiguration(__roomJid, data, SubmitRoomConfigurationResult);

            }

            //if (mucX.HasStatus(201)) // 201 =  room is awaiting configuration.
            //    __mm.RequestInstantRoom(__roomJid);

            //if (NewUserEnterRoom != null)
            //    NewUserEnterRoom(new User() { UserID = e.Presence.From.User, Name = e.Presence.Nick });
        }

        private void SubmitRoomConfigurationResult(object sender, IqEventArgs args) {
            //var s = args.Iq;
        }

        private void MessageCallback(object sender, MessageEventArgs e) {
            if (__isInRoom && NewGroupChatMessage != null && e.Message.Type == Matrix.Xmpp.MessageType.GroupChat) {
                var dept = "";
                var userid = "";
                var name = "";
                ProccessMessage(e.Message.From.Resource, ref dept, ref userid, ref name);
                NewGroupChatMessage(new User() {
                    Name = name,
                    UserID = userid,
                    Dept = dept
                }, e.Message.Body, e.Message.Delay != null ? e.Message.Delay.Stamp : DateTime.Now);
            }
        }

        private void xmppClient_OnMessage(object sender, MessageEventArgs e) {
            if (!__isInRoom && NewMessage != null) {
                var dept = "";
                var userid = "";
                var name = "";
                ProccessMessage(e.Message.From.Resource, ref dept, ref userid, ref name);
                NewMessage(new User() {
                    Name = name,
                    UserID = userid,
                    Dept = dept
                }, e.Message.Body, e.Message.Delay != null ? e.Message.Delay.Stamp : DateTime.Now);
            }
        }

        public void ProccessMessage(string resource, ref string dept, ref string userid, ref string name) {
            var array = resource.Split('_');
            dept = "";
            userid = "";
            name = "";
            if (array.Length == 2) {
                userid = array[0];
                name = array[1];
            } else if (array.Length == 3) {
                dept = array[0];
                userid = array[1];
                name = array[2];
            }
        }

        private void mm_OnInvite(object sender, MessageEventArgs e) {
            __roomJid = e.Message.From;

            if (NewInvitation != null)
                NewInvitation(e.Message.Value);
        }


        void xmppClient_OnError(object sender, Matrix.ExceptionEventArgs e) {
            //__xmppClient.Close();
        }

        void xmppClient_OnAuthError(object sender, Matrix.Xmpp.Sasl.SaslEventArgs e) {
            __xmppClient.Close();
            __instance = null;
            __isAuth = false;
            if (__userid != null) {
                XMPPHelper.CreateUser(__userid, XMPPHelper.LoginKey);

                __userid = null;
            }

            ////if (OnAuthError != null) {
            ////    OnAuthError("Auth failure");
            ////}

        }

        void xmppClient_OnLogin(object sender, Matrix.EventArgs e) {
            __isAuth = true;
        }

        IMChatRepository repository = new IMChatRepository();
        public ofMessageArchive GetLastMessageInChatRoom(string roomid) {
            var rtn = repository.GetLastMessageInChatRoom(new IMChatService.GetLastMessageInChatRoomRt() { pRoomId = roomid });
            if (rtn.msg == "OK") {
                return rtn.wResult;
            } else {
                return null;
            }
        }

        public List<ofMessageArchive> GetMessageHistoryInChatRoom(string roomid) {
            var rtn = repository.GetMessageHistoryInChatRoom(new IMChatService.GetMessageHistoryInChatRoomRt() { pRoomId = roomid });
            if (rtn.msg == "OK") {
                return rtn.wLst.ToList();
            } else {
                return null;
            }
        }

        //public Task SendUnicastMessageAsync(string recepient, string msg) {
        //    throw new NotImplementedException();
        //}
    }
}
