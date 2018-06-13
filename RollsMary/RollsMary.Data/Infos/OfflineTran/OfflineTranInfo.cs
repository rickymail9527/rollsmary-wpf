using AcsFabric.Data.Helper;
using RollsMary.Data.DataContext.OfflineTranDataContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.Data.Infos.OfflineTran {
    public class OfflineTranInfo {
        //private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string connectionString = Utils.GetConnectionString(CONNECTION_STRING_TYPE.ROLLSMARYCONNECTIONSTRING);
        //private string __localWritableConnectionString = Properties.Settings.Default.RollsMaryLocalWritableConnectionString;
        private string __localWritableConnectionString = Utils.GetConnectionString(CONNECTION_STRING_TYPE.ROLLSMARYLOCALWRITABLECONNECTIONSTRING);

        public List<GetOfflineTranBatchLstResult> GetOfflineTranBatchLst(long? pRowID) {
            List<GetOfflineTranBatchLstResult> _rtnList = null;
            try {
                using (OfflineTranDataContext _dc = new OfflineTranDataContext(__localWritableConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetOfflineTranBatchLst(pRowID).ToList();
                }
                return _rtnList;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOfflineTranLstResult> GetOfflineTranLst(long? pRowID, int? pCompNo) {
            List<GetOfflineTranLstResult> _rtnList = null;
            try {
                using (OfflineTranDataContext _dc = new OfflineTranDataContext(__localWritableConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetOfflineTranLst(pRowID, pCompNo).ToList();
                }
                return _rtnList;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public void SetOnline(int? pMainCompNo, DateTime? pStartSyncDateTime, DateTime? pLastSyncDateTime, ref int? pErrCode, ref string pMsg) {
            try {
                using (OfflineTranDataContext _dc = new OfflineTranDataContext(__localWritableConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _dc.SetOnline(pMainCompNo, pStartSyncDateTime, pLastSyncDateTime, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                throw new Exception(_ex.Message);
            }
        }

        public List<SetUserEnquiryLogResult> SetUserEnquiryLog(List<Share.Models.UserEnquiryLogModel> pLst, char? pActionType, int? pMainCompNo, string pNonceToken, ref int? pErrCode, ref string pMsg) {
            List<SetUserEnquiryLogResult> _rtnLst = null;
            try {
                using (OfflineTranDataContext _dc = new OfflineTranDataContext(__localWritableConnectionString)) {
                    _dc.CommandTimeout = 180;
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<Share.Models.UserEnquiryLogModel>(pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetUserEnquiryLog(pXML, pActionType, pMainCompNo, pNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOfflineOALstResult> GetOfflineOALst(long? pRowID, long? pBatchID, char? pStatus, DateTime? pUpdDt, ref string pMsg, string pOARefNo = "", string pRefNo = "") {
            List<GetOfflineOALstResult> _rtnLst = null;

            try {
                using (OfflineTranDataContext _dc = new OfflineTranDataContext(__localWritableConnectionString)) {
                    _dc.CommandTimeout = 180;
                    _rtnLst = _dc.GetOfflineOALst(pRowID, pStatus, pOARefNo, pRefNo, pUpdDt, pBatchID, 1, int.MaxValue).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetOfflineOALst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOfflineTranDtlMappingLstResult> GetOfflineTranDtlMappingLst(long? pTranRID, int? pCompNo) {
            List<GetOfflineTranDtlMappingLstResult> _rtnList = null;
            try {
                using (OfflineTranDataContext _dc = new OfflineTranDataContext(__localWritableConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetOfflineTranDtlMappingLst(pTranRID, pCompNo, 'Y', null, null, null).ToList();
                }
                return _rtnList;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public void ClearRollsMary_Offline(int? pMainCompNo, ref int? pErrCode, ref string pMsg) {
            try {
                using (OfflineTranDataContext _dc = new OfflineTranDataContext(__localWritableConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _dc.ClearRollsMary_Offline(pMainCompNo, 0, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                throw new Exception(_ex.Message);
            }
        }

        public void SetFailedOA(string pFailedOAXMLStr, int? pMainCompNo, long? pBatchID, DateTime? pFailedDateTime, ref int? pErrCode, ref string pMsg) {
            try {
                using (OfflineTranDataContext _dc = new OfflineTranDataContext(__localWritableConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();

                    XElement pXML = XElement.Parse(pFailedOAXMLStr);

                    _dc.SetFailedOA(pXML, pMainCompNo, pBatchID, pFailedDateTime, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
    }
}
