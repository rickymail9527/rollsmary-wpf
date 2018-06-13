using AcsFabric.Data.Helper;
using RollsMary.IISMonitorModel.DataContext;
using RollsMary.IISMonitorModel.Helper;
using RollsMary.IISMonitorModel.RequestModels;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.IISMonitorModel.Infos {

    public class RollsMaryInfo {
        //private string __localWritableConnectionString = RollsMary.IISMonitor.Properties.Settings.Default.RollsMaryLocalWritableConnectionString;
        private string __localWritableConnectionString = Utils.GetConnectionString(CONNECTION_STRING_TYPE.ROLLSMARYLOCALWRITABLECONNECTIONSTRINGFORIISMONITORMODEL);
        //private string connectionString = RollsMary.IISMonitor.Properties.Settings.Default.RollsMaryConnectionString;
        private string connectionString = Utils.GetConnectionString(CONNECTION_STRING_TYPE.ROLLSMARYCONNECTIONSTRINGFORIISMONITORMODEL);

        public List<CheckOfflineOAResult> CheckOfflineOA(CheckOfflineOARt pRt, ref int? pErrCode, ref string pErrMsg) {
            List<CheckOfflineOAResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnList = _dc.CheckOfflineOA(pRt.pLastOfflineDateTime, pRt.pCompNo, pRt.pMainCompNo, ref pErrCode, ref pErrMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pErrMsg, pErrCode)) {
                    pErrMsg = "OK";
                }

                return _rtnList;
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        public List<GetIISResult> GetIIS(long pRowID) {
            List<GetIISResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnList = _dc.GetIIS(pRowID).ToList();
                }
                return _rtnList;
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        public List<GetIISLstResult> GetIISLst() {
            List<GetIISLstResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnList = _dc.GetIISLst().ToList();
                }
                return _rtnList;
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        public List<GetOfflineOALstResult> GetOfflineOALst(GetOfflineOALstRt pRt) {
            List<GetOfflineOALstResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnList = _dc.GetOfflineOALst(pRt.pRowID, pRt.pStatus, pRt.pOARefNo, pRt.pRefNo, pRt.pUpdDt, pRt.pBatchID, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                return _rtnList;
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        public List<GetOfflineStepLogLstResult> GetOfflineStepLogLst(GetOfflineStepLogLstRt pRt) {
            List<GetOfflineStepLogLstResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnList = _dc.GetOfflineStepLogLst(pRt.pCompNo, pRt.pStatus).ToList();
                }
                return _rtnList;
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        public List<GetOfflineTranBatchResult> GetOfflineTranBatch(GetOfflineTranBatchRt pRt) {
            List<GetOfflineTranBatchResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(__localWritableConnectionString)) {
                    _rtnList = _dc.GetOfflineTranBatch(pRt.pRowID).ToList();
                }
                return _rtnList;
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        public List<GetOfflineTranBatchLstResult> GetOfflineTranBatchLst(GetOfflineTranBatchLstRt pRt) {
            List<GetOfflineTranBatchLstResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(__localWritableConnectionString)) {
                    _rtnList = _dc.GetOfflineTranBatchLst(pRt.pRowID).ToList();
                }
                return _rtnList;
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        public List<GetOfflineTranDtlMappingLstResult> GetOfflineTranDtlMappingLst(GetOfflineTranDtlMappingLstRt pRt) {
            List<GetOfflineTranDtlMappingLstResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnList = _dc.GetOfflineTranDtlMappingLst(0, pRt.pCompNo, 'N', pRt.pOfflineRID, pRt.pMappingStr, pRt.pOnlineRID).ToList();
                }
                return _rtnList;
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        public List<GetOfflineTranLstResult> GetOfflineTranLst(GetOfflineTranLstRt pRt) {
            List<GetOfflineTranLstResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnList = _dc.GetOfflineTranLst(pRt.pRowID, pRt.pCompNo).ToList();
                }
                return _rtnList;
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        public List<SetCounterBalAudit_Offline_SyncResult> SetCounterBalAudit_Offline_Sync(SetCounterBalAudit_Offline_SyncRt pRt, ref int? pErrCode, ref string pErrMsg) {
            List<SetCounterBalAudit_Offline_SyncResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    XElement pXML = null;
                    if (!string.IsNullOrEmpty(pRt.pParamUpdateXMLStr))
                        pXML = XElement.Parse(pRt.pParamUpdateXMLStr);

                    _rtnList = _dc.SetCounterBalAudit_Offline_Sync(pXML, pRt.pCompNo, pRt.pCounterBalAuditRID, pRt.pOfflineDtlRID, 0, ref pErrCode, ref pErrMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pErrMsg, pErrCode)) {
                    pErrMsg = "OK";
                }

                return _rtnList;
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        public List<SetCounterBalDtl_Offline_SyncResult> SetCounterBalDtl_Offline_Sync(SetCounterBalDtl_Offline_SyncRt pRt, ref int? pErrCode, ref string pErrMsg) {
            List<SetCounterBalDtl_Offline_SyncResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    XElement pXML = null;
                    if (!string.IsNullOrEmpty(pRt.pParamUpdateXMLStr))
                        pXML = XElement.Parse(pRt.pParamUpdateXMLStr);

                    _rtnList = _dc.SetCounterBalDtl_Offline_Sync(pXML, pRt.pCompNo, pRt.pCounterBalDtlRID, pRt.pOfflineDtlRID, 0, ref pErrCode, ref pErrMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pErrMsg, pErrCode)) {
                    pErrMsg = "OK";
                }

                return _rtnList;
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        public List<SetCounterBalV3_Offline_SyncResult> SetCounterBalV3_Offline_Sync(SetCounterBalV3_Offline_SyncRt pRt, ref int? pErrCode, ref string pErrMsg) {
            List<SetCounterBalV3_Offline_SyncResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    XElement pXML = null;
                    if (!string.IsNullOrEmpty(pRt.pParamUpdateXMLStr))
                        pXML = XElement.Parse(pRt.pParamUpdateXMLStr);

                    _rtnList = _dc.SetCounterBalV3_Offline_Sync(pXML, pRt.pCompNo, pRt.pCounterBalRID, pRt.pOfflineDtlRID, 0, ref pErrCode, ref pErrMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pErrMsg, pErrCode)) {
                    pErrMsg = "OK";
                }

                return _rtnList;
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        public List<SetCustWinLossRemark_Offline_SyncResult> SetCustWinLossRemark_Offline_Sync(SetCustWinLossRemark_Offline_SyncRt pRt, ref int? pErrCode, ref string pErrMsg) {
            List<SetCustWinLossRemark_Offline_SyncResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnList = _dc.SetCustWinLossRemark_Offline_Sync(pRt.pCompNo, pRt.pCustWinLossRID, pRt.pOfflineDtlRID, 0, ref pErrCode, ref pErrMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pErrMsg, pErrCode)) {
                    pErrMsg = "OK";
                }

                return _rtnList;
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        public void SetIIS(SetIISRt pRt, ref int? pErrCode, ref string pErrMsg) {
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetIISResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _dc.SetIIS(pXML, ref pErrCode, ref pErrMsg);
                }

                if (AcsUtils.IsOutputMessageOK(pErrMsg, pErrCode)) {
                    pErrMsg = "OK";
                }
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        public List<SetOfflineLogResult> SetOfflineLog(SetOfflineLogRt pRt, ref int? pErrCode, ref string pErrMsg) {
            List<SetOfflineLogResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetOfflineStepLogDtlResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _rtnList = _dc.SetOfflineLog(pXML, pRt.pMainCompNo, 0, "", 'N', ref pErrCode, ref pErrMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pErrMsg, pErrCode)) {
                    pErrMsg = "OK";
                }

                return _rtnList;
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        public List<SetOfflineOAResult> SetOfflineOA(SetOfflineOARt pRt, ref int? pErrCode, ref string pErrMsg) {
            List<SetOfflineOAResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetOfflineOAResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _rtnList = _dc.SetOfflineOA(pXML, pRt.pCompNo, 0, ref pErrCode, ref pErrMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pErrMsg, pErrCode)) {
                    pErrMsg = "OK";
                }

                return _rtnList;
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        public List<SetOfflineTranResult> SetOfflineTran(SetOfflineTranRt pRt, ref int? pErrCode, ref string pErrMsg) {
            List<SetOfflineTranResult> _rtnList = null;
            long? _tranRID = 0;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetOfflineTranResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _rtnList = _dc.SetOfflineTran(pXML, pRt.pCompNo, 0, ref _tranRID, ref pErrCode, ref pErrMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pErrMsg, pErrCode)) {
                    pErrMsg = "OK";
                }

                return _rtnList;
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        public List<SetOfflineTranBatchResult> SetOfflineTranBatch(SetOfflineTranBatchRt pRt, ref long? pBatchID, ref int? pErrCode, ref string pErrMsg) {
            List<SetOfflineTranBatchResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(__localWritableConnectionString)) {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetOfflineTranBatchResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _rtnList = _dc.SetOfflineTranBatch(pXML, pRt.pCompNo, 0, ref pBatchID, ref pErrCode, ref pErrMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pErrMsg, pErrCode)) {
                    pErrMsg = "OK";
                }

                return _rtnList;
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        public List<SetOfflineTranDtlResult> SetOfflineTranDtl(SetOfflineTranDtlRt pRt, ref int? pErrCode, ref string pErrMsg) {
            List<SetOfflineTranDtlResult> _rtnList = null;
            long? _tranDtlRID = 0;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetOfflineTranDtlResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _rtnList = _dc.SetOfflineTranDtl(pXML, pRt.pCompNo, 0, ref _tranDtlRID, ref pErrCode, ref pErrMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pErrMsg, pErrCode)) {
                    pErrMsg = "OK";
                }

                return _rtnList;
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        public List<SetOfflineTranDtlMappingResult> SetOfflineTranDtlMapping(SetOfflineTranDtlMappingRt pRt, ref int? pErrCode, ref string pErrMsg) {
            List<SetOfflineTranDtlMappingResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetOfflineTranDtlMappingResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _rtnList = _dc.SetOfflineTranDtlMapping(pXML, pRt.pCompNo, 0, ref pErrCode, ref pErrMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pErrMsg, pErrCode)) {
                    pErrMsg = "OK";
                }

                return _rtnList;
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        public List<SetRolling_Offline_SyncResult> SetRolling_Offline_Sync(SetRolling_Offline_SyncRt pRt, ref int? pErrCode, ref string pErrMsg) {
            List<SetRolling_Offline_SyncResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    XElement pXML = null;
                    if (!string.IsNullOrEmpty(pRt.pParamUpdateXMLStr))
                        pXML = XElement.Parse(pRt.pParamUpdateXMLStr);

                    _rtnList = _dc.SetRolling_Offline_Sync(pXML, pRt.pCompNo, pRt.pRollTranDtlRID, pRt.pRollTranRID, pRt.pOfflineDtlRID, 0, ref pErrCode, ref pErrMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pErrMsg, pErrCode)) {
                    pErrMsg = "OK";
                }

                return _rtnList;
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        public List<SetShiftCut_PLACE_Offline_SyncResult> SetShiftCut_PLACE_Offline_Sync(SetShiftCut_PLACE_Offline_SyncRt pRt, ref int? pErrCode, ref string pErrMsg) {
            List<SetShiftCut_PLACE_Offline_SyncResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    XElement pXML = null;
                    if (!string.IsNullOrEmpty(pRt.pParamUpdateXMLStr))
                        pXML = XElement.Parse(pRt.pParamUpdateXMLStr);

                    _rtnList = _dc.SetShiftCut_PLACE_Offline_Sync(pRt.pCompNo, pRt.pCageCodeIn, pRt.pUpdBy, pRt.bNonceToken, pXML, pRt.pOfflineDtlRID, ref pErrCode, ref pErrMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pErrMsg, pErrCode)) {
                    pErrMsg = "OK";
                }

                return _rtnList;
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        public List<SetSwitchCompShift_Offline_SyncResult> SetSwitchCompShift_Offline_Sync(SetSwitchCompShift_Offline_SyncRt pRt, ref int? pErrCode, ref string pErrMsg) {
            List<SetSwitchCompShift_Offline_SyncResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    XElement pXML = null;
                    if (!string.IsNullOrEmpty(pRt.pParamUpdateXMLStr))
                        pXML = XElement.Parse(pRt.pParamUpdateXMLStr);

                    _rtnList = _dc.SetSwitchCompShift_Offline_Sync(pXML, pRt.pMainCompNo, pRt.pCompNo, pRt.pCageCodeIn, pRt.pCompShiftRID, pRt.pOfflineDtlRID, 0, ref pErrCode, ref pErrMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pErrMsg, pErrCode)) {
                    pErrMsg = "OK";
                }

                return _rtnList;
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        public List<SetTransferCentre_Offline_SyncResult> SetTransferCentre_Offline_Sync(SetTransferCentre_Offline_SyncRt pRt, ref int? pErrCode, ref string pErrMsg) {
            List<SetTransferCentre_Offline_SyncResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    _rtnList = _dc.SetTransferCentre_Offline_Sync(pRt.pCompNo, pRt.pChipTranRID, pRt.pOfflineDtlRID, 0, ref pErrCode, ref pErrMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pErrMsg, pErrCode)) {
                    pErrMsg = "OK";
                }

                return _rtnList;
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        public List<SetWinLoss_PLACE_Offline_SyncResult> SetWinLoss_PLACE_Offline_Sync(SetWinLoss_PLACE_Offline_SyncRt pRt, ref int? pErrCode, ref string pErrMsg) {
            List<SetWinLoss_PLACE_Offline_SyncResult> _rtnList = null;
            try {
                using (RollsMaryDataContext _dc = new RollsMaryDataContext(connectionString)) {
                    XElement pXML = null;
                    if (!string.IsNullOrEmpty(pRt.pParamUpdateXMLStr))
                        pXML = XElement.Parse(pRt.pParamUpdateXMLStr);

                    _rtnList = _dc.SetWinLoss_PLACE_Offline_Sync(pXML, pRt.pCompNo, pRt.pCustWinLossRID, pRt.pOfflineDtlRID, 0, ref pErrCode, ref pErrMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pErrMsg, pErrCode)) {
                    pErrMsg = "OK";
                }

                return _rtnList;
            } catch (Exception _ex) {
                throw _ex;
            }
        }
    }
}