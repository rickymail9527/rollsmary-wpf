
using IM.WebAPI.DataContext;
using IM.WebAPI.RequestModels;
using Newtonsoft.Json;
using RollsMary.Share.WebAPI.Helper;
using RollsMary.Share.WebAPI.Models;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Web;

namespace IM.Data.Infos {
    public class IMInfo {

        //private string imConnectionString = Data.Properties.Settings.Default.CRM_IMConnectionString;


        public List<ofMessageArchive> GetLastMessageInChatRoom(GetLastMessageInChatRoomRt pRt, ref string pMsg) {
            List<ofMessageArchive> _rtn=new List<ofMessageArchive>();
            DateTime _now = DateTime.UtcNow;
            try {
                using (IM_ServerDataContext _dc = new IM_ServerDataContext()) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.ofMessageArchives.Where(x => x.toJID == pRt.pRoomId).OrderByDescending(x => x.sentDate).Take(3).ToList();
                }
                pMsg = "OK";
                
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("GetLastMessageInChatRoom", _ex);
                //throw new Exception(_ex.Message);
            }

            Logging("GetLastMessageInChatRoom", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rtn), pMsg == "OK" ? 200 : 400, 0, "");
            InspectError(pMsg);
            return _rtn;
        }

        public List<ofMessageArchive> GetMessageHistoryInChatRoom(GetMessageHistoryInChatRoomRt pRt, ref string pMsg) {
            List<ofMessageArchive> _rtn=new List<ofMessageArchive>();
            DateTime _now = DateTime.UtcNow;
            try {
                using (IM_ServerDataContext _dc = new IM_ServerDataContext()) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.ofMessageArchives.Where(x => x.toJID == pRt.pRoomId).OrderBy(x => x.sentDate).ToList();
                }
                pMsg = "OK";
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("GetLastMessageInChatRoom", _ex);
                //throw new Exception(_ex.Message);
            }

            Logging("GetMessageHistoryInChatRoom", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rtn), pMsg == "OK" ? 200 : 400, 0, "");
            InspectError(pMsg);
            return _rtn;
        }

        public int GetUnreadMessageCount(GetUnreadMessageCountRt pRt, ref string pMsg) {
            int _rtn=0;
            DateTime _now = DateTime.UtcNow;
            try {
                using (IM_ServerDataContext _dc = new IM_ServerDataContext()) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    var readMsgIDs = _dc.ofUserReadMessages.Where(x => x.dept == pRt.pDept && x.requestRID == pRt.pRequestRid).Select(x => x.messageID).Distinct();
                    var totalMsgCount = _dc.ofMessageArchives.Where(x => x.toJID == pRt.pRoomId
                                            && !readMsgIDs.Contains(x.messageID ?? 0)
                                            && x.fromJID != null && x.toJIDResource.Substring(0, x.toJIDResource.IndexOf('_')) != pRt.pDept).Count();
                    _rtn = totalMsgCount;
                }
                pMsg = "OK";
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("GetUnreadMessageCount", _ex);
                //throw new Exception(_ex.Message);
            }

            Logging("GetUnreadMessageCount", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rtn), pMsg == "OK" ? 200 : 400, 0, "");
            InspectError(pMsg);
            return _rtn;

        }

        public int GetUnreadMessageCount_User(GetUnreadMessageCountRt pRt, ref string pMsg) {
            int _rtn=0;
            DateTime _now = DateTime.UtcNow;
            try {
                using (IM_ServerDataContext _dc = new IM_ServerDataContext()) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    var readMsgIDs = _dc.ofUserReadMessages.Where(x => x.userID == pRt.pUserRid && x.requestRID == pRt.pRequestRid).Select(x => x.messageID).Distinct();
                    var totalMsgCount = _dc.ofMessageArchives.Where(x => x.toJID == pRt.pRoomId
                                            && !readMsgIDs.Contains(x.messageID ?? 0)
                                            && x.fromJID != null && x.fromJID.Substring(0, x.fromJID.IndexOf('@')) != pRt.pUserId).Count();
                    _rtn = totalMsgCount;
                }
                pMsg = "OK";
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("GetUnreadMessageCount", _ex);
                //throw new Exception(_ex.Message);
            }

            Logging("GetUnreadMessageCount", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rtn), pMsg == "OK" ? 200 : 400, 0, "");
            InspectError(pMsg);
            return _rtn;
        }

        public void SetUserReadMessageByRoomId(SetUserReadMessageByRoomIdRt pRt, ref string pMsg) {
            DateTime _now = DateTime.UtcNow;
            try {
                using (IM_ServerDataContext _dc = new IM_ServerDataContext()) {
                    var readMsgIDs = _dc.ofUserReadMessages.Where(x => x.userID == pRt.pUserRid && x.requestRID == pRt.pRequestRid).Select(x => x.messageID);
                    var msgIDs = _dc.ofMessageArchives
                        .Where(x => x.toJID == pRt.pRoomId && x.fromJID != null && x.fromJID.Substring(0, x.fromJID.IndexOf('@')) != pRt.pUserId
                    && !readMsgIDs.Contains(x.messageID ?? 0)).Select(x => x.messageID);

                    var objs = new List<ofUserReadMessage>();
                    foreach (var id in msgIDs) {
                        objs.Add(new ofUserReadMessage() { userID = pRt.pUserRid, requestRID = pRt.pRequestRid, messageID = id ?? 0, dept = pRt.pDept });
                    }
                    _dc.ofUserReadMessages.InsertAllOnSubmit(objs);
                    _dc.SubmitChanges();
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("SetUserReadMessageByRoomId", _ex);
                //throw new Exception(_ex.Message);
            }

            Logging("SetUserReadMessageByRoomId", _now, JsonConvert.SerializeObject(pRt), string.Empty, pMsg == "OK" ? 200 : 400, 0, "");
            InspectError(pMsg);
        }

        public void SetUserReadMessage(SetUserReadMessageRt pRt, ref string pMsg) {
            DateTime _now = DateTime.UtcNow;
            try {
                using (IM_ServerDataContext _dc = new IM_ServerDataContext()) {
                    _dc.ofUserReadMessages.InsertAllOnSubmit(pRt.pLst);
                    _dc.SubmitChanges();
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("SetUserReadMessage", _ex);
                //throw new Exception(_ex.Message);
            }

            Logging("SetUserReadMessage", _now, JsonConvert.SerializeObject(pRt), string.Empty, pMsg == "OK" ? 200 : 400, 0, "");
            InspectError(pMsg);
        }

        public List<ofUserReadMessage> GetUserReadMessage(GetUserReadMessageRt pRt, ref string pMsg) {
            List<ofUserReadMessage> _rtn=new List<ofUserReadMessage>();
            DateTime _now = DateTime.UtcNow;
            try {
                using (IM_ServerDataContext _dc = new IM_ServerDataContext()) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.ofUserReadMessages.Where(x => x.userID == pRt.pUserRid && x.requestRID == pRt.pRequestRid).ToList();
                }
                pMsg = "OK";
               
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("SetUserReadMessage", _ex);
                //throw new Exception(_ex.Message);
            }

            Logging("GetUserReadMessage", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rtn), pMsg == "OK" ? 200 : 400, 0, "");
            InspectError(pMsg);
            return _rtn;
        }

        public List<string> GetUserRoom(GetUserRoomRt pRt, ref string pMsg) {
            List<string> _rtn=new List<string>();
            DateTime _now = DateTime.UtcNow;
            try {
                using (IM_ServerDataContext _dc = new IM_ServerDataContext()) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    var query = (from p in _dc.ofConParticipants
                                 join c in _dc.ofConversations on p.conversationID equals c.conversationID
                                 where c.room != null && p.bareJID != null && p.bareJID.Substring(0, p.bareJID.IndexOf('@')) == pRt.pUserID
                                 select c.room).Distinct();

                    _rtn = query.ToList();
                }
                pMsg = "OK";
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("GetUserRoom", _ex);
                //throw new Exception(_ex.Message);
            }

            Logging("GetUserReadMessage", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rtn), pMsg == "OK" ? 200 : 400, 0, "");
            InspectError(pMsg);
            return _rtn;
        }

        //未使用
        public void EditMessage(EditMessageRt pRt, ref string pMsg) {
            //string _rtn;
            try {
                using (IM_ServerDataContext _dc = new IM_ServerDataContext()) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    var msg = _dc.ofMessageArchives.Where(x => x.fromJID.StartsWith(pRt.pUserID) && x.body == pRt.pOldMessage)
                        .OrderByDescending(x => x.messageID).FirstOrDefault();
                    msg.stanza.Replace(pRt.pOldMessage, pRt.pNewMessage);
                    msg.body = pRt.pNewMessage;

                    _dc.SubmitChanges();
                }
                pMsg = "OK";
                //return pRt.pNewMessage;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("EditMessage", _ex);
                throw new Exception(_ex.Message);
            }
        }
        //未使用
        public void DeleteMessage(EditMessageRt pRt, ref string pMsg) {
            try {
                using (IM_ServerDataContext _dc = new IM_ServerDataContext()) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    var msg = _dc.ofMessageArchives.Where(x => x.fromJID.StartsWith(pRt.pUserID) && x.body == pRt.pOldMessage)
                        .OrderByDescending(x => x.messageID).FirstOrDefault();

                    _dc.ofMessageArchives.DeleteOnSubmit(msg);

                    _dc.SubmitChanges();
                }
                pMsg = "OK";
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("EditMessage", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<eFile> GetChatFiles(Guid[] fileIDs, ref string pMsg) {
            List<eFile> _rtn = new List<eFile>();
            DateTime _now = DateTime.UtcNow;
            try {
                using (IM_DocDataContext _dc = new IM_DocDataContext()) {
                    _rtn = _dc.eFiles.Where(x => fileIDs.Contains(x.wFileDataStreamID)).ToList();
                }
                pMsg = "OK";
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("GetChatFiles", _ex);
                //throw new Exception(_ex.Message);
            }

            Logging("GetChatFiles", _now, JsonConvert.SerializeObject(new { fileIDs = fileIDs } ), JsonConvert.SerializeObject(_rtn), pMsg == "OK" ? 200 : 400, 0, "");
            InspectError(pMsg);
            return _rtn;
        }

        public void SetChatFiles(SetChatFilesRt pRt, ref string pMsg) {
            DateTime _now = DateTime.UtcNow;
            try {
                using (IM_DocDataContext _dc = new IM_DocDataContext()) {
                    foreach (var item in pRt.pLst) {
                        item.wCrtDt = DateTime.Now;
                        item.wUpdDt = DateTime.Now;
                        item.wDocName = item.wDocName ?? "";
                        item.wDocExt = item.wDocExt ?? "";

                        item.wStatus = 'A';
                    }
                    _dc.eFiles.InsertAllOnSubmit(pRt.pLst);
                    _dc.SubmitChanges();
                }
                pMsg = "OK";
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("SetChatFiles", _ex);
                //throw new Exception(_ex.Message);
            }

            Logging("SetChatFiles", _now, JsonConvert.SerializeObject(pRt), string.Empty, pMsg == "OK" ? 200 : 400, 0, "");
            InspectError(pMsg);
        }

        public void SetXmppLog(SetXmppLogRt pRt) {
            DateTime _now = DateTime.UtcNow;
            Logging("SetXmppLog", _now, pRt.pContent, string.Empty, 200, 0, "");
        }

        private void InspectError(string pErrMsg) {
            if (pErrMsg!= "OK")
                throw new Exception(pErrMsg);
        }

        public static void Logging(string pApiName, DateTime pRequestTimeUTC, string pRequestBody, string pResponseBody, decimal pResponseStatus, long pUserRid, string pAdditionalKey) {
            if (ConfigurationManager.AppSettings["ElasticSearchEndPoint"] != null) {
                string _elasticEndpoint = ConfigurationManager.AppSettings["ElasticSearchEndPoint"].ToString();
                string _indexName = "rollsmary-webapi-im-" + Utils.Now.ToString("yyyyMMdd");
                APICallLoggingModel _log = new APICallLoggingModel() {
                    RequestTimeUTC = pRequestTimeUTC,
                    ClientIP = HttpContext.Current != null ? HttpContext.Current.Request.UserHostAddress : "",
                    App = "IM_API",
                    Direction = LoggingDirection.IN,
                    ApiName = pApiName,
                    ClientRequestTime = new DateTime(1990, 1, 1),
                    ResponseTimeUTC = DateTime.UtcNow,
                    RequestBody = pRequestBody,
                    ResponseStatus = pResponseStatus,
                    ResponseBody = pResponseBody,
                    UserRID = pUserRid,
                    AdditionalKey = pAdditionalKey
                };

                Utils.ElasticLoggingApiCall(_elasticEndpoint, _indexName, _log);
            }
        }
    }
}
