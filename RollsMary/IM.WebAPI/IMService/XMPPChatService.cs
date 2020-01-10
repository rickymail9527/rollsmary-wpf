using agsXMPP;
using agsXMPP.Collections;
using agsXMPP.protocol.client;
using agsXMPP.protocol.x.data;
using agsXMPP.protocol.x.muc;
using IM.Data.Infos;
using IM.WebAPI.DataContext;
using NLog;
using System;
using System.Collections.Concurrent;
using System.Linq;
using System.Threading.Tasks;

namespace IM.WebAPI.IMService {
    public class XMPPChatService {

        private XmppClientConnection __xmppClient = null;
        private MucManager __mm = null;
        private Jid __roomJid = null;
        private Jid __currentUser = null;
        private string __nickname = null;
        private string __userid = null;
        private bool __isInRoom = false;
        private bool __isAuth = false;
        private bool __isSessionConflict = false;
        private static XMPPChatService __instance = null;

        //private HashSet<string> __roomInChating = new HashSet<string>();
        private ConcurrentDictionary<string, byte> __roomInChating = new ConcurrentDictionary<string, byte>();
        Logger _logger = LogManager.GetLogger("requestLogger");

        public bool IsInRoom(string roomid) {
            return __roomInChating.ContainsKey(roomid);
        }

        /// <summary>
        /// 是否登录成功
        /// </summary>
        public bool IsAuth {
            get {
                return __isAuth;
            }
        }

        public bool IsSessionConflict {
            get {
                return __isSessionConflict && __xmppClient?.XmppConnectionState == XmppConnectionState.Disconnected;
            }
        }

        private XMPPChatService() {
            //XMPPHelper.SetLicense();
            __xmppClient = new XmppClientConnection();

            __xmppClient.OnLogin += __xmppClient_OnLogin;
            __xmppClient.OnAuthError += __xmppClient_OnAuthError; ;
            __xmppClient.OnError += __xmppClient_OnError; ;
            __xmppClient.OnMessage += __xmppClient_OnMessage;
            __xmppClient.OnStreamError += __xmppClient_OnStreamError;
            __xmppClient.OnReadXml += __xmppClient_OnReadXml;
            __xmppClient.OnWriteXml += __xmppClient_OnWriteXml;
            __xmppClient.OnSaslStart += __xmppClient_OnSaslStart;
            __xmppClient.OnSocketError += __xmppClient_OnSocketError;

            __mm = new MucManager(__xmppClient);

            //__mm.AcceptDefaultConfiguration += mm_OnInvite;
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


        TaskCompletionSource<string> loginResult = null;
        /// <summary>
        /// 登录XMPP service
        /// </summary>
        /// <param name="name"></param>
        /// <param name="password"></param>
        public Task<string> Login(string name, string password) {
            loginResult = new TaskCompletionSource<string>();
            Jid jid = XMPPHelper.GetJid(name);
            __currentUser = jid;
            __xmppClient.Password = password;
            __xmppClient.Username = jid.User;
            __xmppClient.Server = jid.Server;
            __xmppClient.ConnectServer = jid.Server;
            __xmppClient.AutoResolveConnectServer = false;//true 有overflow error
            __xmppClient.Port = XMPPHelper.Port;
            __xmppClient.Resource = "imapi";//为了区别resouce name，不踢mary的同一账号下线
            __userid = name;
            __xmppClient.Open();
            return loginResult.Task;
            //Console.WriteLine("XMPP hashcode: " + __xmppClient.GetHashCode());
        }

        private void __xmppClient_OnSocketError(object sender, Exception ex) {
            loginResult?.TrySetResult("SocketError: "+ex.Message);
        }

        private void __xmppClient_OnStreamError(object sender, agsXMPP.Xml.Dom.Element e) {
            //<stream:error xmlns:stream="http://etherx.jabber.org/streams"><conflict xmlns="urn:ietf:params:xml:ns:xmpp-streams" /></stream:error>
            if (e.HasTag("conflict")) {
                __isSessionConflict = true;
            }
        }

        private void __xmppClient_OnSaslStart(object sender, agsXMPP.sasl.SaslEventArgs args) {
            args.Auto = false;
            args.Mechanism = agsXMPP.protocol.sasl.Mechanism.GetMechanismName(agsXMPP.protocol.sasl.MechanismType.PLAIN);
        }

        private void __xmppClient_OnWriteXml(object sender, string xml) {
            Console.WriteLine("SEND: " + xml);
            LogEventInfo _thisEvent = new LogEventInfo(LogLevel.Trace, "", "");
            _thisEvent.Properties["method"] = "SEND";
            _thisEvent.Properties["datetime"] = DateTime.UtcNow.AddHours(8);
            _thisEvent.Properties["content"] = xml;
            _logger.Trace(_thisEvent);
        }

        private void __xmppClient_OnReadXml(object sender, string xml) {
            Console.WriteLine("RECV: " + xml);
            LogEventInfo _thisEvent = new LogEventInfo(LogLevel.Trace, "", "");
            _thisEvent.Properties["method"] = "RECV";
            _thisEvent.Properties["datetime"] = DateTime.UtcNow.AddHours(8);
            _thisEvent.Properties["content"] = xml;
            _logger.Trace(_thisEvent);
        }


        public void Logout() {
            __roomInChating.Clear();
            __xmppClient.OnLogin -= __xmppClient_OnLogin;
            __xmppClient.OnAuthError -= __xmppClient_OnAuthError; ;
            __xmppClient.OnError -= __xmppClient_OnError; ;
            __xmppClient.OnMessage -= __xmppClient_OnMessage;
            __xmppClient.OnStreamError -= __xmppClient_OnStreamError;
            __xmppClient.OnReadXml -= __xmppClient_OnReadXml;
            __xmppClient.OnWriteXml -= __xmppClient_OnWriteXml;
            __xmppClient.OnSaslStart -= __xmppClient_OnSaslStart;
            __xmppClient.Close();
            __instance = null;

        }

        TaskCompletionSource<bool> enterRoomResult = null;
        /// <summary>
        /// 进入聊天室
        /// </summary>
        /// <param name="nickname">聊天室里使用的昵称</param>
        /// <param name="roomid">roomid</param>
        public Task<bool> EnterRoom(string nickname, string roomid = null) {
            __nickname = nickname;
            if (roomid != null) {
                __roomJid = XMPPHelper.GetRoomJid(roomid);
            }
            if (__roomJid != null && !IsInRoom(__roomJid.ToString())) {
                enterRoomResult = new TaskCompletionSource<bool>();
                __roomInChating.TryAdd(__roomJid.ToString(), (byte)1);
                __xmppClient.MessageGrabber.Add(__roomJid, new BareJidComparer(), new MessageCB(MessageCallback), null);
                __xmppClient.PresenceGrabber.Add(__roomJid, new BareJidComparer(), new PresenceCB(PresenceCallback), null);
                __mm.JoinRoom(__roomJid, nickname, true);
                return enterRoomResult.Task;
            } else {
                return Task.FromResult(true);
            }

        }

        /// <summary>
        /// 离开现有聊天室
        /// </summary>
        public void ExitRoom(string roomid = null) {
            if (roomid != null) {
                __roomJid = XMPPHelper.GetRoomJid(roomid);
            }
            if (__roomJid != null && IsInRoom(__roomJid.ToString())) {
                byte v = 0;
                __roomInChating.TryRemove(__roomJid.ToString(), out v);
                __xmppClient.MessageGrabber.Remove(__roomJid);
                __xmppClient.PresenceGrabber.Remove(__roomJid);
                __mm.LeaveRoom(__roomJid, __nickname);

                __roomJid = null;
                //__isInRoom = false;
            }
        }

        public void ExitAllRoom() {
            foreach (string roomID in __roomInChating.Keys) {
                ExitRoom(roomID);
            }
        }

        ///// <summary>
        ///// 单对单发信息
        ///// </summary>
        ///// <param name="recepient">收件人userid</param>
        ///// <param name="msg">讯息</param>
        //public void SendMessage(string recepient, string msg) {
        //    var message = new Message {
        //        Type = MessageType.chat,
        //        To = XMPPHelper.GetJid(recepient),
        //        Body = msg
        //    };

        //    __xmppClient.Send(message);
        //}


        TaskCompletionSource<string> sendMessageResult = null;
        /// <summary>
        /// 进入聊天室后，发群组讯息
        /// </summary>
        /// <param name="msg">讯息</param>
        public Task<string> SendGroupChatMessage(string msg, string roomid = null) {
            sendMessageResult = new TaskCompletionSource<string>();
            if (roomid != null) {
                __roomJid = XMPPHelper.GetRoomJid(roomid);
            }
            if (__roomJid != null) {
                var message = new Message {
                    Type = MessageType.groupchat,
                    To = __roomJid,
                    Body = msg
                };

                __xmppClient.Send(message);
            }

            return sendMessageResult.Task;
        }

        public Task<string> SendGroupChatMessageWithFile(string msg, eFile[] files, string roomid = null) {
            sendMessageResult = new TaskCompletionSource<string>();
            if (roomid != null) {
                __roomJid = XMPPHelper.GetRoomJid(roomid);
            }
            if (__roomJid != null) {
                var message = new Message {
                    Type = MessageType.groupchat,
                    To = __roomJid,
                    Body = msg
                };
                if (files != null && files.Length > 0) {
                    //Guid id = Guid.NewGuid();
                    Guid id = files.Select(x => x.wFileDataStreamID).FirstOrDefault();
                    
                    //Task.Factory.StartNew(() => {
                        string pMsg = "";
                        IMInfo _imInfo = new IMInfo();
                        _imInfo.SetChatFiles(new RequestModels.SetChatFilesRt() 
                        {
                            pLst = files.ToList()
                        }, ref pMsg);
                        if (pMsg=="OK") {
                            message.AddChild(new agsXMPP.protocol.x.data.Data() { Value = id.ToString("N") });
                            __xmppClient.Send(message);
                        }
                   // });
                } else {
                    __xmppClient.Send(message);
                }
            }

            return sendMessageResult.Task;
        }

        private void PresenceCallback(object sender, agsXMPP.protocol.client.Presence pres, object data) {
            if (pres.Error != null) {
                //进入房间有错误的话
                if (__roomInChating.ContainsKey(__roomJid.ToString())) {
                    byte v = 0;
                    __roomInChating.TryRemove(__roomJid.ToString(), out v);
                    __xmppClient.MessageGrabber.Remove(__roomJid);
                    __xmppClient.PresenceGrabber.Remove(__roomJid);
                }
                enterRoomResult.SetResult(false);
                return;
            }

            ////用户离开chatroom
            //if (pres.Type == PresenceType.unavailable && UserLeaveRoom != null) {
            //    var dept = "";
            //    var userid = "";
            //    var name = "";
            //    ProccessMessage(pres.From.Resource, ref dept, ref userid, ref name);
            //    UserLeaveRoom(new Model.User() {
            //        Name = name,
            //        UserID = userid,
            //        Dept = dept
            //    }, pres.From.User);
            //    return;
            //}

            var mucX = pres.MucUser;


            if (mucX != null)  // 201 =  room is awaiting configuration.
            {
                var list = mucX.SelectElements(typeof(Status)).OfType<Status>();
                if (list != null && list.Any(x => x.Code == StatusCode.RoomCreated)) {
                    agsXMPP.protocol.x.data.Data xdata = new agsXMPP.protocol.x.data.Data();
                    xdata.Type = agsXMPP.protocol.x.data.XDataFormType.submit;
                    xdata.AddField(new Field("FORM_TYPE", "roomconfig", FieldType.Hidden)).SetValue("http://jabber.org/protocol/muc#roomconfig");
                    xdata.AddField(new Field("muc#roomconfig_persistentroom", "persistentroom", FieldType.Boolean)).SetValue("1");
                    //data.AddField("muc#roomconfig_roomname", "roomname", FieldType.TextSingle).SetValue("TestRoom In 0409");
                    //data.AddField("muc#roomconfig_roomdesc", "roomname", FieldType.TextSingle).SetValue("TestRoom In 0409");

                    //__xmppClient.Send(__roomJid, data, SubmitRoomConfigurationResult);
                    var mamiq = new IQ() {
                        Type = IqType.set,
                        To = __roomJid
                    };

                    mamiq.Query = new agsXMPP.Xml.Dom.Element() { TagName = "query", Namespace = @"http://jabber.org/protocol/muc#owner" };
                    mamiq.Query.AddChild(xdata);
                    mamiq.GenerateId();
                    __xmppClient.IqGrabber.SendIq(mamiq, new IqCB(IqCB));
                }

                if (pres.From.Resource.Contains(__userid)) {
                    if (list != null && list.Any(x => (int)x.Code == 110)) {
                        enterRoomResult.TrySetResult(true);
                    } else {
                        enterRoomResult.TrySetResult(false);
                    }
                }
            } else {
                if (pres.From.Resource.Contains(__userid)) {
                    enterRoomResult?.TrySetResult(false);
                }
            }
        }

        void IqCB(object sender, IQ iq, object data) {

        }

        //group chat
        private void MessageCallback(object sender, agsXMPP.protocol.client.Message msg, object data) {
            if (__nickname == msg.From.Resource)//驗證自己發的消息
            {
                if (msg.Error != null){
                    sendMessageResult.TrySetResult(String.Format("{0}:{1}",msg.Error.Code.ToString(), msg.Error.ErrorText));
                } 
                else if (IsInRoom(msg.From.Bare.ToString()) && msg.Type == agsXMPP.protocol.client.MessageType.groupchat) {
                    sendMessageResult.TrySetResult("OK");
                }
                else
                {
                    sendMessageResult.TrySetResult("Not in room");
                }
            }
        }

        //root
        private void __xmppClient_OnMessage(object sender, agsXMPP.protocol.client.Message msg) {

        }


        public void ProccessMessage(string resource, ref string dept, ref string userid, ref string name) {

            dept = "";
            userid = "";
            name = "";
            if (resource == null) return;
            var array = resource.Split('_');
            if (array.Length == 2) {
                userid = array[0];
                name = array[1];
            } else if (array.Length >= 3) {
                dept = array[0];
                userid = array[1];
                name = array[2];
            }
        }


        private void __xmppClient_OnError(object sender, Exception ex) {
            ////__xmppClient.Close();
            //__xmppClient.OnLogin -= __xmppClient_OnLogin;
            //__xmppClient.OnAuthError -= __xmppClient_OnAuthError; ;
            //__xmppClient.OnError -= __xmppClient_OnError; ;
            //__xmppClient.OnMessage -= __xmppClient_OnMessage;
            //__xmppClient.OnStreamError -= __xmppClient_OnStreamError;
            //__xmppClient.OnReadXml -= __xmppClient_OnReadXml;
            //__xmppClient.OnWriteXml -= __xmppClient_OnWriteXml;
            //__xmppClient.OnSaslStart -= __xmppClient_OnSaslStart;
            //__xmppClient.Close();
            //__instance = null;
            //__isAuth = false;
            loginResult?.TrySetResult("Error:"+ex.Message);
        }

        private void __xmppClient_OnAuthError(object sender, agsXMPP.Xml.Dom.Element e) {
            __xmppClient.OnLogin -= __xmppClient_OnLogin;
            __xmppClient.OnAuthError -= __xmppClient_OnAuthError; ;
            __xmppClient.OnError -= __xmppClient_OnError; ;
            __xmppClient.OnMessage -= __xmppClient_OnMessage;
            __xmppClient.OnStreamError -= __xmppClient_OnStreamError;
            __xmppClient.OnReadXml -= __xmppClient_OnReadXml;
            __xmppClient.OnWriteXml -= __xmppClient_OnWriteXml;
            __xmppClient.OnSaslStart -= __xmppClient_OnSaslStart;
            __xmppClient.Close();
            __instance = null;
            __isAuth = false;
            agsXMPP.protocol.sasl.Failure failure = e as agsXMPP.protocol.sasl.Failure;
            if (failure != null)
            {
                loginResult?.TrySetResult(failure.Condition.ToString());
            }
            else
            {
                loginResult?.TrySetResult("AuthError");
            }
            
            ////if (OnAuthError != null) {
            ////    OnAuthError("Auth failure");
            ////}

        }

        private void __xmppClient_OnLogin(object sender) {
            __isAuth = true;
            __isSessionConflict = false;
            loginResult?.SetResult("OK");
        }

    }
}
