using AcsFabric.Data.Helper;
using Newtonsoft.Json;
using RollsMary.Data.Api.RequestModels;
using RollsMary.Data.Api.ResponseModels;
using RollsMary.Data.DataContext.BaseContext;
using RollsMary.Data.RequestModels.Base;
using RollsMary.Data.ResultModels.Base;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Helper.GoogleTranslate;
using RollsMary.Share.Models;
using StackExchange.Redis;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.DirectoryServices;
using System.DirectoryServices.AccountManagement;
using System.IO;
using System.Linq;
using System.Net;
using System.Security.Cryptography;
using System.Text;
using System.Transactions;
using System.Xml.Linq;

namespace RollsMary.Data.Infos.Base {

    public partial class BaseInfo {
        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string connectionString_MainDB = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString_MainDB;
        private string connectionString_rpt = RollsMary.Data.Properties.Settings.Default.RollsMaryRptConnectionString;
        private string connectionString_CreditSummary = RollsMary.Data.Properties.Settings.Default.RollsMaryCreditSummaryConnectionString;
        private string __connectionStringCRM = Properties.Settings.Default.CRMConnectionString;
        private string RedisConnectionString = AcsUtils.GetWebConfigValue("RedisConn");
        private string connectionString_sunerp = RollsMary.Data.Properties.Settings.Default.SUNERPConnectionString;
        private string connectionString_sunerpRpt = RollsMary.Data.Properties.Settings.Default.SUNERPRptConnectionString;
        private string connectionString_sunerp_warehouse = RollsMary.Data.Properties.Settings.Default.SUNERPWarehouseConnectionString;
        private string connectionString_sunerp_warehouseRpt = RollsMary.Data.Properties.Settings.Default.SUNERPWarehouseRptConnectionString;


        public List<GetCheckActionAuthorityResult> GetCheckActionAuthority(GetCheckActionAuthorityRt pRt, ref string pMsg) {
            List<GetCheckActionAuthorityResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                    _symCrpt.Salt = Share.Resources.Lang.wSalt;
                    pRt.pActionCode = string.IsNullOrEmpty(pRt.pActionCode) ? "" : _symCrpt.Encrypt(pRt.pActionCode);
                    pRt.pUserDefActionCode = string.IsNullOrEmpty(pRt.pUserDefActionCode) ? "" : _symCrpt.Encrypt(pRt.pUserDefActionCode);

                    _symCrpt.Salt = Share.Resources.Lang.wSaltStaffCard;
                    pRt.pCardActionCode = string.IsNullOrEmpty(pRt.pCardActionCode) ? "" : _symCrpt.Encrypt(pRt.pCardActionCode);

                    _rtnList = _dc.GetCheckActionAuthority(pRt.pFunctionCd, pRt.pActionCode, pRt.pCardActionCode, pRt.pUserDefActionCode, pRt.pActionType, pRt.pUpd, pRt.pShift, pRt.pLineGrp, pRt.pCompNo, pRt.pCageCodeIn, pRt.pAuth, pRt.pMachineName, pRt.pActionAgentCodeIn, pRt.pLoginID).ToList();

                    try {
                        if (_rtnList != null) {
                            ArrayList _limitAppove_User = new ArrayList { "rollsmary.aml", "rmwynn.aml", "rmwynn3.aml", "rmwynnp.aml", "rmven.aml", "rmstdc.aml", "rmsw.aml", "rmscc.aml", "rmparis.aml", "rmnl.aml",
                                                                            "rmmgm2.aml", "rmmgm1.aml", "rmlarc2.aml", "rmlarc.aml", "rmgalaxy3.aml", "rmgalaxy.aml", "rmfs.aml", "rmcode.aml", "rmaltria.aml", "rmcage.aml",
                                                                            "rmkorea.aml", "rmmel.aml", "rmvn.aml", "rmmnlcod1.aml", "rmmnlcod2.aml", "rmmnlsol1.aml", "rmmnlsol2.aml", "rmmnlsol3.aml", "rmcgy.aml", "rmmnlccage.aml" };
                            bool _isUserMatch = _limitAppove_User.OfType<string>().Any(a => a == _rtnList[0].wUpdateUserId);
                            if (_rtnList[0].wUpdateUserDomain == "suncity-group" && _isUserMatch == true) {
                                if (CheckSSO_AccountEnable(_rtnList[0].wUpdateUserId) == false) {
                                    _rtnList[0].wResult = 3; // Account InActive
                                }
                            }
                        }
                    } catch { }
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetAgentByAgentCode_UserControlResult GetAgentByAgentCodeUC(GetAgentByAgentCodeUCRt pRt, ref string pMsg) {
            GetAgentByAgentCode_UserControlResult _rtn = null;

            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetAgentByAgentCode_UserControl(pRt.pLineGrp, pRt.pAgentCode, pRt.pAgentCodeIn, pRt.bMainCompNo,
                            pRt.pUserRid, pRt.pIncludeTerminate, pRt.pLocation).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentByAgentCodeUC", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetAgentFurtherInfoByAgentCode_UserControlResult GetAgentFurtherInfoByAgentCodeUC(GetAgentFurtherInfoByAgentCodeUCRt pRt, ref string pMsg) {
            GetAgentFurtherInfoByAgentCode_UserControlResult _rtn = null;

            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetAgentFurtherInfoByAgentCode_UserControl(pRt.pAgentCodeIn, pRt.bMainCompNo, pRt.pUserRid, pRt.pIncludeTerminate).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentFurtherInfoByAgentCodeUC", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomer_UserControlResult> GetCustomer_UserControl(GetCustomerUCRt pRt, ref string pMsg) {
            List<GetCustomer_UserControlResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCustomer_UserControl(pRt.pAgentCodeIn, pRt.pGroup, pRt.pRollTranNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("BaseInfo.GetCustomer_UserControl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GeteSettleTranAdditionalFeeResult> GeteSettleTranAdditionalFee(GeteSettleTranAdditionalFeeRt pRt, ref string pMsg) {
            List<GeteSettleTranAdditionalFeeResult> _result = new List<GeteSettleTranAdditionalFeeResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _result = _dc.GeteSettleTranAdditionalFee(pRt.pRowID, pRt.pYearMth, pRt.pCurrCode, pRt.pAgentCodeIn, pRt.pTop, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GeteSettleTranAdditionalFee", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public List<GetSettlePeriodListResult> GetSettlePeriodList(GetSettlePeriodListRt pRt, ref string pMsg) {
            List<GetSettlePeriodListResult> _rtnList = new List<GetSettlePeriodListResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetSettlePeriodList(pRt.pCompNo, pRt.pShowType).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettlePeriodList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetDocumentByRowIDResult> GetDocumentByRowID(GetDocumentByRowIDRt pRt, ref string pMsg) {
            List<GetDocumentByRowIDResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _rtnList = _dc.GetDocumentByRowID(pRt.pAgentCodeIn, pRt.pRowID, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetDocumentByCategoryTypeResult> GetDocumentByCategoryType(GetDocumentByCategoryTypeRt pRt, ref string pMsg) {
            List<GetDocumentByCategoryTypeResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetDocumentByCategoryType(pRt.pRefRID, pRt.pCategory, pRt.pType, pRt.pSizeType, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentInfoForRollingResult> GetAgentInfoForRollingUC(GetAgentInfoForRollingUCRt pRt, ref string pMsg) {
            List<GetAgentInfoForRollingResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentInfoForRolling(pRt.pCompNo, pRt.pCageCodeIn, pRt.pAgentCodeIn, pRt.pCardCode).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentLock_ByRowIDResult> GetAgentLock_ByRowID(GetByRowIdRt_Base pRt, ref string pMsg) {
            List<GetAgentLock_ByRowIDResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentLock_ByRowID(pRt.RowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetIVRAuthPersonResult> GetIVRAuthPerson(GetIVRAuthPersonRt pRt, ref string pMsg) {
            List<GetIVRAuthPersonResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetIVRAuthPerson(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentByAgentCodeResult> GetAgentByAgentCode(GetAgentByAgentCodeUCRt pRt, ref string pMsg) {
            List<GetAgentByAgentCodeResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentByAgentCode(pRt.pLineGrp, pRt.pAgentCode, pRt.pAgentCodeIn, pRt.pCompNo, pRt.pUserRid, pRt.pIncludeTerminate, pRt.pLocation).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgent_ByKeyResult> GetAgent_ByKey(GetByAgentCodeIn_Base pRt, ref string pMsg) {
            List<GetAgent_ByKeyResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentTreeResult> GetAgentTree(GetAgentTreeRt_Base pRt, ref string pMsg) {
            List<GetAgentTreeResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentTree(pRt.pAgentCodeIn, pRt.pShowSelf).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomerByTelbCustIdOrRIdResult> GetCustomerByTelbCustIdOrRId(GetCustomerByTelbCustIdOrRIdRt pRt, ref string pMsg) {
            List<GetCustomerByTelbCustIdOrRIdResult> _rtnList = new List<GetCustomerByTelbCustIdOrRIdResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCustomerByTelbCustIdOrRId(pRt.pRowID, pRt.pCustID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustomerByTelbCustIdOrRId", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetFunctionFilterResult> GetFunctionFilter(GetFunctionFilterRt pRt, ref string pMsg) {
            List<GetFunctionFilterResult> _rtnList = new List<GetFunctionFilterResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetFunctionFilter(pRt.pFunctionCd, pRt.pLineGrp, pRt.pDept, pRt.pStatus).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetFunctionFilter", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentRelationResult> GetAgentRelation(GetAgentRelationRt pRt, ref string pMsg) {
            List<GetAgentRelationResult> _rtnList = new List<GetAgentRelationResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentRelation(pRt.pAgentCodeIn, pRt.pOtherAgent).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentRelation", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentRelation_DisplayResult> GetAgentRelation_Display(GetAgentRelationRt pRt, ref string pMsg) {
            List<GetAgentRelation_DisplayResult> _rtnList = new List<GetAgentRelation_DisplayResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentRelation_Display(pRt.pAgentCodeIn, pRt.pOtherAgent).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentRelation_Display", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentLabelResult> GetAgentLabel(GetAgentLabelRt pRt, ref string pMsg) {
            List<GetAgentLabelResult> _rtnList = new List<GetAgentLabelResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentLabel(pRt.pAgentCodeIn, pRt.pType, pRt.pLang, pRt.pDept).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentLabel", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCardCodeResult> GetCardCode(GetCardCodeRt pRt, ref string pMsg) {
            List<GetCardCodeResult> _rtnList = new List<GetCardCodeResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _rtnList = _dc.GetCardCode(pRt.pCompNo, pRt.pAgentCodeIn, pRt.pType, pRt.pRefNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCardCode", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTransferAllTranResult> GetTransferAllTran(GetByGUIDRt pRt, ref string pMsg) {
            List<GetTransferAllTranResult> _rtnList = new List<GetTransferAllTranResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _rtnList = _dc.GetTransferAllTran(pRt.pGuid).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTransferAllTran", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTransferAllTran_PrintResult> GetTransferAllTran_Print(GetByGUIDRt pRt, ref string pMsg) {
            List<GetTransferAllTran_PrintResult> _rtnList = new List<GetTransferAllTran_PrintResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _rtnList = _dc.GetTransferAllTran_Print(pRt.pGuid).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTransferAllTran_Print", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetIOUTran_Base_GroupIOUResult> GetIOUTran_Base_GroupIOU(GetIOUTran_Base_GroupIOURt pRt, ref string pMsg) {
            List<GetIOUTran_Base_GroupIOUResult> _rtnList = new List<GetIOUTran_Base_GroupIOUResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetIOUTran_Base_GroupIOU(pRt.pRowIDCSV).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOUTran_Base_GroupIOU", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentLock_ByAgentActionResult> GetAgentLock_ByAgentAction(GetAgentLock_ByAgentActionRt pRt, ref string pMsg) {
            List<GetAgentLock_ByAgentActionResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentLock_ByAgentAction(pRt.pAgentCodeIn, pRt.pActionCode).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentAuth_UserControlResult> GetAgentAuth_UserControl(GetByAgentCodeIn_Base pRt, ref string pMsg) {
            List<GetAgentAuth_UserControlResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentAuth_UserControl(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public DataContext.SUNERP.BaseContext.GetAgentReferrer_UserControlResult GetAgentReferrerUC(GetAgentReferrerUCRt pRt, ref string pMsg) {
            DataContext.SUNERP.BaseContext.GetAgentReferrer_UserControlResult _rtnList = null;
            try {
                using (DataContext.SUNERP.BaseContext.BaseDataContext _dc = new DataContext.SUNERP.BaseContext.BaseDataContext(connectionString_sunerp)) {
                    _rtnList = _dc.GetAgentReferrer_UserControl(pRt.pRowID, pRt.pReferrerNo).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                throw new Exception(_ex.Message);
            }
        }


        public List<GetUser_UserControlResult> GetUser_UserControl(ref string pMsg) {
            List<GetUser_UserControlResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetUser_UserControl().ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetFunctionSearchPanelResult> GetFunctionSearchPanel(GetFunctionSearchPanelRt pRt, ref string pMsg) {
            List<GetFunctionSearchPanelResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetFunctionSearchPanel(pRt.pFunctionCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //Set   =============================================================================

        public List<SetTransferCentreResult> SetTransferCentre(SetTransferCentreRt pRt, ref string pGUID, ref int? pErrCode, ref string pMsg) {
            List<SetTransferCentreResult> _rtn = null;

            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    //--取得營運是否用New Db Flow，用於Check RollsMary用到的Operate table是否用New Db
                    //--Y 在Data Info從RollsMary_Operate db取得來Check, N 直接Check Operate相關的table
                    if (IsOperateNewDbFlow()) {
                        //注: 要從RollsMary取得pOperateRefNo;
                        string _operateRefNo = string.Empty;
                        //*******從RollsMary取得operateRefNo Start*******

                        foreach (var item in pRt.pTransferModel.TransferDtl) {
                            if (item.CapitalDtl != null) {
                                if (!string.IsNullOrEmpty(item.CapitalDtl.wOperateRefNo)) {
                                    _operateRefNo = _operateRefNo + item.CapitalDtl.wOperateRefNo;
                                }
                            }
                        }

                        //********從RollsMary取得operateRefNo end*******
                        if (!string.IsNullOrEmpty(_operateRefNo)) {
                            WS_OPDB.OperateDbSoapClient _opDbs = new WS_OPDB.OperateDbSoapClient();
                            int _cntValidOpRefNo = _opDbs.OPDB_GetCntValidOpRefNo_SetTransferCentre(_operateRefNo);
                            if (_cntValidOpRefNo == 0) {
                                pErrCode = 1201;
                                pMsg = "Invalid Operate Ref#. 營運編號不存在/已取消/已離場/已結算";
                                return null;
                            }
                        }
                    }

                    XElement pXML = null;
                    string _pXMLStr = AcsUtils.TransferCentre_ToXML(pRt.pTransferModel).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.SetTransferCentre(pXML, pRt.pTryRun, pRt.bNonceToken, 'Y', ref pGUID, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                //2019-08-20 綜合理財 客人名稱中存在客人黑名單時記錄及當時SAVE 經手人及授權人
                //2019-09-18 11:03:17 Client中了黑名單才Log
                if (pMsg == "OK" && pRt.pTryRun == 'N' && pRt.pTransferModel != null && pRt.pTransferModel.wIsBlackListTran) {
                    using (DataContext.SUNERP.BaseContext.BaseDataContext _dcs = new DataContext.SUNERP.BaseContext.BaseDataContext(connectionString_sunerp)) {
                        SetTransferCentreResult _transfer = null;
                        _transfer = _rtn.Where(s => s.wIsInternalTran == 'N').FirstOrDefault() != null ? _rtn.Where(s => s.wIsInternalTran == 'N').FirstOrDefault() : _rtn.FirstOrDefault();
                        string _pBaseJson = string.Empty;
                        string _pJson = string.Empty;
                        int? _ErrCode = 0;
                        string _ErrMsg = "";
                        BaseJsonModel _baseJsonModel = new BaseJsonModel() {
                            TestMode = "",
                            NonceToken = ""
                        };
                        List<CustBlackHitTranModel> _Json = new List<CustBlackHitTranModel>();
                        _Json.Add(new CustBlackHitTranModel() {
                            CompNo = pRt.pTransferModel.wCompNo,
                            CageCodeIn = pRt.pTransferModel.wCageCodeIn,
                            AgentCodeIn = pRt.pTransferModel.wAgentCodeIn,
                            CustFromDB = "Rollsmary",
                            CustomerRID = _transfer.wCustomerRID,
                            LogTransferType = (pRt.pTransferModel.wFuncCd == "FINANCIAL_CENTRE" && pRt.pTransferModelExtend.ActionType == "REPAYMENT") ? "MARKERDTLV2" : pRt.pTransferModel.wFuncCd,
                            LogTranType = _transfer.wTranType,
                            LogFinancialTranType = pRt.pTransferModelExtend.FinancialTranType,
                            LogActionType = pRt.pTransferModelExtend.ActionType,
                            UUID = pRt.pGUID,
                            TranNo = string.IsNullOrWhiteSpace(_transfer.wRefNo) ? _transfer.RowID.ToString() : _transfer.wRefNo,
                            AuthBy = pRt.pTransferModel.wAuthBy,
                            UpdBy = pRt.pTransferModel.wUpdBy
                        });

                        _pBaseJson = JsonConvert.SerializeObject(_baseJsonModel);
                        _pJson = JsonConvert.SerializeObject(_Json);
                        _dcs.SetProcessBlackListTranLog(_pBaseJson, _pJson, ref _ErrCode, ref _ErrMsg);
                    }
                }

                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetTransferCentre", _ex);
                throw new Exception(_ex.Message);
            }
        }

        private bool IsOperateNewDbFlow() {
            using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                if (_dc.GetSysTable_ByItemCode_Base(ConstantString.KEY_IS_OPERATE_NEW_DB_FLOW).Select(s => s.wValue).FirstOrDefault() == "Y") {
                    return true;
                }
            }
            return false;
        }

        public List<SetDocumentResult> SetDocument(SetDocumentRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetDocumentResult> _rtnLst = null;
            List<SetDocumentWithThumbnailResult> _rtnLst2 = null;
            var _guid = string.IsNullOrEmpty(pRt.pDocumentModel.Select(s => s.wGuid).FirstOrDefault()) ?
                Share.Global.Func.GenGuid("DOC") :
                pRt.pDocumentModel.Select(s => s.wGuid).FirstOrDefault();
            pRt.pDocumentModel.ForEach(m => m.wGuid = _guid);
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetDocumentResult>(pRt.pDocumentModel).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    string[] _fileExt = { "JPG", "JPEG", "PNG" };
                    if (_fileExt.Contains(pRt.pDocumentModel.FirstOrDefault().wDocExt.ToUpper()) && pRt.bActionType == 'I' && pRt.pDocumentModel.All(m => m.wSizeType == 'O' || m.wSizeType == null)) {
                        _rtnLst2 = _dc.SetDocumentWithThumbnail(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.pByteFile, Utils.ResampleJPG(pRt.pByteFile, 750), Utils.ResampleJPG(pRt.pByteFile, 30), 'N', pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();

                        if (_rtnLst2 != null && _rtnLst2.Count > 0)
                            _rtnLst = _rtnLst2.Select(s => s.CastWithPropertyNames<SetDocumentResult>()).ToList();
                    } else {
                        _rtnLst = _dc.SetDocument(pXML, pRt.bActionType, pRt.bMainCompNo, new System.Data.Linq.Binary(pRt.pByteFile), 'N', pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                    }

                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }

                }

                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetDocument", _ex);
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetAgentLockResult> SetAgentLock(SetAgentLockRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetAgentLockResult> _rtnLst = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAgentLock_ByRowIDResult>(pRt.pAgentLockData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetAgentLock(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetAgentResult> SetAgent(SetAgentRt_Base pRt, ref int? pErrCode, ref string pMsg) {
            List<SetAgentResult> _rtnLst = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAgent_ByKeyResult>(pRt.pAgentData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetAgent(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetFunctionFilterResult> SetFunctionFilter(SetFunctionFilterRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetFunctionFilterResult> _rtnLst = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetFunctionFilterResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetFunctionFilter(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetUserEnquiryLogResult> SetUserEnquiryLog(SetUserEnquiryLogRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetUserEnquiryLogResult> _rtnLst = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_MainDB)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<Share.Models.UserEnquiryLogModel>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetUserEnquiryLog(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetAgentRelationResult> SetAgentRelation(SetAgentRelationRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetAgentRelationResult> _rtnLst = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAgentRelationResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetAgentRelation(pXML, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetTransferCentreRollBackResult> SetTransferCentreRollBack(SetTransferCentreRollBackRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetTransferCentreRollBackResult> _rtnList = new List<SetTransferCentreRollBackResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.SetTransferCentreRollBack(pRt.bMainCompNo, pRt.bMainCageCodeIn, pRt.bMainCounter, pRt.pType, pRt.pRemark, pRt.pRollBackGUID, pRt.pTryRun, pRt.pIsTransfer, pRt.pUpdBy, pRt.pAuthBy, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();
                    if (pErrCode == 0) {
                        pMsg = "OK";
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetTransferCentreRollBack", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAccountingSummaryValuesResult> GetAccountingSummaryValues(GetAccountingSummaryValuesRt pRt, ref string pMsg) {
            List<GetAccountingSummaryValuesResult> _rtnList = new List<GetAccountingSummaryValuesResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAccountingSummaryValues(pRt.pYearMth, pRt.pCutOffDate).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAccountingSummaryValues", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void WriteRequestLog(WriteRequestLogRt pRt) {
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_MainDB)) {
                    _dc.WriteRequestLog(pRt.pDBName, pRt.pIISName, pRt.pThreadID, pRt.pType, pRt.pModuleName, pRt.pOperateName, pRt.pParams, (Int64)pRt.pTimeSpent.TotalMilliseconds, pRt.pDataLength, pRt.pTimeSpent,
                        pRt.pTraceID, pRt.pIP, DateTime.Parse(pRt.bClientRtDt), pRt.pTraceRemark);
                }
            } catch (Exception _ex) {
                //throw new Exception(_ex.Message);
            }
        }

        //Function  =========================================================================



        public List<PrintoutAlignTypesRt> GetPrintoutAlignLst(GetPrintoutAlignLstRt pRt) {
            List<GetPrintoutAlignLstResult> _lst = new List<GetPrintoutAlignLstResult>();
            List<PrintoutAlignTypesRt> _return = new List<PrintoutAlignTypesRt>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _lst = _dc.GetPrintoutAlignLst(pRt.wRowID, pRt.wCompGroupID, pRt.wCompNo, pRt.wCageCodeIn, pRt.wLineGrp, pRt.wTableName).ToList();
                }
                if (_lst != null && _lst.Count > 0) {
                    _lst.ForEach(e => {
                        var item = new PrintoutAlignTypesRt() {
                            FontSize = e.wFontSize ?? 0,
                            Left = e.wLeft,
                            Top = e.wTop,
                            wFieldName = e.wFieldName,
                            RowId = e.RowID,
                            wConverter = e.wConverter,
                            wConverterParam = e.wConverterParam,
                            wHeight = e.wHeight,
                            wIsHeader = e.wIsHeader,
                            wStringFormat = e.wStringFormat,
                            wWidth = e.wWidth,

                            wCompGroupID = e.wCompGroupID,
                            wCompNo = e.wCompNo,
                            wLineGrp = e.wLineGrp,
                            wTableName = e.wTableName
                        };
                        var IndexCnt = _return.Where(q => q.wFieldName == item.wFieldName || q.wFieldName.StartsWith(item.wFieldName + "_")).Count();
                        if (IndexCnt == 0) {
                            item.key = e.wFieldName;
                        } else {
                            item.key = string.Format("{0}_{1}", e.wFieldName, IndexCnt + 1);
                        }
                        _return.Add(item);
                    });
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetPrintoutAlignLst", _ex);
                throw new Exception(_ex.Message);
            }
            return _return;
        }

        public void SetPrintoutAlign(SetPrintoutAlignRt pRt, ref int? pErrCode, ref string pMsg) {
            List<GetPrintoutAlignLstResult> _lst = new List<GetPrintoutAlignLstResult>();
            try {
                if (pRt.m_lst != null && pRt.m_lst.Count > 0) {
                    foreach (var e in pRt.m_lst) {
                        _lst.Add(new GetPrintoutAlignLstResult() {
                            RowID = e.RowId,
                            wCompGroupID = e.wCompGroupID,
                            wTableName = e.wTableName,
                            wLineGrp = e.wLineGrp,
                            wCompNo = e.wCompNo,
                            wCageCodeIn = e.wCageCodeIn,
                            wWidth = e.wWidth,
                            wStringFormat = e.wStringFormat,
                            wIsHeader = e.wIsHeader,
                            wHeight = e.wHeight,
                            wConverterParam = e.wConverterParam,
                            wConverter = e.wConverter,
                            wFieldName = e.wFieldName,
                            wFontSize = e.FontSize,
                            wLeft = e.Left,
                            wTop = e.Top
                        });
                    }
                    using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                        XElement pXML = null;
                        string _pXMLStr = Transform.ToXML<GetPrintoutAlignLstResult>(_lst).InnerXml;

                        pXML = XElement.Parse(_pXMLStr);
                        _dc.SetPrintoutAlign(pXML, pRt.bMainCompNo, ref pErrCode, ref pMsg);
                    }
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SetPrintoutAlignLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int WriteApiLog(WriteApiLogRt pRt, ref int? pErrCode, ref string pMsg) {
            int? _rtnRowId = -1;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    //XElement pXML = null;
                    //string _pXMLStr = Transform.ToXML<GetAgentRemarkHis_ByRowIDResult>(pRt.pAgentRemarkData).InnerXml;
                    //pXML = XElement.Parse(_pXMLStr);
                    _dc.WriteApiLog(pRt.pCompNo, pRt.pApiName, pRt.pQueryStr, pRt.pPostData, pRt.pTranType, pRt.pSrc, pRt.pResponse, pRt.pFailCnt,
                        pRt.pReferRID, pRt.pStatus, pRt.pActionDt, pRt.pType, ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnRowId ?? -1;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetUsrResult> GetUsr(GetUserRt pRt, ref string pMsg) {
            var _rtn = new List<GetUsrResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtn = _dc.GetUsr(pRt.pUsrID, pRt.pLineGrp, pRt.bPageSize, pRt.bPageNum).ToList();
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public int SetUser(SetUserRt pRt, ref string pMsg) {
            int? _rtn = -1;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    var _lst = new List<GetUsrResult>();
                    _lst.Add(pRt.pUsr);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML(_lst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    int? errCode = 0;
                    long? rowID = 0;
                    _rtn = _dc.SetUsr(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref errCode, ref pMsg, ref rowID);
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn ?? -1;
        }

        public int SetUsr(SetUsrRt pRt, ref string pMsg) {
            int? _rtn = -1;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    var lst = new List<GetMUserByUsrIdResult>();
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetMUserByUsrIdResult>(lst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    int? errCode = 0;
                    long? rowID = 0;
                    _rtn = _dc.SetUsr(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref errCode, ref pMsg, ref rowID);
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn ?? -1;
        }

        public string GenStaffCardActCode(GenStaffCardActCodeRt pRt, ref string pMsg) {
            string _encrptActionCode = "";
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    bool? pIsExists = true;
                    byte[] _rndByte = new byte[2];
                    int _rndInt;
                    int _genCount = 0;
                    string _actionCode = "";
                    Random _rnd1 = new Random(Environment.TickCount + System.Diagnostics.Process.GetCurrentProcess().Id);

                    while (pIsExists ?? false) {
                        _rndByte[0] = Convert.ToByte(_rnd1.Next(97, 122));
                        _rndByte[1] = Convert.ToByte(_rnd1.Next(97, 122));
                        _rndInt = _rnd1.Next(1, 999999);
                        // Convert the new byte[] into a char[] and then into a string.
                        Encoding utf8 = Encoding.UTF8;
                        char[] utf8Chars = new char[utf8.GetCharCount(_rndByte, 0, _rndByte.Length)];
                        utf8.GetChars(_rndByte, 0, _rndByte.Length, utf8Chars, 0);
                        // Action Code
                        _actionCode = String.Format("{0}{1}{2}", utf8Chars[0].ToString(), utf8Chars[1].ToString(), _rndInt.ToString());
                        _genCount++;
                        // Check Existed
                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = RollsMary.Share.Resources.Lang.wSaltStaffCard;
                        _encrptActionCode = _symCrpt.Encrypt(_actionCode);

                        _dc.GetIsExistsUserBySt15de(_encrptActionCode, ref pIsExists);
                        if (!(pIsExists ?? false) || _genCount == 10) {
                            break;
                        }
                    }
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _encrptActionCode;
        }

        public List<GetMUserByUsrIdResult> GetMUserByUsrId(GetMUserByUsrIdRt pRt, ref string pMsg) {
            var _rtn = new List<GetMUserByUsrIdResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtn = _dc.GetMUserByUsrId(pRt.wUsrId, pRt.wLineGrp).ToList();
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetAgentRemarkHisForAgentSummayResult> GetAgentRemarkHistoryList(string pAgentCodeIn, long? pUserRid, int? pCompNo, string pForFunc, string pLocation, ref string pMsg) {
            List<GetAgentRemarkHisForAgentSummayResult> _rtnList = new List<GetAgentRemarkHisForAgentSummayResult>();
            string _redisKey = string.Format("GETREMARKLST_{0}_{1}_{2}_{3}_{4}", pAgentCodeIn, pUserRid, pCompNo, pForFunc, pLocation);

            //Redis - check cache
            if (!string.IsNullOrEmpty(RedisConnectionString)) {
                try {
                    using (ConnectionMultiplexer _redis = ConnectionMultiplexer.Connect(RedisConnectionString)) {
                        IDatabase _redisDB = _redis.GetDatabase(1);
                        if (_redisDB.KeyExists(_redisKey)) {
                            _rtnList = JsonConvert.DeserializeObject<List<GetAgentRemarkHisForAgentSummayResult>>(_redisDB.StringGet(_redisKey));
                            return _rtnList;
                        }

                        _redis.Dispose();
                    }
                } catch (Exception _ex) {
                    AcsUtils.WriteEvtLog("REDIS", _ex);
                }
            }

            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _rtnList = _dc.GetAgentRemarkHisForAgentSummay(pUserRid, pAgentCodeIn, pCompNo, pForFunc, pLocation).ToList();
                }
                pMsg = "OK";

                //Redis - save the result set
                if (!string.IsNullOrEmpty(RedisConnectionString)) {
                    try {
                        using (ConnectionMultiplexer _redis = ConnectionMultiplexer.Connect(RedisConnectionString)) {
                            IDatabase _redisDB = _redis.GetDatabase(1);

                            DateTime? _minExpiryTime = _rtnList.Select(q => q.wExpireDatetime).Min();
                            TimeSpan _redisExpiryTime = new TimeSpan(1, 0, 0, 0);

                            if (_minExpiryTime != null) {
                                _redisExpiryTime = (_minExpiryTime - Utils.Now).Value;
                            }
                            _redisDB.StringSet(_redisKey, JsonConvert.SerializeObject(_rtnList), _redisExpiryTime);

                            _redis.Dispose();
                        }

                    } catch (Exception _ex) {
                        AcsUtils.WriteEvtLog("REDIS", _ex);
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }

        public List<GetFlowSetResult> GetFlowSet(GetFlowSetRt pRt, ref string pMsg) {
            List<GetFlowSetResult> _rtnList = new List<GetFlowSetResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetFlowSet(pRt.pFlowCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetFlowSet", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public DataTable GetFlowData(GetFlowDataRt pRt, ref string pMsg) {
            DataTable _rtnTbl = new DataTable("FlowData");

            try {
                string _cmdStr = pRt.pSqlCmd;
                if (Check_SqlCmd(_cmdStr)) {
                    pMsg = "Error Cmd";
                    return null;
                } else {
                    using (SqlConnection _conn = new SqlConnection(Properties.Settings.Default.RollsMaryConnectionString)) {
                        _conn.Open();

                        using (SqlCommand _cmd = new SqlCommand(_cmdStr, _conn)) {
                            if (pRt.pSqlParam.Count > 0) {
                                foreach (var item in pRt.pSqlParam) {
                                    _cmd.Parameters.Add(new SqlParameter() {
                                        ParameterName = item.pParamName,
                                        SqlValue = item.pValue,
                                        SqlDbType = item.pSqlDbType,
                                        Size = item.pSize
                                    });
                                }
                            }

                            using (SqlDataAdapter sqlAdpt = new SqlDataAdapter(_cmd)) {
                                sqlAdpt.Fill(_rtnTbl);
                            }
                        }
                        _conn.Close();
                    }
                    pMsg = "OK";
                }
            } catch (Exception ex) {
                throw ex;
            }
            return _rtnTbl;
        }

        private bool Check_SqlCmd(string pSqlCmd) {
            if (Check_Contains(pSqlCmd, "Insert") || Check_Contains(pSqlCmd, "Update") || Check_Contains(pSqlCmd, "Delete") || Check_Contains(pSqlCmd, "Exec")) {
                return true;
            }
            return false;
        }

        public bool Check_Contains(string source, string toCheck) {
            return (source == null ? "" : source).IndexOf(toCheck, StringComparison.OrdinalIgnoreCase) >= 0;
        }

        public List<GetAgentCreditLabelResult> GetAgentCreditLabel(GetAgentCreditLabelRt pRt, ref string pMsg) {
            List<GetAgentCreditLabelResult> _rtnList = new List<GetAgentCreditLabelResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentCreditLabel(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentCreditLabel", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSettleTranDtlSumDeduct_BaseResult> GetSettleTranDtlSumDeduct_Base(GetSettleTranDtlSumDeduct_BaseRt pRt, ref string pMsg) {
            List<GetSettleTranDtlSumDeduct_BaseResult> _rtn = new List<GetSettleTranDtlSumDeduct_BaseResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _rtn = _dc.GetSettleTranDtlSumDeduct_Base(pRt.pYearMth, pRt.pAgentCodeIn, pRt.pTryRunMode).ToList();
                }
            } catch (Exception _ex) {
                //pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleTranDtlSumPointExpDtl_ReportResult", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetSettleTranDtlSumPointExpDtl_BaseResult> GetSettleTranDtlSumPointExpDtl_Base(GetSettleTranDtlSumPointExpDtl_BaseRt pRt, ref string pMsg) {
            List<GetSettleTranDtlSumPointExpDtl_BaseResult> _rtn = new List<GetSettleTranDtlSumPointExpDtl_BaseResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _rtn = _dc.GetSettleTranDtlSumPointExpDtl_Base(pRt.pYearMth, pRt.pAgentCodeIn, pRt.pTryRunMode).ToList();
                }
            } catch (Exception _ex) {
                //pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleTranDtlSumPointExpDtl_ReportResult", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetDeptCommunicationListResult> GetDeptCommunicationList(GetDeptCommunicationListRt pRt, ref string pMsg) {
            List<GetDeptCommunicationListResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnList = _dc.GetDeptCommunicationList(pRt.pFunctionCd, pRt.pRefRid, pRt.pStatus, pRt.pCompNo, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetDeptCommunicationList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetDeptCommunicationResult> SetDeptCommunication(SetDeptCommunicationRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetDeptCommunicationResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _rtnList = _dc.SetDeptCommunication(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetDeptCommunication", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTeamList_BaseResult> GetTeamList_Base(GetTeamList_BaseRt pRt, ref string pMsg) {
            List<GetTeamList_BaseResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTeamList_Base(pRt.pTeamName, pRt.pDeptRID, pRt.pDeptCode, pRt.pLineGrp, pRt.pStatus).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTeamMemberList_BaseResult> GetTeamMemberList_Base(GetTeamMemberList_BaseRt pRt, ref string pMsg) {
            List<GetTeamMemberList_BaseResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTeamMemberList_Base(pRt.pTeamRid).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #region 查數易-->戶口過期次數&累計轉碼月份顯示

        public List<GetAgentSummaryCredit_OverdueCntResult> GetAgentSummaryCredit_OverdueCnt(GetAgentSummaryCredit_OverdueCntRt pRt, ref string pMsg) {
            List<GetAgentSummaryCredit_OverdueCntResult> _rtn = new List<GetAgentSummaryCredit_OverdueCntResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _rtn = _dc.GetAgentSummaryCredit_OverdueCnt(pRt.pAgentCodeIn, pRt.pYear).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentSummaryCredit_OverdueCnt", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtn;
        }

        public List<GetAgentSummary_RollingMonthLstResult> GetAgentSummary_RollingMonthLst(GetAgentSummary_RollingMonthLstRt pRt, ref string pMsg) {
            List<GetAgentSummary_RollingMonthLstResult> _rtnList = new List<GetAgentSummary_RollingMonthLstResult>();

            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _rtnList = _dc.GetAgentSummary_RollingMonthLst(pRt.pAgentCodeIn, pRt.pYear, pRt.pCompNo, pRt.pCageCodeIn, pRt.pLocationGrp, pRt.pShowSubLevel, pRt.pWithHiddenPlay).ToList();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentSummary_RollingMonthLst", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        #endregion 查數易-->戶口過期次數&累計轉碼月份顯示

        #region Base Print Data

        //GetIOUTran_ByRowID
        public GetIOUTran_Base_ByRowIDResult GetIOUTran_Base_ByRowID(GetByRowIdRt_Base pRt, ref string pMsg) {
            GetIOUTran_Base_ByRowIDResult _rtn = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetIOUTran_Base_ByRowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOUTran_Base_ByRowID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetChipTran_Base_ByRowIDResult GetChipTran_Base_RowID(GetByRowIdRt_Base pRt, ref string pMsg) {
            GetChipTran_Base_ByRowIDResult _rtn = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetChipTran_Base_ByRowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetChipTran_Base_RowID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetChipTran_Base_ByGuidResult GetChipTran_Base_ByGuid(GetChipTran_Base_ByGuidRt pRt, ref string pMsg) {
            GetChipTran_Base_ByGuidResult _rtn = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetChipTran_Base_ByGuid(pRt.RowID, pRt.pGuid).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetChipTran_Base_RowID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetCapitalTran_Base_ByRowIDResult GetCapitalTran_Base_ByRowID(GetByRowIdRt_Base pRt, ref string pMsg) {
            GetCapitalTran_Base_ByRowIDResult _rtn = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetCapitalTran_Base_ByRowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCapitalTran_Base_RowID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetSpecialIOUTran_Base_ByRowIDResult GetSpecialIOUTran_Base_ByRowID(GetByRowIdRt_Base pRt, ref string pMsg) {
            GetSpecialIOUTran_Base_ByRowIDResult _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSpecialIOUTran_Base_ByRowID(pRt.RowID).FirstOrDefault();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSpecialIOUTran_ByRowId", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public GetIOUTran_Base_RptAustResult GetIOUTran_Base_RptAust(GetIOUTran_Base_RptAustRt pRt, ref string pMsg) {
            GetIOUTran_Base_RptAustResult _result = new GetIOUTran_Base_RptAustResult();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _result = _dc.GetIOUTran_Base_RptAust(pRt.RowID, pRt.pIsEnablePrintContractNo).FirstOrDefault();
                    if (_result != null) {
                        var _lst = _dc.GetCountryCode();
                        String _zipStr = String.Join("|\\+", _lst.Select(q => q.wDialCode.ToString()).ToList());
                        _zipStr = "(" + _zipStr + ")";

                        System.Text.RegularExpressions.Regex reg = new System.Text.RegularExpressions.Regex(_zipStr);

                        _result.wAgentZip = reg.Match(_result.wAgentTel).Value.ToString();
                        _result.wAgentTel = reg.Replace(_result.wAgentTel, "");
                        pMsg = "OK";
                    }
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetIOUTran_Base_RptAust", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public GetIOUTran_Base_PrintDataResult GetIOUTran_Base_PrintData(GetIOUTran_Base_PrintDataRt pRt, ref string pMsg) {
            GetIOUTran_Base_PrintDataResult _rtn = new GetIOUTran_Base_PrintDataResult();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetIOUTran_Base_PrintData(pRt.pRowId, pRt.pIsEnablePrintContractNo, pRt.pIsIOURefNo_AutoGen, pRt.pExtLineGrp).FirstOrDefault();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOUTran_Base_PrintData", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public GetSpecialIOUTran_Base_PrintDataResult GetSpecialIOUTran_Base_PrintData(GetIOUTran_Base_PrintDataRt pRt, ref string pMsg) {
            GetSpecialIOUTran_Base_PrintDataResult _rtn = new GetSpecialIOUTran_Base_PrintDataResult();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetSpecialIOUTran_Base_PrintData(pRt.pRowId, pRt.pIsEnablePrintContractNo, pRt.pIsIOURefNo_AutoGen, pRt.pExtLineGrp).FirstOrDefault();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSpecialIOUTran_Base_PrintData", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetFoodDrinkBalSummaryResult> GetFoodDrinkBalSummary(GetFoodDrinkBalSummaryRt pRt, ref int? ErrCode, ref string pMsg, bool pIsUnitTestMode = false) {
            List<GetFoodDrinkBalSummaryResult> _rtn = new List<GetFoodDrinkBalSummaryResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    if (pIsUnitTestMode == false) {
                        //Call Month end sp to calculate
                        _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                        _dc.SetMthEndInfo(pRt.pCompNo, pRt.pYearMth, pRt.pAgentCodeIn, pRt.pLineGrp, pRt.pTranType,
                                            pRt.pIsSummary, pRt.pCreateRec, pRt.pTryRunMode, pRt.pLocationGrp, pRt.pGlobalPointFxRate,
                                            pRt.pFxRate_ForeignToHKD, null, pRt.pUpdBy, ref ErrCode, ref pMsg);
                    }

                    using (BaseDataContext _dc_rpt = new BaseDataContext(connectionString_rpt)) {
                        //Get Data from eSettleTran_TryRun
                        _rtn = _dc_rpt.GetFoodDrinkBalSummary(pRt.pYearMth, pRt.pAgentCodeIn, pRt.pLineGrp).ToList();
                    }

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetFoodDrinkBalSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetFoodDrinkBalSummary_V2Result> GetFoodDrinkBalSummary_V2(GetFoodDrinkBalSummary_V2Rt pRt, ref int? ErrCode, ref string pMsg, bool pIsUnitTestMode = false) {
            List<GetFoodDrinkBalSummary_V2Result> _rtn = new List<GetFoodDrinkBalSummary_V2Result>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    int _timeout = _dc.CommandTimeout;

                    if (pIsUnitTestMode == false) {
                        //Call Month end sp to calculate
                        _dc.CommandTimeout = 600;
                        _dc.SetMthEndInfo(pRt.pCompNo, pRt.pYearMth, pRt.pAgentCodeIn, pRt.pLineGrp, pRt.pTranType,
                                            pRt.pIsSummary, pRt.pCreateRec, pRt.pTryRunMode, pRt.pLocationGrp, pRt.pGlobalPointFxRate,
                                            pRt.pFxRate_ForeignToHKD, null, pRt.pUpdBy, ref ErrCode, ref pMsg);

                        _dc.CommandTimeout = _timeout;
                    }

                    //Get Data from eSettleTran_TryRun
                    _rtn = _dc.GetFoodDrinkBalSummary_V2(pRt.pYearMth, pRt.pAgentCodeIn).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetFoodDrinkBalSummary_V2", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetUsrSMSTel_BASEResult> GetUsrSMSTel_BASE(GetUsrSMSTel_BASERt pRt, ref string pMsg) {
            var _rtn = new List<GetUsrSMSTel_BASEResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtn = _dc.GetUsrSMSTel_BASE(pRt.pAgentCodeIn, pRt.pCustomerRid, pRt.pType, "", pRt.pSMSType).ToList();
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetSettleTranCommSummaryResult> GetSettleTranCommSummary(GetSettleTranCommSummaryRt pRt, ref int? ErrCode, ref string pMsg) {
            List<GetSettleTranCommSummaryResult> _rtn = new List<GetSettleTranCommSummaryResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetSettleTranCommSummary(pRt.pYearMth, pRt.pLineGrp, pRt.pAgentCodeIn).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleTranCommSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetAgentPointAndCommByYearMthResult> GetAgentPointAndCommByYearMth(GetAgentPointAndCommByYearMthRt pRt, ref int? ErrCode, ref string pMsg) {
            List<GetAgentPointAndCommByYearMthResult> _rtn = new List<GetAgentPointAndCommByYearMthResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    //Call Month end sp to calculate
                    _dc.CommandTimeout = 1800;
                    //Temp use for update H_Paid Value
                    _dc.SetMthEndInfo(10, pRt.pYearMth, pRt.pAgentCodeIn, "", "H", "Y", "Y", "1", "All", 1, 0, null, 1000000000, ref ErrCode, ref pMsg);

                    _dc.SetMthEndInfo(10, pRt.pYearMth, pRt.pAgentCodeIn, "", "H", "N", "N", "1", "", 0, 0, null, 1000000000, ref ErrCode, ref pMsg);
                    //_dc.SetMthEndInfo(pRt.pCompNo, pRt.pYearMth, pRt.pAgentCodeIn, pRt.pLineGrp, pRt.pTranType,
                    //                  pRt.pIsSummary, pRt.pCreateRec, pRt.pTryRunMode, pRt.pLocationGrp, pRt.pGlobalPointFxRate,
                    //                  pRt.pFxRate_ForeignToHKD, null, pRt.pUpdBy, ref ErrCode, ref pMsg);
                    using (BaseDataContext _dc_rpt = new BaseDataContext(connectionString_rpt)) {
                        _dc_rpt.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                        _rtn = _dc_rpt.GetAgentPointAndCommByYearMth(pRt.pAgentCodeIn, pRt.pYearMth).ToList();
                        pMsg = "OK";
                    }
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentPointAndCommByYearMth", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        #endregion Base Print Data

        #region CRM

        public List<GetAgentAuthList_ByAgentCodeInResult> GetAgentAuthList_ByAgentCodeIn(GetByAgentCodeIn_Base pRt, ref string pMsg) {
            List<GetAgentAuthList_ByAgentCodeInResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentAuthList_ByAgentCodeIn(pRt.pAgentCodeIn, null).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #region Agent Auth
        public List<GetAgentAuthList_ByAgentCodeResult> GetAgentAuthList_ByAgentCode(GetAgentAuthList_AgentCodeRt pRt, ref string pMsg) {
            List<GetAgentAuthList_ByAgentCodeResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentAuthList_ByAgentCode(pRt.pAgentCode).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentAuthList_ByAgentCode", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentAuthList_ByCNameResult> GetAgentAuthList_ByCName(GetAgentAuthList_ByCNameRt pRt, ref string pMsg) {
            List<GetAgentAuthList_ByCNameResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentAuthList_ByCName(pRt.pCName, pRt.pType).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentAuthList_ByCName", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        public List<GetAgentSubLevelList_ByAgentCodeInResult> GetAgentSubLevelList_ByAgentCodeIn(GetByAgentCodeIn_Base pRt, ref string pMsg) {
            List<GetAgentSubLevelList_ByAgentCodeInResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentSubLevelList_ByAgentCodeIn(pRt.pAgentCodeIn, null).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentCustomerList_ByAgentCodeInResult> GetAgentCustomerList_ByAgentCodeIn(GetByAgentCodeIn_Base pRt, ref string pMsg) {
            List<GetAgentCustomerList_ByAgentCodeInResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentCustomerList_ByAgentCodeIn(pRt.pAgentCodeIn, null).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //public List<GetAgentRollRankResult> GetAgentRollRank(GetAgentRollRankRt pRt, ref string pMsg) {
        //    List<GetAgentRollRankResult> _rtnList = null;
        //    try {
        //        using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
        //            _rtnList = _dc.GetAgentRollRank(pRt.pAgentCodeIn, pRt.pEndMonth, pRt.pEndYear, pRt.pNumOfMonth).ToList();
        //        }
        //        pMsg = "OK";
        //        return _rtnList;
        //    } catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //        //AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        //public List<GetAgentRollingFlowResult> GetAgentRollingFlow(GetAgentRollingFlowRt pRt, ref string pMsg) {
        //    List<GetAgentRollingFlowResult> _rtnList = null;
        //    try {
        //        using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
        //            _rtnList = _dc.GetAgentRollingFlow(pRt.pAgentCodeIn, pRt.pEndMonth, pRt.pEndYear, pRt.pNumOfMonth).ToList();
        //        }
        //        pMsg = "OK";
        //        return _rtnList;
        //    } catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //        //AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        //public List<GetAgentCustWLSettleInstantResult> GetAgentCustWLSettleInstant(GetAgentCustWLSettleInstantRt pRt, ref string pMsg) {
        //    List<GetAgentCustWLSettleInstantResult> _rtnList = null;
        //    try {
        //        using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
        //            _rtnList = _dc.GetAgentCustWLSettleInstant(pRt.pAgentCodeIn, pRt.pMonth, pRt.pYear).ToList();
        //        }
        //        pMsg = "OK";
        //        return _rtnList;
        //    } catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //        //AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        //public List<GetAgentIOUResult> GetAgentIOU(GetAgentIOURt pRt, ref string pMsg) {
        //    List<GetAgentIOUResult> _rtnList = null;
        //    try {
        //        using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
        //            _rtnList = _dc.GetAgentIOU(pRt.pAgentCodeIn, pRt.pYearMonth, pRt.pShowSubLevel).ToList();
        //        }
        //        pMsg = "OK";
        //        return _rtnList;
        //    } catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //        //AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        //public List<GetAgentCreditResult> GetAgentCredit(GetAgentCreditRt pRt, ref string pMsg)
        //{
        //    List<GetAgentCreditResult> _rtnList = null;
        //    try
        //    {
        //        using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt))
        //        {
        //            _rtnList = _dc.GetAgentCredit(pRt.pAgentCodeIn).ToList();
        //        }
        //        pMsg = "OK";
        //        return _rtnList;
        //    }
        //    catch (System.Exception _ex)
        //    {
        //        pMsg = _ex.Message;
        //        //AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        //public List<GetAgentTypeCRMDashResult> GetAgentTypeCRMDash(GetAgentTypeCRMDashRt pRt, ref string pMsg) {
        //    List<GetAgentTypeCRMDashResult> _rtnList = null;
        //    try {
        //        using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
        //            _rtnList = _dc.GetAgentTypeCRMDash(pRt.pAgentCodeIn, pRt.pEndMonth, pRt.pEndYear, pRt.pNumOfMonth).ToList();
        //        }
        //        pMsg = "OK";
        //        return _rtnList;
        //    } catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //        //AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        #endregion CRM

        #region Credit Summary 唱M

        public List<GetAgentSummaryCredit_UpLvl_V2Result> GetAgentSummaryCredit_UpLvl_V2(GetAgentSummaryCredit_UpLvl_Dtl_V2Rt pRt, ref string pMsg) {
            List<GetAgentSummaryCredit_UpLvl_V2Result> _rtnList = new List<GetAgentSummaryCredit_UpLvl_V2Result>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_CreditSummary)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentSummaryCredit_UpLvl_V2(pRt.pAgentCodeIn, pRt.pIsUpAgent, pRt.pCreditType).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentSummaryCredit_UpLvl_V3Result> GetAgentSummaryCredit_UpLvl_V3(GetAgentSummaryCredit_UpLvl_Dtl_V3Rt pRt, ref string pMsg) {
            List<GetAgentSummaryCredit_UpLvl_V3Result> _rtnList = new List<GetAgentSummaryCredit_UpLvl_V3Result>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_CreditSummary)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentSummaryCredit_UpLvl_V3(pRt.pAgentCodeIn, pRt.pIsUpAgent, pRt.pCreditType, pRt.pCurrCode).ToList();
                    //_rtnList = _dc.GetAgentSummaryCredit_UpLvl_V3_Alex(pRt.pAgentCodeIn, pRt.pIsUpAgent, pRt.pCreditType, pRt.pCurrCode).Select(s => s.CastWithPropertyNames<GetAgentSummaryCredit_UpLvl_V3Result>()).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }


        public List<GetAgentSummaryCredit_UpLvl_Dtl_V2Result> GetAgentSummaryCredit_UpLvl_Dtl_V2(GetAgentSummaryCredit_UpLvl_Dtl_V2Rt pRt, ref string pMsg) {
            List<GetAgentSummaryCredit_UpLvl_Dtl_V2Result> _rtnList = new List<GetAgentSummaryCredit_UpLvl_Dtl_V2Result>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_CreditSummary)) {
                    _rtnList = _dc.GetAgentSummaryCredit_UpLvl_Dtl_V2(pRt.pAgentCodeIn, pRt.pIsUpAgent, pRt.pType, pRt.pMode).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentSummaryCredit_UpLvl_Dtl_V3Result> GetAgentSummaryCredit_UpLvl_Dtl_V3(GetAgentSummaryCredit_UpLvl_Dtl_V3Rt pRt, ref string pMsg) {
            List<GetAgentSummaryCredit_UpLvl_Dtl_V3Result> _rtnList = new List<GetAgentSummaryCredit_UpLvl_Dtl_V3Result>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_CreditSummary)) {
                    _rtnList = _dc.GetAgentSummaryCredit_UpLvl_Dtl_V3(pRt.pAgentCodeIn, pRt.pIsUpAgent, pRt.pType, pRt.pMode, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldCommResult> GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldComm(GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldCommRt pRt, ref string pMsg) {
            List<GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldCommResult> _rtnList = new List<GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldCommResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_CreditSummary)) {
                    _rtnList = _dc.GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldComm(pRt.pAgentCodeIn, pRt.pIsUpAgent, pRt.pType, pRt.pMode, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }


        public List<GetAgentSummaryCredit_Dtl_V2Result> GetAgentSummaryCredit_Dtl_V2(GetAgentSummaryCredit_UpLvl_Dtl_V2Rt pRt, ref string pMsg) {
            List<GetAgentSummaryCredit_Dtl_V2Result> _rtnList = new List<GetAgentSummaryCredit_Dtl_V2Result>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_CreditSummary)) {
                    _rtnList = _dc.GetAgentSummaryCredit_Dtl_V2(pRt.pAgentCodeIn, 'Y', pRt.pCreditType).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentSummaryCredit_Dtl_V3Result> GetAgentSummaryCredit_Dtl_V3(GetAgentSummaryCredit_UpLvl_Dtl_V3Rt pRt, ref string pMsg) {
            List<GetAgentSummaryCredit_Dtl_V3Result> _rtnList = new List<GetAgentSummaryCredit_Dtl_V3Result>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_CreditSummary)) {
                    _rtnList = _dc.GetAgentSummaryCredit_Dtl_V3(pRt.pAgentCodeIn, 'Y', pRt.pCreditType, 'Y', pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }



        public List<GetAgentSummaryCredit_FreezeDtlResult> GetAgentSummaryCredit_FreezeDtl(GetAgentSummaryCredit_FreezeDtlRt pRt, ref string pMsg) {
            List<GetAgentSummaryCredit_FreezeDtlResult> _rtnList = new List<GetAgentSummaryCredit_FreezeDtlResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentSummaryCredit_FreezeDtl(pRt.pAgentCodeIn, pRt.pIsUpAgent, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetMthEndFxRateResult> GetMthEndFxRate(GetMthEndFxRateRt pRt, ref string pMsg) {
            List<GetMthEndFxRateResult> _rtnList = new List<GetMthEndFxRateResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetMthEndFxRate(pRt.pLocationGrp, pRt.pSettlePeriod, pRt.pAgentCodeIn, pRt.pGenRec, pRt.pType, pRt.pCurrCode).ToList();

                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMthEndFxRate", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SetMthEndFxRateResult> SetMthEndFxRate(SetMthEndFxRateRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetMthEndFxRateResult> _rtnLst = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement XML = null;
                    string _pStrXML = Transform.ToXML<GetMthEndFxRateResult>(pRt.pData).InnerXml;
                    XML = XElement.Parse(_pStrXML);
                    _rtnLst = _dc.SetMthEndFxRate(XML, pRt.pSettlePeriod, pRt.pLocationGrp, pRt.bActionType, pRt.bMainCompNo, pRt.pType, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                    return _rtnLst;
                }
            } catch (Exception _ex) {
                pMsg = (_ex.Message ?? "") + (pMsg ?? "");
                AcsUtils.WriteEvtLog("SetMthEndFxRate", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string PostCentroid(string pEndPoint, string pContentJSON, ref string msg) {
            HttpWebResponse _response = null;
            string _responseStr = string.Empty;
            msg = "OK";

            var _webRequest = (HttpWebRequest)WebRequest.Create(new Uri(pEndPoint));
            _webRequest.Accept = "application/json";
            _webRequest.ContentType = "application/json";
            _webRequest.Method = "POST";

            string _junketCode = "";
            string _publicKey = "";

            List<GetSysTable_ByItemCode_BaseResult> _rtnList = new List<GetSysTable_ByItemCode_BaseResult>();
            using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                _rtnList = _dc.GetSysTable_ByItemCode_Base("CENTROID_JUNKET_CODE").ToList();
                if (_rtnList.Count() > 0)
                    _junketCode = _rtnList.Select(s => s.wValue).FirstOrDefault() ?? "";

                _rtnList = _dc.GetSysTable_ByItemCode_Base("CENTROID_PUBLIC_KEY").ToList();
                if (_rtnList.Count() > 0)
                    _publicKey = _rtnList.Select(s => s.wValue).FirstOrDefault() ?? "";
            }

            using (RSACryptoServiceProvider _rsa = new RSACryptoServiceProvider()) {
                _rsa.FromXmlString(_publicKey);
                _webRequest.Headers.Add("Identity", _junketCode + ", " + Convert.ToBase64String(_rsa.Encrypt(Encoding.Unicode.GetBytes(DateTime.UtcNow.ToString(ConstantString.STR_DATEMINUTE)), false)));
            }

            Byte[] _bytes = UTF8Encoding.UTF8.GetBytes(pContentJSON);
            try {
                Stream _requestStream = _webRequest.GetRequestStream();
                _requestStream.Write(_bytes, 0, _bytes.Length);
                _requestStream.Close();

                _response = (HttpWebResponse)_webRequest.GetResponse();
            } catch (Exception ex) {
                //AcsUtils.WriteEvtLog(@"GetResponse Fail.", ex);
                AcsUtils.WriteEvtLog(@"GetResponse Fail.", new Exception(pEndPoint + " " + ex.Message));
                msg = ex.Message;
                throw ex;
            }
            if (_response != null) {
                Stream _stream = _response.GetResponseStream();
                StreamReader _sr = new StreamReader(_stream);
                _responseStr = _sr.ReadToEnd();
                _stream.Close();
                _sr.Close();
            }
            return _responseStr;
        }

        public string GetCentroidPersonCheckHTML(GetCentroidPersonCheckHTMLRt pRt, ref string pMsg) {
            //GetCentroidPersonCheckHTMLRp _rtn = new GetCentroidPersonCheckHTMLRp();
            string _rtn;
            CentroidPersonCheckHTMLRt _postContent = new CentroidPersonCheckHTMLRt() {
                junket_code = pRt.pJunketCode,
                person_code = pRt.pAgentCode,
                person_name = pRt.pAgentName,
                person_id_type = pRt.pIDType,
                person_id_no = pRt.pIDNo,
                person_birthdate = pRt.pBirthDate,
                search_mode = pRt.pMode.ToString(),
                company_name_json = pRt.pCompanyName
            };
            string _endPoint = string.Empty;
            try {
                //string _clientCertPath = HttpContext.Current.Server.MapPath("./Cert/CentroidClientCert.cer");
                //string _clientCertPath = HttpContext.Current.Server.MapPath("./Cert/suncity.pfx");
                List<GetSysTable_ByItemCode_BaseResult> _rtnList = new List<GetSysTable_ByItemCode_BaseResult>();
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _rtnList = _dc.GetSysTable_ByItemCode_Base("CENTROID_WEBAPI_ENDPOINT").ToList();
                    if (_rtnList.Count() > 0)
                        _endPoint = _rtnList.Select(s => s.wValue).FirstOrDefault() ?? "";
                }
                _rtn = PostCentroid(_endPoint + "/V1/person_check_html", JsonConvert.SerializeObject(_postContent), ref pMsg);
                //pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", new Exception(_endPoint + "/V1/person_check_html" + " " + _ex.Message));
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public string GetHtml(GetHtmlRt pRt, ref string pMsg) {
            string _data = "";

            string _url = string.Empty;
            try {
                List<GetSysTable_ByItemCode_BaseResult> _rtnList = new List<GetSysTable_ByItemCode_BaseResult>();
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _rtnList = _dc.GetSysTable_ByItemCode_Base(pRt.pType).ToList();
                    if (_rtnList.Count() > 0)
                        _url = _rtnList.Select(s => s.wValue).FirstOrDefault() ?? "";
                }

                HttpWebRequest _request = (HttpWebRequest)WebRequest.Create(_url + pRt.pQueryStr);
                HttpWebResponse response = (HttpWebResponse)_request.GetResponse();

                if (response.StatusCode == HttpStatusCode.OK) {
                    Stream receiveStream = response.GetResponseStream();
                    StreamReader readStream = null;

                    if (response.CharacterSet == null) {
                        readStream = new StreamReader(receiveStream);
                    } else {
                        readStream = new StreamReader(receiveStream, Encoding.GetEncoding(response.CharacterSet));
                    }

                    _data = readStream.ReadToEnd();

                    response.Close();
                    readStream.Close();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", new Exception(_url + pRt.pQueryStr + " " + _ex.Message));
                throw new Exception(_ex.Message);
            }

            return _data;
        }

        public GetExpTranCard_ByRowIDResult GetExpTranCard_ByRowId(GetByRowIdRt_Base pRt, ref string pMsg) {
            GetExpTranCard_ByRowIDResult _rtn = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    var _lineGrp = "";
                    _dc.GetLineGrp(String.IsNullOrWhiteSpace(pRt.bUsrId) ? pRt.bFromIPadUserId : pRt.bUsrId, ref _lineGrp);
                    _rtn = _dc.GetExpTranCard_ByRowID(pRt.RowID, _lineGrp).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetAgentSummaryCredit_IOUPenalty_V2Result> GetAgentSummaryCredit_IOUPenalty_V2(GetAgentSummaryCredit_IOUPenalty_V2Rt pRt, ref string pMsg) {
            List<GetAgentSummaryCredit_IOUPenalty_V2Result> _rtnList = new List<GetAgentSummaryCredit_IOUPenalty_V2Result>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentSummaryCredit_IOUPenalty_V2(pRt.pAgentCodeIn, pRt.pIsUpAgent, pRt.pMType, pRt.pCurrCode).ToList();
                    pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIOUPenaltyList", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        #endregion Credit Summary 唱M

        #region Check SSO
        public Boolean CheckSSO_AccountEnable(String pUserWindowLoginId) {
            // Check Windows AD進行SSO, LDAP檢查該AD Account是否active
            string _ldapAcc = "ldapreadersvc3";
            string _ldapPw = "P@ssw0rdSCG!d@p";
            string _errorMessage = string.Empty;
            try {
                DirectoryEntry _ldapConnection = new DirectoryEntry("LDAP://10.1.100.11", _ldapAcc, _ldapPw);

                DirectorySearcher _directorySearch = new DirectorySearcher(_ldapConnection);
                _directorySearch.Filter = "(&(objectClass=user)(SAMAccountName=" + pUserWindowLoginId + "*))";
                SearchResult _results = _directorySearch.FindOne();

                if (_results != null) {
                    PrincipalContext _ctx = new PrincipalContext(ContextType.Domain, "SUNCITY-GROUP.COM", _ldapAcc, _ldapPw);
                    UserPrincipal _user = UserPrincipal.FindByIdentity(_ctx, pUserWindowLoginId);

                    try {
                        DirectoryEntry _result = (DirectoryEntry)_user.GetUnderlyingObject();
                        int _uac = (int)_result.Properties["useraccountcontrol"].Value;
                        bool _isAccountEnabled = !Convert.ToBoolean(_uac & 2);

                        if (_isAccountEnabled == false) {
                            _errorMessage = "USER_DISABLED_IN_AD";
                        }
                    } catch (Exception ex) {
                        _errorMessage = ex.Message.ToString();
                    }
                } else {
                    _errorMessage = "USER_NOT_FOUND_IN_AD";
                }
            } catch (System.DirectoryServices.DirectoryServicesCOMException ex) {
                _errorMessage = ex.Message.ToString();
            }

            return string.IsNullOrEmpty(_errorMessage);
        }
        #endregion Check SSO

        public List<GetBFPointSummary_ByAgentCodeInResult> GetBFPointSummary_ByAgentCodeIn(GetBFPointSummary_ByAgentCodeInRt pRt, ref string pMsg) {
            List<GetBFPointSummary_ByAgentCodeInResult> _rtnList = new List<GetBFPointSummary_ByAgentCodeInResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetBFPointSummary_ByAgentCodeIn(pRt.pAgentCodeIn, pRt.pYear, pRt.pMonth).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBFPointSummary_ByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMthEndCurrListResult> GetMthEndCurrList(GetMthEndCurrListRt pRt, ref string pMsg) {
            List<GetMthEndCurrListResult> _rtnList = new List<GetMthEndCurrListResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetMthEndCurrList(pRt.pYearMth).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMthEndCurrList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentLabel_MDResult> GetAgentLabel_MD(GetAgentLabelMDRt pRt, ref string pMsg) {
            try {
                List<GetAgentLabel_MDResult> _rtnList = new List<GetAgentLabel_MDResult>();

                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentLabel_MD(pRt.pAgentCodeIn, pRt.pFunctionCd, pRt.pLang).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentLabel_MD", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetNameCardResult> GetNameCard(GetNameCardRt pRt, ref string pMsg) {
            try {
                List<GetNameCardResult> _rtnList = null;

                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetNameCard(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetNameCard", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetNameCardResult> SetNameCard(SetNameCardRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                List<SetNameCardResult> _rtnList = null;

                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetNameCardResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _rtnList = _dc.SetNameCard(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetNameCard", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetNameCardLstResult> GetNameCardLst(GetNameCardLstRt pRt, ref string pMsg) {
            try {
                List<GetNameCardLstResult> _rtnList = null;

                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetNameCardLst(pRt.pRefTable, pRt.pRefRid, pRt.pStatus, pRt.pLangCd, pRt.pPageNum, pRt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetNameCard", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetDocumentResult> SetDocumentWithAgentContract(SetDocumentWithAgentContractRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetDocumentResult> _rtnLst = new List<SetDocumentResult>();
            try {
                var option = new TransactionOptions {
                    IsolationLevel = System.Transactions.IsolationLevel.ReadCommitted,
                    Timeout = TimeSpan.FromSeconds(20)
                };

                using (var _ts = new TransactionScope(TransactionScopeOption.Required, option)) {
                    try {
                        using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                            XElement pXML = null;
                            string _pXMLStr = Transform.ToXML<GetDocumentResult>(pRt.pDocumentModel).InnerXml;
                            pXML = XElement.Parse(_pXMLStr);
                            _rtnLst = _dc.SetDocument(pXML, pRt.bActionType, pRt.bMainCompNo, new System.Data.Linq.Binary(pRt.pByteFile), 'N', pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                            if (_rtnLst != null) {
                                List<SetAgentContractResult> _AgentContractRtn = new List<SetAgentContractResult>();
                                List<GetAgentContractResult> _contractLst = new List<GetAgentContractResult>();
                                GetAgentContractResult _rs = new GetAgentContractResult();
                                if (pRt.bActionType == 'D') {
                                    /*
                                    List<GetAgentContractLstResult> _agRtnList = _dc.GetAgentContractLst(pRt.pDocumentModel.FirstOrDefault().wRefRID.ToString(), 'A', "zh-TW", 1, 1000).ToList();
                                    GetAgentContractLstResult _rec = _agRtnList.Where(x => x.wDocumentRid == _rtnLst.FirstOrDefault().RowID).FirstOrDefault();
                                    _rs.RowID = _rec.RowID;
                                    _rs.wDocumentRid = (long)_rtnLst.FirstOrDefault().RowID;
                                    _rs.wStatus = pRt.pDocumentModel.FirstOrDefault().wStatus;
                                    */

                                    _rs.RowID = pRt.pAgentContractModel.FirstOrDefault().RowID;
                                    _rs.wDocumentRid = pRt.pAgentContractModel.FirstOrDefault().wDocumentRid;
                                    _rs.wStatus = pRt.pAgentContractModel.FirstOrDefault().wStatus;

                                } else if (pRt.bActionType == 'U') {
                                    _rs.RowID = pRt.pAgentContractModel.FirstOrDefault().RowID;
                                }

                                _rs.RecordState = pRt.bActionType.ToString();
                                _rs.wAgentCodeIn = pRt.pAgentContractModel.FirstOrDefault().wAgentCodeIn;
                                _rs.wContractType = pRt.pAgentContractModel.FirstOrDefault().wContractType;
                                _rs.wDocumentRid = (long)_rtnLst.FirstOrDefault().RowID;
                                _rs.wAccompaniedBy = pRt.pAgentContractModel.FirstOrDefault().wAccompaniedBy;
                                _rs.wCompleteDt = pRt.pAgentContractModel.FirstOrDefault().wCompleteDt;
                                _rs.wStatus = pRt.pAgentContractModel.FirstOrDefault().wStatus;
                                _rs.wCrtBy = pRt.pAgentContractModel.FirstOrDefault().wUpdBy;
                                _rs.wCrtDt = pRt.pAgentContractModel.FirstOrDefault().wUpdDt;
                                _rs.wUpdBy = _rs.wCrtBy;
                                _rs.wUpdDt = _rs.wCrtDt;
                                _contractLst.Add(_rs);

                                pXML = null;
                                _pXMLStr = Transform.ToXML(_contractLst).InnerXml;
                                pXML = XElement.Parse(_pXMLStr);
                                _AgentContractRtn = _dc.SetAgentContract(pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, 'Y', ref pErrCode, ref pMsg).ToList();

                            }
                        }

                        if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                            _ts.Complete();
                            pMsg = "OK";
                        }

                    } catch (Exception _ex) {
                        _ts.Dispose();
                        pMsg = _ex.Message;
                        AcsUtils.WriteEvtLog("", _ex);
                        throw new Exception(_ex.Message);
                    }
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCustomerRemarkResult> GetCustomerRemark(GetCustomerRemarkRt pRt, ref string pMsg) {
            try {
                List<GetCustomerRemarkResult> _rtnList = null;

                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCustomerRemark(pRt.pCustomerRID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCustomerRemark", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetAgentIdentityLstResult> GetAgentIdentityLst(GetAgentIdentityLstRt pRt, ref string pMsg) {
            try {
                List<GetAgentIdentityLstResult> _rtnList = new List<GetAgentIdentityLstResult>();

                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentIdentityLst(pRt.pAgentCodeIn, pRt.pDeptRid).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }



        public List<GetAgentSummaryPhotoResult> GetAgentSummaryPhoto(GetAgentSummaryPhotoRt pRt, ref string pMsg) {
            List<GetAgentSummaryPhotoResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentSummaryPhoto(pRt.RowID, pRt.pSizeType).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCalendarInfoByDateResult> GetCalendarInfoByDate(GetCalendarInfoByDateRt pRt, ref string pMsg) {
            try {
                List<GetCalendarInfoByDateResult> _rtnList = new List<GetCalendarInfoByDateResult>();

                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCalendarInfoByDate(pRt.pAgentCodeIn, pRt.pDate, pRt.bUserLineGrp).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCalendarInfoListResult> GetCalendarInfoList(GetCalendarInfoListRt pRt, ref string pMsg) {
            try {
                List<GetCalendarInfoListResult> _rtnList = new List<GetCalendarInfoListResult>();

                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCalendarInfoList(pRt.pAgentCodeIn, pRt.pFromDate, pRt.pToDate, pRt.bUserLineGrp).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCalendarInfoResult> GetCalendarInfo(GetCalendarInfoRt pRt, ref string pMsg) {
            try {
                List<GetCalendarInfoResult> _rtnList = new List<GetCalendarInfoResult>();

                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCalendarInfo(pRt.pRowID).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public int SetCalendarInfo(SetCalendarInfoRt pRt, ref string pMsg) {
            int? _rtn = -1;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCalendarInfoResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    int? errCode = 0;
                    _rtn = _dc.SetCalendarInfo(pXML, pRt.bMainCompNo, pRt.pTestMode, pRt.pNonceToken, pRt.pReturnResultSet, ref errCode, ref pMsg);
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn ?? -1;
        }

        public List<GetMD_AgentDataAnalysisResult> GetMD_AgentDataAnalysis_Base(GetMD_AgentDataAnalysis_BaseRt pRt, ref string pMsg) {
            List<GetMD_AgentDataAnalysisResult> _rtnList = new List<GetMD_AgentDataAnalysisResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetMD_AgentDataAnalysis(pRt.pUsrRid, pRt.pYearMth, pRt.pLineGrp, pRt.pTabType, pRt.pRole, pRt.pTeamRID).ToList();
                    pMsg = "OK";

                }
                return _rtnList;

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string GetAgentMobileStatus(string apiName, string pAgentCodeIn) {
            string _result = string.Empty;

            try {
                using (DataContext.SUNERP.BaseContext.BaseDataContext _dc = new DataContext.SUNERP.BaseContext.BaseDataContext(connectionString_sunerpRpt)) {
                    GetAgentMobileStatus _json = new GetAgentMobileStatus();
                    _json.data = new List<CheckAgentIVRResultDtlModel>();
                    _dc.CommandTimeout = 45;
                    List<DataContext.SUNERP.BaseContext.GetAgentMobileStatusResult> _rp = _dc.GetAgentMobileStatus(pAgentCodeIn).ToList();
                    if (_rp.Any()) {
                        _rp.ForEach(s => _json.data.Add(s.CastWithPropertyNames<CheckAgentIVRResultDtlModel>()));
                        if (_rp.Count > 0) {
                            _json.has_mapped = "Y";
                        } else {
                            _json.has_mapped = "N";
                        }
                    }
                    _result = JsonConvert.SerializeObject(_json);
                }

            } catch (Exception ex) {
                _result = ex.Message;
            }
            return _result;
        }


        public List<GetMDAgentList_MDDResult> GetMDAgentList_MDD(GetMDAgentSearchRt pRt, ref string pMsg) {
            List<GetMDAgentList_MDDResult> _rtnLst = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetMDAgentList_MDD(pRt.pUsrID, pRt.pSearchXML, pRt.pYearMth, pRt.bSort, pRt.pRole, pRt.pTeamRID, pRt.pSizeType, pRt.bPageNum, pRt.bPageSize).ToList();
                }

                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMDAgentNewAssignList_MDDResult> GetMDAgentNewAssignList_MDD(GetMDAgentSearchRt pRt, ref string pMsg) {
            List<GetMDAgentNewAssignList_MDDResult> _rtnLst = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetMDAgentNewAssignList_MDD(pRt.pUsrID, pRt.pSearchXML, pRt.pYearMth, pRt.bSort, pRt.pRole, pRt.pTeamRID, pRt.pSizeType, pRt.bPageNum, pRt.bPageSize).ToList();
                }

                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMDAgentTransferList_MDDResult> GetMDAgentTransferList_MDD(GetMDAgentSearchRt pRt, ref string pMsg) {
            List<GetMDAgentTransferList_MDDResult> _rtnLst = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetMDAgentTransferList_MDD(pRt.pUsrID, pRt.pSearchXML, pRt.pYearMth, pRt.bSort, pRt.pRole, pRt.pTeamRID, pRt.pSizeType, pRt.bPageNum, pRt.bPageSize).ToList();
                }

                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentTripListByRollInTimeResult> GetAgentTripListByRollInTime(GetAgentTripListByRollInTimeRt pRt, ref string pMsg) {
            List<GetAgentTripListByRollInTimeResult> _rtnLst = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetAgentTripListByRollInTime(pRt.pAgentCodeIn, pRt.pCompNo, pRt.pRollInTime, pRt.pCustWinLossTranRowID).ToList();
                }

                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMDAgentTripList_MonthSchedule_MDDResult> GetMDAgentTripList_MonthSchedule_MDD(GetMDAgentTripList_MonthSchedule_MDDRt pRt, ref string pMsg) {
            List<GetMDAgentTripList_MonthSchedule_MDDResult> _rtnLst = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetMDAgentTripList_MonthSchedule_MDD(pRt.pFromDate, pRt.pToDate, pRt.pCompNo, pRt.pLineGrp, pRt.pUsrRid, pRt.pConditionYearMth, pRt.pSearchXML, pRt.pRole, pRt.pTeamRID).ToList();
                }

                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetMDAgentTripList_Month_MDDResult> GetMDAgentTripList_Month_MDD(GetMDAgentTripList_Month_MDDRt pRt, ref string pMsg) {
            List<GetMDAgentTripList_Month_MDDResult> _rtnLst = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetMDAgentTripList_Month_MDD(pRt.pYearMth, pRt.pCurrDate, pRt.pCompNo, pRt.pLineGrp, pRt.pUsrRid, pRt.pConditionYearMth, pRt.pSearchXML, pRt.pRole, pRt.pTeamRID).ToList();
                    pMsg = "OK";
                    return _rtnLst;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetTeamMemberList_MDDResult> GetTeamMemberList_MDD(GetTeamMemberList_MDDRt pRt, ref string pMsg) {
            List<GetTeamMemberList_MDDResult> _rtnLst = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetTeamMemberList_MDD(pRt.pUsrRID, pRt.pYearMth).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }



        public List<GetMDAgentTripDtlList_Month_MDDResult> GetMDAgentTripDtlList_Month_MDD(GetMDAgentTripDtlList_Month_MDDRt pRt, ref string pMsg) {
            List<GetMDAgentTripDtlList_Month_MDDResult> _rtnLst = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement XML = null;
                    string _pStrXML = Transform.ToXML<GetMDAgentTripList_Month_MDDResult>(pRt.pLst).InnerXml;
                    XML = XElement.Parse(_pStrXML);
                    _rtnLst = _dc.GetMDAgentTripDtlList_Month_MDD(XML, pRt.pYearMth, pRt.pCurrDate, pRt.pCompNo, pRt.pLineGrp, pRt.pUsrRid, pRt.pConditionYearMth, pRt.pSearchXML, pRt.pRole, pRt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetDocumentLstByRefRIDResult> GetDocumentLstByRefRID(GetDocumentLstByRefRIDRt pRt, ref string pMsg) {
            List<GetDocumentLstByRefRIDResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    XElement XML = null;
                    string _pStrXML = Transform.ToXML<GetDocumentLstByRefRIDResult>(pRt.pRefRIDLst).InnerXml;
                    XML = XElement.Parse(_pStrXML);
                    _rtnList = _dc.GetDocumentLstByRefRID(XML, pRt.pCategory, pRt.pType, pRt.pSizeType, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMDTeamAnalysisResult> GetMDTeamAnalysis(GetMDTeamAnalysisRt pRt, ref string pMsg) {
            List<GetMDTeamAnalysisResult> _rtnLst = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetMDTeamAnalysis(pRt.pUsrRid, pRt.pYearMth, pRt.pLineGrp, pRt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMDTeamAnalysis", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMDTeamContactResult> GetMDTeamContact(GetMDTeamContactRt pRt, ref string pMsg) {
            List<GetMDTeamContactResult> _rtnLst = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetMDTeamContact(pRt.pUsrRid, pRt.pYearMth).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMDTeamContact", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMDBossPhoto_ByAgentCodeInResult> GetMDBossPhoto_ByAgentCodeIn(GetMDBossPhoto_ByAgentCodeInRt pRt, ref string pMsg) {
            List<GetMDBossPhoto_ByAgentCodeInResult> _rtnList = null;

            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetMDBossPhoto_ByAgentCodeIn(pRt.pAgentCodeIn, pRt.pSizeType).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMDBossPhoto_ByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCheckIVRResult> GetCheckIVR(GetCheckIVRRt pRt, ref string pMsg) {
            List<GetCheckIVRResult> _rtnList = null;

            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCheckIVR(pRt.pIVRPwd, pRt.pAgentCodeIn, pRt.pCheckAgentCodeIn, pRt.pPageAgentCodeIn, pRt.pGuid).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCheckIVR", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetDocumentByGuidResult> GetDocumentByGuid(GetDocumentByGuidRt pRt, ref string pMsg) {
            List<GetDocumentByGuidResult> _rtnList = null;

            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetDocumentByGuid(pRt.pGuid, pRt.pSizeType).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetDocumentByGuidResult> GetDocumentByGuidSUNERP(GetDocumentByGuidRt pRt, ref string pMsg) {
            List<GetDocumentByGuidResult> _rtnList = null;

            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_sunerp)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetDocumentByGuid(pRt.pGuid, pRt.pSizeType).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMDAgentList_MDD_V2Result> GetMDAgentList_MDD_V2(GetMDAgentSearchRt pRt, ref string pMsg) {
            List<GetMDAgentList_MDD_V2Result> _rtnLst = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXML = new XElement("DataSet", (pRt.pAgentList ?? string.Empty).Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wAgentCodeIn", t))));

                    _rtnLst = _dc.GetMDAgentList_MDD_V2(pRt.pUsrID, pRt.pSearchXML, pXML, pRt.pYearMth, pRt.bSort, pRt.pRole, pRt.pTeamRID, pRt.pSizeType, pRt.bPageNum, pRt.bPageSize).ToList();
                }

                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetFollowTeamMember_ByAgentCodeInResult> GetFollowTeamMember_ByAgentCodeIn(GetFollowTeamMember_ByAgentCodeInRt pRt, ref string pMsg) {
            List<GetFollowTeamMember_ByAgentCodeInResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetFollowTeamMember_ByAgentCodeIn(pRt.pAgentCodeIn, pRt.pDeptCode).ToList();
                }
                pMsg = "";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetFollowTeamMember_ByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetIOUDialResult> GetIOUDial(GetByRowIdRt_Base pRt, ref string pMsg) {
            List<GetIOUDialResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetIOUDial(pRt.RowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetIOUDialDtlResult> GetIOUDialDtl(GetByRowIdRt_Base pRt, ref string pMsg) {
            List<GetIOUDialDtlResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetIOUDialDtl(pRt.RowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetIOUDialResult> SetIOUDial(SetIOUDialRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetIOUDialResult> _rtnLst = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement XML = null;
                    string _pStrXML = Transform.ToXML<GetIOUDialResult>(pRt.pHdrData).InnerXml;
                    XML = XElement.Parse(_pStrXML);


                    XElement XMLDtl = null;
                    string _pStrXMLDtl = Transform.ToXML<GetIOUDialDtlResult>(pRt.pDtlData).InnerXml;
                    XMLDtl = XElement.Parse(_pStrXMLDtl);



                    _rtnLst = _dc.SetIOUDial(XML, XMLDtl, pRt.pFlowGuid, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                    return _rtnLst;
                }
            } catch (Exception _ex) {
                pMsg = (_ex.Message ?? "") + (pMsg ?? "");
                AcsUtils.WriteEvtLog("SetIOUDial", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_Manage_DinnerResult> GetMD_AgentDataAnalysis_V2_Manage_Dinner(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_Manage_DinnerResult> _rtnLst = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_Manage_Dinner(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatio", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_Manage_MeetingResult> GetMD_AgentDataAnalysis_V2_Manage_Meeting(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_Manage_MeetingResult> _rtnLst = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_Manage_Meeting(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatio", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentPointExp_V2Result> GetAgentPointExp_V2(GetAgentPointExp_V2Rt rt, ref int? pErrCode, ref string pMsg) {
            List<GetAgentPointExp_V2Result> _rtnLst = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetAgentPointExp_V2(rt.pYearMth, rt.pAgentCodeIn, rt.pLineGrp, ref pErrCode, ref pMsg).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentPointExp_V2", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRollComboResult> GetRollCombo(GetRollComboRt pRt, ref string pMsg) {
            List<GetRollComboResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _rtnList = _dc.GetRollCombo(pRt.pCompNo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetUsrSMSTel_ByAgentCodeInResult> GetUsrSMSTel_ByAgentCodeIn(GetUsrSMSRt pRt, ref string pMsg) {
            List<GetUsrSMSTel_ByAgentCodeInResult> _rtnList = new List<GetUsrSMSTel_ByAgentCodeInResult>();

            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _rtnList = _dc.GetUsrSMSTel_ByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUsrSMSTel_ByAgentCodeInResult", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public void SetTelebetTranDtl_Base(long pTelebetTranDtlRowID, string pGUID, ref long pTelebetTranRowID, ref int? pErrCode, ref string pMsg) {
            List<GetTelebetTranDtlResult> _telebetDtlLst = new List<GetTelebetTranDtlResult>();
            GetTelebetTranDtlResult _telebetDtl = new GetTelebetTranDtlResult();

            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    //Get original data for update 
                    _telebetDtlLst = _dc.GetTelebetTranDtl(pTelebetTranDtlRowID, 0).ToList();
                    if (_telebetDtlLst.Any()) {
                        _telebetDtl = _telebetDtlLst.FirstOrDefault();
                        _telebetDtl.wGuid = pGUID;

                        // StSetTelebetTranDtl - update GUID
                        List<GetTelebetTranDtlResult> _lst = new List<GetTelebetTranDtlResult>();
                        _lst.Add(_telebetDtl);

                        XElement pXML = null;
                        string _pXMLStr = Transform.ToXML<GetTelebetTranDtlResult>(_lst).InnerXml;
                        pXML = XElement.Parse(_pXMLStr);

                        long? _rtnRowId = 0;
                        _dc.SetTelebetTranDtl(pXML, 'U', _telebetDtl.wCompNo, "", ref pErrCode, ref pMsg, ref _rtnRowId);

                        pTelebetTranRowID = _telebetDtl.wTelebetTranRid;
                        if (pErrCode != 0 || pMsg != "") {
                            //Take error log
                            _dc.WriteApiLog(10, "SetTelebetTranDtl_Base", "", pTelebetTranDtlRowID.ToString() + "|" + pGUID, "", "", pMsg, 0,
                                pTelebetTranDtlRowID, "C", DateTime.UtcNow.AddHours(8), "", ref pErrCode, ref pMsg);
                        }
                    }
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SetTelebetTranDtl_Base", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTelebetTranLstResult> GetTelebetTranLst_Base(long pTelebetTranRowID, ref string pMsg) {

            List<GetTelebetTranLstResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _rtnList = _dc.GetTelebetTranLst(pTelebetTranRowID, 0, 0, "").ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetTranLst", _ex);
                throw new Exception(_ex.Message);
            }
        }



        public SCMv2APIRespModel CallPreFundInComplete_EasyBet(long pTelebetTranDtlRowID, GetTelebetTranLstResult pTelebetTran) {
            SCMv2APIRespModel _rtn = new SCMv2APIRespModel();
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            GetTelebetTranDtl_ByRowIDResult _telebetTranDtl = new GetTelebetTranDtl_ByRowIDResult();
            List<GetTelebetCompSet_TelebetResult> _telebetCompSetList = new List<GetTelebetCompSet_TelebetResult>();
            GetTelebetTranInfo_BaseResult _telebetTranInfo = new GetTelebetTranInfo_BaseResult();

            string _res = string.Empty;
            string _syncURL = string.Empty;
            string _zoneCd = string.Empty;

            using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                _syncURL = _dc.GetSysTable_ByItemCode_Base("Telebet_API_URL").Select(s => s.wValue).FirstOrDefault();
                _telebetTranDtl = _dc.GetTelebetTranDtl_ByRowID(pTelebetTranDtlRowID).FirstOrDefault();
                _telebetTranInfo = _dc.GetTelebetTranInfo_Base(pTelebetTran.wCustomerRid, pTelebetTran.wCompNo, pTelebetTran.wCageCodeIn, pTelebetTranDtlRowID).FirstOrDefault();

                _telebetCompSetList = _dc.GetTelebetCompSet_Telebet(_telebetTranDtl.wCompNo, _telebetTranDtl.wCageCodeIn, "").ToList();
                if (_telebetCompSetList.Any()) {
                    _zoneCd = _telebetCompSetList.Select(s => s.wZoneCD).FirstOrDefault() ?? "";
                }

                if (_telebetTranDtl != null) {
                    _syncURL += "/api/V2/Rollex/PreFundInComplete";

                    try {
                        _dict.Add("memberUserId", _telebetTranInfo.wCustomerID);
                        _dict.Add("memberUserDesc", _telebetTranInfo.wCustCName);
                        _dict.Add("zoneCd", _zoneCd);
                        _dict.Add("rollexFundIOLongRowId", pTelebetTranDtlRowID.ToString());
                        _dict.Add("memberSessionId", _telebetTranInfo.wSessionID.ToString());
                        _dict.Add("rollingCreditAmt", _telebetTranDtl.wAmount.ToString());
                        _dict.Add("currCode", _telebetTranInfo.wCurrCode);
                        _dict.Add("chipCd", _telebetTranInfo.wChipCode);
                        _dict.Add("openBal_S", _telebetTranDtl.wAmount_S.ToString());
                        _dict.Add("openBal_MI", _telebetTranDtl.wAmount_MI.ToString());
                        _dict.Add("openBal_C", _telebetTranDtl.wAmount_C.ToString());
                        _dict.Add("openBal_I", _telebetTranDtl.wAmount_I.ToString());
                        _dict.Add("openBal_CI", _telebetTranDtl.wAmount_CI.ToString());
                        _dict.Add("telbBPlayRatio", _telebetTranDtl.wTelbBPlayRatio.ToString());
                        _dict.Add("bPlayRatio", _telebetTranDtl.wBPlayRatio.ToString());
                        _dict.Add("bPlayRatioHold", _telebetTranDtl.wBPlayRatioHold.ToString());
                        _dict.Add("customerRid", _telebetTranInfo.wCustomerRid.ToString());
                        _dict.Add("agentLoginId", _telebetTranInfo.wAgentCode_Old);
                        _dict.Add("agentCodeIn", _telebetTranInfo.wAgentCodeIn);

                        _res = Utils.PostDataToREST_SCMV2(_syncURL, Utils.CreateFormattedPostRequest(_dict));
                    } catch (Exception ex) {
                        AcsUtils.WriteEvtLog("PreFundInComplete_Base", ex);
                    }
                }
                if (!_res.StartsWith("{\"errCd\"")) {
                    SCMv2APIRespModel _resObj = JsonConvert.DeserializeObject<SCMv2APIRespModel>(_res);
                    if (_resObj != null) {
                        _rtn = _resObj;
                        _rtn.errCd = _resObj.errCd;
                    }
                } else {
                    if (!_res.Contains("Bad Request.")) {
                        //AddRetrySCMRequestToApiLog("FUNDIN_V2", _syncURL, Utils.CreateFormattedPostRequest(_dict), pTelebetTranDtlRid);
                    }
                    _rtn.errCd = 999;
                }

                int? __errorCode = 0;
                string __errMsg = "";
                _dc.WriteApiLog(99, "PreFundInComplete_Base", _syncURL, Utils.CreateFormattedPostRequest(_dict), "O", "RollsMary", _res, 0, pTelebetTranDtlRowID, "C", DateTime.UtcNow.AddHours(8), "", ref __errorCode, ref __errMsg);
                return _rtn;
            }
        }






        public void SetTelebetTranAndDtl(long pTelebetTranDtlRowID, long pTelebetTranRowID, SCMv2APIRespModel pV2RespModel, GetTelebetTranLstResult pTelebetTranLst, ref int? pErrCode, ref string pMsg) {
            List<GetTelebetTranDtlResult> _telebetDtlLst = new List<GetTelebetTranDtlResult>();
            GetTelebetTranDtlResult _telebetDtl = new GetTelebetTranDtlResult();

            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    //Get original data for update 
                    _telebetDtlLst = _dc.GetTelebetTranDtl(pTelebetTranDtlRowID, 0).ToList();
                    if (_telebetDtlLst.Any()) {
                        _telebetDtl = _telebetDtlLst.FirstOrDefault();
                        _telebetDtl.wAgentTotCustCurTableBal_HKD = pV2RespModel.agentTotCustCurTableBal_HKD ?? 0;
                        _telebetDtl.wAgentTotCustCurTableBal_CNY = pV2RespModel.agentTotCustCurTableBal_CNY ?? 0;
                        _telebetDtl.wAgentTotCustCurTableBal_PHP = pV2RespModel.agentTotCustCurTableBal_PHP ?? 0;
                        _telebetDtl.wCustCurTableBal = pV2RespModel.custCurTableBal ?? 0;

                        // StSetTelebetTranDtl - update tableBal
                        List<GetTelebetTranDtlResult> _lst = new List<GetTelebetTranDtlResult>();
                        _lst.Add(_telebetDtl);

                        XElement pXML = null;
                        string _pXMLStr = Transform.ToXML<GetTelebetTranDtlResult>(_lst).InnerXml;
                        pXML = XElement.Parse(_pXMLStr);

                        long? _rtnRowId = 0;
                        _dc.SetTelebetTranDtl(pXML, 'U', _telebetDtl.wCompNo, "", ref pErrCode, ref pMsg, ref _rtnRowId);

                        pTelebetTranRowID = _telebetDtl.wTelebetTranRid;
                        if (pErrCode != 0 || pMsg != "") {
                            //Take error log
                            _dc.WriteApiLog(10, "SetTelebetTranDtl", "", "", "", "", pMsg, 0,
                                pTelebetTranDtlRowID, "C", DateTime.UtcNow.AddHours(8), "", ref pErrCode, ref pMsg);
                        }

                        List<GetTelebetTranLstResult> _lstHdr = new List<GetTelebetTranLstResult>();
                        _lstHdr.Add(pTelebetTranLst);

                        XElement pXMLHdr = null;
                        string _pXMLHdrStr = Transform.ToXML<GetTelebetTranLstResult>(_lstHdr).InnerXml;
                        pXMLHdr = XElement.Parse(_pXMLHdrStr);

                        //if (pRt.bActionType.ToString() == ConstantString.ACTIONTYPE_INSERT)
                        _dc.SetTelebetTran(pXMLHdr, 'U', pTelebetTranLst.wCompNo, "", ref pErrCode, ref pMsg, ref _rtnRowId);

                        if (pErrCode != 0 || pMsg != "") {
                            //Take error log
                            _dc.WriteApiLog(10, "SetTelebetTran", "", "", "", "", pMsg, 0,
                                pTelebetTranLst.RowID, "C", DateTime.UtcNow.AddHours(8), "", ref pErrCode, ref pMsg);
                        }
                    }
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SetTelebetTranAndDtl_Base", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetTelebetTran(GetTelebetTranLstResult pTelebetTranLst, ref int? pErrCode, ref string pMsg) {
            List<GetTelebetTranDtlResult> _telebetDtlLst = new List<GetTelebetTranDtlResult>();
            GetTelebetTranDtlResult _telebetDtl = new GetTelebetTranDtlResult();

            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    long? _rtnRowId = 0;
                    List<GetTelebetTranLstResult> _lstHdr = new List<GetTelebetTranLstResult>();
                    _lstHdr.Add(pTelebetTranLst);

                    XElement pXMLHdr = null;
                    string _pXMLHdrStr = Transform.ToXML<GetTelebetTranLstResult>(_lstHdr).InnerXml;
                    pXMLHdr = XElement.Parse(_pXMLHdrStr);

                    //if (pRt.bActionType.ToString() == ConstantString.ACTIONTYPE_INSERT)
                    _dc.SetTelebetTran(pXMLHdr, 'U', pTelebetTranLst.wCompNo, "", ref pErrCode, ref pMsg, ref _rtnRowId);

                    if (pErrCode != 0 || pMsg != "") {
                        //Take error log
                        _dc.WriteApiLog(10, "SetTelebetTran", "", "", "", "", pMsg, 0,
                            pTelebetTranLst.RowID, "C", DateTime.UtcNow.AddHours(8), "", ref pErrCode, ref pMsg);
                    }
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SetTelebetTran_Base", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSMSTemplateByTemplatePrefixResult> GetSMSTemplateByTemplatePrefix(GetSMSTemplateByTemplatePrefixRt pRt, ref string pMsg) {
            List<GetSMSTemplateByTemplatePrefixResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSMSTemplateByTemplatePrefix(pRt.pTemplateTypePrefix).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSMSTemplateByTemplatePrefix", _ex);
                throw new Exception(_ex.Message);
            }
        }





        public List<GetAgentCardResult> GetAgentCard(GetAgentCardRt pRt, ref string pMsg) {
            List<GetAgentCardResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentCard(pRt.pAgentCodeIn, pRt.pHolderName, pRt.pStatus, pRt.pCardGroup, pRt.bUserLineGrp, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }






        public List<GetAgentAuthTelByAgentCodeInResult> GetAgentAuthTelByAgentCodeIn(GetAgentAuthTelByAgentCodeInRt pRt, ref string pMsg) {
            List<GetAgentAuthTelByAgentCodeInResult> list = null;

            try {
                using (var dc = new BaseDataContext(connectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    list = dc.GetAgentAuthTelByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetAgentAuthTelByAgentCodeIn", e);
            }

            return list;
        }

        public List<GetSMSLang_ByAgentCodeInResult> GetSMSLang_ByAgentCodeIn(GetSMSLang_ByAgentCodeInRt pRt, ref string pMsg) {
            List<GetSMSLang_ByAgentCodeInResult> list = null;

            try {
                using (var dc = new BaseDataContext(connectionString)) {
                    dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    list = dc.GetSMSLang_ByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
            } catch (Exception e) {
                pMsg = e.Message;
                AcsUtils.WriteEvtLog("GetSMSLang_ByAgentCodeIn", e);
            }

            return list;
        }


        public List<GetSMSHistoryBySMSTypeResult> GetSMSHistoryBySMSType(GetSMSHistoryBySMSTypeRt pRt, ref string pMsg) {

            List<GetSMSHistoryBySMSTypeResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSMSHistoryBySMSType(pRt.pReferRowID, pRt.pSMSType).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSMSHistoryBySMSType", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SetApiGoogleTranslate(SetApiGoogleTranslateRt pRt, ref string pErrMsg) {
            string pTargetStr = string.Empty;
            try {
                string _url = "";
                string _apiKey = "";
                List<string> _sourceStrList = new List<string>();

                GetSysTable_ByItemCode_BaseResult _sysResult = new GetSysTable_ByItemCode_BaseResult();
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    GetSysTable_ByItemCode_BaseResult _urlResult = _dc.GetSysTable_ByItemCode_Base("GOOGLE_TRANSLATE_API_URL").FirstOrDefault();
                    if (_sysResult != null) {
                        _url = _urlResult.wValue ?? "";//https://translation.googleapis.com/language/translate/v2
                    }

                    GetSysTable_ByItemCode_BaseResult _keyResult = _dc.GetSysTable_ByItemCode_Base("GOOGLE_TRANSLATE_API_KEY").FirstOrDefault();
                    if (_sysResult != null) {
                        _apiKey = _keyResult.wValue ?? "";//AIzaSyCN4zJ7S49pvFc_eJuoXcGgDj9E9jIKm40
                    }
                }

                if (_url == "") {
                    pErrMsg = "Can Not Find The SetApiGoogleTranslate Url";
                    return pTargetStr;
                }

                if (_apiKey == "") {
                    pErrMsg = "Can Not Find The SetApiGoogleTranslate Key";
                    return pTargetStr;
                }

                _sourceStrList.Add(pRt.pSourceStr);

                GoogleTranslateMsg _response = GoogleTranslate.Translate(_url, _apiKey, _sourceStrList, pRt.pTargeLang);
                if (_response != null) {
                    if (_response.error == null) {
                        if (_response.data != null && _response.data.translations != null && _response.data.translations.Count > 0) {
                            pTargetStr = _response.data.translations.Select(s => s.translatedText).FirstOrDefault();
                        } else {
                            pErrMsg = "SetApiGoogleTranslate Error";
                        }
                    } else {
                        pErrMsg = _response.error.message;
                    }
                } else {
                    pErrMsg = "SetApiGoogleTranslate Error";
                }
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("SetApiGoogleTranslate", _ex);
                throw new Exception(_ex.Message);
            }
            return pTargetStr;
        }

        public List<GetPreviewPrintOutInfoResult> GetPreviewPrintOutInfo(GetPreviewPrintOutInfoRt pRt, ref string pMsg) {
            List<GetPreviewPrintOutInfoResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _rtnList = _dc.GetPreviewPrintOutInfo(pRt.pAgentCodeIn, pRt.bMainCompNo, pRt.bMainCageCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.BaseContext.GetDocumentByCategoryDocTypeResult> GetDocumentByCategoryDocType(GetDocumentByCategoryDocTypeRt pRt, ref string pMsg) {
            List<DataContext.SUNERP.BaseContext.GetDocumentByCategoryDocTypeResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.BaseContext.BaseDataContext _dc = new DataContext.SUNERP.BaseContext.BaseDataContext(connectionString_sunerp)) {
                    _rtnList = _dc.GetDocumentByCategoryDocType(pRt.pRefRID, pRt.pCategory, pRt.pDocType, pRt.pSizeType, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetProcessTelebetTranDtlFundInRef(SetProcessTelebetTranDtlFundInRefRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (DataContext.SUNERP.BaseContext.BaseDataContext _dc = new DataContext.SUNERP.BaseContext.BaseDataContext(connectionString_sunerp)) {
                    XElement pXMLHdr = null;
                    string _pXMLHdrStr = Transform.ToXML<TelebetTranDtlFundInRef>(pRt.pLst).InnerXml;
                    pXMLHdr = XElement.Parse(_pXMLHdrStr);


                    _dc.SetProcessTelebetTranDtlFundInRef(pXMLHdr, pRt.bMainCompNo, 0, "", 'N', ref pErrCode, ref pMsg).ToList();

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessTelebetTranDtlFundInRef", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.BaseContext.GetTelebetTranDtlByRowIDResult> GetTelebetTranDtlByRowID(long pTelebetTranRowID, ref string pMsg) {

            List<DataContext.SUNERP.BaseContext.GetTelebetTranDtlByRowIDResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.BaseContext.BaseDataContext _dc = new DataContext.SUNERP.BaseContext.BaseDataContext(connectionString_sunerp)) {
                    _rtnList = _dc.GetTelebetTranDtlByRowID(pTelebetTranRowID).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTelebetTranDtlByRowID", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetChipTranMappingResult> SetChipTranMapping(SetChipTranMappingRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetChipTranMappingResult> _rtn = new List<SetChipTranMappingResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<ChipTranMappingDtl>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    //throw new NotImplementedException();

                    _rtn = _dc.SetChipTranMapping(pXML, pRt.bMainCompNo, pRt.bToken, 'Y', ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }

                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetProcessTelebetWalletTranComplete(SetProcessTelebetWalletTranCompleteRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (DataContext.SUNERP.BaseContext.BaseDataContext _dc = new DataContext.SUNERP.BaseContext.BaseDataContext(connectionString_sunerp)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dc.SetProcessTelebetWalletTranComplete(pRt.pTelebetWalletTranRID, pRt.pUUIDChipB, pRt.pUUIDMarker, pRt.pUpdBy, pRt.bMainCompNo, 0, "", ref pErrCode, ref pMsg);
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessTelebetWalletTranComplete", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SCMv3TeleBetApprovalFundInComplete(SCMv3TeleBetApprovalFundInCompleteRt pRt, ref int? pErrCode, ref string pMsg) {
            bool _apiSuccess = false;
            string _SCMEndPoint = string.Empty;
            DataContext.SUNERP.BaseContext.GetTelebetApprovalFundInCompleteByRowIDResult _teleBetApprovalFundInCompleteResult;
            try {
                using (DataContext.SUNERP.BaseContext.BaseDataContext _dcSUNERP = new DataContext.SUNERP.BaseContext.BaseDataContext(connectionString_sunerp)) {
                    _dcSUNERP.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    XElement pXMLTelebetTranDtlFundInRef = null;
                    string _pXMLTelebetTranDtlFundInRefStr = Transform.ToXML<TelebetTranDtlFundInRefModel>(pRt.pTelebetTranDtlFundInRefLst).InnerXml;
                    pXMLTelebetTranDtlFundInRef = XElement.Parse(_pXMLTelebetTranDtlFundInRefStr);

                    XElement pXMLChipTranMapping = null;
                    string _pXMLChipTranMappingStr = Transform.ToXML<ChipTranMappingModel>(pRt.pChipTranMapping).InnerXml;
                    pXMLChipTranMapping = XElement.Parse(_pXMLChipTranMappingStr);

                    _dcSUNERP.SetProcessTeleBetApprovalFundInComplete_Begin(pRt.pTelebetTranDtlRID, pXMLTelebetTranDtlFundInRef, pXMLChipTranMapping, pRt.pIsFundInComplete, pRt.pUpdBy, pRt.bMainCompNo, 0, "", ref pErrCode, ref pMsg);
                    if (pRt.pIsFundInComplete == "Y" && AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        _teleBetApprovalFundInCompleteResult = _dcSUNERP.GetTelebetApprovalFundInCompleteByRowID(pRt.pTelebetTranDtlRID).FirstOrDefault();

                        if (_teleBetApprovalFundInCompleteResult != null) {
                            using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                                _SCMEndPoint = _dc.GetSysTable_ByItemCode_Base("SCMv3_API_URL").Select(s => s.wValue).FirstOrDefault();
                            }

                            try {
                                FundInCompleteRt _rt = new FundInCompleteRt();
                                _rt.admissionId = _teleBetApprovalFundInCompleteResult.AdmissionID;
                                _rt.memberLogin = _teleBetApprovalFundInCompleteResult.TelbCustomerID;
                                _rt.fundInOutId = _teleBetApprovalFundInCompleteResult.RefRID;
                                _rt.externalFundInOutId = _teleBetApprovalFundInCompleteResult.RowID;
                                _rt.isApproved = true;
                                _rt.availableFundInLimit = 0; //(_teleBetApprovalFundInCompleteResult.AvailCredit ?? 0);//這個時候SysStatus 已經為C了

                                CallApiRpMsg _apiRtn = Utils.CallApi<CallApiRpMsg>(_SCMEndPoint, "/api/v3/common/fundInComplete", _rt);
                                if (_apiRtn != null && !AcsUtils.IsOutputMessageOK(_apiRtn.message, _apiRtn.code) && _apiRtn.code != 7013) {//這個api比較特別,7013：This transaction has been done already;我們就當成功了
                                    _apiSuccess = false;
                                } else {
                                    _apiSuccess = true;
                                }
                            } catch (Exception _apiEx) {
                                //call api error暫時不提醒，並且不要影響現有操作
                            }

                            _dcSUNERP.SetProcessTeleBetApprovalFundInComplete_End(pRt.pTelebetTranDtlRID, _apiSuccess ? 'S' : 'F', pRt.pUpdBy, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg);

                        }
                    }
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SCMv3TeleBetApprovalFundInComplete", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SCMv3EasyBetApprovalFundInComplete(SCMv3EasyBetApprovalFundInCompleteRt pRt, ref int? pErrCode, ref string pMsg) {
            bool _apiSuccess = false;
            string _SCMEndPoint = string.Empty;
            DataContext.SUNERP.BaseContext.GetTelebetApprovalFundInCompleteByRowIDResult _easyBetApprovalFundInCompleteResult;
            try {
                using (DataContext.SUNERP.BaseContext.BaseDataContext _dcSUNERP = new DataContext.SUNERP.BaseContext.BaseDataContext(connectionString_sunerp)) {
                    _dcSUNERP.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dcSUNERP.SetProcessEasyBetApprovalFundInComplete_Begin(pRt.pTelebetTranDtlRID, pRt.pUUIDChipB, pRt.pUUIDMarker, pRt.pTelebetWalletTranRID, pRt.pIsFundInComplete, pRt.pUpdBy, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg);
                    if (pRt.pIsFundInComplete == "Y" && AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        _easyBetApprovalFundInCompleteResult = _dcSUNERP.GetTelebetApprovalFundInCompleteByRowID(pRt.pTelebetTranDtlRID).FirstOrDefault();

                        if (_easyBetApprovalFundInCompleteResult != null) {
                            using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                                _SCMEndPoint = _dc.GetSysTable_ByItemCode_Base("SCMv3_API_URL").Select(s => s.wValue).FirstOrDefault();
                            }

                            try {
                                FundInCompleteRt _rt = new FundInCompleteRt();
                                _rt.admissionId = _easyBetApprovalFundInCompleteResult.AdmissionID;
                                _rt.memberLogin = _easyBetApprovalFundInCompleteResult.TelbCustomerID;
                                _rt.fundInOutId = _easyBetApprovalFundInCompleteResult.RefRID;
                                _rt.externalFundInOutId = _easyBetApprovalFundInCompleteResult.RowID;
                                _rt.isApproved = true;
                                _rt.availableFundInLimit = 0; //(_easyBetApprovalFundInCompleteResult.AvailCredit ?? 0);//這個時候SysStatus 已經為C了

                                CallApiRpMsg _apiRtn = Utils.CallApi<CallApiRpMsg>(_SCMEndPoint, "/api/v3/common/fundInComplete", _rt);
                                if (_apiRtn != null && !AcsUtils.IsOutputMessageOK(_apiRtn.message, _apiRtn.code) && _apiRtn.code != 7013) {//這個api比較特別,7013：This transaction has been done already;我們就當成功了
                                    _apiSuccess = false;
                                } else {
                                    _apiSuccess = true;
                                }
                            } catch (Exception _apiEx) {
                                //call api error暫時不提醒，並且不要影響現有操作
                            }

                            _dcSUNERP.SetProcessEasyBetApprovalFundInComplete_End(pRt.pTelebetTranDtlRID, _apiSuccess ? 'S' : 'F', pRt.pUpdBy, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg);
                        }

                    }
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SCMv3EasyBetApprovalFundInComplete", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void MTBEasyBetApprovalFundInComplete(MTBEasyBetApprovalFundInCompleteRt pRt, ref int? pErrCode, ref string pMsg) {
            bool _apiSuccess = false;
            string _SCMEndPoint = string.Empty;
            DataContext.SUNERP.BaseContext.GetTelebetApprovalFundInCompleteByRowIDResult _easyBetApprovalFundInCompleteResult;
            try {
                using (DataContext.SUNERP.BaseContext.BaseDataContext _dcSUNERP = new DataContext.SUNERP.BaseContext.BaseDataContext(connectionString_sunerp)) {
                    _dcSUNERP.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _dcSUNERP.SetMTBProcessEasyBetApprovalFundInComplete_Begin(pRt.pTelebetTranDtlRID, pRt.pUUID, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg);
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        _easyBetApprovalFundInCompleteResult = _dcSUNERP.GetTelebetApprovalFundInCompleteByRowID(pRt.pTelebetTranDtlRID).FirstOrDefault();

                        if (_easyBetApprovalFundInCompleteResult != null) {
                            using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                                _SCMEndPoint = _dc.GetSysTable_ByItemCode_Base("SCMv3_API_URL").Select(s => s.wValue).FirstOrDefault();
                            }

                            try {
                                FundInCompleteRt _rt = new FundInCompleteRt();
                                _rt.admissionId = _easyBetApprovalFundInCompleteResult.AdmissionID;
                                _rt.memberLogin = _easyBetApprovalFundInCompleteResult.TelbCustomerID;
                                _rt.fundInOutId = _easyBetApprovalFundInCompleteResult.RefRID;
                                _rt.externalFundInOutId = _easyBetApprovalFundInCompleteResult.RowID;
                                _rt.isApproved = true;
                                _rt.availableFundInLimit = 0; //(_easyBetApprovalFundInCompleteResult.AvailCredit ?? 0);//這個時候SysStatus 已經為C了

                                CallApiRpMsg _apiRtn = Utils.CallApi<CallApiRpMsg>(_SCMEndPoint, "/api/v3/common/fundInComplete", _rt);
                                if (_apiRtn != null && !AcsUtils.IsOutputMessageOK(_apiRtn.message, _apiRtn.code) && _apiRtn.code != 7013) {//這個api比較特別,7013：This transaction has been done already;我們就當成功了
                                    _apiSuccess = false;
                                } else {
                                    _apiSuccess = true;
                                }
                            } catch (Exception _apiEx) {
                                //call api error暫時不提醒，並且不要影響現有操作
                            }

                            _dcSUNERP.SetProcessEasyBetApprovalFundInComplete_End(pRt.pTelebetTranDtlRID, _apiSuccess ? 'S' : 'F', pRt.pUpdBy, pRt.bMainCompNo, 0, pRt.bNonceToken, ref pErrCode, ref pMsg);
                        }

                    }
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SCMv3EasyBetApprovalFundInComplete", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetPokerTranCentreResponse(SetPokerTranCentreResponseRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (DataContext.SUNERP.BaseContext.BaseDataContext _dc = new DataContext.SUNERP.BaseContext.BaseDataContext(connectionString_sunerp)) {
                    _dc.SetPokerTranCentreResponse(pRt.pRowID, pRt.pAgentCodeIn, pRt.pCardCode, pRt.pUUID, pRt.pRecType, pRt.pUpdBy, pRt.bMainCompNo, 0, "", ref pErrCode, ref pMsg);

                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetPokerTranCentreResponse", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetDocumentByCategoryTypeResult> GetDocumentByCategoryTypeSUNERP(GetDocumentByCategoryTypeRt pRt, ref string pMsg) {
            List<GetDocumentByCategoryTypeResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_sunerp)) {
                    _rtnList = _dc.GetDocumentByCategoryType(pRt.pRefRID, pRt.pCategory, pRt.pType, pRt.pSizeType, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                throw new Exception(_ex.Message);
            }
        }

        public List<SetDocumentResult> SetDocumentSUNERP(SetDocumentRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetDocumentResult> _rtnLst = null;
            List<SetDocumentWithThumbnailResult> _rtnLst2 = null;
            var _guid = string.IsNullOrEmpty(pRt.pDocumentModel.Select(s => s.wGuid).FirstOrDefault()) ?
                Share.Global.Func.GenGuid("DOC") :
                pRt.pDocumentModel.Select(s => s.wGuid).FirstOrDefault();
            pRt.pDocumentModel.ForEach(m => m.wGuid = _guid);
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_sunerp)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetDocumentResult>(pRt.pDocumentModel).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    string[] _fileExt = { "JPG", "JPEG", "PNG" };
                    if (_fileExt.Contains(pRt.pDocumentModel.FirstOrDefault().wDocExt.ToUpper()) && pRt.bActionType == 'I' && pRt.pDocumentModel.All(m => m.wSizeType == 'O' || m.wSizeType == null)) {
                        _rtnLst2 = _dc.SetDocumentWithThumbnail(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.pByteFile, Utils.ResampleJPG(pRt.pByteFile, 750), Utils.ResampleJPG(pRt.pByteFile, 75), 'N', pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();

                        if (_rtnLst2 != null && _rtnLst2.Count > 0)
                            _rtnLst = _rtnLst2.Select(s => s.CastWithPropertyNames<SetDocumentResult>()).ToList();
                    } else {
                        _pXMLStr = Transform.ToXML<SetDocumentSUNERPModel>(pRt.pDocumentModel.Select(s => new SetDocumentSUNERPModel() {
                            RowID = s.RowID,
                            CompNo = s.wCompNo,
                            CageCodeIn = s.wCageCodeIn,
                            RefTable = s.wRefTable,
                            RefRID = s.wRefRID,
                            DocName = s.wDocName,
                            DocExt = s.wDocExt,
                            DocType = s.wType,
                            Category = s.wCategory,
                            DocDesc = s.wDesc,
                            UpdBy = s.wUpdBy,
                            UpdDt = s.wUpdDt,
                            RecStatus = s.wStatus,
                            SysRemark = s.wSysRemark,
                            UUID = s.wGuid,
                            SizeType = s.wSizeType
                        }).ToList()).InnerXml;
                        pXML = XElement.Parse(_pXMLStr);
                        _rtnLst = _dc.SetDocument(pXML, pRt.bActionType, pRt.bMainCompNo, new System.Data.Linq.Binary(pRt.pByteFile), 'N', pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                    }

                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }

                }

                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetDocument", _ex);
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public void SetProcessAgentProfileHoldChipTranStatus(SetProcessAgentProfileHoldChipTranStatusRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (DataContext.SUNERP.BaseContext.BaseDataContext _dc = new DataContext.SUNERP.BaseContext.BaseDataContext(connectionString_sunerp)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    string _pBaseJson = JsonConvert.SerializeObject(new BaseJsonModel { TestMode = "0", NonceToken = "", LastUpdDT = null });
                    string _pJson = JsonConvert.SerializeObject(pRt);

                    _dc.SetProcessAgentProfileHoldChipTranStatus(_pBaseJson, _pJson, pRt.bMainCompNo, 'N', ref pErrCode, ref pMsg);

                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetPokerTranCentreResponse", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public Dictionary<string, List<GetLookUpItemListByTypesResult>> GetLookUpItemListByTypes(GetLookUpItemListByTypesRt pRt, ref string pMsg) {
            Dictionary<string, List<GetLookUpItemListByTypesResult>> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_sunerp)) {
                    _rtnList = _dc.GetLookUpItemListByTypes(pRt.pRecTypes).GroupBy(r => r.RecType).ToDictionary(r => r.Key, r => r.ToList());
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentCalendarResult> SUNCRM_GetAgentCalendar(SUNCRM_GetAgentCalendarRt pRt, ref string pMsg) {
            List<SUNCRM_GetAgentCalendarResult> _rtnList = null;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_sunerp_warehouseRpt)) {
                    _rtnList = _dc.SUNCRM_GetAgentCalendar(pRt.pAgentCodeIn, pRt.pDateFrom, pRt.pDateTo).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                throw new Exception(_ex.Message);
            }
        }

        public Dictionary<string, SUNCRM_GetAgentActivityCountResult> SUNCRM_GetAgentActivityCount(SUNCRM_GetAgentActivityCountRt pRt, ref string pMsg) {
            List<SUNCRM_GetAgentActivityListResult> rtnList;
            Dictionary<string, SUNCRM_GetAgentActivityCountResult> _rtnCount = new Dictionary<string, SUNCRM_GetAgentActivityCountResult>();
            Dictionary<string, List<SUNCRM_GetAgentActivityListResult>> resultListInMap = new Dictionary<string, List<SUNCRM_GetAgentActivityListResult>>();
            SUNCRM_GetAgentActivityCountResult countResult;
            List<SUNCRM_GetAgentActivityListResult> resultList;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_sunerp_warehouseRpt)) {
                    rtnList = _dc.SUNCRM_GetAgentActivityList(pRt.pAgentCodeIn, pRt.pEndDate, pRt.pActivityType, pRt.pInterval, pRt.pUserID).ToList();
                }

                foreach (var type in CRM_Schedule_Type.TYPE_LIST) {
                    _rtnCount.Add(type, new SUNCRM_GetAgentActivityCountResult());
                    resultListInMap.Add(type, new List<SUNCRM_GetAgentActivityListResult>());
                }
                bool bGaming;
                foreach (var r in rtnList) {
                    countResult = _rtnCount[r.ActivityType];
                    resultList = resultListInMap[r.ActivityType];
                    if (countResult != null) {
                        countResult.Total++;
                        bGaming = r.ActivityType.Equals(CRM_Schedule_Type.GAMING);
                        if ((bGaming && !CRM_Schedule_RecStatus.AGENT_ACTIVITY_REC_STATUS_GAMING_CLOSED_STATUS.Equals(r.ShowStatus)) ||
                               (!bGaming && !CRM_Schedule_RecStatus.AGENT_ACTIVITY_REC_STATUS_CLOSED_STATUS.Equals(r.ShowStatus))) {
                            countResult.InProgressTotal++;
                        }
                        resultList.Add(r);
                    }
                }

            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                throw new Exception(_ex.Message);
            }

            if (!string.IsNullOrEmpty(RedisConnectionString)) {
                try {
                    using (ConnectionMultiplexer _redis = ConnectionMultiplexer.Connect(RedisConnectionString)) {
                        IDatabase _redisDB = _redis.GetDatabase(1);

                        TimeSpan _redisExpiryTime = new TimeSpan(0, 0, 5, 0);
                        foreach (var key in _rtnCount.Keys) {
                            countResult = _rtnCount[key];
                            resultList = resultListInMap[key];
                            countResult.SearchKey = string.Format("GETAGENTACTIVITY_{0}", Guid.NewGuid());
                            _redisDB.StringSet(countResult.SearchKey, JsonConvert.SerializeObject(resultList), _redisExpiryTime);
                        }
                        _redis.Dispose();
                    }
                } catch (Exception _ex) {
                    pMsg = _ex.Message;
                    AcsUtils.WriteEvtLog("REDIS", _ex);
                    throw new Exception(_ex.Message);
                }
            }
            pMsg = "OK";
            return _rtnCount;
        }

        public List<SUNCRM_GetAgentActivityListResult> SUNCRM_GetAgentActivityList(SUNCRM_GetAgentActivityListRt pRt, ref string pMsg, out bool pKeyExist) {
            pKeyExist = false;
            List<SUNCRM_GetAgentActivityListResult> _rtnList = null;
            if (!string.IsNullOrEmpty(RedisConnectionString)) {
                //Redis - check cache
                try {
                    using (ConnectionMultiplexer _redis = ConnectionMultiplexer.Connect(RedisConnectionString)) {
                        IDatabase _redisDB = _redis.GetDatabase(1);
                        if (_redisDB.KeyExists(pRt.pSearchKey)) {
                            _rtnList = JsonConvert.DeserializeObject<List<SUNCRM_GetAgentActivityListResult>>(_redisDB.StringGet(pRt.pSearchKey)).Skip(pRt.pPageNum * pRt.pPageSize).Take(pRt.pPageSize).ToList();
                            pKeyExist = true;
                        }
                        _redis.Dispose();
                    }
                    pMsg = "OK";
                } catch (Exception _ex) {
                    pMsg = _ex.Message;
                    AcsUtils.WriteEvtLog("REDIS", _ex);
                }
            }
            return _rtnList;
        }

        public void CallModifyBenefits(CallModifyBenefitsRt pRt, ref int? pErrCode, ref string pMsg) {
            string _apiMsg = string.Empty;
            bool _apiSuccess = false;
            string _endPoint = string.Empty;
            string _email = string.Empty;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    List<GetUsrInfo_ByRowIDResult> _lst = new List<GetUsrInfo_ByRowIDResult>();
                    _lst = _dc.GetUsrInfo_ByRowID(pRt.pUsrRID).ToList();
                    if (_lst != null && _lst.Any()) {
                        _email = _lst.Select(s => s.wEmail).FirstOrDefault() ?? string.Empty;
                    }

                    _endPoint = _dc.GetSysTable_ByItemCode_Base("BENEFITTOLIST_URL").Select(s => s.wValue).FirstOrDefault();

                    ModifyBenefitsRt _rt = new ModifyBenefitsRt();
                    _rt.agent_code_in = pRt.pAgentCodeIn;
                    _rt.id = pRt.pId;
                    _rt.status = pRt.pStatus;
                    _rt.email = _email;
                    _rt.remark = pRt.pRemark;

                    try {
                        ModifyBenefitsRp _apiRtn = Utils.CallApi<ModifyBenefitsRp>(_endPoint, "/benefits/changeBenefitStatus", _rt);
                        if (_apiRtn != null && (_apiRtn.code != 0 || _apiRtn.status_code != 200)) {
                            if (_apiRtn.code != 0) {
                                _apiMsg = "Call Api changeBenefitStatus Failed:" + "code:" + _apiRtn.code.ToString() + ((_apiRtn != null && !string.IsNullOrEmpty(_apiRtn.message)) ? (",message:" + _apiRtn.message) : string.Empty);
                            } else if (_apiRtn.status_code != 200) {
                                _apiMsg = "Call Api changeBenefitStatus Failed:" + "status_code:" + _apiRtn.status_code.ToString() + ((_apiRtn != null && !string.IsNullOrEmpty(_apiRtn.message)) ? (",message:" + _apiRtn.message) : string.Empty);
                            }

                        } else {
                            _apiSuccess = true;
                        }
                    } catch (Exception _apiEx) {
                        _apiMsg = "Call Api modifyBenefits Failed:" + ((_apiEx != null && !string.IsNullOrEmpty(_apiEx.Message)) ? _apiEx.Message : string.Empty);
                    }
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    if (_apiSuccess) {
                        pMsg = "OK";
                    } else {
                        pMsg = _apiMsg;
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CallModifyBenefits", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetCapitalTran_FreezeSourceResult> GetCapitalTran_FreezeSource(GetCapitalTran_FreezeSourceRt pRt, ref string pMsg) {
            List<GetCapitalTran_FreezeSourceResult> _rtn = null;

            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string strOut = string.Empty;
                    _rtn = _dc.GetCapitalTran_FreezeSource(pRt.pRowID, pRt.pRefNo).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCapitalTran_FreezeSource", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.BaseContext.GetAgentBenefitsLstResult> GetAgentBenefitsLst(GetAgentBenefitsLstRt pRt, ref string pMsg) {

            List<DataContext.SUNERP.BaseContext.GetAgentBenefitsLstResult> _rtnList = null;
            try {
                using (DataContext.SUNERP.BaseContext.BaseDataContext _dc = new DataContext.SUNERP.BaseContext.BaseDataContext(connectionString_sunerp)) {
                    _rtnList = _dc.GetAgentBenefitsLst(pRt.pAgentCodeIn).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentBenefitsLst", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<DataContext.SUNERP.BaseContext.GetRecentAgentBenefitsListV2Result> GetRecentAgentBenefitsListV2(GetRecentAgentBenefitsListV2Rt pRt, ref string pMsg) {

            List<DataContext.SUNERP.BaseContext.GetRecentAgentBenefitsListV2Result> _rtnList = null;
            try {
                using (DataContext.SUNERP.BaseContext.BaseDataContext _dc = new DataContext.SUNERP.BaseContext.BaseDataContext(connectionString_sunerp)) {
                    _rtnList = _dc.GetRecentAgentBenefitsListV2(pRt.pAgentCodeIn).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRecentAgentBenefitsListV2", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetBPlayTranDtl_BaseResult> GetBPlayTranDtl_Base(GetBPlayTranDtl_BaseRt pRt, ref string pMsg) {
            List<GetBPlayTranDtl_BaseResult> _rtn = null;

            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string strOut = string.Empty;
                    _rtn = _dc.GetBPlayTranDtl_Base(pRt.pBPlayTranRefNo).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBPlayTranDtl_Base", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.BaseContext.GetBlackListInfoByMatchKeyV2Result> GetBlackListInfoByMatchKeyV2(GetBlackListInfoByMatchKeyV2Rt pRt, ref string pMsg) {
            List<DataContext.SUNERP.BaseContext.GetBlackListInfoByMatchKeyV2Result> _rtn = null;

            try {
                using (DataContext.SUNERP.BaseContext.BaseDataContext _dc = new DataContext.SUNERP.BaseContext.BaseDataContext(connectionString_sunerp)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string strOut = string.Empty;
                    _rtn = _dc.GetBlackListInfoByMatchKeyV2(JsonConvert.SerializeObject(pRt.pCheckLst), pRt.pCompNo, 'Y', ref strOut).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetBlackListInfoByMatchKeyV2", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.BaseContext.GetAgentRelatedOutstandingResult> GetAgentRelatedOutstanding(GetAgentRelatedOutstandingRt pRt, ref int? pErrCode, ref string pMsg) {
            List<DataContext.SUNERP.BaseContext.GetAgentRelatedOutstandingResult> _rtn = null;

            try {
                using (DataContext.SUNERP.BaseContext.BaseDataContext _dc = new DataContext.SUNERP.BaseContext.BaseDataContext(connectionString_sunerp)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string strOut = string.Empty;
                    _rtn = _dc.GetAgentRelatedOutstanding(pRt.pRefNo, pRt.pAgentCodeIn, pRt.pCustomerRid, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentRelatedOutstanding", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.BaseContext.GetSMSAgentOutstandingResult> GetSMSAgentOutstanding(GetSMSAgentOutstandingRt pRt) {
            List<DataContext.SUNERP.BaseContext.GetSMSAgentOutstandingResult> _rtn = null;

            try {
                using (DataContext.SUNERP.BaseContext.BaseDataContext _dc = new DataContext.SUNERP.BaseContext.BaseDataContext(connectionString_sunerp)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string strOut = string.Empty;
                    _rtn = _dc.GetSMSAgentOutstanding(pRt.pAgentCodeIn).ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetSMSAgentOutstanding", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.BaseContext.GetRecentPitTranDataResult> GetRecentPitTranData(GetRecentPitTranDataRt pRt) {
            List<DataContext.SUNERP.BaseContext.GetRecentPitTranDataResult> _rtn = null;

            try {
                using (DataContext.SUNERP.BaseContext.BaseDataContext _dc = new DataContext.SUNERP.BaseContext.BaseDataContext(connectionString_sunerp)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string strOut = string.Empty;
                    _rtn = _dc.GetRecentPitTranData(JsonConvert.SerializeObject(pRt.pCustomerRidList)).ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRecentPitTranData", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSMSAgentCreditLabelResult> GetSMSAgentCreditLabel(GetByAgentCodeIn_Base pRt, ref string pMsg) {
            List<GetSMSAgentCreditLabelResult> _rtnList = new List<GetSMSAgentCreditLabelResult>();
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetSMSAgentCreditLabel(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSMSAgentCreditLabel", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string GetIsSkipAgentRelatedOutstandingAuthRight(long pUserRid, string pViewModelCode) {
            string _result = string.Empty;
            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString_rpt)) {
                    _result = _dc.GetIsSkipAgentRelatedOutstandingAuthRight(pUserRid, pViewModelCode).Select(s => s.wIsSkip).FirstOrDefault();
                }
            } catch (Exception ex) {
                _result = ex.Message;
            }
            return _result;
        }

        public List<GetUsrSMSTel_CountTelResult> GetUsrSMSTel_CountTel(GetUsrSMSTel_CountTelRt pRt, ref string pMsg) {
            List<GetUsrSMSTel_CountTelResult> _rtn = null;

            try {
                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    string strOut = string.Empty;

                    XElement _pAgentListXML = null;
                    if (pRt.pTranAgentList != null) {
                        string _pXMLStr = Transform.ToXML<AgentListRt>(pRt.pTranAgentList).InnerXml;
                        _pAgentListXML = XElement.Parse(_pXMLStr);
                    }

                    _rtn = _dc.GetUsrSMSTel_CountTel(_pAgentListXML, pRt.pUserLineGrp).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentDailyCashOut", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetIVRSuccessResult> GetIVRSuccess(GetIVRSuccessRt pRt, ref string pMsg) {
            try {
                List<GetIVRSuccessResult> _rtnList = null;

                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetIVRSuccess(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetIVRSuccess", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetIVRSuccessResult> SetIVRSuccess(SetIVRSuccessRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                List<SetIVRSuccessResult> _rtnList = null;

                using (BaseDataContext _dc = new BaseDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetIVRSuccessResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _rtnList = _dc.SetIVRSuccess(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetIVRSuccess", _ex);
                throw new Exception(_ex.Message);
            }
        }
    }

}

internal class CentroidPersonCheckHTMLRt {
    public string junket_code { get; set; }
    public string person_code { get; set; }
    public string person_name { get; set; }
    public string person_id_type { get; set; }
    public string person_id_no { get; set; }
    public DateTime person_birthdate { get; set; }
    public string search_mode { get; set; }
    public string[] company_name_json { get; set; }
}
