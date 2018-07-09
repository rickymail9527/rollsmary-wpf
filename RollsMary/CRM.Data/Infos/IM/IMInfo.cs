using CRM.Data.DataContext;
using CRM.Data.DataContext.IMChatDataContext;
using CRM.Data.Helpers;
using CRM.Data.RequestModels.IM;
using System;
using System.Collections.Generic;
using System.Linq;

namespace CRM.Data.Infos.IM {
    public class IMInfo {
        private string crmConnectionString = CRM.Data.Properties.Settings.Default.CRMConnectionString;
        private string imConnectionString = CRM.Data.Properties.Settings.Default.IMConnectionString;
        private string imdocConnectionString = CRM.Data.Properties.Settings.Default.CRM_IM_DocConnectionString;
        public List<GetUserLstForIMResult> GetUserLstForIM(GetUserLstForIM_Rt pRt, ref string pMsg) {
            List<GetUserLstForIMResult> _rtnList = null;
            try {
                using (IMDataContext _dc = new IMDataContext(crmConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetUserLstForIM(pRt.pDept, pRt.pStatus, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUserLstForIM", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public ofMessageArchive GetLastMessageInChatRoom(GetLastMessageInChatRoomRt pRt, ref string pMsg) {
            ofMessageArchive _rtn;

            try {
                using (IM_ServerDataContext _dc = new IM_ServerDataContext(imConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.ofMessageArchives.Where(x => x.toJID == pRt.pRoomId).OrderByDescending(x => x.sentDate).FirstOrDefault();
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetLastMessageInChatRoom", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<ofMessageArchive> GetMessageHistoryInChatRoom(GetMessageHistoryInChatRoomRt pRt, ref string pMsg) {
            List<ofMessageArchive> _rtn;

            try {
                using (IM_ServerDataContext _dc = new IM_ServerDataContext(imConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.ofMessageArchives.Where(x => x.toJID == pRt.pRoomId).OrderBy(x => x.sentDate).ToList();
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetLastMessageInChatRoom", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public int GetUnreadMessageCount(GetUnreadMessageCountRt pRt, ref string pMsg) {
            int _rtn;
            try {
                using (IM_ServerDataContext _dc = new IM_ServerDataContext(imConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    var readMsgIDs = _dc.ofUserReadMessages.Where(x => x.dept == pRt.pDept && x.requestRID == pRt.pRequestRid).Select(x => x.messageID).Distinct();
                    var totalMsgCount = _dc.ofMessageArchives.Where(x => x.toJID == pRt.pRoomId
                                            && !readMsgIDs.Contains(x.messageID ?? 0)
                                            && x.fromJID != null && x.toJIDResource.Substring(0, x.toJIDResource.IndexOf('_')) != pRt.pDept).Count();
                    _rtn = totalMsgCount;
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUnreadMessageCount", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public void SetUserReadMessageByRoomId(SetUserReadMessageByRoomIdRt pRt, ref string pMsg) {
            try {
                using (IM_ServerDataContext _dc = new IM_ServerDataContext(imConnectionString)) {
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

                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetUserReadMessageByRoomId", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetUserReadMessage(SetUserReadMessageRt pRt, ref string pMsg) {
            try {
                using (IM_ServerDataContext _dc = new IM_ServerDataContext(imConnectionString)) {
                    _dc.ofUserReadMessages.InsertAllOnSubmit(pRt.pLst);
                    _dc.SubmitChanges();
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetUserReadMessage", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<ofUserReadMessage> GetUserReadMessage(GetUserReadMessageRt pRt, ref string pMsg) {
            List<ofUserReadMessage> _rtn;
            try {
                using (IM_ServerDataContext _dc = new IM_ServerDataContext(imConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.ofUserReadMessages.Where(x => x.userID == pRt.pUserRid && x.requestRID == pRt.pRequestRid).ToList();
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetUserReadMessage", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<string> GetUserRoom(GetUserRoomRt pRt, ref string pMsg) {
            List<string> _rtn;
            try {
                using (IM_ServerDataContext _dc = new IM_ServerDataContext(imConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    var query = (from p in _dc.ofConParticipants
                                 join c in _dc.ofConversations on p.conversationID equals c.conversationID
                                 where c.room != null && p.bareJID != null && p.bareJID.Substring(0, p.bareJID.IndexOf('@')) == pRt.pUserID
                                 select c.room).Distinct();

                    _rtn = query.ToList();
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUserRoom", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void EditMessage(EditMessageRt pRt, ref string pMsg) {
            //string _rtn;
            try {
                using (IM_ServerDataContext _dc = new IM_ServerDataContext(imConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    var msg = _dc.ofMessageArchives.Where(x => x.fromJID.StartsWith(pRt.pUserID) && x.body == pRt.pOldMessage)
                        .OrderByDescending(x => x.messageID).FirstOrDefault();
                    msg.stanza.Replace(pRt.pOldMessage, pRt.pNewMessage);
                    msg.body = pRt.pNewMessage;

                    _dc.SubmitChanges();
                }
                //return pRt.pNewMessage;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("EditMessage", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void DeleteMessage(EditMessageRt pRt, ref string pMsg) {
            try {
                using (IM_ServerDataContext _dc = new IM_ServerDataContext(imConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    var msg = _dc.ofMessageArchives.Where(x => x.fromJID.StartsWith(pRt.pUserID) && x.body == pRt.pOldMessage)
                        .OrderByDescending(x => x.messageID).FirstOrDefault();

                    _dc.ofMessageArchives.DeleteOnSubmit(msg);

                    _dc.SubmitChanges();
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("EditMessage", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<eFile> GetChatFiles(GetChatFilesRt pRt, ref string pMsg) {
            List<eFile> _rtn;
            try {
                using (IM_DocDataContext _dc = new IM_DocDataContext(imdocConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.eFiles.Where(x => pRt.pFileIDs.Contains(x.wFileDataStreamID)).ToList();
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetChatFiles", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetChatFiles(SetChatFilesRt pRt, ref string pMsg) {
            try {
                using (IM_DocDataContext _dc = new IM_DocDataContext(imdocConnectionString)) {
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
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetChatFiles", _ex);
                throw new Exception(_ex.Message);
            }
        }
    }
}
