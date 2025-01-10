using RollsMary.Data.DataContext.UpdateClientContext;
using RollsMary.Data.RequestModels.UpdateClient;
using System;
using System.Collections.Generic;
using System.Linq;


namespace RollsMary.Data.Infos.UpdateClient {

    public class UpdateClientInfo {
        private string connectionString = Properties.Settings.Default.RollsMaryRptConnectionString;

        public GetSysTable_ByItemCode_UpdateClientResult GetSysTable_ByItem_UpdateClient(string pItemCode, ref string pMsg) {
            GetSysTable_ByItemCode_UpdateClientResult _rtn = null;
            try {
                using (UpdateClientDataContext _dc = new UpdateClientDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    List<GetSysTable_ByItemCode_UpdateClientResult> _lst = new List<GetSysTable_ByItemCode_UpdateClientResult>();
                    _lst = _dc.GetSysTable_ByItemCode_UpdateClient(pItemCode).ToList();
                    if (_lst.Count > 0)
                        _rtn = _lst.FirstOrDefault();
                    pMsg = "OK";
                    return _rtn;
                }
            }
            catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetEndPointByCageCodeInResult GetEndPointByCageCodeIn(string pCageCodeIn, ref string pMsg) {
            List<GetEndPointByCageCodeInResult> _lst = new List<GetEndPointByCageCodeInResult>();

            GetEndPointByCageCodeInResult _endPointData = new GetEndPointByCageCodeInResult();
            try {
                using (UpdateClientDataContext _dc = new UpdateClientDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _lst = _dc.GetEndPointByCageCodeIn(pCageCodeIn).ToList();
                    if (_lst.Count > 0)
                        _endPointData = _lst.FirstOrDefault();
                    pMsg = "OK";
                }
                return _endPointData;
            }
            catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetEndPointByCageCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public RefreshProcessTokenResult RefreshProcessToken(RefreshProcessTokenRt pRt, ref string pMsg) {
            RefreshProcessTokenResult _rtn = null;
            try {
                using (UpdateClientDataContext _dc = new UpdateClientDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    List<RefreshProcessTokenResult> _lst = new List<RefreshProcessTokenResult>();
                    _lst = _dc.RefreshProcessToken(pRt.pSerialNumber, pRt.pProcessToken).ToList();
                    if (_lst.Count > 0) {
                        _rtn = _lst.FirstOrDefault();
                    }
                    pMsg = "OK";
                    return _rtn;
                }
            }
            catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog(nameof(RefreshProcessToken), _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetProcessTokenResult GetProcessToken(ref string pMsg) {
            GetProcessTokenResult _rtn = null;
            try {
                using (UpdateClientDataContext _dc = new UpdateClientDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    List<GetProcessTokenResult> _lst = new List<GetProcessTokenResult>();
                    _lst = _dc.GetProcessToken(null).ToList();
                    if (_lst.Count > 0)
                        _rtn = _lst.FirstOrDefault();
                    pMsg = "OK";
                    return _rtn;
                }
            }
            catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog(nameof(GetProcessToken), _ex);
                throw new Exception(_ex.Message);
            }
        }

    }
}
