using AcsFabric.Data.Helper;
//using RollsMary.Data.RequestModels.EMI;
using RollsMary.Data.DataContext.EMIDataContext;
using RollsMary.Data.RequestModels.EMI;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.Data.Infos.EMI {
    public class EMIInfo {
        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        public List<GetUsrCapitalTranResult> GetUsrCapitalTran(GetUsrCapitalTranRt pRt, ref string pMsg) {
            List<GetUsrCapitalTranResult> _rtnList = null;
            try {
                using (EMIDataContext _dc = new EMIDataContext(connectionString)) {
                    _rtnList = _dc.GetUsrCapitalTran(pRt.pAgentCodeIn, pRt.pAgentCName, pRt.pUsrRid, pRt.pLineGrp, pRt.pType, pRt.pStatus, pRt.pTranType, pRt.pRefNo,
                                                        pRt.pCompNo, pRt.bCageCodeIn, pRt.pCurrCode, pRt.pLocation, pRt.pLocationGrp, pRt.pFmDate, pRt.pToDate,
                                                        pRt.pShowStoreOutstanding, (short)pRt.pDayIssueInterest, pRt.pIOUTType, pRt.pIOURefNo, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetCapitalTran_Store_RefNoResult GetCapitalTran_Store_RefNo(GetCapitalTran_Store_RefNoRt pRt, ref string pMsg) {
            GetCapitalTran_Store_RefNoResult _rtn = null;
            try {
                using (EMIDataContext _dc = new EMIDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetCapitalTran_Store_RefNo(pRt.pRowID, pRt.pRefNo, pRt.pTranType).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetUsrCapitalTran_Store_RefNoResult GetUsrCapitalTran_Store_RefNo(GetUsrCapitalTran_Store_RefNoRt pRt, ref string pMsg) {
            GetUsrCapitalTran_Store_RefNoResult _rtn = null;
            try {
                using (EMIDataContext _dc = new EMIDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetUsrCapitalTran_Store_RefNo(pRt.pRowID, pRt.pRefNo, pRt.pTranType).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetUsrCapitalResult> SetUsrCapital(SetUsrCapitalRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetUsrCapitalResult> _rtn = null;

            try {
                using (EMIDataContext _dc = new EMIDataContext(connectionString)) {

                    XElement pXML = null;
                    string _pXMLStr = AcsUtils.TransferCentre_ToXML(pRt.pTransferModel).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtn = _dc.SetUsrCapital(pXML, pRt.bMainCompNo, pRt.bMainCageCodeIn, pRt.bMainCounter, pRt.pUsrRid, pRt.pRequestRid, pRt.pTranType, pRt.pRemark, pRt.pSysRemark, pRt.pUpdBy, pRt.pAuthBy, pRt.pTryRun, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetUsrCapital", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetUsrChipTranResult> GetUsrChipTran(GetUsrChipTranRt pRt, ref string pMsg) {
            List<GetUsrChipTranResult> _rtnList = null;
            try {
                using (EMIDataContext _dc = new EMIDataContext(connectionString)) {
                    _rtnList = _dc.GetUsrChipTran(pRt.pUsrRid, pRt.pUsrCName, pRt.pLineGrp, pRt.pLocation, pRt.pLocationGrp, pRt.pCompNo, pRt.bCageCodeIn, pRt.pCurrCode, pRt.pFmDate, pRt.pToDate,
                        pRt.pType, pRt.pTranType, pRt.pStatus, pRt.pIsInternal, pRt.pIsForeignGrp, pRt.bSort, pRt.bPageNum, pRt.bPageSize
                    ).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetUsrChipTran_RefNoResult GetUsrChipTran_RefNo(GetUsrChipTran_RefNoRt pRt, ref string pMsg) {
            GetUsrChipTran_RefNoResult _rtn = null;
            try {
                using (EMIDataContext _dc = new EMIDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetUsrChipTran_RefNo(pRt.pRowID, pRt.pRefNo, pRt.pTranType).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetUsrChipTranWithdrawResult> SetUsrChipTranWithdraw(SetUsrChipTranWithdrawRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetUsrChipTranWithdrawResult> _rtn = null;
            try {
                using (EMIDataContext _dc = new EMIDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetUsrChipTranResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtn = _dc.SetUsrChipTranWithdraw(pXML, pRt.pUsrRid, pRt.bMainCompNo, pRt.bMainCageCodeIn, pRt.bMainCounter, pRt.pUpdBy, pRt.pAuthBy, pRt.pTryRun, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetUsrChipTranWithdraw", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetUsrChipTranResult> SetUsrChipTran(SetUsrChipTranRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetUsrChipTranResult> _rtn = null;

            try {
                using (EMIDataContext _dc = new EMIDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetUsrChipTran_RefNoResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtn = _dc.SetUsrChipTran(pXML, pRt.bActionType, pRt.pGuid, pRt.bMainCompNo, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetUsrChipTran", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetUsrChipTranEditResult> SetUsrChipTranEdit(SetUsrChipTranEditRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetUsrChipTranEditResult> _rtn = null;

            try {
                using (EMIDataContext _dc = new EMIDataContext(connectionString)) {

                    XElement pXML = null;
                    string _pXMLStr = AcsUtils.TransferCentre_ToXML(pRt.pTransferModel).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtn = _dc.SetUsrChipTranEdit(pXML, pRt.pUsrChipTranRid, pRt.bMainCompNo, pRt.pUpdBy, pRt.pAuthBy, pRt.pTryRun, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetUsrChipTranEdit", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetUsrDepositWithdrawRequestResult> GetUsrDepositWithdrawRequest(GetUsrDepositWithdrawRequestRt pRt, ref int? pErrCode, ref string pMsg) {
            List<GetUsrDepositWithdrawRequestResult> _rtn = null;

            try {
                using (EMIDataContext _dc = new EMIDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetUsrDepositWithdrawRequest(pRt.pUsrCName, pRt.pUsrRid, pRt.pLocation, pRt.pLocationGrp, pRt.pCompNo, pRt.bCageCodeIn, pRt.pCurrCode, pRt.pFmDate, pRt.pToDate, pRt.pTranType, pRt.pIsVoid, pRt.pStatus, pRt.pRefNo, pRt.pSelectionMode, pRt.pLineGrp, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUsrDepositWithdrawRequest", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetUsrDepositWithdrawRequestResult> SetUsrDepositWithdrawRequest(SetUsrDepositWithdrawRequestRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetUsrDepositWithdrawRequestResult> _rtn = null;
            try {
                using (EMIDataContext _dc = new EMIDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetUsrDepositWithdrawRequest_ByRowIDResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtn = _dc.SetUsrDepositWithdrawRequest(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;

                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetUsrDepositWithdrawRequest", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetUsrDepositWithdrawRequest_ByRowIDResult GetUsrDepositWithdrawRequest_ByRowID(GetUsrDepositWithdrawRequest_ByRowIDRt pRt, ref int? pErrCode, ref string pMsg) {
            GetUsrDepositWithdrawRequest_ByRowIDResult _rtn = null;

            try {
                using (EMIDataContext _dc = new EMIDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetUsrDepositWithdrawRequest_ByRowID(pRt.pRowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUsrDepositWithdrawRequest_ByRowID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetUsrChipCapitalBalResult> GetUsrChipCapitalBal(GetUsrChipCapitalBalRt pRt, ref int? pErrCode, ref string pMsg) {
            List<GetUsrChipCapitalBalResult> _rtn = null;

            try {
                using (EMIDataContext _dc = new EMIDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetUsrChipCapitalBal(pRt.pUsrCName, pRt.pHaveBal, pRt.pUsrId, pRt.pBTMCardNo, pRt.pLineGrp, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUsrChipCapitalBal", _ex);
                throw new Exception(_ex.Message);
            }
        }


    }
}