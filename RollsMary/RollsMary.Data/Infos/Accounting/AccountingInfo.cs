using AcsFabric.Data.Helper;
using Microsoft.International.Converters.TraditionalChineseToSimplifiedConverter;
using RollsMary.Data.DataContext.AccountingContext;
using RollsMary.Data.RequestModels.Accounting;
using RollsMary.Data.Infos.WebApi;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net;
using System.Text;
using System.Web;
using System.Xml.Linq;
using System.Xml;
using System.Xml.Serialization;
using RollsMary.Share.Models;
using AcsFabric.Data.Helper;
using System.Xml.Linq;
using RollsMary.Share;
using RollsMary.Data.DataContext;

namespace RollsMary.Data.Infos.Accounting {
    public class AccountingInfo {

        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string acctConnectionString = RollsMary.Data.Properties.Settings.Default.RollexAcctConnectionString;


        public List<GetGlDeptListResult> GetGlDeptList(GetGlDeptListRt pRt, ref string pMsg) {
            List<GetGlDeptListResult> _rtnList = new List<GetGlDeptListResult>();
            try {
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetGlDeptList(pRt.bSort).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetGlDept_ByRowIDResult GetGlDept_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetGlDept_ByRowIDResult _rtn = null;
            try {
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetGlDept_ByRowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long? SetGlDept(SetGlDeptRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                long? _rtnFirstRowId = null;
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetGlDept_ByRowIDResult>(pRt.pGlDeptData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnFirstRowId = _dc.SetGlDept(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).Select(s => s.RowID).FirstOrDefault();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnFirstRowId;

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCOAOptionsResult> GetCOAOptions(GetCOAOptionsRt pRt, ref string pMsg) {
            List<GetCOAOptionsResult> _rtnList = null;
            try {
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCOAOptions(pRt.pYearMth).OrderBy(s => s.wAcctNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVouDtlEventCodeResult> GetVouDtlEventCode(GetVouDtlEventCodeRt pRt, ref string pMsg) {
            List<GetVouDtlEventCodeResult> _rtnList = null;
            try {
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVouDtlEventCode(pRt.pEventCode).OrderBy(s => s.RowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetGlCoaLstResult> GetGlCoaLst(GetGlCoaLstRt pRt, ref string pMsg) {
            List<GetGlCoaLstResult> _rtnList = new List<GetGlCoaLstResult>();
            try {
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetGlCoaLst(pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public long SetGlCoa(SetGlCoaRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = -1;
            try {
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetGlCoaLstResult>(pRt.pGlCoaData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.GlCoaCUD(pXML, pRt.bNonceToken, ref pErrCode, ref pMsg);//pSessionInfo先傳bNonceToken
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }

                return _rtnRowId ?? -1;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        /// <summary>
        /// 會計->票單查詢List
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public List<GetVouDtlListResult> GetVouDtlList(GetVouDtlListRt pRt, ref string pMsg) {
            List<GetVouDtlListResult> _rtnList = null;
            try {
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVouDtlList(pRt.pAccCode, pRt.bMainCompNo, pRt.pDeptCode, pRt.pYearMth, pRt.pEventCode, pRt.pLocationGrp, pRt.pVouId, pRt.bSort).ToList();
                }
                pMsg = "OK";
                return _rtnList;

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVouDtlResult> GetVouDtl(GetVouDtlRt pRt, ref string pMsg) {
            List<GetVouDtlResult> _rtnList = null;
            try {
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVouDtl(pRt.pVouId).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVouListResult> GetVouList(GetVouListRt pRt, ref string pMsg) {
            List<GetVouListResult> _rtnList = null;
            try {
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVouList(pRt.pVouId, pRt.pYearMth, pRt.pVouNo, pRt.pLocationGrp, pRt.bSort).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVouPrefixListResult> GetVouPrefixList(ref string pMsg) {
            List<GetVouPrefixListResult> _rtnList = null;
            try {
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _rtnList = _dc.GetVouPrefixList().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetUniqueIDResult> GetUniqueID(GetUniqueIDRt pRt, ref string pMsg) {
            List<GetUniqueIDResult> _rtnList = null;
            try {
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _rtnList = _dc.GetUniqueID(pRt.pCompNo, pRt.pTableName, pRt.pNoOfRecord).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetGlVou_ByRowIDResult GetGlVou_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetGlVou_ByRowIDResult _rtn = null;
            try {
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetGlVou_ByRowID(pRt.RowID).FirstOrDefault();

                    pMsg = "OK";
                    return _rtn;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetGlVouDtl_ByVouIDResult> GetGlVouDtl_ByVouID(GetGlVouDtl_ByVouIDRt pRt, ref string pMsg) {
            List<GetGlVouDtl_ByVouIDResult> _rtnList = null;
            try {
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _rtnList = _dc.GetGlVouDtl_ByVouID(pRt.pVouID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string GlVouCUD(GlVouCUDRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _GlVouLstXml;
                    string _GlVouLstXmlStr = pRt.pGlVouLstData == null ? "" : Transform.ToXML<GetGlVou_ByRowIDResult>(pRt.pGlVouLstData).InnerXml;
                    _GlVouLstXml = string.IsNullOrEmpty(_GlVouLstXmlStr) ? null : XElement.Parse(_GlVouLstXmlStr);

                    XElement _GlVouDtlLstXml;
                    string _GlVouDtlLstXmlStr = pRt.pGlVouDtlLstData == null ? "" : Transform.ToXML<GetVouDtlResult>(pRt.pGlVouDtlLstData).InnerXml;
                    _GlVouDtlLstXml = string.IsNullOrEmpty(_GlVouDtlLstXmlStr) ? null : XElement.Parse(_GlVouDtlLstXmlStr);

                    XElement _GlVouImageLstXml;
                    string _GlVouImageLstXmlStr = pRt.pGlVouImageListData == null ? "" : Transform.ToXML<GetGlVouImageListResult>(pRt.pGlVouImageListData).InnerXml;
                    _GlVouImageLstXml = string.IsNullOrEmpty(_GlVouImageLstXmlStr) ? null : XElement.Parse(_GlVouImageLstXmlStr);

                    _dc.GlVouCUD(_GlVouLstXml, _GlVouDtlLstXml, _GlVouImageLstXml, pRt.pSessionInfo, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return pMsg;
        }

        public string SetVoucherReviewStatus(SetVoucherReviewStatusRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _dc.SetVoucherReviewStatus(pRt.pRowID, pRt.pIsReviewed, pRt.pUpdateUserRid, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return pMsg;
        }

        public List<GetLatestCurrentResult> GetLatestCurrent(GetLatestCurrentRt pRt, ref string pMsg) {
            List<GetLatestCurrentResult> _rtnList = null;
            try {
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _rtnList = _dc.GetLatestCurrent(pRt.pYearMth).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRoleProgDtlListResult> GetRoleProgDtlList(GetRoleProgDtlListRt pRt, ref string pMsg) {
            List<GetRoleProgDtlListResult> _rtnList = new List<GetRoleProgDtlListResult>();
            try {
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRoleProgDtlList(pRt.pRoleCd, pRt.pProgCd, pRt.pType).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetGlVouImageListResult> GetGlVouImageList(GetGlVouImageListRt pRt, ref string pMsg) {
            List<GetGlVouImageListResult> _rtnList = new List<GetGlVouImageListResult>();
            try {
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetGlVouImageList(pRt.pVouId, pRt.pVouDtlId).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetGlVouImage(SetGlVouImageRt pRt, ref string pMsg, ref int? pErrCode) {
            try {
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _xml;
                    string _xmlStr = Transform.ToXML<GetGlVouImageListResult>(pRt.wLst).InnerXml;
                    _xml = XElement.Parse(_xmlStr);
                    _dc.SetGlVouImage(_xml, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return pMsg;
        }

        public List<GetSysPeriodListResult> GetSysPeriodList(ref string pMsg) {
            List<GetSysPeriodListResult> _rtnList = new List<GetSysPeriodListResult>();
            try {
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _rtnList = _dc.GetSysPeriodList().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetFxMasterLstResult> GetFxMasterLst(ref string pMsg) {
            List<GetFxMasterLstResult> _rtn = new List<GetFxMasterLstResult>();
            try {
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _rtn = _dc.GetFxMasterLst().ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetFxMasterLst", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetNormalFxMasterResult> GetNormalFxMaster(ref string pMsg) {
            List<GetNormalFxMasterResult> _rtn = new List<GetNormalFxMasterResult>();
            try {
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _rtn = _dc.GetNormalFxMaster().ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetNormalFxMaster", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetFxRateListResult> GetFxRateList(GetFxRateListRt pRt, ref string pMsg) {
            List<GetFxRateListResult> _rtn = new List<GetFxRateListResult>();
            try {
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetFxRateList(pRt.pCurrCode, pRt.pToCurrCode, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public GetFxRate_ByRowIDResult GetFxRate_ByRowID(RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetFxRate_ByRowIDResult _rtn = null;
            try {
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetFxRate_ByRowID(pRt.RowID).FirstOrDefault();

                    pMsg = "OK";
                    return _rtn;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetFxRate(SetFxRateRt pRt, ref string pMsg, ref int? pErrCode) {
            try {
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _xml;
                    string _xmlStr = Transform.ToXML<GetFxRate_ByRowIDResult>(pRt.pData).InnerXml;
                    _xml = XElement.Parse(_xmlStr);
                    _dc.SetFxRate(_xml, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return pMsg;
        }

        public List<GetCompExpShareListResult> GetCompExpShareList(GetCompExpShareListRt pRt, ref string pMsg) {
            List<GetCompExpShareListResult> _rtn = new List<GetCompExpShareListResult>();
            try {
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetCompExpShareList(pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCompExpShare", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public GetCompExpShare_ByRowIDResult GetCompExpShare_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetCompExpShare_ByRowIDResult _rtn = null;
            try {
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetCompExpShare_ByRowID(pRt.RowID).FirstOrDefault();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCompExpShare_ByRowID", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<GetCompExpGrpResult> GetCompExpGrp(ref string pMsg) {
            List<GetCompExpGrpResult> _rtn = new List<GetCompExpGrpResult>();
            try {
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _rtn = _dc.GetCompExpGrp().ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCompExpShare", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public string SetCompExpShare(SetCompExpShareRt pRt, ref string pMsg, ref int? pErrCode) {
            try {
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _xml;
                    string _xmlStr = Transform.ToXML<GetCompExpShare_ByRowIDResult>(pRt.pData).InnerXml;
                    _xml = XElement.Parse(_xmlStr);
                    _dc.SetCompExpShare(_xml, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return pMsg;
        }

        public List<GetReportAccountingOptLst_REPORTResult> GetReportAccountingOptLst_REPORT(RequestModels.OnlyBaseRt pRt, ref string pMsg) {
            List<GetReportAccountingOptLst_REPORTResult> _rtnList = null;
            try {
                using (AccountingDataContext _dc = new AccountingDataContext(acctConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetReportAccountingOptLst_REPORT().ToList();
                }
                pMsg = "OK";

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAccountingMiscItemResult> GetAccountingMiscItem(GetAccountingMiscItemRt pRt, ref string pMsg) {
            List<GetAccountingMiscItemResult> _rtnList = null;
            try {
                using (AccountingDepartmentDataContext _dc = new AccountingDepartmentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAccountingMiscItem(pRt.pLocationGrp, pRt.pGroup, pRt.pYearMth, pRt.pStatus).ToList();
                }
                pMsg = "OK";

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAccountingMiscLstResult> GetAccountingMiscLst(GetAccountingMiscLstRt pRt, ref string pMsg) {
            List<GetAccountingMiscLstResult> _rtnList = null;
            try {
                using (AccountingDepartmentDataContext _dc = new AccountingDepartmentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAccountingMiscLst(pRt.pLocationGrp, pRt.pGroup, pRt.pYearMth, pRt.pStatus, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAccountingMiscLstByGrpResult> GetAccountingMiscLstByGrp(GetAccountingMiscLstByGrpRt pRt, ref string pMsg) {
            List<GetAccountingMiscLstByGrpResult> _rtnList = null;
            try {
                using (AccountingDepartmentDataContext _dc = new AccountingDepartmentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAccountingMiscLstByGrp(pRt.pYearMth, pRt.pGroup, pRt.pStatus, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<GetAccountingMiscResult> GetAccountingMisc(GetAccountingMiscRt pRt, ref string pMsg) {
            List<GetAccountingMiscResult> _rtnList = null;
            try {
                using (AccountingDepartmentDataContext _dc = new AccountingDepartmentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAccountingMisc(pRt.pLocationGrp, pRt.pGroup, pRt.pYearMth, pRt.pStatus, pRt.pIsReport).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SetAccountingMiscResult> SetAccountingMisc(SetAccountingMiscRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetAccountingMiscResult> _rtnLst = null;
            try {
                using (AccountingDepartmentDataContext _dc = new AccountingDepartmentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetAccountingMisc(pXML, pRt.bMainCompNo, 'N', pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAccountingMisc", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAccountingIncomeItemResult> GetAccountingIncomeItem(GetAccountingIncomeItemRt pRt, ref string pMsg) {
            List<GetAccountingIncomeItemResult> _rtnList = null;
            try {
                using (AccountingDepartmentDataContext _dc = new AccountingDepartmentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAccountingIncomeItem(pRt.pLocationGrp, pRt.pGroup, pRt.pYearMth, pRt.pStatus).ToList();
                }
                pMsg = "OK";

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<GetAccountingIncomeLstResult> GetAccountingIncomeLst(GetAccountingIncomeLstRt pRt, ref string pMsg) {
            List<GetAccountingIncomeLstResult> _rtnList = null;
            try {
                using (AccountingDepartmentDataContext _dc = new AccountingDepartmentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAccountingIncomeLst(pRt.pLocationGrp, pRt.pGroup, pRt.pYearMth, pRt.pStatus, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<GetAccountingIncomeLstByGrpResult> GetAccountingIncomeLstByGrp(GetAccountingIncomeLstByGrpRt pRt, ref string pMsg) {
            List<GetAccountingIncomeLstByGrpResult> _rtnList = null;
            try {
                using (AccountingDepartmentDataContext _dc = new AccountingDepartmentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAccountingIncomeLstByGrp(pRt.pYearMth, pRt.pGroup, pRt.pStatus, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<GetAccountingIncomeResult> GetAccountingIncome(GetAccountingIncomeRt pRt, ref string pMsg) {
            List<GetAccountingIncomeResult> _rtnList = null;
            try {
                using (AccountingDepartmentDataContext _dc = new AccountingDepartmentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAccountingIncome(pRt.pLocationGrp, pRt.pGroup, pRt.pYearMth, pRt.pStatus, pRt.pIsReport).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SetAccountingIncomeResult> SetAccountingIncome(SetAccountingIncomeRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetAccountingIncomeResult> _rtnLst = null;
            try {
                using (AccountingDepartmentDataContext _dc = new AccountingDepartmentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetAccountingIncome(pXML, pRt.bMainCompNo, 'N', pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAccountingIncome", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAccountingConditionLstResult> GetAccountingConditionLst(GetAccountingConditionLstRt pRt, ref string pMsg) {
            List<GetAccountingConditionLstResult> _rtnList = null;
            try {
                using (AccountingDepartmentDataContext _dc = new AccountingDepartmentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAccountingConditionLst(pRt.pQueryType, pRt.pEffectYearMth, pRt.pExpiryYearMth, pRt.pStatus, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAccountingConditionResult> GetAccountingCondition(GetAccountingConditionRt pRt, ref string pMsg) {
            List<GetAccountingConditionResult> _rtnList = null;
            try {
                using (AccountingDepartmentDataContext _dc = new AccountingDepartmentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAccountingCondition(pRt.pQueryType, pRt.pEffectYearMth, pRt.pExpiryYearMth, pRt.pStatus).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SetAccountingConditionResult> SetAccountingCondition(SetAccountingConditionRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetAccountingConditionResult> _rtnLst = null;
            try {
                using (AccountingDepartmentDataContext _dc = new AccountingDepartmentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetAccountingCondition(pXML, pRt.bMainCompNo, 'N', pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAccountingCondition", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetAccountingAgentShareResult> GetAccountingAgentShare(GetAccountingAgentShareRt pRt, ref string pMsg) {
            List<GetAccountingAgentShareResult> _rtnList = null;
            try {
                using (AccountingDepartmentDataContext _dc = new AccountingDepartmentDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAccountingAgentShare(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

    }
}
