using agsXMPP;
using agsXMPP.Collections;
using agsXMPP.protocol.client;
using agsXMPP.protocol.x.data;
using agsXMPP.protocol.x.muc;
using RollsMary.Share.IM.Helper;
using RollsMary.Share.IM.IMChatService;
using System;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Documents;

namespace RollsMary.Share.IM.Service {
    public class XMPPChatService {
        /// <summary>
        /// 收到讯息时，包括群组讯息
        /// </summary>
        public event Action<Model.User, string, DateTime> NewMessage;
        /// <summary>
        /// 收到群组讯息时
        /// </summary>
        public event Action<Model.User, string, string, string[], DateTime> NewGroupChatMessage;
        ///// <summary>
        ///// 收到群组图片时
        ///// </summary>
        //public event Action<Model.User, string, string, FlowDocument, DateTime> NewGroupChatImage;
        ///// <summary>
        ///// 新用户进入群组时
        ///// </summary>
        //public event Action<Model.User> NewUserEnterRoom;
        /// <summary>
        /// 用户离开群组时
        /// </summary>
        public event Action<Model.User, string> UserLeaveRoom;
        /// <summary>
        /// 用户断线
        /// </summary>
        public event Action UserDisconnected;
        /// <summary>
        /// 用户断线
        /// </summary>
        public event Action UserConnected;
        /// <summary>
        /// 错误
        /// </summary>
        public event Action<string> Error;
        ///// <summary>
        ///// 有邀请时
        ///// </summary>
        //public event Action<string> NewInvitation;

        //public event Action<string, int> NewUnreadMessage;

        //public event Action OnSessionConflict;

        private XmppClientConnection __xmppClient = null;
        private MucManager __mm = null;
        private Jid __roomJid = null;
        private Jid __currentUser = null;
        private string __nickname = null;
        private string __userid = null;
        private bool __isInRoom = false;
        private bool __isAuth = false;
        private bool __isSessionConflict = false;
        private bool __isOnline = false;
        private bool __isLogout = false;
        //private int reconnectCount = 0;
        //private int reconnectMax = 5;
        private static XMPPChatService __instance = null;

        //private HashSet<string> __roomInChating = new HashSet<string>();
        private ConcurrentDictionary<string, byte> __roomInChating = new ConcurrentDictionary<string, byte>();

        public bool IsInRoom(string roomid) {
            return __roomInChating.ContainsKey(roomid);
        }
        //private ConcurrentDictionary<string, int> __unreadCountInRoom = new ConcurrentDictionary<string, int>();

        //public ConcurrentDictionary<string, int> UnreadMessageCountByRequestNo {
        //    get {
        //        //var dict = new Dictionary<string, int>();
        //        //foreach (var item in __unreadCountInRoom) {
        //        //    dict.Add(item.Key, item.Value);
        //        //}

        //        return __unreadCountInRoom;
        //    }
        //}

        /// <summary>
        /// 是否登录成功
        /// </summary>
        public bool IsAuth {
            get {
                return __isAuth;
            }
        }

        public bool IsOnline {
            get {
                return __isOnline;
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
            __xmppClient.OnIq += __xmppClient_OnIq;
            __xmppClient.OnClose += __xmppClient_OnClose;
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

        TaskCompletionSource<bool> loginResult = null;
        /// <summary>
        /// 登录XMPP service
        /// </summary>
        /// <param name="name"></param>
        /// <param name="password"></param>
        public Task<bool> Login(string name, string password) {
            loginResult = new TaskCompletionSource<bool>();
            Jid jid = XMPPHelper.GetJid(name);
            __currentUser = jid;
            __xmppClient.Password = password;
            __xmppClient.Username = jid.User;
            __xmppClient.Server = jid.Server;
            __xmppClient.ConnectServer = jid.Server;
            __xmppClient.AutoResolveConnectServer = true;
            __xmppClient.Port = XMPPHelper.Port;
            
            __userid = name;
            __xmppClient.Open();
            return loginResult.Task;
            //Console.WriteLine("XMPP hashcode: " + __xmppClient.GetHashCode());
        }

        private void __xmppClient_OnSocketError(object sender, Exception ex) {
            loginResult?.TrySetResult(false);
            if (Error != null) {
                Error("IM socket error: " + ex.Message);
            }
        }

        private void __xmppClient_OnClose(object sender) {
            __isOnline = false;
            //__xmppClient.OnLogin -= __xmppClient_OnLogin;
            //__xmppClient.OnAuthError -= __xmppClient_OnAuthError; ;
            //__xmppClient.OnError -= __xmppClient_OnError; ;
            //__xmppClient.OnMessage -= __xmppClient_OnMessage;
            //__xmppClient.OnStreamError -= __xmppClient_OnStreamError;
            //__xmppClient.OnReadXml -= __xmppClient_OnReadXml;
            //__xmppClient.OnWriteXml -= __xmppClient_OnWriteXml;
            //__xmppClient.OnSaslStart -= __xmppClient_OnSaslStart;
            //__xmppClient.OnIq -= __xmppClient_OnIq;
            //__xmppClient.OnClose -= __xmppClient_OnClose;
            //__xmppClient.OnSocketError -= __xmppClient_OnSocketError;
            //if (__roomJid != null) {
            //    ExitRoom(__roomJid.ToString().Substring(0, __roomJid.ToString().IndexOf('@')));
            //}


            __roomInChating.Clear();
            //__xmppClient.OnLogin -= __xmppClient_OnLogin;
            //__xmppClient.OnAuthError -= __xmppClient_OnAuthError; ;
            //__xmppClient.OnError -= __xmppClient_OnError; ;
            //__xmppClient.OnMessage -= __xmppClient_OnMessage;
            //__xmppClient.OnStreamError -= __xmppClient_OnStreamError;
            //__xmppClient.OnReadXml -= __xmppClient_OnReadXml;
            //__xmppClient.OnWriteXml -= __xmppClient_OnWriteXml;
            //__xmppClient.OnSaslStart -= __xmppClient_OnSaslStart;
            //__xmppClient.OnIq -= __xmppClient_OnIq;
            //__xmppClient.OnClose -= __xmppClient_OnClose;
            //__xmppClient.OnSocketError -= __xmppClient_OnSocketError;
            if (UserDisconnected != null) {
                UserDisconnected();
            }


            //bool result = false;
            //do {
            //    System.Threading.Thread.Sleep(5000);
            //    result = await Login(__userid, XMPPHelper.LoginKey);
            //    reconnectCount++;
            //}
            //while (!result && reconnectCount < reconnectMax);

            
        }

        private void __xmppClient_OnIq(object sender, IQ iq) {
            if (iq.FirstChild is agsXMPP.protocol.extensions.ping.Ping) {
                Console.WriteLine("##responding server ping...");
                iq.SwitchDirection();
                iq.Type = IqType.result;
                agsXMPP.protocol.extensions.ping.Ping ping = iq.Query as agsXMPP.protocol.extensions.ping.Ping;
                __xmppClient.Send(iq);
            }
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
            repository.SetXmppLog(new SetXmppLogRt() { pContent = "SEND: " + xml });
        }

        private void __xmppClient_OnReadXml(object sender, string xml) {
            Console.WriteLine("RECV: " + xml);
            repository.SetXmppLog(new SetXmppLogRt() { pContent = "RECV: " + xml });
        }

        public void ResetSessionConflict() {
            __isSessionConflict = false;
        }


        public void Logout() {
            __isLogout = true;
            __roomInChating.Clear();
            __xmppClient.OnLogin -= __xmppClient_OnLogin;
            __xmppClient.OnAuthError -= __xmppClient_OnAuthError; ;
            __xmppClient.OnError -= __xmppClient_OnError; ;
            __xmppClient.OnMessage -= __xmppClient_OnMessage;
            __xmppClient.OnStreamError -= __xmppClient_OnStreamError;
            __xmppClient.OnReadXml -= __xmppClient_OnReadXml;
            __xmppClient.OnWriteXml -= __xmppClient_OnWriteXml;
            __xmppClient.OnSaslStart -= __xmppClient_OnSaslStart;
            __xmppClient.OnIq -= __xmppClient_OnIq;
            __xmppClient.OnClose -= __xmppClient_OnClose;
            __xmppClient.OnSocketError -= __xmppClient_OnSocketError;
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
        public void Invite(string userid, string subject = "", string roomid = null) {
            if (roomid != null) {
                __roomJid = XMPPHelper.GetRoomJid(roomid);
            }
            if (__roomJid != null) {
                __mm.Invite(XMPPHelper.GetJid(userid), __roomJid, subject);
            }
        }


        /// <summary>
        /// 邀请多人加入聊天室，只能创建聊天室的人邀请
        /// </summary>
        /// <param name="useridArray"></param>
        public void InviteMultiUser(string[] useridArray, string roomid = null) {
            if (roomid != null) {
                __roomJid = XMPPHelper.GetRoomJid(roomid);
            }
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
            if (__roomJid != null && !IsInRoom(__roomJid.ToString()) && IsOnline) {
                __roomInChating.TryAdd(__roomJid.ToString(), (byte)1);
                __nickname = nickname;
                __xmppClient.MessageGrabber.Add(__roomJid, new BareJidComparer(), new MessageCB(MessageCallback), null);
                __xmppClient.PresenceGrabber.Add(__roomJid, new BareJidComparer(), new PresenceCB(PresenceCallback), null);
                __mm.JoinRoom(__roomJid, nickname, true);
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

        /// <summary>
        /// 单对单发信息
        /// </summary>
        /// <param name="recepient">收件人userid</param>
        /// <param name="msg">讯息</param>
        public void SendMessage(string recepient, string msg) {
            var message = new Message {
                Type = MessageType.chat,
                To = XMPPHelper.GetJid(recepient),
                Body = msg
            };

            __xmppClient.Send(message);
        }

        /// <summary>
        /// 进入聊天室后，发群组讯息
        /// </summary>
        /// <param name="msg">讯息</param>
        public void SendGroupChatMessage(string msg, string roomid = null) {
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
        }

        public void SendGroupChatMessageWithFile(string msg, eFile[] files, string roomid = null) {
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
                    Task.Factory.StartNew(() => {
                        var flag = SetChatFiles(files);
                        if (flag) {
                            message.AddChild(new agsXMPP.protocol.x.data.Data() { Value = id.ToString("N") });
                            __xmppClient.Send(message);
                        }
                    });
                } else {
                    __xmppClient.Send(message);
                }
            }
        }

        //public void SendGroupChatMessageWithFile(string msg, Dictionary<Guid, byte[]> dict, string roomid = null) {
        //    if (roomid != null) {
        //        __roomJid = XMPPHelper.GetRoomJid(roomid);
        //    }
        //    if (__roomJid != null) {
        //        var message = new Message {
        //            Type = MessageType.groupchat,
        //            To = __roomJid,
        //            Body = msg
        //        };
        //        if (dict != null && dict.Count > 0) {
        //            List<eFile> files = new List<eFile>();
        //            foreach (var item in dict) {
        //                files.Add(new eFile() {
        //                    wType = "PHOTO",
        //                    wFileDataStreamID = item.Key,
        //                    wFileData = item.Value
        //                });
        //            }

        //            Task.Factory.StartNew(() => {
        //                var flag = SetChatFiles(files);
        //                if (flag) {
        //                    //message.AddChild(new agsXMPP.protocol.x.data.Data() { Value = id.ToString("N") });
        //                    __xmppClient.Send(message);
        //                }
        //            });
        //        } else {
        //            __xmppClient.Send(message);
        //        }
        //    }
        //}

        private void PresenceCallback(object sender, agsXMPP.protocol.client.Presence pres, object data) {
            if (pres.Error != null) {
                //进入房间有错误的话
                if (__roomInChating.ContainsKey(__roomJid.ToString())) {
                    byte v = 0;
                    __roomInChating.TryRemove(__roomJid.ToString(), out v);
                    __xmppClient.MessageGrabber.Remove(__roomJid);
                    __xmppClient.PresenceGrabber.Remove(__roomJid);
                }

                return;
            }

            //用户离开chatroom
            if (pres.Type == PresenceType.unavailable && UserLeaveRoom != null) {
                var dept = "";
                var userid = "";
                var name = "";
                ProccessMessage(pres.From.Resource, ref dept, ref userid, ref name);

                UserLeaveRoom(new Model.User() {
                    Name = name,
                    UserID = userid,
                    Dept = dept
                }, pres.From.User);
                //if (__roomInChating.ContainsKey(__roomJid.ToString())) {
                //    byte v = 0;
                //    __roomInChating.TryRemove(__roomJid.ToString(), out v);
                //    __xmppClient.MessageGrabber.Remove(__roomJid);
                //    __xmppClient.PresenceGrabber.Remove(__roomJid);
                //}
                return;
            }

            var mucX = pres.MucUser;

            //<item xmlns="http://jabber.org/protocol/muc#user" role="moderator" jid="demo01@davidchen-pc/agsXMPP" affiliation="owner" />
            //    <status xmlns="http://jabber.org/protocol/muc#user" code="110" />
            //    <status xmlns="http://jabber.org/protocol/muc#user" code="100" />
            //    <status xmlns="http://jabber.org/protocol/muc#user" code="201" />


            if (mucX != null)  // 201 =  room is awaiting configuration.
            {
                var list = mucX.SelectElements(typeof(Status)).OfType<Status>();
                if (list != null && list.Any(x => x.Code == StatusCode.RoomCreated)) {
                    agsXMPP.protocol.x.data.Data xdata = new agsXMPP.protocol.x.data.Data();
                    xdata.Type = agsXMPP.protocol.x.data.XDataFormType.submit;
                    xdata.AddField(new Field("FORM_TYPE", "roomconfig", FieldType.Hidden)).SetValue("http://jabber.org/protocol/muc#roomconfig");
                    xdata.AddField(new Field("muc#roomconfig_persistentroom", "persistentroom", FieldType.Boolean)).SetValue("1");
                    //xdata.AddField(new Field("muc#roomconfig_passwordprotectedroom", "Password Required to Enter?", FieldType.Boolean)).SetValue("1");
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
            }

            //if (mucX.HasStatus(201)) // 201 =  room is awaiting configuration.
            //    __mm.RequestInstantRoom(__roomJid);

            //if (NewUserEnterRoom != null)
            //    NewUserEnterRoom(new User() { UserID = e.Presence.From.User, Name = e.Presence.Nick });
        }

        void IqCB(object sender, IQ iq, object data) {
            //If the room creation fails because the specified room configuration options violate one or more service policies
            //(e.g., because the password for a password-protected room is blank),
            //the service MUST return a <not-acceptable/> error.
            //If the room owner cancels the initial configuration, the service MUST destroy the room,
            //making sure to send unavailable presence to the room owner
            //create room failed, cancel creation
            if (iq.Error != null && iq.Error.Code == ErrorCode.NotAcceptable) {
                if (__roomInChating.ContainsKey(__roomJid.ToString())) {
                    byte v = 0;
                    __roomInChating.TryRemove(__roomJid.ToString(), out v);
                    __xmppClient.MessageGrabber.Remove(__roomJid);
                    __xmppClient.PresenceGrabber.Remove(__roomJid);
                }

                var mamiq = new IQ() {
                    Type = IqType.set,
                    To = __roomJid
                };

                agsXMPP.protocol.x.data.Data xdata = new agsXMPP.protocol.x.data.Data();
                xdata.Type = agsXMPP.protocol.x.data.XDataFormType.cancel;
                mamiq.Query = new agsXMPP.Xml.Dom.Element() { TagName = "query", Namespace = @"http://jabber.org/protocol/muc#owner" };
                mamiq.Query.AddChild(xdata);
                mamiq.GenerateId();
                __xmppClient.IqGrabber.SendIq(mamiq, new IqCB(IqCB2));
            }
        }

        void IqCB2(object sender, IQ iq, object data) { }

        //group chat
        private void MessageCallback(object sender, agsXMPP.protocol.client.Message msg, object data) {
            if (IsInRoom(msg.From.Bare.ToString()) && NewGroupChatMessage != null && msg.Type == agsXMPP.protocol.client.MessageType.groupchat) {
                var dept = "";
                var userid = "";
                var name = "";
                ProccessMessage(msg.From.Resource, ref dept, ref userid, ref name);

                //image existed
                if (msg.HasTag(typeof(agsXMPP.protocol.x.data.Data))) {
                    var e = msg.SelectSingleElement(typeof(agsXMPP.protocol.x.data.Data));
                    var xdata = e as agsXMPP.protocol.x.data.Data;
                    var fileIDs = xdata.Value?.Split(',');

                    NewGroupChatMessage(new Model.User() {
                        Name = name,
                        UserID = userid,
                        Dept = dept
                    }, msg.From.User, msg.Body, fileIDs, msg.XDelay != null ? msg.XDelay.Stamp : DateTime.Now);
                } /*else if (msg.Body.Contains("image_")) {

                }*/ else {
                    NewGroupChatMessage(new Model.User() {
                        Name = name,
                        UserID = userid,
                        Dept = dept
                    }, msg.From.User, msg.Body, null, msg.XDelay != null ? msg.XDelay.Stamp : DateTime.Now);
                }

            }
        }

        //root
        private void __xmppClient_OnMessage(object sender, agsXMPP.protocol.client.Message msg) {
            if (NewMessage != null) {
                var dept = "";
                var userid = "";
                var name = "";
                ProccessMessage(msg.From.Resource, ref dept, ref userid, ref name);
                NewMessage(new Model.User() {
                    Name = name,
                    UserID = userid,
                    Dept = dept
                }, msg.Body, msg.XDelay != null ? msg.XDelay.Stamp : DateTime.Now);
            }
        }

        public string ProccessRichMessage(FlowDocument flowDocument) {
            return new TextRange(flowDocument.ContentStart, flowDocument.ContentEnd).Text;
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
            } else if (array.Length == 3) {
                dept = array[0];
                userid = array[1];
                name = array[2];
            }
        }



        //private void mm_OnInvite(object sender, MessageEventArgs e) {
        //    __roomJid = e.Message.From;

        //    if (NewInvitation != null)
        //        NewInvitation(e.Message.Value);
        //}


        private void __xmppClient_OnError(object sender, Exception ex) {
            loginResult?.TrySetResult(false);
            //__xmppClient.Close();
        }

        private void __xmppClient_OnAuthError(object sender, agsXMPP.Xml.Dom.Element e) {
            __xmppClient.Close();
            __instance = null;
            __isAuth = false;
            if (__userid != null) {
                XMPPHelper.CreateUser(__userid, XMPPHelper.LoginKey);

                __userid = null;
            }
            loginResult?.TrySetResult(false);
            ////if (OnAuthError != null) {
            ////    OnAuthError("Auth failure");
            ////}

        }

        private void __xmppClient_OnLogin(object sender) {
            __isAuth = true;
            __isOnline = true;
            __isSessionConflict = false;
            __isLogout = false;
            loginResult?.TrySetResult(true);

            if (UserConnected != null) {
                UserConnected();
            }
        }

        IMChatRepository repository = new IMChatRepository();
        public List<ofMessageArchive> GetLastMessageInChatRoom(string roomid) {
            return repository.GetLastMessageInChatRoom(new IMChatService.GetLastMessageInChatRoomRt() { pRoomId = roomid });
        }

        public List<ofMessageArchive> GetMessageHistoryInChatRoom(string roomid) {
            return repository.GetMessageHistoryInChatRoom(new IMChatService.GetMessageHistoryInChatRoomRt() { pRoomId = roomid });
        }

        public List<ofUserReadMessage> GetUserReadMessage(long userRid, long requestRid) {
            return repository.GetUserReadMessage(new IMChatService.GetUserReadMessageRt() { pUserRid = userRid, pRequestRid = requestRid });
        }

        public bool SetUserReadMessage(List<ofUserReadMessage> pList) {
            var list = new ArrayOfOfUserReadMessage();
            list.AddRange(pList);
            return repository.SetUserReadMessage(new SetUserReadMessageRt() { pLst = list });
        }

        public bool SetUserReadMessageByRoomId(long pRequestRid, string pRequestNo, long pUserRid, string pUserID, string dept) {
            var room = XMPPHelper.GetRoomStr(XMPPHelper.RoomId_Prefix + pRequestNo);
            return repository.SetUserReadMessageByRoomId(new SetUserReadMessageByRoomIdRt() { pRequestRid = pRequestRid, pRoomId = room, pUserRid = pUserRid, pUserId = pUserID, pDept = dept });
        }

        public int GetUnreadMessageCount(long pRequestRid, long pUserRid, string pRequestNo, string pUserID, string dept) {
            var room = XMPPHelper.GetRoomStr(XMPPHelper.RoomId_Prefix + pRequestNo);
            return repository.GetUnreadMessageCount(new GetUnreadMessageCountRt() { pRoomId = room, pRequestRid = pRequestRid, pUserRid = pUserRid, pUserId = pUserID, pDept = dept });

        }

        public int GetUnreadMessageCount_User(long pRequestRid, long pUserRid, string pRequestNo, string pUserID, string dept) {
            var room = XMPPHelper.GetRoomStr(XMPPHelper.RoomId_Prefix + pRequestNo);
            return repository.GetUnreadMessageCount_User(new GetUnreadMessageCountRt() { pRoomId = room, pRequestRid = pRequestRid, pUserRid = pUserRid, pUserId = pUserID, pDept = dept });

        }

        public List<string> GetUserRoom(string userid) {
            return repository.GetUserRoom(new IMChatService.GetUserRoomRt() { pUserID = userid });
        }

        //public bool EditMessage(string userid, string oldMessage, string newMessage) {
        //    return repository.EditMessage(new EditMessageRt() { pUserID = userid, pOldMessage = oldMessage, pNewMessage = newMessage });
        //    //return rtn.msg == "OK";
        //}

        public bool SetChatFiles(IEnumerable<eFile> files) {
            var list = new ArrayOfEFile();
            list.AddRange(files);
            return repository.SetChatFiles(new SetChatFilesRt() { pLst = list });
        }

        public IEnumerable<eFile> GetChatFiles(string[] fileIDs) {
            List<Guid> IDs = new List<Guid>();
            Array.ForEach(fileIDs, (id) => { IDs.Add(Guid.Parse(id)); });
            var list = new ArrayOfGuid();
            list.AddRange(IDs);
            return repository.GetChatFiles(new GetChatFilesRt() { pFileIDs = list });
        }

        //public Task SendUnicastMessageAsync(string recepient, string msg) {
        //    throw new NotImplementedException();
        //}
    }
}
