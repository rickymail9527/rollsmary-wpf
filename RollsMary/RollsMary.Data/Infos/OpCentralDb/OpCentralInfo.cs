using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RollsMary.Data.DataContext.OpCentralDbContext;
using RollsMary.Data.RequestModels.OpCentralDb;
using RollsMary.Share.Global.Constants;
using RollsMary.Share;
using RollsMary.Share.Resources;
using System.Xml.Linq;
using AcsFabric.Data.Helper;

namespace RollsMary.Data.Infos.OpCentralDb {
    public class OpCentralInfo {
        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMary_Operate_CentralConnectionString;

        public List<GetOperateTranDtlByRefNoOutsideBySeqNoResult> GetOperateTranDtlByRefNoOutsideBySeqNo(GetOperateTranDtlByRefNoOutsideBySeqNoRt pRt, ref string pMsg) {
            var _rtnList = new List<GetOperateTranDtlByRefNoOutsideBySeqNoResult>();
            try {
                using (OpCentralBidDataContext _dc = new OpCentralBidDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetOperateTranDtlByRefNoOutsideBySeqNo(pRt.pRefNoOutside,pRt.pSeqNo,pRt.pIsCentralRequest).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSysTableByItemCodeResult> GetSysTableByItemCode(GetSysTableByItemCodeRt pRt, ref string pMsg) {
            var _rtnList = new List<GetSysTableByItemCodeResult>();
            try {
                using (OpCentralBidDataContext _dc = new OpCentralBidDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSysTableByItemCode(pRt.pItemCode).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOperateTranCompListResult> GetOpTranCompList(GetOperateTranCompListRt pRt,ref string pMsg) {
            var _rtnList = new List<GetOperateTranCompListResult>();
            try {
                using (OpCentralBidDataContext _dc = new OpCentralBidDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetOperateTranCompList(pRt.pTranRID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void WriteErrorLog(WriteErrorLogRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (OpCentralBidDataContext _dc = new OpCentralBidDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.WriteErrorLog(pRt.pMainCompNo, pRt.pCompNo, pRt.pLogCode, pRt.pLogInfo, ref pErrCode, ref pMsg);
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetOperateTranCustHisResult> GetOperateTranCustHis(GetOperateTranCustHisRt pRt,ref string pMsg) {
            var _rtnList = new List<GetOperateTranCustHisResult>();
            try {
                using (OpCentralBidDataContext _dc = new OpCentralBidDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetOperateTranCustHis(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long OperateTranInsertUpdate(OperateTranInsertUpdateRt pRt, ref string pMsg) {
            //RecOperate _updType = RecOperate.Ins;
            GetOperateTranDtlByRefNoOutsideBySeqNoResult _PrevDataClone = new GetOperateTranDtlByRefNoOutsideBySeqNoResult();
            //GetOperateTranDtlByRefNoOutsideBySeqNoResult _PrevData;
            //Previou record
            //if (pRt.pOperateTranDtl.RowID == 0) {
            //    _updType = RecOperate.Ins;
            //    _PrevData = new GetOperateTranDtlByRefNoOutsideBySeqNoResult();
            //} else {
            //    _updType = RecOperate.Upd;
            //    _PrevData = pRt.pOperateTranDtl;
            //    Utils.CopyClassProperties(_PrevData, ref _PrevDataClone);
            //}

            if (pRt.pOperateTranDtl.wStatusSMS == "0" && pRt.pOperateTranDtl.wStatusOperate == "6") {
                new Exception(Lang.global_msgErrOperateQuitBeforeStart);
            }

            int? _rtn = -1;
            string _msg = "";
            long? _rid = null;

            using (OpCentralBidDataContext _dc =new OpCentralBidDataContext(connectionString)) {
                XElement _xmlTranDtlLst = null;
                XElement _xmlCompLst = null;
                XElement _xmlTranIOULst = null;
                XElement _xmlTranCustHisLst = null;

                //This function currently not using TranIOU
                pRt.pOperateTranIOULst = new List<GetOperateTranIOUListResult>();
                if (pRt.pOperateTranDtl != null) {
                    List<GetOperateTranDtlByRefNoOutsideBySeqNoResult> _tranDtlLst = new List<GetOperateTranDtlByRefNoOutsideBySeqNoResult>();
                    _tranDtlLst.Add(pRt.pOperateTranDtl);
                    string _tranDtlLstStr = Transform.ToXML<GetOperateTranDtlByRefNoOutsideBySeqNoResult>(_tranDtlLst).InnerXml;
                    _xmlTranDtlLst = XElement.Parse(_tranDtlLstStr);
                }
                if (pRt.pOperateTranCompLst != null) {
                    string _tranIOULstStr = Transform.ToXML<GetOperateTranCompListResult>(pRt.pOperateTranCompLst).InnerXml;
                    _xmlTranIOULst = XElement.Parse(_tranIOULstStr);
                }
                if (pRt.pOperateTranCustHisLst != null) {
                    string _tranCustHisLstStr = Transform.ToXML<GetOperateTranCustHisResult>(pRt.pOperateTranCustHisLst).InnerXml;
                    _xmlTranCustHisLst = XElement.Parse(_tranCustHisLstStr);
                }

                _dc.OperateTranInsertUpdate("", pRt.pMainCompNo, "", pRt.pIsOutside, _xmlTranDtlLst, _xmlCompLst, _xmlTranIOULst, _xmlTranCustHisLst, ref _rtn, ref _rid, ref _msg);

                if (_rtn == null) {
                    _rtn = -1;
                }

                string _rsltMsg = (_rtn == 0) ? "OK" : _msg;
                if (_rsltMsg!=""&& _rsltMsg != "OK") {
                    throw new Exception(_rsltMsg);
                } else {
                    return _rid ?? 0;
                }
            }
        }

        public void OperateUpdateAllowTranForBid(OperateUpdateAllowTranForBidRt pRt,ref string pMsg) {
            try {
                using (OpCentralBidDataContext _dc = new OpCentralBidDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.OperateUpdateAllowTranForBid(pRt.pRefNoOutside, pRt.pIsAllow);
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAppsRegistrationInfoByAppsIDResult> GetAppsRegistrationInfoByAppsID(GetAppsRegistrationInfoByAppsIDRt pRt,ref string pMsg) {
            var _rtnList = new List<GetAppsRegistrationInfoByAppsIDResult>();
            try {
                using (OpCentralBidDataContext _dc = new OpCentralBidDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetAppsRegistrationInfoByAppsID(pRt.pAppsID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void WriteOperateTranLog(WriteOperateTranLogRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (OpCentralBidDataContext _dc = new OpCentralBidDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.WriteOperateTranLog(pRt.pOperation, pRt.pRefNo, pRt.pRefNoOutside, pRt.pDataObj, pRt.pIsError, pRt.pErrorMsg, ref pErrCode, ref pMsg);
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
    }
}
