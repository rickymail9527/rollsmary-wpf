using CRM.Data.DataContext;
using CRM.Data.Helpers;
using CRM.Data.RequestModels.IM;
using System;
using System.Collections.Generic;
using System.Linq;

namespace CRM.Data.Infos.IM {
    public class IMInfo {
        private string crmConnectionString = CRM.Data.Properties.Settings.Default.CRMConnectionString;
        private string openfireConnectionString = CRM.Data.Properties.Settings.Default.OpenFireConnectionString;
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
                using (IM_ServerDataContext _dc = new IM_ServerDataContext(openfireConnectionString)) {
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
                using (IM_ServerDataContext _dc = new IM_ServerDataContext(openfireConnectionString)) {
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
    }
}
