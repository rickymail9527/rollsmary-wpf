using AcsFabric.Data.Helper;
using Microsoft.International.Converters.TraditionalChineseToSimplifiedConverter;
using Newtonsoft.Json;
using RollsMary.Data.DataContext;
using RollsMary.Data.DataContext.CRMDataContext;
using RollsMary.Data.DataContext.SMSContext;
using RollsMary.Data.Extend.SMS;
using RollsMary.Data.RequestModels.SMS;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Models.SMS;
using RollsMary.Share.Resources;
using SMSEngine;
using SMSEngine.Models;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.Data.Infos.SMS {
    public class SMSInfo {
        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string opDbConnectionString = RollsMary.Data.Properties.Settings.Default.RollsMary_OperateConnectionString;
        private string crmDbConnectionString = RollsMary.Data.Properties.Settings.Default.CRMConnectionString;
        private string SUNERPConnectionString = RollsMary.Data.Properties.Settings.Default.SUNERPConnectionString;
        private int? __roomId;
        private struct __SMSUserType {
            public const string Agent = "AGENT";
            public const string Customer = "CUST";
            public const string Management = "MANAGE";
        }
        private struct __Lang {
            public const string HKG = "HKG";
        }

        public List<GetSMSLvl1TemplateResult> GetSMSLvl1Template(GetSMSTemplateRt pRt, ref string pMsg) {
            List<GetSMSLvl1TemplateResult> _rtnList = null;

            try {
                using (SMSDataContext _dc = new SMSDataContext(connectionString)) {
                    _rtnList = _dc.GetSMSLvl1Template(pRt.pTemplateType, pRt.pRecipientType, pRt.pLangType, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSMSLvl2TemplateResult> GetSMSLvl2Template(GetSMSTemplateRt pRt, ref string pMsg) {
            List<GetSMSLvl2TemplateResult> _rtnList = null;

            try {
                using (SMSDataContext _dc = new SMSDataContext(connectionString)) {
                    _rtnList = _dc.GetSMSLvl2Template(pRt.pTemplateType, pRt.pRecipientType, pRt.pLangType, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSMSLvl3TemplateResult> GetSMSLvl3Template(GetSMSTemplateRt pRt, ref string pMsg) {
            List<GetSMSLvl3TemplateResult> _rtnList = null;

            try {
                using (SMSDataContext _dc = new SMSDataContext(connectionString)) {
                    _rtnList = _dc.GetSMSLvl3Template(pRt.pTemplateType, pRt.pRecipientType, pRt.pLangType, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //        public object GetLastRowDataWithName(GetLastRowDataWithNameRt pRt, ref string pMsg) {
        //            object _rtn = new object();

        //            try {
        //                string _cmdStr = @"SELECT TOP 1
        //                                       *
        //                                FROM " + pRt.pName
        //                                + @" ORDER BY RowID DESC";

        //                using (SMSDataContext _gcDb = new SMSDataContext(connectionString)) {
        //                    _rtn = _gcDb.ExecuteQuery(typeof(object), _cmdStr).Cast<object>().FirstOrDefault();
        //                }
        //            }
        //            catch (Exception ex) {
        //                Console.WriteLine(ex.ToString());
        //                throw ex;
        //            }

        //            return _rtn;
        //        }

        public DataTable GetLastRowDataWithName(GetLastRowDataWithNameRt pRt, ref string pMsg) {
            DataTable _rtnTbl = new DataTable(pRt.pName ?? "");

            try {
                string _cmdStr = @"SELECT TOP 1 * FROM " + pRt.pName + @" ORDER BY RowID DESC";

                using (SqlConnection _conn = new SqlConnection(Properties.Settings.Default.RollsMaryConnectionString)) {
                    _conn.Open();

                    using (SqlCommand _cmd = new SqlCommand(_cmdStr, _conn)) {
                        using (SqlDataAdapter sqlAdpt = new SqlDataAdapter(_cmd)) {
                            sqlAdpt.Fill(_rtnTbl);
                        }
                    }
                    _conn.Close();
                }
                pMsg = "OK";
            } catch (Exception ex) {
                throw ex;
            }
            return _rtnTbl;
        }

        public DataTable GetDataWithStoredProcedure(GetDataWithStoredProcedureRt pRt, ref string pMsg) {
            DataTable _rtnTbl = new DataTable(pRt.pName ?? "");

            try {
                if (pRt.pName.Contains(";") || pRt.pName.Contains("EXEC") || pRt.pRowID < 1)
                    throw new Exception("Invalid SQL Command!");

                string _cmdStr = @"EXEC [spq].[" + pRt.pName + "] @pRowID = " + pRt.pRowID.ToString();

                using (SqlConnection _conn = new SqlConnection(Properties.Settings.Default.RollsMaryConnectionString)) {
                    _conn.Open();

                    using (SqlCommand _cmd = new SqlCommand(_cmdStr, _conn)) {
                        using (SqlDataAdapter sqlAdpt = new SqlDataAdapter(_cmd)) {
                            sqlAdpt.Fill(_rtnTbl);
                        }
                    }
                    _conn.Close();
                }
                pMsg = "OK";
            } catch (Exception ex) {
                throw ex;
            }
            return _rtnTbl;
        }

        //public void SetPlaceQuitRollTran(SetPlaceQuitRollTranRt pRt, ref int? pErrCode, ref string pMsg) {
        //    try {
        //        using (PlaceDataContext _dc = new PlaceDataContext()) {
        //            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

        //            _dc.SetPlaceQuitRollTran(pRt.bMainCompNo, pRt.pCompNo, pRt.pRollTranTranNo, pRt.pCustWinLoss, pRt.pUpdBy, ref pErrCode, ref pMsg);
        //        }
        //        pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
        //    }
        //    catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}
        public CheckGetTelFromCRMResult CheckGetTelFromCRM(CheckGetTelFromCRMRt pRt) {
            CheckGetTelFromCRMResult _result = null;
            try {
                using (SMSDataContext _dc = new SMSDataContext(connectionString)) {
                    _result = _dc.CheckGetTelFromCRM(pRt.pStatus, pRt.pType, pRt.pReferRid).FirstOrDefault();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("CheckGetTelFromCRM", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        private GetSMSAgentAssistanceResult GetSMSAgentAssistance(GetSMSAgentAssistanceRt pRt) {
            GetSMSAgentAssistanceResult _result = null;
            try {
                using (SMSDataContext _dc = new SMSDataContext(connectionString)) {
                    _result = _dc.GetSMSAgentAssistance(pRt.pSmsType, pRt.pReferRid).FirstOrDefault();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("CheckGetTelFromCRM", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        public string SetProcessSMS(Share.Models.SMS.SetProcessSMSModel pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (SMSDataContext _dc = new SMSDataContext(connectionString)) {
                    XElement _XMLSMS = null;
                    XElement _XMLSMSMSg = null;
                    XElement _XMLSMSExtandDtl = null;
                    GetSMSAgentAssistanceRt _bdRt = new GetSMSAgentAssistanceRt();
                    string[] _smsTypeToBD = { SMSTemplateType.SMS_CUSTWINLOSS_EXIT.ToString(), SMSTemplateType.SMS_CUSTWINLOSS_OPEN.ToString() };

                    // Send BD Copy
                    //try {
                    //    foreach (var _item in pRt.pDataSMS) {
                    //        if (_smsTypeToBD.Contains(_item.wType)) {
                    //            _bdRt.pSmsType = _item.wType;
                    //            _bdRt.pReferRid = _item.wReferRid ?? 0;
                    //            string _bdTel = string.Empty;
                    //            GetSMSAgentAssistanceResult _bdResult = GetSMSAgentAssistance(_bdRt);

                    //            if (_bdResult != null) {
                    //                _bdTel = _bdResult.wPriResponseTel ?? "";
                    //                if (!string.IsNullOrEmpty(_bdResult.wPriResponseTel) && !string.IsNullOrEmpty(_bdResult.wSecResponseTel)) {
                    //                    _bdTel += ",";
                    //                }
                    //                _bdTel += _bdResult.wSecResponseTel ?? "";
                    //            }

                    //            _item.wCRMTel = _bdTel;
                    //        }
                    //    }
                    //} catch (Exception _ex) {
                    //    AcsUtils.WriteEvtLog("CRM", _ex);
                    //}

                    string _pXMLSMS = Transform.ToXML<Share.Models.SMS.eSMSExten>(pRt.pDataSMS).InnerXml;
                    string _pXMLSMSMsg = Transform.ToXML<Share.Models.SMS.eSMSMessage>(pRt.pDataSMSMsg).InnerXml;
                    string _pXMLSMSExtandDtl = Transform.ToXML<Share.Models.SMS.eSMSTelDtl>(pRt.pDataSMSTelDtl ?? new List<eSMSTelDtl>()).InnerXml;
                    _XMLSMS = XElement.Parse(_pXMLSMS);
                    _XMLSMSMSg = XElement.Parse(_pXMLSMSMsg);
                    _XMLSMSExtandDtl = XElement.Parse(_pXMLSMSExtandDtl);
                    _dc.SetProcessSMS(_XMLSMS, _XMLSMSMSg, _XMLSMSExtandDtl, pRt.pActionType, pRt.pMainCompNo, pRt.pNonceToken, ref pErrCode, ref pMsg);
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessSMS", _ex);
                throw new Exception(_ex.Message);
            }
            return pMsg;
        }

        public GetSMSCompanyLineGrpResult GetSMSCompanyLineGrp(int pCompNo, string pCageCodeIn, string pLineGrp) {
            GetSMSCompanyLineGrpResult compLineGrp = new GetSMSCompanyLineGrpResult();
            using (SMSDataContext _dc = new SMSDataContext(connectionString)) {
                List<GetSMSCompanyLineGrpResult> compLineGrpLst = _dc.GetSMSCompanyLineGrp(pCompNo, pCageCodeIn, pLineGrp).ToList();
                if (compLineGrpLst != null) {
                    compLineGrp = compLineGrpLst.FirstOrDefault();
                }
                return compLineGrp;
            }
        }

        public void GetSMSLvlTemplate(string SMSTemplateType, int RecipientType, string lang, ref List<SMSStage1Model> lv1List, ref List<SMSStage2Model> lv2List, ref List<SMSStage3Model> lv3List) {
            using (SMSDataContext _dc = new SMSDataContext(connectionString)) {
                lv1List = _dc.GetSMSLvl1Template(SMSTemplateType, RecipientType, lang, 99999, 1).Select(s => s.CastWithPropertyNames<SMSStage1Model>()).ToList();
                lv2List = _dc.GetSMSLvl2Template(SMSTemplateType, RecipientType, lang, 99999, 1).Select(s => s.CastWithPropertyNames<SMSStage2Model>()).ToList();
                lv3List = _dc.GetSMSLvl3Template(SMSTemplateType, RecipientType, lang, 99999, 1).Select(s => s.CastWithPropertyNames<SMSStage3Model>()).ToList();
            }
        }

        public void GetSMSLvlTemplate_Manage(string SMSTemplateType, int RecipientType, string lang, ref List<SMSStage1Model> lv1List, ref List<SMSStage2Model> lv2List, ref List<SMSStage3Model> lv3List) {
            using (SMSDataContext _dc = new SMSDataContext(connectionString)) {
                lv1List = _dc.GetSMSLvl1Template(SMSTemplateType, RecipientType, lang, 99999, 1).Select(s => s.CastWithPropertyNames<SMSStage1Model>()).ToList();
                lv2List = _dc.GetSMSLvl2Template(SMSTemplateType, RecipientType, "zh-TW", 99999, 1).Select(s => s.CastWithPropertyNames<SMSStage2Model>()).ToList();
                lv3List = _dc.GetSMSLvl3Template(SMSTemplateType, RecipientType, "zh-TW", 99999, 1).Select(s => s.CastWithPropertyNames<SMSStage3Model>()).ToList();
            }
        }

        public string SetOneTimePassword(string pDialCode, string pTel, string pAgentCodeIn, string pOneTimePassword, long pRequestID, int pCompNo = 95) {
            string pMsg = "";
            try {
                string pPostData = "";
                GetAgent_ByKeyResult _agent = new GetAgent_ByKeyResult();
                using (SMSDataContext _dc = new SMSDataContext(connectionString)) {
                    _agent = _dc.GetAgent_ByKey(pAgentCodeIn).FirstOrDefault();
                }

                if (_agent == null) {
                    _agent = new GetAgent_ByKeyResult();
                    _agent.wWrittenLang = "HKG";
                }
                APISMSModel _APISMS = new APISMSModel();
                if (_agent.wWrittenLang == "CHN" || _agent.wWrittenLang == "HKG") {
                    _APISMS.wDialCode = pDialCode;
                    _APISMS.wTel = pTel;
                    _APISMS.wRequestID = Int64.Parse(DateTime.UtcNow.AddHours(8).ToString("yyyyMMddHHmmssfff"));
                    _APISMS.wSystem = "rollsmary";
                    _APISMS.wGroup = "";
                    _APISMS.wService = "sunfinance";


                    APISMSContentModel _APISMSContent = new APISMSContentModel();
                    _APISMSContent.wOneTimePassword = pOneTimePassword;
                    _APISMSContent.wRequestID2 = pRequestID.ToString();
                    _APISMSContent.wSendDT = Func.ConvertDateFormat(DateTime.UtcNow.AddHours(8), ConstantString.STR_DATEMINUTE, "Y");
                    _APISMSContent.wSMSType = "OTP";
                    if (_agent.wWrittenLang == "CHN")
                        _APISMSContent.wLang = "SC";
                    else
                        _APISMSContent.wLang = "TC";
                    _APISMS.wContent = new APISMSContentModel();
                    _APISMS.wContent = _APISMSContent;

                    pPostData = Newtonsoft.Json.JsonConvert.SerializeObject(_APISMS);

                    WriteApiLog(pCompNo, "SMS_SC", "", pPostData, "O", "SC", "", pRequestID, "O", null, "SYNC");
                    pMsg = "OK";
                } else {
                    Data.RequestModels.SMS.SetTransferSMSRt _smsRt = new Data.RequestModels.SMS.SetTransferSMSRt() {
                        pTelNo = "+" + pDialCode + "-" + pTel,
                        pAgentCodeIn = pAgentCodeIn,
                        pResult = pOneTimePassword,
                        pSMSType = SMSTemplateType.SMS_ONETIME_PW,
                        pRowID = pRequestID,
                        pCompNo = 95
                    };
                    string _smsResultMsg = "";
                    SetTransferSMS(_smsRt, ref _smsResultMsg);
                    pMsg = _smsResultMsg;
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SMS_SetOneTimePassword", _ex);
                throw new Exception(_ex.Message);
            }
            return pMsg;
        }

        private void WriteApiLog(int pCompNo, string pApiName, string pQueryStr, string pPostData, string pTranType, string pSrc, string pResponse, Int64? pReferRID, string pStatus = "O", DateTime? pActionDt = null, string pType = "") {
            int? _errCode = 0;
            string _errMessage = "";
            using (SMSDataContext _dc = new SMSDataContext(connectionString)) {
                _dc.WriteApiLog(pCompNo, pApiName, pQueryStr, pPostData, pTranType, pSrc, pResponse, 0, pReferRID, pStatus, pActionDt, pType, ref _errCode, ref _errMessage);
            }
        }

        public List<RollsMary.Share.Models.SMS.SMSResultModel> SetTransferSMS(SetTransferSMSRt pRt, ref string pMsg) {
            List<string> _rtnStrList = new List<string>();
            List<RollsMary.Share.Models.SMS.SMSResultModel> _rtnSMSList = new List<RollsMary.Share.Models.SMS.SMSResultModel>();
            RollsMary.Share.Models.SMS.SMSResultModel _SMSResultModel = new Share.Models.SMS.SMSResultModel();
            SMSRecoveryBaseModel _RecModel = null;
            SetTransferSMSRt orgRt = pRt;
            try {
                using (SMSEngineCore _se = new SMSEngineCore()) {
                    using (SMSDataContext _dc = new SMSDataContext(connectionString)) {
                        string _lang = "zh-TW";
                        string _custlang = "zh-TW";
                        SMSEbola _SMSEbola;
                        SMSEbola _ReturnSMSEbola;
                        string _upLevelKey = "upiou";
                        List<SMSStage1Model> _l1List = new List<SMSStage1Model>();
                        List<SMSStage2Model> _l2List = new List<SMSStage2Model>();
                        List<SMSStage3Model> _l3List = new List<SMSStage3Model>();
                        TemplateType _smsEbolaTemplateType = new TemplateType();
                        string _smsTemplateType = "";
                        RecipientType _smsRecipientType = new RecipientType();
                        string _smsEbolaKey = "";
                        GetAgent_ByKeyResult _agent = new GetAgent_ByKeyResult();
                        GetAgentCreateAndFollowUserResult _agentCreateInfo = new GetAgentCreateAndFollowUserResult();
                        bool _noUplevelFlow = true;
                        object _smsDataObj = new object();
                        string _smsType = pRt.pSMSType.ToString();
                        Share.Models.SMS.SMSSettleTranModel _SettleTran = new Share.Models.SMS.SMSSettleTranModel();
                        Share.Models.SMS.SMSSettleTranComplexModel _SettleTranComplex = new Share.Models.SMS.SMSSettleTranComplexModel();
                        Share.Models.SMS.ChipTranStoreModel _ChipTranStore = new Share.Models.SMS.ChipTranStoreModel();
                        List<Share.Models.SMS.ChipTranStoreModel> _ChipTranStoreLst = new List<Share.Models.SMS.ChipTranStoreModel>();
                        Share.Models.SMS.SMSCapitalTranModel _SMSCapitalTran = new Share.Models.SMS.SMSCapitalTranModel();
                        Share.Models.SMS.SMSTelebetFundInModel _SMSTelebetFundIn = new Share.Models.SMS.SMSTelebetFundInModel();
                        Share.Models.SMS.SMSTelebetAgentWalletModel _SMSTelebetAgentWallet = new Share.Models.SMS.SMSTelebetAgentWalletModel();
                        Share.Models.SMS.SMSRollingCashModel _SMSRollingCash = new Share.Models.SMS.SMSRollingCashModel();
                        Share.Models.SMS.SMSIOUModel _SMSIOUResult = new Share.Models.SMS.SMSIOUModel();
                        Share.Models.SMS.SMSSettleTranInstantModel _SMSSettleTranInstant = new SMSSettleTranInstantModel();
                        Share.Models.SMS.SMSRollingModel _SMSTableRoll = new Share.Models.SMS.SMSRollingModel();
                        Share.Models.SMS.SMSTelBetStartModel _SMSTelBStart = new Share.Models.SMS.SMSTelBetStartModel();
                        List<Share.Models.SMS.SMSIOUModel> _SMSIOUList = new List<Share.Models.SMS.SMSIOUModel>();
                        List<SMSEbola> _SMSList = new List<SMSEbola>();
                        List<GetSMSLineIOUOutstandingResult> _SMSLineIOUOutstanding = new List<GetSMSLineIOUOutstandingResult>();
                        List<GetAgentLevelLst_ByAgentCodeInResult> _AgentLevelLstList = new List<GetAgentLevelLst_ByAgentCodeInResult>();
                        List<GetSMSLineBPlayResult> _SMSLineBPlayList = new List<GetSMSLineBPlayResult>();
                        List<GetSMSIOURefNoResult> _SMSIOURefNo = new List<GetSMSIOURefNoResult>();
                        List<GetSettleTranDtlSumResult> _SettleTranDtlSum = new List<GetSettleTranDtlSumResult>();
                        List<GetComplexCommSummaryByGuidResult> _ComplexCommSummaryByGuid = new List<GetComplexCommSummaryByGuidResult>();
                        SMSCreditModel _SMSCredit = new SMSCreditModel();
                        SMSCreditPresetModel _SMSCreditPreset = new SMSCreditPresetModel();
                        List<eSMSTelDtl> _SMSTelDtl = new List<eSMSTelDtl>();
                        List<GetUsrSMSTelResult> _UsrSMSTelList = new List<GetUsrSMSTelResult>();
                        List<GetUsrSMSTel_ForManageResult> _ManageSMSTelList = new List<GetUsrSMSTel_ForManageResult>();
                        //GetTelbCustomer_ByRowIDResult _telbCust = new GetTelbCustomer_ByRowIDResult();
                        GetTelbCustomer_ByRowIDResult _telbCust = new GetTelbCustomer_ByRowIDResult();
                        GetTelbCustCreditResult _telbCustCredit = new GetTelbCustCreditResult();
                        GetRollTranDtlResult _rollTran = new GetRollTranDtlResult();
                        Share.Models.SMS.SMSForeignCustStatusModel _ForeignCustStatus = new Share.Models.SMS.SMSForeignCustStatusModel();
                        List<Share.Models.SMS.SMSForeignShareTelModel> _ForeignShareTelLst = new List<Share.Models.SMS.SMSForeignShareTelModel>();
                        SymCryptography _symCrpt = new SymCryptography();
                        List<GetSMSCustWinLossResult> _CustWinLossLst = new List<GetSMSCustWinLossResult>();
                        List<GetSMSCustWinLossTripResult> _CustWinLossTripLst = new List<GetSMSCustWinLossTripResult>();
                        List<SMSAgentAuthModel> _agentAuthLst = new List<SMSAgentAuthModel>();
                        var IsMDDeptOnly = false;
                        SMSWinLossModel _dataHeader = new SMSWinLossModel();
                        SMSWinLossModel _dataLatest = new SMSWinLossModel();
                        SMSCustWinLossGamblersTripModel _tripHeader = new SMSCustWinLossGamblersTripModel();
                        SMSIOUModel _dataTableRollIOU = new SMSIOUModel();
                        SMSOutStoreLimitModel _outStoreLimitModel = new SMSOutStoreLimitModel();
                        SMSOneTimePWModel _oneTimePWModel = new SMSOneTimePWModel();
                        SMSFirstRollFollowModel _firstrollModel = new SMSFirstRollFollowModel();
                        SMSAgentFollowUpdModel _agentfollowupd = new SMSAgentFollowUpdModel();
                        SMSSpecialAgentCategoryModel _specialAgentCategoryModel = new SMSSpecialAgentCategoryModel();
                        SMSIntroduceFollowStaffModel _introduceFollowStaffModel = new SMSIntroduceFollowStaffModel();
                        List<GetSMSCustWinLossResult> _TmpCustWinLossLst = new List<GetSMSCustWinLossResult>();
                        List<GetSMSCustWinLossRemarkResult> _CustWinLossRemarkLst = new List<GetSMSCustWinLossRemarkResult>();
                        GetSMSBPlaySettleResult _BPlaySettle = new GetSMSBPlaySettleResult();
                        GetAgentupdateRowIDResult _agentupdate = new GetAgentupdateRowIDResult();
                        string newCapitalStr = "";
                        string newLeaveStr = "";
                        GetAgentIOUOutstandingHKDResult _AgentIOUOutStanding = new GetAgentIOUOutstandingHKDResult();
                        List<string> ManageSMSTypeList = new List<string>();
                        List<GetSMSAgentFollowResult> _SMSAgentFollow = new List<GetSMSAgentFollowResult>();
                        List<GetSMSAgentFollowTelResult> _SMSAgentFollowTel = new List<GetSMSAgentFollowTelResult>();
                        List<GetSMSAgentAuth_BOSSResult> _SMSAgentAuthBoss = new List<GetSMSAgentAuth_BOSSResult>();
                        List<GetAgentIdentityLstResult> _AgentIdentityLst = new List<GetAgentIdentityLstResult>();
                        List<GetSMSAgentIdentityLstResult> _SMSAgentIdentityLst = new List<GetSMSAgentIdentityLstResult>();
                        List<GetSMSAgentRelation_DisplayResult> _agentRelationLst = new List<GetSMSAgentRelation_DisplayResult>();
                        List<GetSMSAgentCreditLabelResult> _agentCreditLabelLst = new List<GetSMSAgentCreditLabelResult>();
                        GetSMSCustChipResult _CustChipTranStore = new GetSMSCustChipResult();
                        string _custWrittenLang = "zh-TW";
                        string _telStr = "";
                        string _commStr = "";
                        decimal _ttlAmt = decimal.Zero;
                        string _telb_LuckyStar_AgentCode = "";
                        string _telb_Elite_AgentCode = "";
                        string _telb_JD_AgentCode = "";
                        string _magWebSite = "";
                        string _JDWebSite = "";
                        string _ELTWebSite = "";
                        string _SCMWebSite = "www.ue88.com";
                        string _SCDNWebSite = "";
                        string _SCPPWebSite = "";

                        string _isEnable_SMS_Welcome_V2 = "N";
                        string _isEnable_SMS_BecomeShareHolder_V2 = "N";
                        string _IS_SMS_IOU_V2 = _dc.GetSysTable_ByItemCode_SMS("IS_SMS_IOU_V2").Select(s => s.wValue).FirstOrDefault() ?? "N";
                        string _upLvCustWrittenLang = "";
                        bool _isUpLvCust = false;
                        bool _displayUserIdOnly = _dc.GetSysTable_ByItemCode_SMS("SMS_DISPLAYUSERIDONLY").Select(s => s.wValue).FirstOrDefault() == "Y";
                        int _easyBetComp = 0;
                        long? _TripRid = 0;
                        SMSGlobalModel _globalModel = new SMSGlobalModel();
                        List<SMSAgentFollowModel> _agentFollowLst = new List<SMSAgentFollowModel>();

                        SMSWinLossTripModel _WLTripHeader = new SMSWinLossTripModel();
                        SMSWinLossTripModel _WLTripLatest = new SMSWinLossTripModel();

                        List<GetSMSExpCategoryTripResult> _ExpCategoryTripLst = new List<GetSMSExpCategoryTripResult>();
                        List<GetSMSMDContactNotesTripResult> _MDContactNotesTripLst = new List<GetSMSMDContactNotesTripResult>();
                        SMSIOURejectModel __IOURejectModel = new SMSIOURejectModel();
                        SMSChangePwdModel __changePwdModel = new SMSChangePwdModel();

                        GetAgentProfileCheckInSMSSetResult _CheckInSMSSet = new GetAgentProfileCheckInSMSSetResult();

                        bool _IsSendToRelatedAgentFollower = false;
                        string _agentCodeDisplay = string.Empty;
                        string _tmpLabelStr = string.Empty;

                        bool isSendBD = true;
                        List<GetSMSAgentFollowTelResult> AgentFollowLst = new List<GetSMSAgentFollowTelResult>();
                        List<GetSMSAgentFollowTelResult> TeamFollowLst = new List<GetSMSAgentFollowTelResult>();
                        string[] _smsTypeToFollowStaff = { SMSTemplateType.SMS_CUSTWINLOSS_EXIT.ToString(), SMSTemplateType.SMS_CUSTWINLOSS_OPEN.ToString(), SMSTemplateType.SMS_SCMV3_CUSTWINLOSS_OPEN.ToString(),
                                                SMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP.ToString(),
                                                SMSTemplateType.SMS_IOU.ToString(), SMSTemplateType.SMS_IOURTN.ToString(),
                                                SMSTemplateType.SMS_IOURTN_FOREIGN.ToString(), SMSTemplateType.SMS_IOURTN_OPERATE.ToString(),
                                                SMSTemplateType.SMS_IOU_FOREIGN.ToString(),SMSTemplateType.SMS_IOU_OPERATE.ToString(),
                                                SMSTemplateType.SMS_CREDIT.ToString(), SMSTemplateType.SMS_FIRST_ROLL_FOLLOW.ToString(),
                                                SMSTemplateType.SMS_MONTH_END_SETTLE_COMPLEX.ToString(),SMSTemplateType.SMS_MONTH_END_SETTLE_CANCEL_COMPLEX.ToString(),
                                                SMSTemplateType.SMS_BECOMESHAREHOLDER.ToString(),
                                                SMSTemplateType.SMS_ROLLING_CASH.ToString(),
                                                SMSTemplateType.SMS_MD_TRIP.ToString()
                                                };
                        string[] _smsTypeToFollowTeam = { SMSTemplateType.SMS_CUSTWINLOSS_EXIT.ToString(), SMSTemplateType.SMS_CUSTWINLOSS_OPEN.ToString(), SMSTemplateType.SMS_SCMV3_CUSTWINLOSS_OPEN.ToString(),
                                                SMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP.ToString(),
                                                SMSTemplateType.SMS_IOU.ToString(), SMSTemplateType.SMS_IOURTN.ToString(),
                                                SMSTemplateType.SMS_IOURTN_FOREIGN.ToString(), SMSTemplateType.SMS_IOURTN_OPERATE.ToString(),
                                                SMSTemplateType.SMS_IOU_FOREIGN.ToString(),SMSTemplateType.SMS_IOU_OPERATE.ToString(),
                                                SMSTemplateType.SMS_MONTH_END_SETTLE_COMPLEX.ToString(),SMSTemplateType.SMS_MONTH_END_SETTLE_CANCEL_COMPLEX.ToString(),
                                                SMSTemplateType.SMS_ROLLING_CASH.ToString(),
                                                SMSTemplateType.SMS_MD_TRIP.ToString()
                                                };
                        string[] _MDStaffFollowSMSLst = {
                                                SMSTemplateType.SMS_CREDIT.ToString(),
                                                SMSTemplateType.SMS_ROLLING_CASH.ToString(),
                                                SMSTemplateType.SMS_IOU.ToString(), SMSTemplateType.SMS_IOURTN.ToString(),
                                                SMSTemplateType.SMS_IOURTN_FOREIGN.ToString(), SMSTemplateType.SMS_IOURTN_OPERATE.ToString(),
                                                SMSTemplateType.SMS_IOU_FOREIGN.ToString(),SMSTemplateType.SMS_IOU_OPERATE.ToString(),
                                                SMSTemplateType.SMS_MD_TRIP.ToString()
                                                };

                        string[] _FollowLevel3Lst = { SMSTemplateType.SMS_IOU.ToString(), SMSTemplateType.SMS_IOURTN.ToString(),
                                                SMSTemplateType.SMS_IOURTN_FOREIGN.ToString(), SMSTemplateType.SMS_IOURTN_OPERATE.ToString(),
                                                SMSTemplateType.SMS_IOU_FOREIGN.ToString(),SMSTemplateType.SMS_IOU_OPERATE.ToString()};

                        string[] _FollowNoUpLevelLst = { SMSTemplateType.SMS_ROLLING_CASH.ToString() };

                        //string[] _smsTypeToIOURelatedAgentLst = { SMSTemplateType.SMS_IOU.ToString(), SMSTemplateType.SMS_IOURTN.ToString(),
                        //                        SMSTemplateType.SMS_IOURTN_FOREIGN.ToString(), SMSTemplateType.SMS_IOURTN_OPERATE.ToString(),
                        //                        SMSTemplateType.SMS_IOU_FOREIGN.ToString(),SMSTemplateType.SMS_IOU_OPERATE.ToString()};

                        string _SpecialEnquiryTel = "";

                        // OP#38966, C-Team & D-Team信息分流優化 for 交易動態
                        Dictionary<string, string> _SpecialTeamForTran = new Dictionary<string, string>();
                        _SpecialTeamForTran.Add("客戶推廣-C", "=bw6k7");
                        _SpecialTeamForTran.Add("客戶推廣D-A1", "=bw6k8");
                        _SpecialTeamForTran.Add("客戶推廣D-P1", "=bw6k8");
                        _SpecialTeamForTran.Add("客戶推廣D-A2", "=bw6k8");
                        _SpecialTeamForTran.Add("客戶推廣D-P2", "=bw6k8");
                        _SpecialTeamForTran.Add("客戶推廣D-A3", "=bw6k8");
                        _SpecialTeamForTran.Add("客戶推廣D-P3", "=bw6k8");



                        switch (pRt.pSMSType) {
                            case SMSTemplateType.SMS_TELB_NEWCUSTOMER:
                            case SMSTemplateType.SMS_TELB_RESENDPW:
                            case SMSTemplateType.SMS_TELB_RESET_SH_PW:
                            case SMSTemplateType.SMS_TELB_OTBUYCHIP:
                            case SMSTemplateType.SMS_TELB_BUYCHIP:
                            case SMSTemplateType.SMS_TELB_EXIT:
                            case SMSTemplateType.SMS_TELB_STARTBET:
                            case SMSTemplateType.SMS_SCMV3_TELB_BUYCHIP:
                                _telb_LuckyStar_AgentCode = _dc.GetSysTable_ByItemCode_SMS("TELEBET_LUCKYSTAR_AGENTCODE").Select(s => s.wValue).FirstOrDefault() ?? "ELS888";
                                _telb_Elite_AgentCode = _dc.GetSysTable_ByItemCode_SMS("TELEBET_ELITE_AGENTCODE").Select(s => s.wValue).FirstOrDefault() ?? "EO388888";
                                _telb_JD_AgentCode = _dc.GetSysTable_ByItemCode_SMS("TELEBET_JD_AGENTCODE").Select(s => s.wValue).FirstOrDefault() ?? "JD666";

                                _magWebSite = _dc.GetSysTable_ByItemCode_SMS("TELEBET_MAG_WEBSITE").Select(s => s.wValue).FirstOrDefault() ?? "www.mag818.com";
                                _JDWebSite = _dc.GetSysTable_ByItemCode_SMS("TELEBET_JD_WEBSITE").Select(s => s.wValue).FirstOrDefault() ?? "www.jianda88.com";
                                _ELTWebSite = _dc.GetSysTable_ByItemCode_SMS("TELEBET_ELT_WEBSITE").Select(s => s.wValue).FirstOrDefault() ?? "www.jyvip666.com";
                                _SCMWebSite = _dc.GetSysTable_ByItemCode_SMS("TELEBET_SCM_WEBSITE").Select(s => s.wValue).FirstOrDefault() ?? "www.Univ888.com";
                                _SCDNWebSite = _dc.GetSysTable_ByItemCode_SMS("TELEBET_SCDN_WEBSITE").Select(s => s.wValue).FirstOrDefault() ?? "www.scdn888.com";
                                _SCPPWebSite = _dc.GetSysTable_ByItemCode_SMS("TELEBET_SCPP_WEBSITE").Select(s => s.wValue).FirstOrDefault() ?? "www.scpp888.com";
                                break;
                        }

                        switch (pRt.pSMSType) {
                            case SMSTemplateType.SMS_BECOMESHAREHOLDER:
                                #region SMS_BECOMESHAREHOLDER
                                GetSMSBecomeShareholderResult _BecomeShareholder = _dc.GetSMSBecomeShareholder(pRt.pAgentCodeIn).FirstOrDefault();
                                _isEnable_SMS_BecomeShareHolder_V2 = _dc.GetSysTable_ByItemCode_SMS("IS_ENABLE_SMS_BECOMESHAREHOLDER_V2").Select(s => s.wValue).FirstOrDefault() ?? "N";
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _smsEbolaKey = "Shareholder";
                                if (_isEnable_SMS_BecomeShareHolder_V2 == "Y") {//R#45461，OP#16177,新開戶及新會籍SMS,新入股股東部分
                                    _smsEbolaTemplateType = TemplateType.SMS_BECOMESHAREHOLDER_V2;
                                    _smsTemplateType = SMSTemplateType.SMS_BECOMESHAREHOLDER_V2;
                                    ManageSMSTypeList.Add(SMSTemplateType.SMS_BECOMESHAREHOLDER.ToString());//新的版本需要發給VIP主跟進人，所以需要加到管理層
                                    _SMSAgentFollow = _dc.GetSMSAgentFollow(pRt.pSMSType.ToString(), pRt.pRowID, _agent.wAgentCodeIn, "HOUSEKEEPER", "Y").ToList();//新的版本需要發給VIP主跟進人
                                } else {
                                    _smsEbolaTemplateType = TemplateType.SMS_BECOMESHAREHOLDER;
                                    _smsTemplateType = SMSTemplateType.SMS_BECOMESHAREHOLDER;
                                }

                                _smsRecipientType = RecipientType.AGENT;

                                _smsDataObj = _BecomeShareholder;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_TABLEROLL:
                                #region SMS_TABLEROLL
                                List<long> _rollRIDList = _dc.GetCustWinLossByRollTran(pRt.pRowID.ToString()).Select(s => s.wCustWinLossRID).ToList();
                                List<GetSMSCustWinLossExitResult> _ALLCustWinLoss = new List<GetSMSCustWinLossExitResult>();
                                GetSMSCustWinLossExitResult custWLExitResult = new GetSMSCustWinLossExitResult();
                                Dictionary<string, decimal> clientCapitalTotalDict = new Dictionary<string, decimal>();
                                Dictionary<string, decimal> clientLeaveTotalDict = new Dictionary<string, decimal>();
                                decimal clientTotalWinLoss = decimal.Zero;
                                foreach (var item in _rollRIDList) {
                                    custWLExitResult = _dc.GetSMSCustWinLossExit(item).FirstOrDefault();
                                    _CustWinLossRemarkLst = _dc.GetSMSCustWinLossRemark(item).ToList();
                                    newCapitalStr = "";
                                    newLeaveStr = "";
                                    foreach (GetSMSCustWinLossRemarkResult custWinLossRemark in _CustWinLossRemarkLst) {
                                        if (custWinLossRemark.wIsAddCapital == 'Y') {
                                            newCapitalStr += (string.IsNullOrEmpty(newCapitalStr) ? "" : " + ") + string.Format(ConstantString.STR_AMT_FORMAT_SMS, custWinLossRemark.wAmt) + ConventRemark(custWinLossRemark.wAmtType, custWinLossRemark.wRemarkType);
                                            if (!clientCapitalTotalDict.ContainsKey(custWinLossRemark.wAmtType))
                                                clientCapitalTotalDict.Add(custWinLossRemark.wAmtType, decimal.Zero);
                                            clientCapitalTotalDict[custWinLossRemark.wAmtType] += (decimal)custWinLossRemark.wAmt;
                                        } else if (custWinLossRemark.wRemarkType == "LEAVE") {
                                            newLeaveStr += (string.IsNullOrEmpty(newLeaveStr) ? "" : " + ") + ConventRemarkAction(custWinLossRemark.wAction) + string.Format(ConstantString.STR_AMT_FORMAT_SMS, custWinLossRemark.wAmt) + ConventRemark(custWinLossRemark.wAmtType, custWinLossRemark.wRemarkType);
                                            if (!clientLeaveTotalDict.ContainsKey(custWinLossRemark.wAction + "," + custWinLossRemark.wAmtType))
                                                clientLeaveTotalDict.Add(custWinLossRemark.wAction + "," + custWinLossRemark.wAmtType, decimal.Zero);
                                            clientLeaveTotalDict[custWinLossRemark.wAction + "," + custWinLossRemark.wAmtType] += (decimal)custWinLossRemark.wAmt;
                                        }
                                    }
                                    if (custWLExitResult != null) {
                                        custWLExitResult.wCapitalRemark = newCapitalStr;
                                        custWLExitResult.wLeaveRemark = newLeaveStr;
                                        _ALLCustWinLoss.Add(custWLExitResult);
                                        clientTotalWinLoss += (decimal)custWLExitResult.wCustWinLoss;
                                    }
                                }
                                //  _TmpCustWinLossLst = _dc.GetSMSCustWinLoss(_rollRIDList.FirstOrDefault()).ToList();
                                //_dataHeader = _TmpCustWinLossLst.Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSWinLossModel>()).FirstOrDefault();


                                _SMSTableRoll = _dc.GetSMSRolling(pRt.pRowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSRollingModel>()).FirstOrDefault();
                                _SMSLineBPlayList = _dc.GetSMSLineBPlay(_SMSTableRoll.wAgentCodeIn, pRt.pRefNoBPlay).ToList();
                                _SMSTableRoll.wDataList = _ALLCustWinLoss.Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSWinLossModel>()).ToList();
                                _SMSTableRoll.wBPlayStr = pRt.pRefNoBPlay;
                                _SMSTableRoll.wClientTotalWinLoss = clientTotalWinLoss;
                                _SMSTableRoll.wClientCapitalTotalDict = clientCapitalTotalDict;
                                _SMSTableRoll.wClientLeaveTotalDict = clientLeaveTotalDict;
                                _AgentIOUOutStanding = _dc.GetAgentIOUOutstandingHKD(pRt.pAgentCodeIn).FirstOrDefault();
                                _SMSTableRoll.wOutStandingAmt = _AgentIOUOutStanding.wTotOutstandingHKD ?? 0;
                                List<GetCustWinLossRemarkResult> _cwlRemarkList = new List<GetCustWinLossRemarkResult>();
                                _agent = _dc.GetAgent_ByKey(_SMSTableRoll.wAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                using (SMSDataContext _dc2 = new SMSDataContext(SUNERPConnectionString)) {
                                    foreach (long _rollRID in _rollRIDList) {

                                        List<GetCustWinLossRemarkResult> _list = _dc2.GetCustWinLossRemark(_rollRID, 99999, 1).ToList();

                                        if (_list != null && _list.Count() > 0) {
                                            _cwlRemarkList.AddRange(_list);
                                        }

                                    }
                                }
                                foreach (long iouRtnRowID in pRt.pRowIDList) {
                                    _SMSIOUList.Add(_dc.GetSMSIOU(iouRtnRowID, "").Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSIOUModel>()).FirstOrDefault());
                                }
                                if (_SMSIOUList.Count > 0) {
                                    _dataTableRollIOU = _SMSIOUList.FirstOrDefault();
                                    _dataTableRollIOU.wIsIOUV2 = "N";
                                    if (_IS_SMS_IOU_V2 == "Y") {
                                        GetAgentSummaryCredit_UpLvl_V2Result _V2Result = _dc.GetAgentSummaryCredit_UpLvl_V2(_dataTableRollIOU.wAgentCodeIn, 'N').FirstOrDefault();
                                        _dataTableRollIOU = SetSMSIOUV2(_dataTableRollIOU, _V2Result);
                                    }
                                }
                                _SMSTableRoll.CustWinLossRemarkList = _cwlRemarkList.Where(w => w.wIsAddCapital == 'Y').Select(s => s.CastWithPropertyNames<CustWinLossRemarkModel>()).ToList();
                                _AgentLevelLstList = _dc.GetAgentLevelLst_ByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                                _SMSLineIOUOutstanding = _dc.GetSMSLineIOUOutstanding(pRt.pIOUCompNo, "", "", pRt.pAgentCodeIn, pRt.pCurrCode, pRt.pRefNoBPlay, "", "").ToList();
                                _SMSLineIOUOutstanding = _SMSLineIOUOutstanding.Where(q => q.wGroupType == "UP").OrderByDescending(q => q.wAgentLevel).ToList();
                                //_SMSLineIOUOutstanding = _dc.GetSMSLineIOUOutstanding(_SMSIOUResult.wCompNo, _SMSIOUResult.wIOUType, _SMSIOUResult.wType, _SMSIOUResult.wAgentCodeIn, _SMSIOUResult.wCurrCode.ToString(), _SMSIOUResult.wBPlayRefNo, _SMSIOUResult.wRemark).ToList();
                                _smsEbolaTemplateType = TemplateType.SMS_TABLEROLL;
                                _smsTemplateType = SMSTemplateType.SMS_TABLEROLL;
                                _smsEbolaKey = "Rolling";
                                _upLevelKey = "TableRoll";
                                _smsRecipientType = RecipientType.AGENT;
                                _SMSCapitalTran.wWrittenLang = _agent.wWrittenLang;
                                //if (_SMSTableRoll.wCapitalCIOU == 0 && _SMSTableRoll.wCapitalIOU == 0 && _SMSTableRoll.wCapitalShare == 0 && _SMSTableRoll.wOutStandingAmt == 0) {
                                //    _noUplevelFlow = true;
                                //    _SMSTableRoll.wHasIOU = "N";
                                //} else {
                                //    _noUplevelFlow = false;
                                //    _SMSTableRoll.wHasIOU = "Y";
                                //}
                                _SMSTableRoll.wHasIOU = "Y";
                                _noUplevelFlow = false;
                                //
                                //if (pRt.pSendUpAgent)
                                //    _noUplevelFlow = false;
                                //else
                                //    _noUplevelFlow = true;

                                //_noUplevelFlow = false;
                                _SMSTableRoll.wWrittenLang = _agent.wWrittenLang;
                                _smsDataObj = _SMSTableRoll;

                                _globalModel.wGlobalUpdBy = _displayUserIdOnly ? _SMSTableRoll.wUsrId : (_SMSTableRoll.wUsrId + " " + _SMSTableRoll.wUpdByCName);
                                _globalModel.wGlobalAuthBy = "";
                                break;
                            #endregion
                            case SMSTemplateType.SMS_STORE:
                            case SMSTemplateType.SMS_MONTHLYINT:
                            case SMSTemplateType.SMS_CHIPI:
                            case SMSTemplateType.SMS_STORE_CRM_CASHTRANSFER:
                            case SMSTemplateType.SMS_STORE_CRM_CASHTRANSFER_REFUND:
                            case SMSTemplateType.SMS_MTH_INTER_WORK:
                                #region SMS_STORE||SMS_MONTHLYINT||SMS_CHIPI
                                //if (pRt.pSMSType SMSTemplateType.SMS_STORE== SMSTemplateType.SMS_STORE.ToString()) {
                                //_ChipTranStore = _dc.GetSMSChip(pRt.pRowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.ChipTranStoreModel>()).FirstOrDefault();
                                _ttlAmt = 0;
                                if (pRt.pRowIDList != null) {
                                    foreach (long RowID in pRt.pRowIDList) {
                                        _ChipTranStore = _dc.GetSMSChip(RowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.ChipTranStoreModel>()).FirstOrDefault();
                                        _ttlAmt += (_ChipTranStore.wCashChip * (_ChipTranStore.wTranType == "CS" ? 1 : -1));
                                    }
                                } else {
                                    _ChipTranStore = _dc.GetSMSChip(pRt.pRowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.ChipTranStoreModel>()).FirstOrDefault();
                                    _ttlAmt += (_ChipTranStore.wCashChip * (_ChipTranStore.wTranType == "CS" ? 1 : -1));
                                }
                                if (_ttlAmt < 0) {
                                    _ChipTranStore.wTtlCashChip = _ttlAmt * -1;
                                    _ChipTranStore.wTranType = "CR";
                                } else {
                                    _ChipTranStore.wTtlCashChip = _ttlAmt;
                                    _ChipTranStore.wTranType = "CS";
                                }
                                if (_ChipTranStore.wType == 'B') {
                                    _smsEbolaTemplateType = TemplateType.SMS_STORE;
                                    _smsTemplateType = SMSTemplateType.SMS_STORE;

                                } else {
                                    _smsEbolaTemplateType = TemplateType.SMS_CHIPI;
                                    _smsTemplateType = SMSTemplateType.SMS_CHIPI;
                                    _smsType = SMSTemplateType.SMS_CHIPI.ToString();
                                }

                                _ChipTranStore.wIsVoid = pRt.wIsVoid;
                                _agent = _dc.GetAgent_ByKey(_ChipTranStore.wAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _smsEbolaKey = "store";
                                _smsRecipientType = RecipientType.AGENT;
                                _smsDataObj = _ChipTranStore;
                                if (pRt.pSMSType == SMSTemplateType.SMS_MONTHLYINT) {
                                    pRt.pCageCName = _ChipTranStore.wCageCName;
                                    pRt.pCageEName = _ChipTranStore.wCageEName;
                                    pRt.pCompNo = _ChipTranStore.wCompNo;
                                }
                                if (pRt.pSMSType == SMSTemplateType.SMS_STORE_CRM_CASHTRANSFER) {
                                    List<GetSMSCRMCashTransferCounterResult> _CRMCashTransferCounterLst = _dc.GetSMSCRMCashTransferCounter(pRt.pGuid).ToList();
                                    if (_CRMCashTransferCounterLst.Count() > 0) {
                                        pRt.pCageCName = _CRMCashTransferCounterLst.FirstOrDefault().wTransferSMSName;
                                        pRt.pCageEName = pRt.pCageCName;
                                        _SpecialEnquiryTel = _CRMCashTransferCounterLst.FirstOrDefault().wTel;
                                    }
                                    _smsType = SMSTemplateType.SMS_STORE_CRM_CASHTRANSFER;
                                }

                                if (pRt.pSMSType == SMSTemplateType.SMS_STORE_CRM_CASHTRANSFER_REFUND) {
                                    List<GetSMSCRMCashTransferRefundCounterResult> _CRMCashTransferRefundCounterLst = _dc.GetSMSCRMCashTransferRefundCounter(pRt.pGuid).ToList();
                                    if (_CRMCashTransferRefundCounterLst.Count() > 0) {
                                        pRt.pCageCName = _CRMCashTransferRefundCounterLst.FirstOrDefault().wTransferSMSName;
                                        pRt.pCageEName = pRt.pCageCName;
                                        _SpecialEnquiryTel = _CRMCashTransferRefundCounterLst.FirstOrDefault().wTel;
                                    }
                                    _smsType = SMSTemplateType.SMS_STORE_CRM_CASHTRANSFER_REFUND;
                                }

                                _globalModel.wGlobalUpdBy = _displayUserIdOnly ? _ChipTranStore.wUsrId : (_ChipTranStore.wUsrId + " " + _ChipTranStore.wUpdByCName);
                                _globalModel.wGlobalAuthBy = _displayUserIdOnly ? _ChipTranStore.wAuthByUsrId : (_ChipTranStore.wAuthByUsrId + " " + _ChipTranStore.wAuthByCName);
                                break;
                            #endregion
                            case SMSTemplateType.SMS_OUTSTORE_LIMIT:
                                #region SMS_OUTSTORE_LIMIT
                                GetAgent_ByKeyResult _toAgent = new GetAgent_ByKeyResult();
                                GetUsr_ByRowIDResult _usrResult = new GetUsr_ByRowIDResult();
                                GetUsr_ByRowIDResult _authResult = new GetUsr_ByRowIDResult();
                                _outStoreLimitModel = new SMSOutStoreLimitModel();
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                _toAgent = _dc.GetAgent_ByKey(pRt.pToAgentCodeIn).FirstOrDefault();
                                _usrResult = _dc.GetUsr_ByRowID(pRt.pUpdBy).FirstOrDefault();
                                _authResult = _dc.GetUsr_ByRowID(pRt.pAuthBy).FirstOrDefault();

                                _outStoreLimitModel.wAgentCName = _agent.wCName;
                                _outStoreLimitModel.wAgentCode = _agent.wAgentCode;
                                _outStoreLimitModel.wAgentCodeIn = _agent.wAgentCodeIn;
                                _outStoreLimitModel.wAgentEName = _agent.wEName;
                                _outStoreLimitModel.wCurDateTime = pRt.pDate;
                                _outStoreLimitModel.wResult = pRt.pResult;
                                _outStoreLimitModel.wStoreAmt = pRt.pStoreAmt;
                                _outStoreLimitModel.wCurrCode = pRt.pCurrCode;
                                _outStoreLimitModel.wToAgentCName = _toAgent.wCName;
                                _outStoreLimitModel.wToAgentCode = _toAgent.wAgentCode;
                                _outStoreLimitModel.wToAgentCodeIn = _toAgent.wAgentCodeIn;
                                _outStoreLimitModel.wToAgentEName = _toAgent.wEName;
                                if (_usrResult != null) {
                                    _outStoreLimitModel.wUpdBy = _usrResult.wUpdBy;
                                    _outStoreLimitModel.wUpdByCName = _usrResult.wCName;
                                    _outStoreLimitModel.wUsrId = _usrResult.wUsrId;
                                }
                                if (_authResult != null) {
                                    _outStoreLimitModel.wAuthByUsrId = _authResult.wUsrId;
                                    _outStoreLimitModel.wAuthByCName = _authResult.wCName;
                                }
                                _outStoreLimitModel.wRemark = pRt.pRemark;
                                _outStoreLimitModel.wTranType = "Withdraw";

                                _smsEbolaKey = "outstore";
                                _smsEbolaTemplateType = TemplateType.SMS_OUTSTORE_LIMIT;
                                _smsTemplateType = SMSTemplateType.SMS_OUTSTORE_LIMIT;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsDataObj = _outStoreLimitModel;

                                _globalModel.wGlobalUpdBy = _displayUserIdOnly ? _outStoreLimitModel.wUsrId : (_outStoreLimitModel.wUsrId + " " + _outStoreLimitModel.wUpdByCName);
                                _globalModel.wGlobalAuthBy = _displayUserIdOnly ? _outStoreLimitModel.wAuthByUsrId : (_outStoreLimitModel.wAuthByUsrId + " " + _outStoreLimitModel.wAuthByCName);
                                break;
                            #endregion
                            case SMSTemplateType.SMS_BPLAY_SETTLEPROCESS:
                                #region BPlay Settle Store Chip
                                _ttlAmt = 0;
                                if (pRt.pRowIDList != null) {
                                    foreach (long RowID in pRt.pRowIDList) {
                                        _ChipTranStore = _dc.GetSMSChip(RowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.ChipTranStoreModel>()).FirstOrDefault();
                                        if (_ChipTranStore.wTranType == "CS")
                                            _ttlAmt += _ChipTranStore.wTtlCashChip;
                                        else
                                            _ttlAmt -= _ChipTranStore.wTtlCashChip;
                                    }
                                } else {
                                    _ChipTranStore = _dc.GetSMSChip(pRt.pRowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.ChipTranStoreModel>()).FirstOrDefault();
                                    _ttlAmt += _ChipTranStore.wTtlCashChip;
                                }
                                _ChipTranStore.wTtlCashChip = _ttlAmt;
                                if (_ttlAmt > 0)
                                    _ChipTranStore.wTranType = "CS";
                                else
                                    _ChipTranStore.wTranType = "CR";
                                _ChipTranStore.wIOULst = _dc.GetSMSCentreIOUAmount(pRt.pGuid, _ChipTranStore.wAgentCodeIn, "", "").Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSCentreIOUAmountModel>()).ToList();

                                _ChipTranStore.wHoldStoreAmt = 0;
                                List<GetSMSBPlaySettleHoldStoreResult> holdStoreData = new List<GetSMSBPlaySettleHoldStoreResult>();
                                holdStoreData = _dc.GetSMSBPlaySettleHoldStore(pRt.pGuid, _ChipTranStore.wAgentCodeIn).ToList();
                                foreach (GetSMSBPlaySettleHoldStoreResult data in holdStoreData) {
                                    _ChipTranStore.wHoldStoreAmt += data.wAmount;
                                }

                                _BPlaySettle = _dc.GetSMSBPlaySettle(pRt.pGuid, _ChipTranStore.wAgentCodeIn).FirstOrDefault();
                                if (_BPlaySettle != null) {
                                    _ChipTranStore.wCapital = (decimal)_BPlaySettle.wCapital;
                                    _ChipTranStore.wWinLoss = (decimal)_BPlaySettle.wWinLoss;
                                    _ChipTranStore.wBPlayCurrCode = _BPlaySettle.wCurrCode;
                                    _ChipTranStore.wSettleCurrCode = _BPlaySettle.wSettleCurrCode ?? "";
                                    _ChipTranStore.wSettleRealWinLoss = _BPlaySettle.wSettleRealWinLoss ?? 0;
                                    _ChipTranStore.wRolling = _BPlaySettle.wRolling ?? 0;
                                    _ChipTranStore.wCapitalTips = _BPlaySettle.wCapitalTips ?? 0;
                                    _ChipTranStore.wCustCommission = _BPlaySettle.wCustCommission ?? 0;
                                    _ChipTranStore.wAuthByUsrId = _BPlaySettle.wAuthByUsrId;
                                    _ChipTranStore.wAuthByCName = _BPlaySettle.wAuthByCName;
                                    _ChipTranStore.wCashAmount = _BPlaySettle.wCashAmount;
                                }

                                _smsEbolaTemplateType = TemplateType.SMS_BPLAY_SETTLEPROCESS;
                                _smsTemplateType = SMSTemplateType.SMS_BPLAY_SETTLEPROCESS;
                                _smsType = SMSTemplateType.SMS_STORE.ToString();

                                _agent = _dc.GetAgent_ByKey(_ChipTranStore.wAgentCodeIn).FirstOrDefault();
                                _ChipTranStore.wWrittenLang = _agent.wWrittenLang;
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _smsEbolaKey = "store";
                                _smsRecipientType = RecipientType.AGENT;
                                _smsDataObj = _ChipTranStore;

                                _globalModel.wGlobalUpdBy = _displayUserIdOnly ? _ChipTranStore.wUsrId : (_ChipTranStore.wUsrId + " " + _ChipTranStore.wUpdByCName);
                                _globalModel.wGlobalAuthBy = _displayUserIdOnly ? _ChipTranStore.wAuthByUsrId : (_ChipTranStore.wAuthByUsrId + " " + _ChipTranStore.wAuthByCName);
                                break;
                            #endregion
                            case SMSTemplateType.SMS_CUSTSTORE:
                                #region SMS_CUSTSTORE
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_CUSTSTORE.ToString()) {
                                _CustChipTranStore = _dc.GetSMSCustChip(pRt.pRowID).FirstOrDefault();

                                _agent = _dc.GetAgent_ByKey(_CustChipTranStore.wAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);

                                //GetCustomer_ByRowIDResult _cust = _dc.GetCustomer_ByRowID(_CustChipTranStore.wCustomerRid).FirstOrDefault();
                                _telbCust = _dc.GetTelbCustomer_ByRowID(_CustChipTranStore.wCustomerRid).FirstOrDefault();
                                _custlang = LanguageUtils.CountryCodeToLangCode(_telbCust.wTelbWrittenLang);
                                //_SMSTelDtl.Add(new eSMSTelDtl { wLang = _cust.wTelbWrittenLang, wTelNo = _cust.wTelbSMS });
                                _custWrittenLang = _telbCust.wTelbWrittenLang;
                                _smsEbolaKey = "custstore";
                                _smsEbolaTemplateType = TemplateType.SMS_CUSTSTORE;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsTemplateType = SMSTemplateType.SMS_CUSTSTORE;
                                _smsDataObj = _CustChipTranStore;

                                _globalModel.wGlobalUpdBy = _displayUserIdOnly ? _CustChipTranStore.wUsrID : (_CustChipTranStore.wUsrID + " " + _CustChipTranStore.wUpdByCName);
                                _globalModel.wGlobalAuthBy = _displayUserIdOnly ? _CustChipTranStore.wAuthByUsrId : (_CustChipTranStore.wAuthByUsrId + " " + _CustChipTranStore.wAuthByCName);
                                break;
                            #endregion
                            case SMSTemplateType.SMS_TELB_NEWCUSTOMER:
                                #region SMS_TELB_NEWCUSTOMER
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_TELB_NEWCUSTOMER.ToString()) {
                                GetTelbCustomer_ByRowIDResult _upLvCust = new GetTelbCustomer_ByRowIDResult();
                                _telbCust = _dc.GetTelbCustomer_ByRowID(pRt.pRowID).FirstOrDefault();
                                _agent = _dc.GetAgent_ByKey(_telbCust.wAgentCodeIn).FirstOrDefault();
                                if (_telbCust.wUpLvlCustomerRid != 0) {
                                    _upLvCust = _dc.GetTelbCustomer_ByRowID(_telbCust.wUpLvlCustomerRid).FirstOrDefault();
                                    _telbCust.wAgentCode = _upLvCust.wTelbCustomerID;
                                    _telbCust.wAgentCode_Display = _upLvCust.wTelbCustomerID;
                                    _telbCust.wAgentCName = _upLvCust.wCustCName;
                                    _telbCust.wAgentEName = _upLvCust.wCustEName;
                                    _lang = LanguageUtils.CountryCodeToLangCode(_upLvCust.wTelbWrittenLang);
                                    _upLvCustWrittenLang = _upLvCust.wTelbWrittenLang;
                                    _isUpLvCust = true;
                                } else {
                                    _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                }
                                _custlang = LanguageUtils.CountryCodeToLangCode(_telbCust.wTelbWrittenLang);
                                _custWrittenLang = _telbCust.wTelbWrittenLang;
                                _smsEbolaKey = "vwCustomer";
                                _smsEbolaTemplateType = TemplateType.SMS_TELB_NEWCUSTOMER;
                                //if (pRt.)
                                _smsRecipientType = RecipientType.AGENT;
                                _smsTemplateType = SMSTemplateType.SMS_TELB_NEWCUSTOMER;
                                _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                                _symCrpt.Salt = Lang.wSalt;
                                _telbCust.wCageCName = _dc.GetCompanyLineGrp().Where(q => q.wCompNo == _telbCust.wCompNo && q.wExpireYearMth == "" && q.wLineGrp == "").Select(p => p.wLineGrpCompCName ?? "").FirstOrDefault();
                                _telbCust.wCageEName = _dc.GetCompanyLineGrp().Where(q => q.wCompNo == _telbCust.wCompNo && q.wExpireYearMth == "" && q.wLineGrp == "").Select(p => p.wLineGrpCompEName ?? "").FirstOrDefault();

                                //_telbCust.wSMSTitle_CName = "SCM電投專家";
                                //_telbCust.wSMSTitle_EName = "SCM";
                                //_telbCust.wWebsite = _SCMWebSite;
                                switch (_telbCust.wPlatform) {
                                    case "SCM":
                                        _telbCust.wWebsite = _SCMWebSite;
                                        _telbCust.wSMSTitle_CName = "SCM電投專家";
                                        _telbCust.wSMSTitle_EName = "SCM";
                                        break;
                                    case "SCDN":
                                        _telbCust.wWebsite = _SCDNWebSite;
                                        _telbCust.wSMSTitle_CName = "SCDN";
                                        _telbCust.wSMSTitle_EName = "SCDN";
                                        break;
                                    case "SCPP":
                                        _telbCust.wWebsite = _SCPPWebSite;
                                        _telbCust.wSMSTitle_CName = "SCPP";
                                        _telbCust.wSMSTitle_EName = "SCPP";
                                        break;
                                    default:
                                        _telbCust.wWebsite = _SCMWebSite;
                                        _telbCust.wSMSTitle_CName = "SCM電投專家";
                                        _telbCust.wSMSTitle_EName = "SCM";
                                        break;
                                }

                                _telbCust.wTelbPassword = _symCrpt.Decrypt(_telbCust.wTelbPw ?? "");
                                _telbCust.wTelbShadowPassword = _symCrpt.Decrypt(_telbCust.wTelbShadowLoginPw ?? "");
                                _telbCust.wTelbCreditAvaliable = _dc.GetTelbCustCredit(_telbCust.wTelbCustomerID).Select(q => q.wTelbAvailCredit ?? 0).FirstOrDefault();

                                //Special handle game operator sms customer id show game operator id 
                                if (!string.IsNullOrEmpty(_telbCust.wGameOpUserId)) {
                                    _telbCust.wTelbCustomerNumID = _telbCust.wGameOpUserId;
                                    if (_telbCust.wAgentCode_Old == _telb_LuckyStar_AgentCode || _telbCust.wAgentCode == _telb_LuckyStar_AgentCode) {
                                        _telbCust.wSMSTitle_CName = "MAG";
                                        _telbCust.wSMSTitle_EName = "MAG";
                                        _telbCust.wWebsite = _magWebSite;
                                    } else if (_telbCust.wAgentCode_Old == _telb_Elite_AgentCode || _telbCust.wAgentCode == _telb_Elite_AgentCode) {
                                        _telbCust.wSMSTitle_CName = "ELT";
                                        _telbCust.wSMSTitle_EName = "ELT";
                                        _telbCust.wWebsite = _ELTWebSite;
                                    } else if (_telbCust.wAgentCode_Old == _telb_JD_AgentCode || _telbCust.wAgentCode == _telb_JD_AgentCode) {
                                        _telbCust.wSMSTitle_CName = "JD";
                                        _telbCust.wSMSTitle_EName = "JD";
                                        _telbCust.wWebsite = _JDWebSite;
                                    }
                                }
                                _smsDataObj = _telbCust;
                                AcsUtils.WriteEvtLog("SMS_TELB_NEWCUSTOMER", new Exception(pRt.pRowID + ""));
                                break;
                            #endregion
                            case SMSTemplateType.SMS_TELB_RESENDPW:
                                #region SMS_TELB_RESENDPW
                                _telbCust = _dc.GetTelbCustomer_ByRowID(pRt.pRowID).FirstOrDefault();
                                _agent = _dc.GetAgent_ByKey(_telbCust.wAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _custlang = LanguageUtils.CountryCodeToLangCode(_telbCust.wTelbWrittenLang);
                                _custWrittenLang = _telbCust.wTelbWrittenLang;
                                _smsEbolaKey = "vwCustomer";
                                _smsEbolaTemplateType = TemplateType.SMS_TELB_RESENDPW;
                                //if (pRt.ps)
                                _smsRecipientType = RecipientType.CUSTOMER;
                                _smsTemplateType = SMSTemplateType.SMS_TELB_RESENDPW;
                                _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                                _symCrpt.Salt = Lang.wSalt;
                                _telbCust.wCageCName = _dc.GetCompanyLineGrp().Where(q => q.wCompNo == _telbCust.wCompNo && q.wExpireYearMth == "" && q.wLineGrp == "").Select(p => p.wLineGrpCompCName ?? "").FirstOrDefault();
                                _telbCust.wCageEName = _dc.GetCompanyLineGrp().Where(q => q.wCompNo == _telbCust.wCompNo && q.wExpireYearMth == "" && q.wLineGrp == "").Select(p => p.wLineGrpCompEName ?? "").FirstOrDefault();

                                _telbCust.wTelbPassword = _symCrpt.Decrypt(_telbCust.wTelbPw ?? "");
                                _telbCust.wTelbShadowPassword = _symCrpt.Decrypt(_telbCust.wTelbShadowLoginPw ?? "");
                                _telbCust.wTelbCreditAvaliable = _dc.GetTelbCustCredit(_telbCust.wTelbCustomerID).Select(q => q.wTelbAvailCredit ?? 0).FirstOrDefault();

                                switch (_telbCust.wPlatform) {
                                    case "SCM":
                                        _telbCust.wWebsite = _SCMWebSite;
                                        _telbCust.wSMSTitle_CName = "SCM電投專家";
                                        _telbCust.wSMSTitle_EName = "SCM";
                                        break;
                                    case "SCDN":
                                        _telbCust.wWebsite = _SCDNWebSite;
                                        _telbCust.wSMSTitle_CName = "SCDN";
                                        _telbCust.wSMSTitle_EName = "SCDN";
                                        break;
                                    case "SCPP":
                                        _telbCust.wWebsite = _SCPPWebSite;
                                        _telbCust.wSMSTitle_CName = "SCPP";
                                        _telbCust.wSMSTitle_EName = "SCPP";
                                        break;
                                    default:
                                        _telbCust.wWebsite = _SCMWebSite;
                                        _telbCust.wSMSTitle_CName = "SCM電投專家";
                                        _telbCust.wSMSTitle_EName = "SCM";
                                        break;
                                }

                                //Special handle game operator sms customer id show game operator id 
                                if (!string.IsNullOrEmpty(_telbCust.wGameOpUserId)) {
                                    _telbCust.wTelbCustomerNumID = _telbCust.wGameOpUserId;
                                }

                                _smsDataObj = _telbCust;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_TELB_RESETPW:
                                #region SMS_TELB_RESETPW
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_TELB_RESETPW.ToString()) {

                                _telbCust = _dc.GetTelbCustomer_ByRowID(pRt.pRowID).FirstOrDefault();
                                _agent = _dc.GetAgent_ByKey(_telbCust.wAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _custlang = LanguageUtils.CountryCodeToLangCode(_telbCust.wTelbWrittenLang);
                                _custWrittenLang = _telbCust.wTelbWrittenLang;
                                _smsEbolaKey = "vwCustomer";
                                _smsEbolaTemplateType = TemplateType.SMS_TELB_RESETPW;
                                //if (pRt.ps)
                                _smsRecipientType = RecipientType.AGENT;
                                _smsTemplateType = SMSTemplateType.SMS_TELB_RESETPW;
                                _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                                _symCrpt.Salt = Lang.wSalt;
                                _telbCust.wCageCName = _dc.GetCompanyLineGrp().Where(q => q.wCompNo == _telbCust.wCompNo && q.wExpireYearMth == "" && q.wLineGrp == "").Select(p => p.wLineGrpCompCName ?? "").FirstOrDefault();
                                _telbCust.wCageEName = _dc.GetCompanyLineGrp().Where(q => q.wCompNo == _telbCust.wCompNo && q.wExpireYearMth == "" && q.wLineGrp == "").Select(p => p.wLineGrpCompEName ?? "").FirstOrDefault();

                                _telbCust.wTelbPassword = _symCrpt.Decrypt(_telbCust.wTelbPw ?? "");
                                _telbCust.wTelbShadowPassword = _symCrpt.Decrypt(_telbCust.wTelbShadowLoginPw ?? "");
                                _telbCust.wTelbCreditAvaliable = _dc.GetTelbCustCredit(_telbCust.wTelbCustomerID).Select(q => q.wTelbAvailCredit ?? 0).FirstOrDefault();

                                switch (_telbCust.wPlatform) {
                                    case "SCM":
                                        _telbCust.wWebsite = _SCMWebSite;
                                        _telbCust.wSMSTitle_CName = "SCM電投專家";
                                        _telbCust.wSMSTitle_EName = "SCM";
                                        break;
                                    case "SCDN":
                                        _telbCust.wWebsite = _SCDNWebSite;
                                        _telbCust.wSMSTitle_CName = "SCDN";
                                        _telbCust.wSMSTitle_EName = "SCDN";
                                        break;
                                    case "SCPP":
                                        _telbCust.wWebsite = _SCPPWebSite;
                                        _telbCust.wSMSTitle_CName = "SCPP";
                                        _telbCust.wSMSTitle_EName = "SCPP";
                                        break;
                                    default:
                                        _telbCust.wWebsite = _SCMWebSite;
                                        _telbCust.wSMSTitle_CName = "SCM電投專家";
                                        _telbCust.wSMSTitle_EName = "SCM";
                                        break;
                                }

                                if (!string.IsNullOrEmpty(_telbCust.wGameOpUserId)) {
                                    _telbCust.wTelbCustomerNumID = _telbCust.wGameOpUserId;
                                    if (_telbCust.wAgentCode_Old == _telb_LuckyStar_AgentCode || _telbCust.wAgentCode == _telb_LuckyStar_AgentCode) {
                                        _telbCust.wSMSTitle_CName = "MAG";
                                        _telbCust.wSMSTitle_EName = "MAG";
                                        _telbCust.wWebsite = _magWebSite;
                                    } else if (_telbCust.wAgentCode_Old == _telb_Elite_AgentCode || _telbCust.wAgentCode == _telb_Elite_AgentCode) {
                                        _telbCust.wSMSTitle_CName = "ELT";
                                        _telbCust.wSMSTitle_EName = "ELT";
                                        _telbCust.wWebsite = _ELTWebSite;
                                    } else if (_telbCust.wAgentCode_Old == _telb_JD_AgentCode || _telbCust.wAgentCode == _telb_JD_AgentCode) {
                                        _telbCust.wSMSTitle_CName = "JD";
                                        _telbCust.wSMSTitle_EName = "JD";
                                        _telbCust.wWebsite = _JDWebSite;
                                    }
                                }
                                _smsDataObj = _telbCust;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_TELB_AGENT_WEBPW:
                                #region SMS_TELB_AGENT_WEBPW
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                AgentModel _agentModel = _agent.CastWithPropertyNames<Share.Models.SMS.AgentModel>();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _smsEbolaKey = "vwAgent";
                                _smsEbolaTemplateType = TemplateType.SMS_TELB_AGENT_WEBPW;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsTemplateType = SMSTemplateType.SMS_TELB_AGENT_WEBPW;
                                _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                                _symCrpt.Salt = Lang.wSaltAgentWebPassword;
                                _agentModel.wAgentLoginPW = _symCrpt.Decrypt(_agentModel.wWebPassword ?? "");
                                _smsDataObj = _agentModel;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_TELB_RESET_SH_PW:
                                #region SMS_TELB_RESET_SH_PW
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_TELB_RESET_SH_PW.ToString()) {
                                _telbCust = _dc.GetTelbCustomer_ByRowID(pRt.pRowID).FirstOrDefault();
                                _agent = _dc.GetAgent_ByKey(_telbCust.wAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _custlang = LanguageUtils.CountryCodeToLangCode(_telbCust.wTelbWrittenLang);
                                _custWrittenLang = _telbCust.wTelbWrittenLang;
                                _smsEbolaKey = "vwCustomer";
                                _smsEbolaTemplateType = TemplateType.SMS_TELB_RESET_SH_PW;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsTemplateType = SMSTemplateType.SMS_TELB_RESET_SH_PW;
                                _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                                _symCrpt.Salt = Lang.wSalt;
                                _telbCust.wCageCName = _dc.GetCompanyLineGrp().Where(q => q.wCompNo == _telbCust.wCompNo && q.wExpireYearMth == "" && q.wLineGrp == "").Select(p => p.wLineGrpCompCName ?? "").FirstOrDefault();
                                _telbCust.wCageEName = _dc.GetCompanyLineGrp().Where(q => q.wCompNo == _telbCust.wCompNo && q.wExpireYearMth == "" && q.wLineGrp == "").Select(p => p.wLineGrpCompEName ?? "").FirstOrDefault();

                                _telbCust.wTelbPassword = _symCrpt.Decrypt(_telbCust.wTelbPw ?? "");
                                _telbCust.wTelbShadowPassword = _symCrpt.Decrypt(_telbCust.wTelbShadowLoginPw ?? "");
                                _telbCust.wTelbCreditAvaliable = _dc.GetTelbCustCredit(_telbCust.wTelbCustomerID).Select(q => q.wTelbAvailCredit ?? 0).FirstOrDefault();

                                switch (_telbCust.wPlatform) {
                                    case "SCM":
                                        _telbCust.wWebsite = _SCMWebSite;
                                        _telbCust.wSMSTitle_CName = "SCM電投專家";
                                        _telbCust.wSMSTitle_EName = "SCM";
                                        break;
                                    case "SCDN":
                                        _telbCust.wWebsite = _SCDNWebSite;
                                        _telbCust.wSMSTitle_CName = "SCDN";
                                        _telbCust.wSMSTitle_EName = "SCDN";
                                        break;
                                    case "SCPP":
                                        _telbCust.wWebsite = _SCPPWebSite;
                                        _telbCust.wSMSTitle_CName = "SCPP";
                                        _telbCust.wSMSTitle_EName = "SCPP";
                                        break;
                                    default:
                                        _telbCust.wWebsite = _SCMWebSite;
                                        _telbCust.wSMSTitle_CName = "SCM電投專家";
                                        _telbCust.wSMSTitle_EName = "SCM";
                                        break;
                                }

                                _smsDataObj = _telbCust;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_TELB_OTBUYCHIP:
                                #region SMS_TELB_OTBUYCHIP
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_TELB_OTBUYCHIP.ToString()) {
                                _telbCust = _dc.GetTelbCustomer_ByRowID(pRt.pRowID).FirstOrDefault();
                                _agent = _dc.GetAgent_ByKey(_telbCust.wAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _custlang = LanguageUtils.CountryCodeToLangCode(_telbCust.wTelbWrittenLang);
                                //_SMSTelDtl.Add(new eSMSTelDtl { wLang = _telbCust.wTelbWrittenLang, wTelNo = _telbCust.wTelbSMS });
                                _custWrittenLang = _telbCust.wTelbWrittenLang;
                                _smsEbolaKey = "vwCustomer";
                                _smsEbolaTemplateType = TemplateType.SMS_TELB_OTBUYCHIP;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsTemplateType = SMSTemplateType.SMS_TELB_OTBUYCHIP;
                                _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                                _symCrpt.Salt = Lang.wSalt;
                                _rollTran = _dc.GetRollTranDtl(pRt.pRollTranID.ToString()).FirstOrDefault();
                                _telbCust.wCageCName = _dc.GetCompanyLineGrp().Where(q => q.wCompNo == _rollTran.wCompNo && q.wExpireYearMth == "" && q.wLineGrp == "").Select(p => p.wLineGrpCompCName ?? "").FirstOrDefault();
                                _telbCust.wCageEName = _dc.GetCompanyLineGrp().Where(q => q.wCompNo == _rollTran.wCompNo && q.wExpireYearMth == "" && q.wLineGrp == "").Select(p => p.wLineGrpCompEName ?? "").FirstOrDefault();

                                _telbCust.wTelbRolling = pRt.pRolling;
                                _telbCust.wTelbPassword = _symCrpt.Decrypt(_telbCust.wTelbPw ?? "");
                                _telbCust.wTelbShadowPassword = _symCrpt.Decrypt(_telbCust.wTelbShadowLoginPw ?? "");
                                //_cust.wTelbCreditAvaliable = ObjectContext.spqGetTelbCustCredit(_data.wTelbCustomerID).Select(q => q.wTelbAvailCredit ?? 0).FirstOrDefault();

                                switch (_telbCust.wPlatform) {
                                    case "SCM":
                                        _telbCust.wWebsite = _SCMWebSite;
                                        _telbCust.wSMSTitle_CName = "SCM電投專家";
                                        _telbCust.wSMSTitle_EName = "SCM";
                                        break;
                                    case "SCDN":
                                        _telbCust.wWebsite = _SCDNWebSite;
                                        _telbCust.wSMSTitle_CName = "SCDN";
                                        _telbCust.wSMSTitle_EName = "SCDN";
                                        break;
                                    case "SCPP":
                                        _telbCust.wWebsite = _SCPPWebSite;
                                        _telbCust.wSMSTitle_CName = "SCPP";
                                        _telbCust.wSMSTitle_EName = "SCPP";
                                        break;
                                    default:
                                        _telbCust.wWebsite = _SCMWebSite;
                                        _telbCust.wSMSTitle_CName = "SCM電投專家";
                                        _telbCust.wSMSTitle_EName = "SCM";
                                        break;
                                }
                                _smsDataObj = _telbCust;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_TELB_BUYCHIP:
                                #region SMS_TELB_BUYCHIP
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_TELB_BUYCHIP.ToString()) {
                                _telbCust = _dc.GetTelbCustomer_ByRowID(pRt.pRowID).FirstOrDefault();
                                _telbCustCredit = _dc.GetTelbCustCredit(_telbCust.wTelbCustomerID).FirstOrDefault();
                                _agent = _dc.GetAgent_ByKey(_telbCust.wAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _custlang = LanguageUtils.CountryCodeToLangCode(_telbCust.wTelbWrittenLang);
                                //_SMSTelDtl.Add(new eSMSTelDtl { wLang = _telbCust.wTelbWrittenLang, wTelNo = _telbCust.wTelbSMS });
                                _custWrittenLang = _telbCust.wTelbWrittenLang;
                                _smsEbolaKey = "vwCustomer";
                                _smsEbolaTemplateType = TemplateType.SMS_TELB_BUYCHIP;
                                _smsRecipientType = RecipientType.CUSTOMER;
                                _smsTemplateType = SMSTemplateType.SMS_TELB_BUYCHIP;
                                _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                                _symCrpt.Salt = Lang.wSalt;
                                _rollTran = _dc.GetRollTranDtl(pRt.pRollTranID.ToString()).FirstOrDefault();
                                _telbCust.wCageCName = _dc.GetCompanyLineGrp().Where(q => q.wCompNo == _rollTran.wCompNo && q.wExpireYearMth == "" && q.wLineGrp == "").Select(p => p.wLineGrpCompCName ?? "").FirstOrDefault();
                                _telbCust.wCageEName = _dc.GetCompanyLineGrp().Where(q => q.wCompNo == _rollTran.wCompNo && q.wExpireYearMth == "" && q.wLineGrp == "").Select(p => p.wLineGrpCompEName ?? "").FirstOrDefault();


                                switch (_telbCust.wPlatform) {
                                    case "SCM":
                                        _telbCust.wWebsite = _SCMWebSite;
                                        _telbCust.wSMSTitle_CName = "SCM電投專家";
                                        _telbCust.wSMSTitle_EName = "SCM";
                                        break;
                                    case "SCDN":
                                        _telbCust.wWebsite = _SCDNWebSite;
                                        _telbCust.wSMSTitle_CName = "SCDN";
                                        _telbCust.wSMSTitle_EName = "SCDN";
                                        break;
                                    case "SCPP":
                                        _telbCust.wWebsite = _SCPPWebSite;
                                        _telbCust.wSMSTitle_CName = "SCPP";
                                        _telbCust.wSMSTitle_EName = "SCPP";
                                        break;
                                    default:
                                        _telbCust.wWebsite = _SCMWebSite;
                                        _telbCust.wSMSTitle_CName = "SCM電投專家";
                                        _telbCust.wSMSTitle_EName = "SCM";
                                        break;
                                }

                                if (_telbCust.wAgentCode_Old == _telb_LuckyStar_AgentCode || _telbCust.wAgentCode == _telb_LuckyStar_AgentCode) {
                                    _telbCust.wCageCName = _telbCust.wCageCName.Replace("太陽城", "");
                                    _telbCust.wCageEName = _telbCust.wCageEName.Replace("Suncity", "");
                                    _telbCust.wSMSTitle_CName = "MAG";
                                    _telbCust.wSMSTitle_EName = "MAG";
                                    _telbCust.wWebsite = _magWebSite;
                                } else if (_telbCust.wAgentCode_Old == _telb_Elite_AgentCode || _telbCust.wAgentCode == _telb_Elite_AgentCode) {
                                    _telbCust.wCageCName = _telbCust.wCageCName.Replace("太陽城", "");
                                    _telbCust.wCageEName = _telbCust.wCageEName.Replace("Suncity", "");
                                    _telbCust.wSMSTitle_CName = "ELT";
                                    _telbCust.wSMSTitle_EName = "ELT";
                                    _telbCust.wWebsite = _ELTWebSite;
                                } else if (_telbCust.wAgentCode_Old == _telb_JD_AgentCode || _telbCust.wAgentCode == _telb_JD_AgentCode) {
                                    _telbCust.wCageCName = _telbCust.wCageCName.Replace("太陽城", "");
                                    _telbCust.wCageEName = _telbCust.wCageEName.Replace("Suncity", "");
                                    _telbCust.wSMSTitle_CName = "JD";
                                    _telbCust.wSMSTitle_EName = "JD";
                                    _telbCust.wWebsite = _JDWebSite;
                                }

                                _telbCust.wExtNo = pRt.pExtNo;
                                _telbCust.wTelbCreditAvaliable = _telbCustCredit.wTelbAvailCredit ?? 0;
                                _telbCust.wTelbRolling = pRt.pRolling;
                                _telbCust.wTelbPassword = _symCrpt.Decrypt(_telbCust.wTelbPw ?? "");
                                _telbCust.wTelbShadowPassword = _symCrpt.Decrypt(_telbCust.wTelbShadowLoginPw ?? "");
                                if (_agent.wAgentCode_Old == "JJK9" && _telbCust.wIsTelbPremiumAcc == 'Y') {
                                    _telbCust.wShowRollingAmt = true;
                                } else {
                                    _telbCust.wShowRollingAmt = false;
                                }
                                //_cust.wTelbCreditAvaliable = ObjectContext.spqGetTelbCustCredit(_data.wTelbCustomerID).Select(q => q.wTelbAvailCredit ?? 0).FirstOrDefault();
                                _smsDataObj = _telbCust;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_TELB_EXIT:
                                #region SMS_TELB_EXIT
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_TELB_EXIT.ToString()) {
                                _telbCust = _dc.GetTelbCustomer_ByRowID(pRt.pRowID).FirstOrDefault();
                                _agent = _dc.GetAgent_ByKey(_telbCust.wAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _custlang = LanguageUtils.CountryCodeToLangCode(_telbCust.wTelbWrittenLang);
                                _custWrittenLang = _telbCust.wTelbWrittenLang;
                                _smsEbolaKey = "vwCustomer";
                                _smsEbolaTemplateType = TemplateType.SMS_TELB_EXIT;
                                _smsRecipientType = RecipientType.CUSTOMER;
                                _smsTemplateType = SMSTemplateType.SMS_TELB_EXIT;
                                _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                                _symCrpt.Salt = Lang.wSalt;
                                _rollTran = _dc.GetRollTranDtl(pRt.pRollTranID.ToString()).FirstOrDefault();
                                _telbCust.wCageCName = _dc.GetCompanyLineGrp().Where(q => q.wCompNo == _rollTran.wCompNo && q.wExpireYearMth == "" && q.wLineGrp == "").Select(p => p.wLineGrpCompCName ?? "").FirstOrDefault();
                                _telbCust.wCageEName = _dc.GetCompanyLineGrp().Where(q => q.wCompNo == _rollTran.wCompNo && q.wExpireYearMth == "" && q.wLineGrp == "").Select(p => p.wLineGrpCompEName ?? "").FirstOrDefault();

                                _telbCust.wTelbPassword = _symCrpt.Decrypt(_telbCust.wTelbPw ?? "");
                                _telbCust.wTelbShadowPassword = _symCrpt.Decrypt(_telbCust.wTelbShadowLoginPw ?? "");
                                _telbCust.wTelbCreditAvaliable = _dc.GetTelbCustCredit(_telbCust.wTelbCustomerID).Select(q => q.wTelbAvailCredit ?? 0).FirstOrDefault();

                                //_telbCust.wSMSTitle_CName = "SCM電投專家";
                                //_telbCust.wSMSTitle_EName = "SCM";
                                //_telbCust.wWebsite = _SCMWebSite;

                                //Special handle game operator sms customer id show game operator id 

                                switch (_telbCust.wPlatform) {
                                    case "SCM":
                                        _telbCust.wWebsite = _SCMWebSite;
                                        _telbCust.wSMSTitle_CName = "SCM電投專家";
                                        _telbCust.wSMSTitle_EName = "SCM";
                                        break;
                                    case "SCDN":
                                        _telbCust.wWebsite = _SCDNWebSite;
                                        _telbCust.wSMSTitle_CName = "SCDN";
                                        _telbCust.wSMSTitle_EName = "SCDN";
                                        break;
                                    case "SCPP":
                                        _telbCust.wWebsite = _SCPPWebSite;
                                        _telbCust.wSMSTitle_CName = "SCPP";
                                        _telbCust.wSMSTitle_EName = "SCPP";
                                        break;
                                    default:
                                        _telbCust.wWebsite = _SCMWebSite;
                                        _telbCust.wSMSTitle_CName = "SCM電投專家";
                                        _telbCust.wSMSTitle_EName = "SCM";
                                        break;
                                }

                                if (!string.IsNullOrEmpty(_telbCust.wGameOpUserId)) {
                                    _telbCust.wTelbCustomerNumID = _telbCust.wGameOpUserId;
                                    if (_telbCust.wAgentCode_Old == _telb_LuckyStar_AgentCode || _telbCust.wAgentCode == _telb_LuckyStar_AgentCode) {
                                        _telbCust.wCageCName = _telbCust.wCageCName.Replace("太陽城", "");
                                        _telbCust.wCageEName = _telbCust.wCageEName.Replace("Suncity", "");
                                        _telbCust.wSMSTitle_CName = "MAG";
                                        _telbCust.wSMSTitle_EName = "MAG";
                                        _telbCust.wWebsite = _magWebSite;
                                    } else if (_telbCust.wAgentCode_Old == _telb_Elite_AgentCode || _telbCust.wAgentCode == _telb_Elite_AgentCode) {
                                        _telbCust.wCageCName = _telbCust.wCageCName.Replace("太陽城", "");
                                        _telbCust.wCageEName = _telbCust.wCageEName.Replace("Suncity", "");
                                        _telbCust.wSMSTitle_CName = "ELT";
                                        _telbCust.wSMSTitle_EName = "ELT";
                                        _telbCust.wWebsite = _ELTWebSite;
                                    } else if (_telbCust.wAgentCode_Old == _telb_JD_AgentCode || _telbCust.wAgentCode == _telb_JD_AgentCode) {
                                        _telbCust.wCageCName = _telbCust.wCageCName.Replace("太陽城", "");
                                        _telbCust.wCageEName = _telbCust.wCageEName.Replace("Suncity", "");
                                        _telbCust.wSMSTitle_CName = "JD";
                                        _telbCust.wSMSTitle_EName = "JD";
                                        _telbCust.wWebsite = _JDWebSite;
                                    }
                                }

                                _SMSTelBStart = _telbCust.CastWithPropertyNames<Share.Models.SMS.SMSTelBetStartModel>();
                                _SMSTelBStart.wCapitalAmt = pRt.wCapitalAmt;
                                _SMSTelBStart.wTableCheckOutAmt = pRt.wTableCheckOutAmt;
                                _SMSTelBStart.wWinLossAmt = pRt.wWinLossAmt;
                                _SMSTelBStart.wTelbRolling = _rollTran.wRolling ?? 0;
                                if (_agent.wAgentCode_Old == "JJK9" && _telbCust.wIsTelbPremiumAcc == 'Y') {
                                    _SMSTelBStart.wShowRollingAmt = true;
                                } else {
                                    _SMSTelBStart.wShowRollingAmt = false;
                                }
                                _smsDataObj = _SMSTelBStart;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_TELB_STARTBET:
                                #region SMS_TELB_STARTBET
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_TELB_STARTBET.ToString()) {
                                _telbCust = _dc.GetTelbCustomer_ByRowID(pRt.pRowID).FirstOrDefault();
                                _agent = _dc.GetAgent_ByKey(_telbCust.wAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _custlang = LanguageUtils.CountryCodeToLangCode(_telbCust.wTelbWrittenLang);
                                //_SMSTelDtl.Add(new eSMSTelDtl { wLang = _telbCust.wTelbWrittenLang, wTelNo = _telbCust.wTelbSMS });
                                _smsEbolaKey = "vwCustomer";
                                _smsEbolaTemplateType = TemplateType.SMS_TELB_STARTBET;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsTemplateType = SMSTemplateType.SMS_TELB_STARTBET;
                                _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                                _symCrpt.Salt = Lang.wSalt;
                                _telbCust.wCageCName = _dc.GetCompanyLineGrp().Where(q => q.wCompNo == _telbCust.wCompNo && q.wExpireYearMth == "" && q.wLineGrp == "").Select(p => p.wLineGrpCompCName ?? "").FirstOrDefault();
                                _telbCust.wCageEName = _dc.GetCompanyLineGrp().Where(q => q.wCompNo == _telbCust.wCompNo && q.wExpireYearMth == "" && q.wLineGrp == "").Select(p => p.wLineGrpCompEName ?? "").FirstOrDefault();

                                _telbCust.wTelbPassword = _symCrpt.Decrypt(_telbCust.wTelbPw ?? "");
                                _telbCust.wTelbShadowPassword = _symCrpt.Decrypt(_telbCust.wTelbShadowLoginPw ?? "");
                                _telbCust.wTelbCreditAvaliable = _dc.GetTelbCustCredit(_telbCust.wTelbCustomerID).Select(q => q.wTelbAvailCredit ?? 0).FirstOrDefault();

                                switch (_telbCust.wPlatform) {
                                    case "SCM":
                                        _telbCust.wWebsite = _SCMWebSite;
                                        _telbCust.wSMSTitle_CName = "SCM電投專家";
                                        _telbCust.wSMSTitle_EName = "SCM";
                                        break;
                                    case "SCDN":
                                        _telbCust.wWebsite = _SCDNWebSite;
                                        _telbCust.wSMSTitle_CName = "SCDN";
                                        _telbCust.wSMSTitle_EName = "SCDN";
                                        break;
                                    case "SCPP":
                                        _telbCust.wWebsite = _SCPPWebSite;
                                        _telbCust.wSMSTitle_CName = "SCPP";
                                        _telbCust.wSMSTitle_EName = "SCPP";
                                        break;
                                    default:
                                        _telbCust.wWebsite = _SCMWebSite;
                                        _telbCust.wSMSTitle_CName = "SCM電投專家";
                                        _telbCust.wSMSTitle_EName = "SCM";
                                        break;
                                }

                                _SMSTelBStart = _telbCust.CastWithPropertyNames<Share.Models.SMS.SMSTelBetStartModel>();
                                _SMSTelBStart.wCustName = pRt.wCustName;
                                _SMSTelBStart.wCapitalAmt = pRt.wCapitalAmt;
                                _SMSTelBStart.wGunner = pRt.wGunner;
                                _SMSTelBStart.wBettingTime = pRt.wBettingTime;
                                _smsDataObj = _SMSTelBStart;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_EASYBET_FUNDIN:
                                #region SMS_EASYBET_FUNDIN
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_CAPITAL.ToString()) {
                                _SMSTelebetFundIn = _dc.GetEasyBetFundInOutSMSInfo(pRt.pRowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSTelebetFundInModel>()).FirstOrDefault();

                                _agent = _dc.GetAgent_ByKey(_SMSTelebetFundIn.wAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _smsEbolaKey = "fund";
                                _smsEbolaTemplateType = TemplateType.SMS_EASYBET_FUNDIN;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsTemplateType = SMSTemplateType.SMS_EASYBET_FUNDIN;
                                _SMSTelebetFundIn.wWrittenLang = _agent.wWrittenLang;
                                _smsDataObj = _SMSTelebetFundIn;
                                _easyBetComp = _SMSTelebetFundIn.wCompNo;
                                _globalModel.wGlobalUpdBy = _displayUserIdOnly ? _SMSTelebetFundIn.wUsrId : (_SMSTelebetFundIn.wUsrId + " " + _SMSTelebetFundIn.wUpdByCName);
                                _globalModel.wGlobalAuthBy = _displayUserIdOnly ? _SMSTelebetFundIn.wAuthByUsrId : (_SMSTelebetFundIn.wAuthByUsrId + " " + _SMSTelebetFundIn.wAuthByCName);
                                break;
                            #endregion
                            case SMSTemplateType.SMS_TELB_AGENT_WALLET:
                                #region SMS_TELB_AGENT_WALLET
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_CAPITAL.ToString()) {
                                _SMSTelebetAgentWallet = _dc.GetSMSTelebetAgentWallet(pRt.pCompNo, pRt.pCageCodeIn, pRt.pGuid).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSTelebetAgentWalletModel>()).FirstOrDefault();

                                _agent = _dc.GetAgent_ByKey(_SMSTelebetAgentWallet.wAgentCodeIn).FirstOrDefault();
                                //_lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _lang = "zh-TW";//暫時只需要發給zh-TW，template暫時也只有 zh-TW
                                _smsEbolaKey = "AgentWallet";
                                _smsEbolaTemplateType = TemplateType.SMS_TELB_AGENT_WALLET;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsTemplateType = SMSTemplateType.SMS_TELB_AGENT_WALLET;
                                _smsDataObj = _SMSTelebetAgentWallet;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_SCMV3_TELB_WALLET:
                                #region SMS_SCMV3_TELB_WALLET
                                _SMSTelebetAgentWallet = _dc.SCMv3_GetSMSTelebetWallet(pRt.pCompNo, pRt.pCageCodeIn, pRt.pGuid).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSTelebetAgentWalletModel>()).FirstOrDefault();
                                _agent = _dc.GetAgent_ByKey(_SMSTelebetAgentWallet.wAgentCodeIn).FirstOrDefault();
                                _lang = "zh-TW";//暫時只需要發給zh-TW，template暫時也只有 zh-TW
                                _smsEbolaKey = "TelbWallet";
                                _smsEbolaTemplateType = TemplateType.SMS_SCMV3_TELB_WALLET;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsTemplateType = SMSTemplateType.SMS_SCMV3_TELB_WALLET;
                                _smsDataObj = _SMSTelebetAgentWallet;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_CAPITAL:
                                #region SMS_CAPITAL
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_CAPITAL.ToString()) {
                                _SMSCapitalTran = _dc.GetSMSCapital(pRt.pRowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSCapitalTranModel>()).FirstOrDefault();

                                _agent = _dc.GetAgent_ByKey(_SMSCapitalTran.wAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _smsEbolaKey = "Capital";
                                _smsEbolaTemplateType = TemplateType.SMS_CAPITAL;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsTemplateType = SMSTemplateType.SMS_CAPITAL;
                                _SMSCapitalTran.wWrittenLang = _agent.wWrittenLang;
                                _smsDataObj = _SMSCapitalTran;
                                switch (_SMSCapitalTran.wType) {
                                    case 'M':
                                        _smsType = SMSTemplateType.SMS_CAPITAL_M.ToString();
                                        break;
                                    case 'H':
                                        _smsType = SMSTemplateType.SMS_CAPITAL_H.ToString();
                                        break;
                                    case 'F':
                                        _smsType = SMSTemplateType.SMS_CAPITAL_F.ToString();
                                        break;
                                    case 'C':
                                        _smsType = SMSTemplateType.SMS_CAPITAL_C.ToString();
                                        break;
                                    case 'O':
                                        _smsType = SMSTemplateType.SMS_CAPITAL_O.ToString();
                                        break;
                                    case 'S':
                                        _smsType = SMSTemplateType.SMS_CAPITAL_S.ToString();
                                        break;
                                }

                                _globalModel.wGlobalUpdBy = _displayUserIdOnly ? _SMSCapitalTran.wUsrId : (_SMSCapitalTran.wUsrId + " " + _SMSCapitalTran.wUpdByCName);
                                _globalModel.wGlobalAuthBy = _displayUserIdOnly ? _SMSCapitalTran.wAuthByUsrId : (_SMSCapitalTran.wAuthByUsrId + " " + _SMSCapitalTran.wAuthByCName);
                                break;
                            #endregion
                            case SMSTemplateType.SMS_IOU:
                            case SMSTemplateType.SMS_IOURTN:
                                #region SMS_IOU||SMS_IOURTN
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_IOU || pRt.pSMSType == SMSTemplateType.SMS_IOURTN) {
                                if (pRt.pSMSType == SMSTemplateType.SMS_IOURTN || pRt.wIsVoid == "Y") {
                                    _SMSIOUList = _dc.GetSMSIOU(pRt.pRowIDList.FirstOrDefault(), "").Where(q => q.wRollSource != "HOLD_STORE").Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSIOUModel>()).ToList();

                                    string _iouReturn = "";
                                    foreach (long iouRtnRowID in pRt.pRowIDList) {
                                        _iouReturn = _iouReturn + "," + iouRtnRowID;
                                    }

                                    _SMSIOURefNo = _dc.GetSMSIOURefNo(_iouReturn, "").Where(q => q.wRollSource != "HOLD_STORE").ToList();
                                    string _IOURtnRef = "";
                                    string _IOURemark = "";
                                    foreach (GetSMSIOURefNoResult iouRtn in _SMSIOURefNo) {
                                        _IOURtnRef += iouRtn.wRefNo + "," + iouRtn.wAmount + "," + iouRtn.wPenaltyRtnAmount + "||";
                                        _IOURemark += string.IsNullOrEmpty(_IOURemark) ? iouRtn.wRemark : "\r\n" + iouRtn.wRemark;
                                    }
                                    if (_SMSIOUList.Count() > 0) {
                                        _SMSIOUResult = _SMSIOUList.FirstOrDefault();
                                        if (pRt.wIsVoid == "Y") {
                                            _SMSIOUResult.wIsVoid = "Y";
                                            _smsType = SMSTemplateType.SMS_IOU.ToString();
                                            pRt.pSMSType = SMSTemplateType.SMS_IOU;
                                        }
                                        if (_SMSIOUResult.wTranType.EndsWith("R")) {
                                            _smsType = SMSTemplateType.SMS_IOURTN.ToString();
                                            pRt.pSMSType = SMSTemplateType.SMS_IOURTN;
                                            _SMSIOUResult.wRecordCount = pRt.pRowIDList.Count;
                                            _SMSIOUResult.wRemarkStr = _IOURemark;
                                            _SMSIOUResult.wIOURtnStr = _IOURtnRef;
                                        }
                                    } else
                                        return _rtnSMSList;
                                } else {
                                    _SMSIOUList = _dc.GetSMSIOU(pRt.pRowID, "").Where(q => q.wRollSource != "HOLD_STORE").Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSIOUModel>()).ToList();
                                    if (_SMSIOUList.Count() > 0) {
                                        _SMSIOUResult = _SMSIOUList.FirstOrDefault();
                                    } else
                                        return _rtnSMSList;
                                }

                                _agent = _dc.GetAgent_ByKey(_SMSIOUResult.wAgentCodeIn).FirstOrDefault();

                                // OP#33709
                                _agentCodeDisplay = string.Format("[{0}](rollsmary://{1}) {2}", _agent.wAgentCode_Display, _agent.wAgentCodeIn, _agent.wCName);

                                // 本戶標籤:
                                _agentCreditLabelLst = _dc.GetSMSAgentCreditLabel(_SMSIOUResult.wAgentCodeIn).ToList();
                                if (_agentCreditLabelLst.Count > 0) {
                                    _tmpLabelStr = _agentCodeDisplay + string.Join(", ", _agentCreditLabelLst.Select(s => "<" + s.wTitle + ">"));
                                    _SMSIOUResult.wCreditLabelStr += "\r\n" + _tmpLabelStr;
                                }

                                _agentRelationLst = _dc.GetSMSAgentRelation_Display(_SMSIOUResult.wAgentCodeIn, 'N', _SMSIOUResult.wBorrower).ToList();
                                foreach (GetSMSAgentRelation_DisplayResult agentRelation in _agentRelationLst) {
                                    _agentCodeDisplay = string.Format("[{0}](rollsmary://{1}) {2}", agentRelation.wAgentCode_Display, agentRelation.wAgentCodeIn, agentRelation.wCName);
                                    // 相關戶口:
                                    _SMSIOUResult.wAgentRelateStr += "\r\n" + _agentCodeDisplay;

                                    // 相關戶口標籤:
                                    _agentCreditLabelLst = _dc.GetSMSAgentCreditLabel(agentRelation.wAgentCodeIn).ToList();
                                    if (_agentCreditLabelLst.Count > 0) {
                                        _tmpLabelStr = _agentCodeDisplay + string.Join(", ", _agentCreditLabelLst.Select(s => "<" + s.wTitle + ">"));
                                        _SMSIOUResult.wCreditLabelStr += "\r\n" + _tmpLabelStr;
                                    }
                                }

                                _SMSIOUResult.wIOULst = _dc.GetSMSCentreIOUAmount(pRt.pGuid, _SMSIOUResult.wAgentCodeIn, "", "HOLD_STORE").Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSCentreIOUAmountModel>()).ToList();
                                _AgentLevelLstList = _dc.GetAgentLevelLst_ByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                                _SMSLineIOUOutstanding = _dc.GetSMSLineIOUOutstanding(_SMSIOUResult.wCompNo, _SMSIOUResult.wIOUType, _SMSIOUResult.wType, _SMSIOUResult.wAgentCodeIn, _SMSIOUResult.wCurrCode.ToString(), _SMSIOUResult.wBPlayRefNo, _SMSIOUResult.wRemark, "").ToList();
                                _SMSLineIOUOutstanding = _SMSLineIOUOutstanding.Where(q => q.wGroupType == "UP").OrderByDescending(q => q.wAgentLevel).ToList();

                                _SMSIOUResult.wIsIOUV2 = "N";
                                if (_IS_SMS_IOU_V2 == "Y") {
                                    GetAgentSummaryCredit_UpLvl_V2Result _V2Result = _dc.GetAgentSummaryCredit_UpLvl_V2(_SMSIOUResult.wAgentCodeIn, 'N').Where(q => q.wIsDirectCreditAcc == 'Y').FirstOrDefault();
                                    _SMSIOUResult = SetSMSIOUV2(_SMSIOUResult, _V2Result);
                                }

                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);

                                _SMSAgentFollow = _dc.GetSMSAgentFollow(pRt.pSMSType.ToString(), pRt.pRowID, _agent.wAgentCodeIn, "DEVELOP", "Y").ToList();
                                _agentFollowLst = _SMSAgentFollow.Select(s => s.CastWithPropertyNames<SMSAgentFollowModel>()).ToList();
                                _SMSIOUResult.wSMSAgentFollowList = _agentFollowLst;
                                _SMSIOUResult.wFlowCd = pRt.pFlowCd;
                                _smsEbolaKey = "iou";
                                _smsDataObj = _SMSIOUResult;
                                _smsEbolaTemplateType = TemplateType.SMS_IOU;
                                _smsTemplateType = SMSTemplateType.SMS_IOU;
                                _smsRecipientType = RecipientType.AGENT;
                                _noUplevelFlow = false;
                                if (!string.IsNullOrEmpty(_SMSIOUResult.wBPlayAgentPortionStr)) {
                                    ManageSMSTypeList.Add(SMSTemplateType.SMS_BPLAY_IOU.ToString());
                                }
                                _upLevelKey = "upiou";

                                _globalModel.wGlobalUpdBy = _displayUserIdOnly ? _SMSIOUResult.wUsrId : (_SMSIOUResult.wUsrId + " " + _SMSIOUResult.wUpdByCName);
                                _globalModel.wGlobalAuthBy = _displayUserIdOnly ? _SMSIOUResult.wAuthByUsrId : (_SMSIOUResult.wAuthByUsrId + " " + _SMSIOUResult.wAuthByCName);
                                break;
                            #endregion
                            case SMSTemplateType.SMS_IOURTN_FOREIGN:
                            case SMSTemplateType.SMS_IOURTN_OPERATE:
                            case SMSTemplateType.SMS_IOU_FOREIGN:
                            case SMSTemplateType.SMS_IOU_OPERATE:
                                #region SMS_IOURTN_FOREIGN||SMS_IOURTN_OPERATE||SMS_IOU_FOREIGN||SMS_IOU_OPERATE
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_IOURTN_FOREIGN.ToString() || pRt.pSMSType == SMSTemplateType.SMS_IOURTN_OPERATE.ToString()
                                //            || pRt.pSMSType == SMSTemplateType.SMS_IOU_FOREIGN.ToString() || pRt.pSMSType == SMSTemplateType.SMS_IOU_OPERATE.ToString()) {
                                _SMSIOUList = _dc.GetSMSIOU(pRt.pRowID, ((pRt.pSMSType == SMSTemplateType.SMS_IOU_FOREIGN || (pRt.pSMSType == SMSTemplateType.SMS_IOURTN_FOREIGN)) ? "F" : "Y")).Where(q => q.wRollSource != "HOLD_STORE")
                                                    .Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSIOUModel>()).ToList();
                                if (_SMSIOUList.Count() > 0)
                                    _SMSIOUResult = _SMSIOUList.FirstOrDefault();
                                else
                                    return _rtnSMSList;

                                if (string.IsNullOrEmpty(_SMSIOUResult.wTranType) == false && _SMSIOUResult.wTranType.EndsWith("R")) {
                                    if (pRt.pSMSType == SMSTemplateType.SMS_IOU_FOREIGN) {
                                        pRt.pSMSType = SMSTemplateType.SMS_IOURTN_FOREIGN;
                                    } else {
                                        pRt.pSMSType = SMSTemplateType.SMS_IOURTN_OPERATE;
                                    }

                                    //_SMSIOUList = _dc.GetSMSIOU(pRt.pRowIDList.FirstOrDefault(), "").Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSIOUModel>()).ToList();
                                    string _iouReturn = "";
                                    foreach (long iouRtnRowID in pRt.pRowIDList) {
                                        _iouReturn = _iouReturn + "," + iouRtnRowID;
                                    }

                                    _SMSIOURefNo = _dc.GetSMSIOURefNo(_iouReturn, "F").Where(q => q.wRollSource != "HOLD_STORE").ToList();
                                    string _IOURtnRef = "";
                                    foreach (GetSMSIOURefNoResult iouRtn in _SMSIOURefNo) {
                                        _IOURtnRef += iouRtn.wRefNo + "," + iouRtn.wAmount + "," + iouRtn.wPenaltyRtnAmount + "||";
                                    }

                                    _SMSIOUResult = _SMSIOUList.FirstOrDefault();
                                    _SMSIOUResult.wRecordCount = pRt.pRowIDList.Count;
                                    _SMSIOUResult.wIOURtnStr = _IOURtnRef;
                                }
                                if (pRt.wIsVoid == "Y") {
                                    _SMSIOUResult.wIsVoid = "Y";

                                }

                                _agent = _dc.GetAgent_ByKey(_SMSIOUResult.wAgentCodeIn).FirstOrDefault();

                                // OP#33709
                                _agentCodeDisplay = string.Format("[{0}](rollsmary://{1}) {2}", _agent.wAgentCode_Display, _agent.wAgentCodeIn, _agent.wCName);

                                // 本戶標籤:
                                _agentCreditLabelLst = _dc.GetSMSAgentCreditLabel(_SMSIOUResult.wAgentCodeIn).ToList();
                                if (_agentCreditLabelLst.Count > 0) {
                                    _tmpLabelStr = _agentCodeDisplay + string.Join(", ", _agentCreditLabelLst.Select(s => "<" + s.wTitle + ">"));
                                    _SMSIOUResult.wCreditLabelStr += "\r\n" + _tmpLabelStr;
                                }

                                _agentRelationLst = _dc.GetSMSAgentRelation_Display(_SMSIOUResult.wAgentCodeIn, 'N', _SMSIOUResult.wBorrower).ToList();
                                foreach (GetSMSAgentRelation_DisplayResult agentRelation in _agentRelationLst) {
                                    _agentCodeDisplay = string.Format("[{0}](rollsmary://{1}) {2}", agentRelation.wAgentCode_Display, agentRelation.wAgentCodeIn, agentRelation.wCName);
                                    // 相關戶口:
                                    _SMSIOUResult.wAgentRelateStr += "\r\n" + _agentCodeDisplay;

                                    // 相關戶口標籤:
                                    _agentCreditLabelLst = _dc.GetSMSAgentCreditLabel(agentRelation.wAgentCodeIn).ToList();
                                    if (_agentCreditLabelLst.Count > 0) {
                                        _tmpLabelStr = _agentCodeDisplay + string.Join(", ", _agentCreditLabelLst.Select(s => "<" + s.wTitle + ">"));
                                        _SMSIOUResult.wCreditLabelStr += "\r\n" + _tmpLabelStr;
                                    }
                                }

                                _SMSIOUResult.wIOULst = _dc.GetSMSCentreIOUAmount(pRt.pGuid, _SMSIOUResult.wAgentCodeIn, "", "HOLD_STORE").Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSCentreIOUAmountModel>()).ToList();

                                _AgentLevelLstList = _dc.GetAgentLevelLst_ByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                                _SMSLineIOUOutstanding = _dc.GetSMSLineIOUOutstanding(_SMSIOUResult.wCompNo, _SMSIOUResult.wIOUType, _SMSIOUResult.wType, _SMSIOUResult.wAgentCodeIn, _SMSIOUResult.wCurrCode.ToString(), _SMSIOUResult.wBPlayRefNo, _SMSIOUResult.wRemark, "").ToList();
                                _SMSLineIOUOutstanding = _SMSLineIOUOutstanding.Where(q => q.wGroupType == "UP").OrderByDescending(q => q.wAgentLevel).ToList();

                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);

                                _agentFollowLst = _SMSAgentFollow.Select(s => s.CastWithPropertyNames<SMSAgentFollowModel>()).ToList();
                                _SMSIOUResult.wSMSAgentFollowList = _agentFollowLst;

                                _SMSIOUResult.wIsIOUV2 = "N";
                                if (_IS_SMS_IOU_V2 == "Y") {
                                    GetAgentSummaryCredit_UpLvl_V2Result _V2Result = _dc.GetAgentSummaryCredit_UpLvl_V2(_SMSIOUResult.wAgentCodeIn, 'N').FirstOrDefault();
                                    _SMSIOUResult = SetSMSIOUV2(_SMSIOUResult, _V2Result);
                                }

                                _smsEbolaKey = "iou";
                                _smsDataObj = _SMSIOUResult;
                                _smsEbolaTemplateType = TemplateType.SMS_IOU;
                                _smsTemplateType = SMSTemplateType.SMS_IOU;
                                _smsRecipientType = RecipientType.AGENT;
                                _noUplevelFlow = false;

                                _upLevelKey = "upiou";

                                _globalModel.wGlobalUpdBy = _displayUserIdOnly ? _SMSIOUResult.wUsrId : (_SMSIOUResult.wUsrId + " " + _SMSIOUResult.wUpdByCName);
                                _globalModel.wGlobalAuthBy = _displayUserIdOnly ? _SMSIOUResult.wAuthByUsrId : (_SMSIOUResult.wAuthByUsrId + " " + _SMSIOUResult.wAuthByCName);
                                break;
                            #endregion
                            case SMSTemplateType.SMS_ROLLDAILY:
                                #region SMS_ROLLDAILY
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_ROLLDAILY.ToString()) {
                                SMSRollDailyModel _SMSRolling = null;
                                //轉碼按場日結 - 戶主
                                //公司信息
                                //原始公司信息
                                List<GetCompanyResult> _companyListOrg = _dc.GetCompany(null, Int32.MaxValue, 1, null).ToList();
                                //過濾後的公司信息
                                List<GetCompanyResult> _companyList = new List<GetCompanyResult>();
                                _companyListOrg = _companyListOrg.Where(e => e.wStatus.Equals('A') && e.wRollingSeq.HasValue).OrderBy(e => e.wRollingSeq).ToList();
                                foreach (GetCompanyResult _company in _companyListOrg) {
                                    string[] _aryCurrCode = _company.wCurrCodeAvailable.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                                    _aryCurrCode = _aryCurrCode.Distinct().ToArray();
                                    foreach (var aryCurrCode in _aryCurrCode) {
                                        GetCompanyResult _CompLst = new GetCompanyResult() {
                                            wCName = _company.wCName,
                                            wCompNo = _company.wCompNo,
                                            wCurrCode = aryCurrCode,
                                            wRollingSeq = _company.wRollingSeq
                                        };
                                        //加入過濾的公司信息
                                        _companyList.Add(_CompLst);
                                    }
                                }
                                //查出Agent sms數據
                                List<GetSMSRollingDailyResult> _smsRollingDaily = _dc.GetSMSRollingDaily(pRt.pAgentCodeIn, pRt.pDate).ToList();
                                if (_smsRollingDaily != null && _smsRollingDaily.Count() > 0) {
                                    List<CompanyRollingModel> _crlst = new List<CompanyRollingModel>();
                                    GetSMSRollingDailyResult _rec = _smsRollingDaily.FirstOrDefault();
                                    for (int i = 0; i < _companyList.Count; i++) {
                                        CompanyRollingModel _cr = new CompanyRollingModel();
                                        if (_smsRollingDaily.Where(q => q.wCompNo == _companyList[i].wCompNo && q.wCurrCode == _companyList[i].wCurrCode).Count() > 0) {
                                            var _foundrec = _smsRollingDaily.Where(p => p.wAgentCodeIn.Equals(_rec.wAgentCodeIn) && p.wCompNo == _companyList[i].wCompNo && p.wCurrCode == _companyList[i].wCurrCode);
                                            _cr.wCompCName = _companyList[i].wCName;
                                            _cr.wCurrCode = _foundrec.Select(p => p.wCurrCode).First();
                                            _cr.wDailyTotal = _foundrec.Select(p => p.wDailyTotal.HasValue ? p.wDailyTotal.Value : 0).First();
                                            _cr.wCompRolling = _foundrec.Select(p => p.wCompRolling.HasValue ? p.wCompRolling.Value : 0).First();
                                            _cr.wMthlyTotal = _foundrec.Select(p => p.wMthlyTotal.HasValue ? p.wMthlyTotal.Value : 0).First();

                                        } else {
                                            _cr.wCompCName = _companyList[i].wCName;
                                            _cr.wCurrCode = "";
                                            _cr.wDailyTotal = 0;
                                            _cr.wCompRolling = 0;
                                            _cr.wMthlyTotal = 0;
                                        }
                                        _crlst.Add(_cr);

                                    }
                                    if (_crlst.Count != 0) { //do not add row record if there is no company record
                                        _SMSRolling = new SMSRollDailyModel() {
                                            wAgentCode = _rec.wAgentCode,
                                            wCreateDate = _rec.wCreateDate,
                                            wDailyTotal = _crlst.Sum(p => p.wDailyTotal),
                                            wMthlyTotal = _crlst.Sum(p => p.wMthlyTotal),
                                            wRolling = _crlst
                                        };
                                    }
                                }
                                if (_SMSRolling == null) {
                                    throw new Exception(string.Format("No Data from GetSMSRollingDaily.wAgentCodeIn={0},pData={1}", pRt.pAgentCodeIn, pRt.pDate));
                                }
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                //_lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _lang = "zh-TW";
                                _smsEbolaKey = "Rolling";
                                _smsEbolaTemplateType = TemplateType.SMS_ROLLDAILY;
                                _smsTemplateType = SMSTemplateType.SMS_ROLLDAILY;
                                _smsRecipientType = RecipientType.ROLLING_AGENT;
                                _smsDataObj = _SMSRolling;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_ROLLDAILYSHARE:
                                #region SMS_ROLLDAILYSHARE
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_ROLLDAILYSHARE.ToString()) {
                                //轉碼按場日結 - 股東組
                                Share.Models.SMS.SMSRollDailyShareModel _SMSRollingDaily = null;
                                List<GetSMSRollingDailyShareResult> _smsList = _dc.GetSMSRollingDailyShare(pRt.pAgentCodeIn, pRt.pDate).ToList();
                                if (_smsList.Count() > 0) {
                                    _SMSRollingDaily = _smsList.Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSRollDailyShareModel>()).FirstOrDefault();
                                    _SMSRollingDaily.wCutDate = pRt.pDate;
                                }

                                if (_SMSRollingDaily == null) {
                                    throw new Exception(string.Format("No Data from GetSMSRollingDailyShare.wAgentCodeIn={0},pData={1}", pRt.pAgentCodeIn, pRt.pDate));
                                }
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                //_lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _lang = "zh-TW";
                                _smsEbolaKey = "Rolling";
                                _smsEbolaTemplateType = TemplateType.SMS_ROLLDAILYSHARE;
                                _smsTemplateType = SMSTemplateType.SMS_ROLLDAILYSHARE;
                                _smsRecipientType = RecipientType.ROLLING_AGENT;
                                _smsDataObj = _SMSRollingDaily;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_WELCOME:
                                #region SMS_WELCOME
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_WELCOME.ToString()) {
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                _isEnable_SMS_Welcome_V2 = _dc.GetSysTable_ByItemCode_SMS("IS_ENABLE_SMS_WELCOME_V2").Select(s => s.wValue).FirstOrDefault() ?? "N";
                                Share.Models.SMS.SMSAgentWelcomeModel _SMSAgent = new Share.Models.SMS.SMSAgentWelcomeModel();
                                AcsUtils.CopyClassProperties(_agent, _SMSAgent);
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _smsEbolaKey = "AGENT";
                                _smsEbolaTemplateType = TemplateType.SMS_WELCOME;
                                _smsTemplateType = SMSTemplateType.SMS_WELCOME;
                                _smsRecipientType = RecipientType.AGENT;
                                if (_isEnable_SMS_Welcome_V2 == "Y") {//2018-03-12 R#45388，OP#16177 新開戶及新會籍SMS的 新開戶訊息部分
                                    _smsTemplateType = SMSTemplateType.SMS_WELCOME_V2;
                                    _smsEbolaTemplateType = TemplateType.SMS_WELCOME_V2;
                                } else {
                                    if (_agent.wAgentLevel == 3) {
                                        _smsTemplateType = SMSTemplateType.SMS_WELCOMELVL3;
                                        _smsEbolaTemplateType = TemplateType.SMS_WELCOMELVL3;
                                    } else if (_agent.wLineGrp == "X" || _agent.wLineGrp == "Z") {
                                        _smsTemplateType = SMSTemplateType.SMS_WELCOMEUNDERXZ;
                                        _smsRecipientType = RecipientType.AGENT_XZ;
                                        _smsEbolaTemplateType = TemplateType.SMS_WELCOMEUNDERXZ;
                                    } else {
                                        _smsTemplateType = SMSTemplateType.SMS_WELCOMEUNDER;
                                        _smsEbolaTemplateType = TemplateType.SMS_WELCOMEUNDER;
                                    }
                                    //_smsTemplateType = SMSTemplateType.SMS_WELCOME;
                                    //_smsRecipientType = RecipientType.AGENT_XZ;
                                }

                                _smsDataObj = _SMSAgent;
                                pRt.pRowID = _agent.RowID;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_WELCOME_UPAGENT_NOTICE:
                                #region SMS_WELCOME_UPAGENT_NOTICE
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_WELCOME.ToString()) {
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();

                                _agentCreateInfo = _dc.GetAgentCreateAndFollowUser(pRt.pAgentCodeIn).FirstOrDefault();
                                SMSAgentWelcomeUpNoticeModel _smsAG = new SMSAgentWelcomeUpNoticeModel();
                                List<GetCompanyLineGrpResult> _compLineGrp = _dc.GetCompanyLineGrp().ToList();

                                _smsAG.wAgentCode_Display = _agent.wAgentCode_Display;
                                _smsAG.wAgentCName = _agent.wCName;
                                _smsAG.wAgentEName = _agent.wEName;
                                _smsAG.wCreateDate = _agent.wCreateDate;
                                _smsAG.wCompCName = _compLineGrp.Where(m => m.wCompNo == _agent.wCompNo && (string.IsNullOrEmpty(m.wLineGrp) || m.wLineGrp == _agent.wLineGrp) && string.IsNullOrEmpty(m.wExpireYearMth) && m.wHaveCounter == 1).OrderByDescending(o => o.wLineGrp).Select(s => s.wLineGrpCompCName).FirstOrDefault() ?? "";
                                _smsAG.wCompEName = _compLineGrp.Where(m => m.wCompNo == _agent.wCompNo && (string.IsNullOrEmpty(m.wLineGrp) || m.wLineGrp == _agent.wLineGrp) && string.IsNullOrEmpty(m.wExpireYearMth) && m.wHaveCounter == 1).OrderByDescending(o => o.wLineGrp).Select(s => s.wLineGrpCompEName).FirstOrDefault() ?? "";
                                _smsAG.wSex = _agent.wSex;

                                if (_agentCreateInfo != null) {
                                    _smsAG.wCreateAccUser = _agentCreateInfo.wCreateBy;
                                    _smsAG.wFollowByUser = _agentCreateInfo.wFollowBy;
                                }

                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _smsEbolaKey = "UPAGENT";
                                _smsEbolaTemplateType = TemplateType.SMS_WELCOME_UPAGENT_NOTICE;
                                _smsTemplateType = SMSTemplateType.SMS_WELCOME_UPAGENT_NOTICE;
                                _smsRecipientType = RecipientType.AGENT;

                                _smsDataObj = _smsAG;
                                pRt.pRowID = _agent.RowID;

                                _AgentLevelLstList = _dc.GetAgentLevelLst_ByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                                _SMSLineIOUOutstanding = _dc.GetSMSLineIOUOutstanding(0, "", "", pRt.pAgentCodeIn, "", "", "", "").ToList();
                                _SMSLineIOUOutstanding = _SMSLineIOUOutstanding.Where(q => q.wGroupType == "UP" && q.wAgentCodeIn == _agent.wUpLvlAgentCodeIn)
                                    .OrderByDescending(q => q.wAgentLevel)
                                    .ToList();
                                _noUplevelFlow = false;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_WELCOME_LVL4TO9://2018-03-14 R#45510，OP#16177,新開戶及新會籍SMS,新開戶代理及股東下線（4-9層）
                                #region SMS_WELCOME_LVL4TO9
                                SMSAgentWelcomeLvl4To9Model _smsAgent = new SMSAgentWelcomeLvl4To9Model();
                                GetSMSWELCOME_LVL4TO9Result _smsWelcomeResult = _dc.GetSMSWELCOME_LVL4TO9(pRt.pAgentCodeIn).FirstOrDefault();
                                AcsUtils.CopyClassProperties(_smsWelcomeResult, _smsAgent);
                                _smsEbolaKey = "DownAgent";
                                _smsEbolaTemplateType = TemplateType.SMS_WELCOME_LVL4TO9;
                                _smsTemplateType = SMSTemplateType.SMS_WELCOME_LVL4TO9;
                                _smsRecipientType = RecipientType.MANAGEMENT;

                                _smsDataObj = _smsAgent;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_AGENTUPD:
                                #region SMS_AGENTUPD
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_AGENTUPD.ToString()) {
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                if (_agent.wType == "AUTH") {
                                    GetAgent_ByKeyResult _upAgent = _dc.GetAgent_ByKey(_agent.wUpLvlAgentCodeIn).FirstOrDefault();
                                    pRt.pAgentUpdateModel.wAgentAuthCName = pRt.pAgentUpdateModel.wAgentCName;
                                    pRt.pAgentUpdateModel.wAgentAuthEName = pRt.pAgentUpdateModel.wAgentEName;
                                    pRt.pAgentUpdateModel.wAgentCName = _upAgent.wCName;
                                    pRt.pAgentUpdateModel.wAgentEName = _upAgent.wEName;
                                }
                                _agentupdate = _dc.GetAgentupdateRowID(_agent.RowID).FirstOrDefault();
                                //_agentDtl = 
                                (pRt.pAgentUpdateModel as SMSAgentUpdateModel).wUsrID = _agentupdate.wUsrID;
                                (pRt.pAgentUpdateModel as SMSAgentUpdateModel).wUpdByCName = _displayUserIdOnly ? "" : _agentupdate.wUsrCName;
                                (pRt.pAgentUpdateModel as SMSAgentUpdateModel).wAuthByUsrId = _agentupdate.wAuthID;
                                (pRt.pAgentUpdateModel as SMSAgentUpdateModel).wAuthByCName = _displayUserIdOnly ? "" : _agentupdate.wAuthName;
                                //GetAgentShareGrp有可能會查不到，比如修改授權卡和過數卡時
                                var sharegrp = _dc.GetAgentShareGrp(pRt.pAgentCodeIn).FirstOrDefault();
                                if (_agent.wType == "AUTH")
                                    sharegrp = _dc.GetAgentShareGrp(_agent.wUpLvlAgentCodeIn).FirstOrDefault();
                                (pRt.pAgentUpdateModel as SMSAgentUpdateModel).wAgentLine = sharegrp == null ? "" : sharegrp.wAgentLine;
                                _AgentLevelLstList = _dc.GetAgentLevelLst_ByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                                _SMSLineIOUOutstanding = _dc.GetSMSLineIOUOutstanding(0, "", "", pRt.pAgentCodeIn, "", "", "", "").ToList();
                                _SMSLineIOUOutstanding = _SMSLineIOUOutstanding.Where(q => q.wGroupType == "UP").OrderByDescending(q => q.wAgentLevel).ToList();
                                if (_agent.wType != "AGENT")
                                    _noUplevelFlow = true;
                                else
                                    _noUplevelFlow = false;
                                //AcsUtils.CopyClassProperties(_agent, _SMSAgent);
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _smsEbolaKey = "agentmodify";
                                _smsType = TemplateType.SMS_AGENTUPD.ToString();
                                _smsEbolaTemplateType = TemplateType.SMS_AGENTUPD;
                                _smsTemplateType = SMSTemplateType.SMS_AGENTUPD;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsDataObj = pRt.pAgentUpdateModel;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_AGENTUPD_MANAGE:
                                #region SMS_AGENTUPD_MANAGE
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_AGENTUPD_MANAGE.ToString()) {
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                if (_agent.wType == "AUTH") {
                                    GetAgent_ByKeyResult _upAgent = _dc.GetAgent_ByKey(_agent.wUpLvlAgentCodeIn).FirstOrDefault();
                                    pRt.pAgentUpdateModel.wAgentAuthCName = pRt.pAgentUpdateModel.wAgentCName;
                                    pRt.pAgentUpdateModel.wAgentAuthEName = pRt.pAgentUpdateModel.wAgentEName;
                                    pRt.pAgentUpdateModel.wAgentCName = _upAgent.wCName;
                                    pRt.pAgentUpdateModel.wAgentEName = _upAgent.wEName;
                                }
                                _agentupdate = _dc.GetAgentupdateRowID(_agent.RowID).FirstOrDefault();
                                //_agentDtl = 
                                (pRt.pAgentUpdateModel as SMSAgentUpdateModel).wUsrID = _agentupdate.wUsrID;
                                (pRt.pAgentUpdateModel as SMSAgentUpdateModel).wUpdByCName = _displayUserIdOnly ? "" : _agentupdate.wUsrCName;
                                (pRt.pAgentUpdateModel as SMSAgentUpdateModel).wAuthByUsrId = _agentupdate.wAuthID;
                                (pRt.pAgentUpdateModel as SMSAgentUpdateModel).wAuthByCName = _displayUserIdOnly ? "" : _agentupdate.wAuthName;
                                //GetAgentShareGrp有可能會查不到，比如修改授權卡和過數卡時
                                var sharegrpM = _dc.GetAgentShareGrp(pRt.pAgentCodeIn).FirstOrDefault();
                                if (_agent.wType == "AUTH")
                                    sharegrp = _dc.GetAgentShareGrp(_agent.wUpLvlAgentCodeIn).FirstOrDefault();
                                (pRt.pAgentUpdateModel as SMSAgentUpdateModel).wAgentLine = sharegrpM == null ? "" : sharegrpM.wAgentLine;
                                _AgentLevelLstList = _dc.GetAgentLevelLst_ByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                                _SMSLineIOUOutstanding = _dc.GetSMSLineIOUOutstanding(0, "", "", pRt.pAgentCodeIn, "", "", "", "").ToList();
                                _SMSLineIOUOutstanding = _SMSLineIOUOutstanding.Where(q => q.wGroupType == "UP").OrderByDescending(q => q.wAgentLevel).ToList();
                                //if (_agent.wType != "AGENT")
                                //    _noUplevelFlow = true;
                                //else
                                _noUplevelFlow = true;
                                //AcsUtils.CopyClassProperties(_agent, _SMSAgent);
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _smsEbolaKey = "agentmodify";
                                _smsType = TemplateType.SMS_AGENTUPD_MANAGE.ToString();
                                _smsEbolaTemplateType = TemplateType.SMS_AGENTUPD_MANAGE;
                                _smsTemplateType = SMSTemplateType.SMS_AGENTUPD_MANAGE;
                                _smsRecipientType = RecipientType.MANAGEMENT;
                                _smsDataObj = pRt.pAgentUpdateModel;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_STORE_NEGATIVE:
                                #region SMS_STORE_NEGATIVE
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                _agentupdate = _dc.GetAgentupdateRowID(_agent.RowID).FirstOrDefault();
                                (pRt.pAgentUpdateModel as SMSAgentUpdateModel).wUsrID = _agentupdate.wUsrID;
                                (pRt.pAgentUpdateModel as SMSAgentUpdateModel).wUpdByCName = _displayUserIdOnly ? "" : _agentupdate.wUsrCName;
                                (pRt.pAgentUpdateModel as SMSAgentUpdateModel).wAuthByUsrId = _agentupdate.wAuthID;
                                (pRt.pAgentUpdateModel as SMSAgentUpdateModel).wAuthByCName = _displayUserIdOnly ? "" : _agentupdate.wAuthName;
                                var storeAgentSharegrp = _dc.GetAgentShareGrp(pRt.pAgentCodeIn).FirstOrDefault();
                                (pRt.pAgentUpdateModel as SMSAgentUpdateModel).wAgentLine = storeAgentSharegrp == null ? "" : storeAgentSharegrp.wAgentLine;

                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _smsEbolaKey = "agentmodify";
                                _smsType = TemplateType.SMS_STORE_NEGATIVE.ToString();
                                _smsEbolaTemplateType = TemplateType.SMS_STORE_NEGATIVE;
                                _smsTemplateType = SMSTemplateType.SMS_STORE_NEGATIVE;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsDataObj = pRt.pAgentUpdateModel;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_AGENTTYPE:
                                #region SMS_AGENTTYPE
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_AGENTUPD.ToString()) {
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                var _agentExtupdate = _dc.GetAgentExtUpdate_byAgentCodeIn(pRt.pAgentCodeIn).FirstOrDefault();
                                GetUsr_ByRowIDResult _user = null;

                                if (pRt.pUpdBy != null && pRt.pUpdBy != 0) {
                                    _user = _dc.GetUsr_ByRowID(pRt.pUpdBy).FirstOrDefault();
                                }

                                //_agentDtl = 
                                (pRt.pAgentUpdateModel as SMSAgentUpdateModel).wUsrID = (_user == null) ? _agentExtupdate.wUsrID : _user.wUsrId;
                                (pRt.pAgentUpdateModel as SMSAgentUpdateModel).wUpdByCName = _displayUserIdOnly ? "" : (_user == null) ? _agentExtupdate.wUsrCName : _user.wCName;
                                (pRt.pAgentUpdateModel as SMSAgentUpdateModel).wAuthByUsrId = string.Empty;
                                (pRt.pAgentUpdateModel as SMSAgentUpdateModel).wAuthByCName = string.Empty;

                                (pRt.pAgentUpdateModel as SMSAgentUpdateModel).wAgentCodeIn = pRt.pAgentCodeIn;
                                //GetAgentShareGrp有可能會查不到，比如修改授權卡和過數卡時
                                var agentTypeSharegrp = _dc.GetAgentShareGrp(pRt.pAgentCodeIn).FirstOrDefault();
                                (pRt.pAgentUpdateModel as SMSAgentUpdateModel).wAgentLine = agentTypeSharegrp == null ? "" : agentTypeSharegrp.wAgentLine;
                                _AgentLevelLstList = _dc.GetAgentLevelLst_ByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                                //_SMSLineIOUOutstanding = _dc.GetSMSLineIOUOutstanding(0, "", "", pRt.pAgentCodeIn, "", "", "").ToList();
                                //_SMSLineIOUOutstanding = _SMSLineIOUOutstanding.Where(q => q.wGroupType == "UP").OrderByDescending(q => q.wAgentLevel).ToList();
                                //if (_agent.wType != "AGENT" || pRt.pSMSType == SMSTemplateType.SMS_AGENTTYPE) {
                                //    _noUplevelFlow = true;
                                //    if (pRt.pSMSType == SMSTemplateType.SMS_AGENTTYPE)
                                //        ManageSMSTypeList.Add(SMSTemplateType.SMS_AGENTTYPE.ToString());
                                //} else
                                //    _noUplevelFlow = false;
                                //AcsUtils.CopyClassProperties(_agent, _SMSAgent);
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _smsEbolaKey = "agentmodify";
                                _smsType = TemplateType.SMS_AGENTTYPE.ToString();
                                _smsEbolaTemplateType = TemplateType.SMS_AGENTTYPE;
                                _smsTemplateType = SMSTemplateType.SMS_AGENTTYPE;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsDataObj = pRt.pAgentUpdateModel;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_CREDIT:
                                #region SMS_CREDIT
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_CREDIT.ToString()) {
                                //_ChipTranStore = _dc.GetSMSChip(pRt.pTranRID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.ChipTranStoreModel>()).FirstOrDefault();
                                //GetSMSCreditResult _credit = _dc.GetSMSCredit(pRt.pAgentCodeIn, pRt.pCurrCode).FirstOrDefault();
                                _SMSCredit = _dc.GetSMSCredit(pRt.pAgentCodeIn, pRt.pCurrCode).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSCreditModel>()).FirstOrDefault();
                                _agent = _dc.GetAgent_ByKey(_SMSCredit.wAgentCodeIn).FirstOrDefault();
                                _AgentLevelLstList = _dc.GetAgentLevelLst_ByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                                _SMSLineIOUOutstanding = _dc.GetSMSLineIOUOutstanding(0, "", "", pRt.pAgentCodeIn, "", "", "", "").ToList();
                                _SMSLineIOUOutstanding = _SMSLineIOUOutstanding.Where(q => q.wGroupType == "UP").OrderByDescending(q => q.wAgentLevel).ToList();
                                _SMSCredit.wAgentLine = _dc.GetAgentShareGrp(pRt.pAgentCodeIn).FirstOrDefault().wAgentLine;
                                _noUplevelFlow = false;
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _smsEbolaKey = "credit";
                                _smsEbolaTemplateType = TemplateType.SMS_CREDIT;
                                _smsTemplateType = SMSTemplateType.SMS_CREDIT;
                                _smsRecipientType = RecipientType.AGENT;
                                _SMSCredit.wWrittenLang = _agent.wWrittenLang;
                                _smsDataObj = _SMSCredit;

                                _globalModel.wGlobalUpdBy = _displayUserIdOnly ? _SMSCredit.wUsrID : (_SMSCredit.wUsrID + " " + _SMSCredit.wUpdByCName);
                                _globalModel.wGlobalAuthBy = _displayUserIdOnly ? _SMSCredit.wAuthByUsrId : (_SMSCredit.wAuthByUsrId + " " + _SMSCredit.wAuthByCName);
                                break;
                            #endregion
                            case SMSTemplateType.SMS_CREDIT_PRESET:
                                #region SMS_CREDIT_PRESET
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_CREDIT.ToString()) {
                                //_ChipTranStore = _dc.GetSMSChip(pRt.pTranRID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.ChipTranStoreModel>()).FirstOrDefault();
                                //GetSMSCreditResult _credit = _dc.GetSMSCredit(pRt.pAgentCodeIn, pRt.pCurrCode).FirstOrDefault();
                                _SMSCreditPreset = _dc.GetSMSCreditPreset(pRt.pRowID, pRt.pAgentCodeIn, pRt.pCurrCode).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSCreditPresetModel>()).FirstOrDefault();
                                _agent = _dc.GetAgent_ByKey(_SMSCreditPreset.wAgentCodeIn).FirstOrDefault();
                                _AgentLevelLstList = _dc.GetAgentLevelLst_ByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                                _SMSLineIOUOutstanding = _dc.GetSMSLineIOUOutstanding(0, "", "", pRt.pAgentCodeIn, "", "", "", "").ToList();
                                _SMSLineIOUOutstanding = _SMSLineIOUOutstanding.Where(q => q.wGroupType == "UP").OrderByDescending(q => q.wAgentLevel).ToList();
                                _SMSCreditPreset.wAgentLine = _dc.GetAgentShareGrp(pRt.pAgentCodeIn).FirstOrDefault().wAgentLine;
                                _noUplevelFlow = false;
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _smsEbolaKey = "credit";
                                _smsEbolaTemplateType = TemplateType.SMS_CREDIT_PRESET;
                                _smsTemplateType = SMSTemplateType.SMS_CREDIT_PRESET;
                                _smsRecipientType = RecipientType.AGENT;
                                _SMSCreditPreset.wWrittenLang = _agent.wWrittenLang;
                                _smsDataObj = _SMSCreditPreset;

                                _globalModel.wGlobalUpdBy = _displayUserIdOnly ? _SMSCreditPreset.wUsrID : (_SMSCreditPreset.wUsrID + " " + _SMSCreditPreset.wUpdByCName);
                                _globalModel.wGlobalAuthBy = _displayUserIdOnly ? _SMSCreditPreset.wAuthByUsrId : (_SMSCreditPreset.wAuthByUsrId + " " + _SMSCreditPreset.wAuthByCName);
                                break;
                            #endregion
                            case SMSTemplateType.SMS_CUSTWINLOSS_OPEN:
                            case SMSTemplateType.SMS_SCMV3_CUSTWINLOSS_OPEN:
                                #region SMS_CUSTWINLOSS_OPEN || SMS_CUSTWINLOSS_EXIT || SMS_SCMV3_CUSTWINLOSS_OPEN
                                _CustWinLossLst = _dc.GetSMSCustWinLoss(pRt.pRowID).ToList();
                                if (_CustWinLossLst.Count > 0) {
                                    _SMSAgentFollow = _dc.GetSMSAgentFollow(pRt.pSMSType.ToString(), pRt.pRowID, "", "", "N").ToList();
                                    _SMSAgentAuthBoss = _dc.GetSMSAgentAuth_BOSS(pRt.pRowID, "MDBOSS", "PLACE").ToList();
                                    //_CustWinLoss.wAgentLine = _dc.GetAgentShareGrp(pRt.pAgentCodeIn).FirstOrDefault().wAgentLine;
                                    _dataHeader = _CustWinLossLst.Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSWinLossModel>()).OrderByDescending(o => o.wDate).FirstOrDefault();
                                    if (pRt.pSMSType == SMSTemplateType.SMS_SCMV3_CUSTWINLOSS_OPEN) {
                                        pRt.pAgentCodeIn = _dataHeader.wAgentCodeIn;
                                        pRt.pIsPreStatusAddCap = false;
                                        _dataHeader.wActionType = 'I';
                                        if (pRt.pIsAddCapital == true)
                                            _dataHeader.wActionType = 'U';
                                    }
                                    _dataHeader.wAgentCodeIn = pRt.pAgentCodeIn;
                                    _dataHeader.wIsAddCapital = pRt.pIsAddCapital;
                                    _dataHeader.wIsPreStatusAddCap = pRt.pIsPreStatusAddCap;

                                    if (string.IsNullOrEmpty(pRt.pCageCName)) {
                                        List<GetCageByCompNoLstResult> _cageByCompNoDataLst = _dc.GetCageByCompNoLst(pRt.pCompNo).Where(s => s.wCageCodeIn == pRt.pCageCodeIn).ToList();
                                        if (_cageByCompNoDataLst.Count() > 0) {
                                            pRt.pCageCName = _cageByCompNoDataLst.FirstOrDefault().wCName;
                                            pRt.pCageEName = _cageByCompNoDataLst.FirstOrDefault().wEName;
                                        }
                                    }

                                    _CustWinLossRemarkLst = _dc.GetSMSCustWinLossRemark(pRt.pRowID).ToList();
                                    newCapitalStr = "";
                                    newLeaveStr = "";
                                    foreach (GetSMSCustWinLossRemarkResult custWinLossRemark in _CustWinLossRemarkLst) {
                                        if (custWinLossRemark.wIsAddCapital == 'Y') {
                                            newCapitalStr += (string.IsNullOrEmpty(newCapitalStr) ? "" : " + ") + string.Format(ConstantString.STR_AMT_FORMAT_SMS, custWinLossRemark.wAmt) + ConventRemark(custWinLossRemark.wAmtType, custWinLossRemark.wRemarkType);
                                        } else if (custWinLossRemark.wRemarkType == "LEAVE") {
                                            newLeaveStr += (string.IsNullOrEmpty(newLeaveStr) ? "" : " + ") + ConventRemarkAction(custWinLossRemark.wAction) + string.Format(ConstantString.STR_AMT_FORMAT_SMS, custWinLossRemark.wAmt) + ConventRemark(custWinLossRemark.wAmtType, custWinLossRemark.wRemarkType);
                                        }
                                    }
                                    _dataHeader.wCapitalRemark = newCapitalStr;
                                    _dataHeader.wLeaveRemark = newLeaveStr;
                                    _dataHeader.wPotentialCapitalAmt = pRt.pRolling;
                                    _dataLatest = _CustWinLossLst.Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSWinLossModel>()).OrderByDescending(o => o.wDate).FirstOrDefault();
                                    _dataLatest.wActionType = pRt.wActionType;
                                    _dataHeader.wDataList = _CustWinLossLst.Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSWinLossModel>()).ToList();
                                    foreach (SMSWinLossModel data in _dataHeader.wDataList) {
                                        if (data.wDate == _dataHeader.wDate) {
                                            _CustWinLossRemarkLst = _dc.GetSMSCustWinLossRemark(data.RowID).ToList();
                                            newCapitalStr = "";
                                            newLeaveStr = "";
                                            foreach (GetSMSCustWinLossRemarkResult custWinLossRemark in _CustWinLossRemarkLst) {
                                                if (custWinLossRemark.wIsAddCapital == 'Y') {
                                                    newCapitalStr += (string.IsNullOrEmpty(newCapitalStr) ? "" : " + ") + string.Format(ConstantString.STR_AMT_FORMAT_SMS, custWinLossRemark.wAmt) + ConventRemark(custWinLossRemark.wAmtType, custWinLossRemark.wRemarkType);
                                                } else if (custWinLossRemark.wRemarkType == "LEAVE") {
                                                    newLeaveStr += (string.IsNullOrEmpty(newLeaveStr) ? "" : " + ") + ConventRemarkAction(custWinLossRemark.wAction) + string.Format(ConstantString.STR_AMT_FORMAT_SMS, custWinLossRemark.wAmt) + ConventRemark(custWinLossRemark.wAmtType, custWinLossRemark.wRemarkType);
                                                }
                                            }
                                            data.wCapitalRemark = newCapitalStr;
                                            data.wLeaveRemark = newLeaveStr;
                                        }
                                    }

                                    _dataHeader.wLatestStatus = _dataLatest.wStatus;
                                    if (_dataHeader.wLatestStatus != "O")
                                        _smsType = SMSTemplateType.SMS_CUSTWINLOSS_EXIT.ToString();
                                    if (_dataLatest == null)
                                        _dataLatest = new SMSWinLossModel();
                                    _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();

                                    _SMSAgentIdentityLst = _dc.GetSMSAgentIdentityLst(pRt.pAgentCodeIn, 0).Where(m => m.wValue == "Y").ToList();

                                    string _identityStr = "";
                                    foreach (GetSMSAgentIdentityLstResult identityLst in _SMSAgentIdentityLst) {
                                        _identityStr += (_identityStr == "" ? "" : " ") + "[" + identityLst.wTitle + "]";
                                    }
                                    _dataHeader.wAgentIdentityLstStr = _identityStr;

                                    _smsEbolaKey = "WinLossHeader";
                                    _smsEbolaTemplateType = TemplateType.SMS_CUSTWINLOSS_OPEN;
                                    _smsTemplateType = SMSTemplateType.SMS_CUSTWINLOSS_OPEN;
                                    _smsRecipientType = RecipientType.AGENT;
                                    _dataHeader.wAgentWrittenLang = __Lang.HKG;//_agent.wWrittenLang;
                                    if (_dataHeader.wPotentialSMS == 'Y' || _dataHeader.wPotentialSMS == 'P') {
                                        ManageSMSTypeList.Add(SMSTemplateType.SMS_PLACE_POTENTIAL.ToString());
                                        if (_dataLatest.wAgentType == "AGENT" || _dataLatest.wCRMAgentIdentity == "SEC_GAMBLERS" || _dataLatest.wCRMAgentIdentity == "SEC_AGENT") { //OP10745 系統身份為[二線玩家] / [二線代理] 都發送到 "場館大額(代理)跟蹤" group (group_id "=bw53V")
                                            ManageSMSTypeList.Add(SMSTemplateType.SMS_PLACE_POTENTIAL_AGENT.ToString());
                                            if (pRt.pLocation == "manila" || pRt.pLocation == "philippines")
                                                if (_dataLatest.wPlayType == "TEL" || _dataLatest.wPlayType == "TEL_RM")
                                                    ManageSMSTypeList.Add(SMSTemplateType.SMS_PLACE_POTENTIAL_FOREIGN_TEL.ToString());
                                            //else
                                            //    ManageSMSTypeList.Add(SMSTemplateType.SMS_PLACE_POTENTIAL_FOREIGN_AGENT.ToString());
                                        } else {
                                            ManageSMSTypeList.Add(SMSTemplateType.SMS_PLACE_POTENTIAL_GAMBLERS.ToString());
                                            if (pRt.pLocation == "manila" || pRt.pLocation == "philippines")
                                                if (_dataLatest.wPlayType == "TEL" || _dataLatest.wPlayType == "TEL_RM")
                                                    ManageSMSTypeList.Add(SMSTemplateType.SMS_PLACE_POTENTIAL_FOREIGN_TEL.ToString());
                                            //else
                                            //    ManageSMSTypeList.Add(SMSTemplateType.SMS_PLACE_POTENTIAL_FOREIGN_GAMBLERS.ToString());
                                        }
                                        __roomId = 777;
                                    } else if ((_dataHeader.wPotentialSMS == 'F' || _dataHeader.wPotentialSMS == 'G') &&
                                        (_dataLatest.wCRMAgentIdentity == "GAMBLERS" || _dataLatest.wCRMAgentIdentity == "CREDIT_GAMBLERS")
                                        /*市場部的客人*/) { //OP11668 客人為市場部的客人, 而且系統身份 = 玩家
                                        ManageSMSTypeList.Add(SMSTemplateType.SMS_PLACE_POTENTIAL_GAMBLERS.ToString());
                                        if (pRt.pLocation == "macau") {
                                            ManageSMSTypeList.Add(SMSTemplateType.SMS_GAMBLERS_FOLLOW.ToString());
                                        }
                                        //if (_dataHeader.wLatestStatus != "O" || pRt.wActionType == 'I')
                                        ManageSMSTypeList.Add(_smsType);
                                    } else {
                                        ManageSMSTypeList.Add(_smsType);
                                    }

                                    //OP#12728 馬尼拉現場出碼不需要只限300萬才發
                                    if ((pRt.pLocation == "manila" || pRt.pLocation == "philippines") && (_dataLatest.wPlayType != "TEL" && _dataLatest.wPlayType != "TEL_RM")) {
                                        if (_dataLatest.wAgentType == "AGENT" || _dataLatest.wCRMAgentIdentity == "SEC_GAMBLERS" || _dataLatest.wCRMAgentIdentity == "SEC_AGENT") {
                                            ManageSMSTypeList.Add(SMSTemplateType.SMS_PLACE_POTENTIAL_FOREIGN_AGENT.ToString());
                                        } else {
                                            ManageSMSTypeList.Add(SMSTemplateType.SMS_PLACE_POTENTIAL_FOREIGN_GAMBLERS.ToString());
                                        }
                                    }

                                    //OP#13869 集團首次入場追蹤 - 只顯示市場部線戶口
                                    IsMDDeptOnly = false;
                                    IsMDDeptOnly = _SMSAgentFollow.Where(s => s.wDeptCode == "DEVELOP").Count() == _SMSAgentFollow.Count();

                                    if (_dataHeader.wIsGrpFirst == "Y" && IsMDDeptOnly == true)
                                        ManageSMSTypeList.Add(SMSTemplateType.SMS_PLACE_FIRST);

                                    //OP#16735 SunPeople越南峴港內部訊息優化
                                    if (pRt.pLocation == "vietnam" && (_dataLatest.wPlayType == "TEL" || _dataLatest.wPlayType == "TEL_RM"))
                                        ManageSMSTypeList.Add(SMSTemplateType.SMS_PLACE_LOCATION_TEL.ToString());
                                    else
                                        ManageSMSTypeList.Add(SMSTemplateType.SMS_PLACE_LOCATION.ToString());

                                    //OP#18026
                                    ManageSMSTypeList.Add(SMSTemplateType.SMS_PLACE_VIP + pRt.pLocation.ToUpper());

                                    if (pRt.pLocation != "macau")
                                        ManageSMSTypeList.Add("SMS_FOREIGN_FOLLOW");

                                    ManageSMSTypeList.Add("SMS_CUSTWINLOSS_FOR_AD");

                                    if (pRt.pSMSType == SMSTemplateType.SMS_SCMV3_CUSTWINLOSS_OPEN) {
                                        ManageSMSTypeList = new List<string>();
                                        if (pRt.pLocation == "vietnam" && (_dataLatest.wPlayType == "TEL" || _dataLatest.wPlayType == "TEL_RM"))
                                            ManageSMSTypeList.Add(SMSTemplateType.SMS_PLACE_LOCATION_TEL.ToString());
                                        else //if (pRt.pLocation == "manila" || pRt.pLocation == "philippines")
                                            if (_dataLatest.wPlayType == "TEL" || _dataLatest.wPlayType == "TEL_RM")
                                            ManageSMSTypeList.Add(SMSTemplateType.SMS_PLACE_POTENTIAL_FOREIGN_TEL.ToString());
                                    }

                                    _dataHeader.wPrevStatus = pRt.pPrevStatus;

                                    _dataHeader.wCageCName = pRt.pCageCName;
                                    _dataHeader.wCustWinLossDiffStr = pRt.pCustWinLossDiffStr;

                                    _agentFollowLst = _SMSAgentFollow.Select(s => s.CastWithPropertyNames<SMSAgentFollowModel>()).ToList();
                                    _dataHeader.wSMSAgentFollowList = _agentFollowLst;
                                    _agentAuthLst = _SMSAgentAuthBoss.Select(s => s.CastWithPropertyNames<SMSAgentAuthModel>()).ToList();
                                    _dataHeader.wSMSAgentAuthLst = _agentAuthLst;

                                    _smsDataObj = _dataHeader;

                                    _globalModel.wGlobalUpdBy = _displayUserIdOnly ? ("[" + _dataHeader.wUsrID + "](user://" + _dataHeader.wUsrID + ")") : (_dataHeader.wUsrID + " " + _dataHeader.wUpdByCName + "(user://{" + _dataHeader.wUsrID + "})");
                                    _globalModel.wGlobalAuthBy = "";
                                } else {
                                    return _rtnSMSList; // checked 場面數deleted
                                }
                                break;
                            #endregion
                            case SMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP://場面玩家行程SMS(R#43084,OP#15883)
                                #region SMS_CUSTWINLOSS_GAMBLERS_TRIP
                                _CustWinLossLst = _dc.GetSMSCustWinLoss(pRt.pRowID).ToList();
                                _SMSAgentFollow = _dc.GetSMSAgentFollow(pRt.pSMSType.ToString(), pRt.pRowID, "", "", "N").ToList();
                                _SMSAgentAuthBoss = _dc.GetSMSAgentAuth_BOSS(pRt.pRowID, "MDBOSS", "PLACE").ToList();
                                _tripHeader = _dc.GetSMSCustWinLoss_Gamblers_Trip(pRt.pRowID).ToList().Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSCustWinLossGamblersTripModel>()).FirstOrDefault();
                                //_CustWinLoss.wAgentLine = _dc.GetAgentShareGrp(pRt.pAgentCodeIn).FirstOrDefault().wAgentLine;
                                _dataHeader = _CustWinLossLst.Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSWinLossModel>()).FirstOrDefault();
                                _dataHeader.wAgentCodeIn = pRt.pAgentCodeIn;
                                _dataHeader.wIsAddCapital = pRt.pIsAddCapital;
                                _dataHeader.wIsPreStatusAddCap = pRt.pIsPreStatusAddCap;

                                _CustWinLossRemarkLst = _dc.GetSMSCustWinLossRemark(pRt.pRowID).ToList();
                                newCapitalStr = "";
                                newLeaveStr = "";
                                foreach (GetSMSCustWinLossRemarkResult custWinLossRemark in _CustWinLossRemarkLst) {
                                    if (custWinLossRemark.wIsAddCapital == 'Y') {
                                        newCapitalStr += (string.IsNullOrEmpty(newCapitalStr) ? "" : " + ") + string.Format(ConstantString.STR_AMT_FORMAT_SMS, custWinLossRemark.wAmt) + ConventRemark(custWinLossRemark.wAmtType, custWinLossRemark.wRemarkType);
                                    } else if (custWinLossRemark.wRemarkType == "LEAVE") {
                                        newLeaveStr += (string.IsNullOrEmpty(newLeaveStr) ? "" : " + ") + ConventRemarkAction(custWinLossRemark.wAction) + string.Format(ConstantString.STR_AMT_FORMAT_SMS, custWinLossRemark.wAmt) + ConventRemark(custWinLossRemark.wAmtType, custWinLossRemark.wRemarkType);
                                    }
                                }
                                _dataHeader.wCapitalRemark = newCapitalStr;
                                _dataHeader.wLeaveRemark = newLeaveStr;
                                _dataHeader.wPotentialCapitalAmt = pRt.pRolling;
                                _dataLatest = _CustWinLossLst.Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSWinLossModel>()).OrderByDescending(o => o.wUpdDt).FirstOrDefault();
                                _dataLatest.wActionType = pRt.wActionType;
                                _dataHeader.wDataList = _CustWinLossLst.Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSWinLossModel>()).ToList();
                                foreach (SMSWinLossModel data in _dataHeader.wDataList) {
                                    _CustWinLossRemarkLst = _dc.GetSMSCustWinLossRemark(data.RowID).ToList();
                                    newCapitalStr = "";
                                    newLeaveStr = "";
                                    foreach (GetSMSCustWinLossRemarkResult custWinLossRemark in _CustWinLossRemarkLst) {
                                        if (custWinLossRemark.wIsAddCapital == 'Y') {
                                            newCapitalStr += (string.IsNullOrEmpty(newCapitalStr) ? "" : " + ") + string.Format(ConstantString.STR_AMT_FORMAT_SMS, custWinLossRemark.wAmt) + ConventRemark(custWinLossRemark.wAmtType, custWinLossRemark.wRemarkType);
                                        } else if (custWinLossRemark.wRemarkType == "LEAVE") {
                                            newLeaveStr += (string.IsNullOrEmpty(newLeaveStr) ? "" : " + ") + ConventRemarkAction(custWinLossRemark.wAction) + string.Format(ConstantString.STR_AMT_FORMAT_SMS, custWinLossRemark.wAmt) + ConventRemark(custWinLossRemark.wAmtType, custWinLossRemark.wRemarkType);
                                        }
                                    }
                                    data.wCapitalRemark = newCapitalStr;
                                    data.wLeaveRemark = newLeaveStr;
                                }

                                _dataHeader.wLatestStatus = _dataLatest.wStatus;
                                //if (_dataHeader.wLatestStatus != "O")
                                //    _smsType = SMSTemplateType.SMS_CUSTWINLOSS_EXIT.ToString();
                                if (_dataLatest == null)
                                    _dataLatest = new SMSWinLossModel();
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                _smsEbolaKey = "WinLossHeader";
                                _smsEbolaTemplateType = TemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP;
                                _smsTemplateType = SMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP;
                                _smsRecipientType = RecipientType.MANAGEMENT;
                                _dataHeader.wAgentWrittenLang = __Lang.HKG;//_agent.wWrittenLang;
                                if (_dataHeader.wPotentialSMS == 'Y' || _dataHeader.wPotentialSMS == 'P') {
                                    if (_dataLatest.wAgentType == "AGENT" || _dataLatest.wCRMAgentIdentity == "SEC_GAMBLERS" || _dataLatest.wCRMAgentIdentity == "SEC_AGENT") {

                                    } else {
                                        ManageSMSTypeList.Add(_smsType);//2018-01-31 跟集團玩家數據及形成追蹤（GROUPid: =bw59E的發送條件）
                                    }
                                } else if ((_dataHeader.wPotentialSMS == 'F' || _dataHeader.wPotentialSMS == 'G') &&
                                    (_dataLatest.wCRMAgentIdentity == "GAMBLERS" || _dataLatest.wCRMAgentIdentity == "CREDIT_GAMBLERS")) {
                                    ManageSMSTypeList.Add(_smsType);//2018-01-31 跟集團玩家數據及形成追蹤（GROUPid: =bw59E的發送條件）
                                }

                                ////OP#12728 馬尼拉現場出碼不需要只限300萬才發
                                //if ((pRt.pLocation == "manila" || pRt.pLocation == "philippines") && (_dataLatest.wPlayType != "TEL" && _dataLatest.wPlayType != "TEL_RM")) {
                                //    if (_dataLatest.wAgentType == "AGENT" || _dataLatest.wCRMAgentIdentity == "SEC_GAMBLERS" || _dataLatest.wCRMAgentIdentity == "SEC_AGENT") {
                                //        ManageSMSTypeList.Add(SMSTemplateType.SMS_PLACE_POTENTIAL_FOREIGN_AGENT.ToString());
                                //    } else {
                                //        ManageSMSTypeList.Add(SMSTemplateType.SMS_PLACE_POTENTIAL_FOREIGN_GAMBLERS.ToString());
                                //    }
                                //}

                                //OP#13869 集團首次入場追蹤 - 只顯示市場部線戶口
                                IsMDDeptOnly = false;
                                IsMDDeptOnly = _SMSAgentFollow.Where(s => s.wDeptCode == "DEVELOP").Count() == _SMSAgentFollow.Count();

                                //if (_dataHeader.wIsGrpFirst == "Y" && IsMDDeptOnly == true)
                                //    ManageSMSTypeList.Add(SMSTemplateType.SMS_PLACE_FIRST);

                                ////if (_dataHeader.wLatestStatus != "O" || pRt.wActionType == 'I') //#11697
                                //ManageSMSTypeList.Add(SMSTemplateType.SMS_PLACE_LOCATION.ToString());

                                //if (pRt.pLocation != "macau")
                                //    ManageSMSTypeList.Add("SMS_FOREIGN_FOLLOW");

                                _dataHeader.wPrevStatus = pRt.pPrevStatus;

                                _dataHeader.wCageCName = pRt.pCageCName;
                                _dataHeader.wCustWinLossDiffStr = pRt.pCustWinLossDiffStr;

                                _agentFollowLst = _SMSAgentFollow.Select(s => s.CastWithPropertyNames<SMSAgentFollowModel>()).ToList();
                                _dataHeader.wSMSAgentFollowList = _agentFollowLst;
                                _agentAuthLst = _SMSAgentAuthBoss.Select(s => s.CastWithPropertyNames<SMSAgentAuthModel>()).ToList();
                                _dataHeader.wSMSAgentAuthLst = _agentAuthLst;

                                _smsDataObj = _dataHeader;

                                _globalModel.wGlobalUpdBy = _displayUserIdOnly ? _dataHeader.wUsrID : (_dataHeader.wUsrID + " " + _dataHeader.wUpdByCName);
                                _globalModel.wGlobalAuthBy = "";
                                break;
                            #endregion
                            case SMSTemplateType.SMS_ROLLING_CASH:
                                #region SMS_ROLLING_CASH
                                //} else if (pRt.pSMSType == SMSTemplateType.SMS_ROLLING_CASH.ToString()) {
                                _SMSRollingCash = _dc.GetSMSRollingCash(pRt.pRowID).Select(s => s.CastWithPropertyNames<SMSRollingCashModel>()).FirstOrDefault();
                                
                                _agent = _dc.GetAgent_ByKey(_SMSRollingCash.wAgentcodeIn).FirstOrDefault();
                                //2019-06-19 個人化設定-接收現金開工信息 
                                _CheckInSMSSet = _dc.GetAgentProfileCheckInSMSSet(_SMSRollingCash.wAgentcodeIn).FirstOrDefault();

                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _AgentIOUOutStanding = _dc.GetAgentIOUOutstandingHKD(_SMSRollingCash.wAgentcodeIn).FirstOrDefault();
                                _SMSLineBPlayList = _dc.GetSMSLineBPlay(_SMSRollingCash.wAgentcodeIn, _SMSRollingCash.wBPlayRefNo).ToList();
                                _AgentLevelLstList = _dc.GetAgentLevelLst_ByAgentCodeIn(_SMSRollingCash.wAgentcodeIn).ToList();
                                _SMSLineIOUOutstanding = _dc.GetSMSLineIOUOutstanding(0, "", "", _SMSRollingCash.wAgentcodeIn, "", _SMSRollingCash.wBPlayRefNo, "", "").ToList(); //BPLAYPORTION
                                //Added OrderByDescending(o => o.wIsSameLineGrp) to make other line's agent move to the bottom of the list, so that the wAgentString won't affected by the _smsLevel IDX
                                _SMSLineIOUOutstanding = _SMSLineIOUOutstanding.Where(q => q.wGroupType == "UP").OrderByDescending(q => q.wAgentLevel).OrderByDescending(o => o.wIsSameLineGrp).ToList();
                                _noUplevelFlow = false;
                                _SMSRollingCash.wOutStandingAmt = _AgentIOUOutStanding.wTotOutstandingHKD ?? 0;
                                _SMSRollingCash.wHasIOU = "Y";

                                _SMSRollingCash.wAgentIdentityList = _dc.GetSMSAgentIdentityLst(pRt.pAgentCodeIn, 0).Where(m => m.wValue == "Y").Select(s => "[" + s.wTitle + "]").ToList();

                                _SMSAgentFollow = _dc.GetSMSAgentFollow(pRt.pSMSType.ToString(), 0, pRt.pAgentCodeIn, "", "N").ToList();
                                _agentFollowLst = _SMSAgentFollow.Select(s => s.CastWithPropertyNames<SMSAgentFollowModel>()).ToList();
                                _SMSRollingCash.wSMSAgentFollowList = _agentFollowLst;

                                //if ((_AgentIOUOutStanding.wTotOutstandingHKD ?? 0) > 0) {
                                //    //_SMSLineIOUOutstanding = _dc.GetSMSLineIOUOutstanding(0, "", "", pRt.pAgentCodeIn, "", _SMSRollingCash.wBPlayRefNo, "").ToList();
                                //    //_SMSLineIOUOutstanding = _SMSLineIOUOutstanding.Where(q => q.wGroupType == "UP").OrderByDescending(q => q.wAgentLevel).ToList();

                                //    //_noUplevelFlow = false;
                                //    _SMSRollingCash.wHasIOU = "Y";
                                //} else {
                                //    _SMSRollingCash.wHasIOU = "Y";
                                //}
                                _SMSRollingCash.wAgentLine = _dc.GetAgentShareGrp(_SMSRollingCash.wAgentcodeIn).Select(s => s.wAgentLine).FirstOrDefault() ?? "";
                                _smsEbolaKey = "Rolling";
                                _smsEbolaTemplateType = TemplateType.SMS_ROLLING_CASH;
                                _smsTemplateType = SMSTemplateType.SMS_ROLLING_CASH;
                                _smsRecipientType = RecipientType.AGENT;
                                _SMSRollingCash.wWrittenLang = _agent.wWrittenLang;

                                // 一條龍 Special Handling
                                if (pRt.pRollingCentreCashAmt > 0) {
                                    _SMSRollingCash.wRollingCashAmt = pRt.pRollingCentreCashAmt;
                                } else if (pRt.pRollingCentreCashAmt < 0) {
                                    _SMSRollingCash.wRollingCashRtnAmt = pRt.pRollingCentreCashAmt * -1;
                                }

                                _smsDataObj = _SMSRollingCash;
                                if (_SMSRollingCash.wRollingCashRtnAmt > 0) {
                                    _smsType = SMSTemplateType.SMS_ROLLING_CASH_RTN.ToString();
                                    if (!string.IsNullOrEmpty(_SMSRollingCash.wBPlayAgentPortionStr))
                                        ManageSMSTypeList.Add(SMSTemplateType.SMS_BPLAY_ROLLING_CASH.ToString());
                                } else {
                                    _smsType = SMSTemplateType.SMS_ROLLING_CASH.ToString();
                                    if (!string.IsNullOrEmpty(_SMSRollingCash.wBPlayAgentPortionStr))
                                        ManageSMSTypeList.Add(SMSTemplateType.SMS_BPLAY_ROLLING_CASH_RTN.ToString());
                                }

                                _globalModel.wGlobalUpdBy = _displayUserIdOnly ? _SMSRollingCash.wUsrId : (_SMSRollingCash.wUsrId + " " + _SMSRollingCash.wUsrCName);
                                _globalModel.wGlobalAuthBy = "";
                                break;
                            #endregion
                            case SMSTemplateType.SMS_MONTH_END_SETTLE:
                            case SMSTemplateType.SMS_MONTH_END_SETTLE_CANCEL:
                                #region SMS_MONTH_END_SETTLE||SMS_MONTH_END_SETTLE_CANCEL
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _smsEbolaKey = "Settle";
                                _smsEbolaTemplateType = pRt.pSMSType == SMSTemplateType.SMS_MONTH_END_SETTLE ? TemplateType.SMS_MONTH_END_SETTLE : TemplateType.SMS_MONTH_END_SETTLE_CANCEL;
                                _smsTemplateType = pRt.pSMSType == SMSTemplateType.SMS_MONTH_END_SETTLE ? SMSTemplateType.SMS_MONTH_END_SETTLE : SMSTemplateType.SMS_MONTH_END_SETTLE_CANCEL;
                                _smsRecipientType = RecipientType.AGENT;
                                // pRt.pSMSSettleTranModel.wWrittenLang = _agent.wWrittenLang;
                                //_smsDataObj = pRt.pSMSSettleTranModel;
                                _SettleTran = _dc.GetSettleTranByRowID(pRt.pRowID).Select(s => s.CastWithPropertyNames<SMSSettleTranModel>()).FirstOrDefault();
                                _SettleTranDtlSum = _dc.GetSettleTranDtlSum(_SettleTran.wYearMth, _SettleTran.wSettleTranNo, _SettleTran.wAgentCodeIn, _SettleTran.wLocationGrp, _SettleTran.wLineGrp, "N", "H_Paid").ToList();
                                _commStr = "";
                                if (_SettleTranDtlSum.Any()) {
                                    foreach (var item in _SettleTranDtlSum.OrderBy(q => q.wCurrCode).GroupBy(x => x.wCurrCode).Select(x => new { group = x.Key }).ToList()) {
                                        _commStr = _commStr + item.group + "," + ((_SettleTranDtlSum.Where(q => q.wCurrCode == item.group).Sum(q => q.wComm))).ToString() + "||";
                                    }
                                }

                                _SettleTran.wWrittenLang = _agent.wWrittenLang;
                                _SettleTran.wCageCName = pRt.pCageCName;
                                _SettleTran.wCageEName = pRt.pCageEName;
                                _SettleTran.wCommStr = _commStr;
                                _smsDataObj = _SettleTran;

                                _globalModel.wGlobalUpdBy = _displayUserIdOnly ? _SettleTran.wPaidByUsrId : (_SettleTran.wPaidByUsrId + " " + _SettleTran.wPaidByCName);
                                _globalModel.wGlobalAuthBy = "";
                                break;
                            #endregion
                            case SMSTemplateType.SMS_MONTH_END_SETTLE_COMPLEX:
                            case SMSTemplateType.SMS_MONTH_END_SETTLE_CANCEL_COMPLEX:
                                #region SMS_MONTH_END_SETTLE_COMPLEX||SMS_MONTH_END_SETTLE_CANCEL_COMPLEX
                                bool _hasH_PaidRewards = false;
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _smsEbolaKey = "Settle";
                                _smsEbolaTemplateType = pRt.pSMSType == SMSTemplateType.SMS_MONTH_END_SETTLE_COMPLEX ? TemplateType.SMS_MONTH_END_SETTLE_COMPLEX : TemplateType.SMS_MONTH_END_SETTLE_CANCEL_COMPLEX;
                                _smsTemplateType = pRt.pSMSType == SMSTemplateType.SMS_MONTH_END_SETTLE_COMPLEX ? SMSTemplateType.SMS_MONTH_END_SETTLE_COMPLEX : SMSTemplateType.SMS_MONTH_END_SETTLE_CANCEL_COMPLEX;
                                _smsRecipientType = RecipientType.AGENT;
                                // pRt.pSMSSettleTranModel.wWrittenLang = _agent.wWrittenLang;
                                //_smsDataObj = pRt.pSMSSettleTranModel;

                                if (pRt.pSMSType == SMSTemplateType.SMS_MONTH_END_SETTLE_CANCEL_COMPLEX)
                                    _SettleTranComplex = _dc.GetSMSSettleTranByGuid(pRt.pGuid).Where(s => s.wStatus == 'X').Select(s => s.CastWithPropertyNames<SMSSettleTranComplexModel>()).FirstOrDefault();
                                else
                                    _SettleTranComplex = _dc.GetSMSSettleTranByGuid(pRt.pGuid).Select(s => s.CastWithPropertyNames<SMSSettleTranComplexModel>()).FirstOrDefault();

                                _ComplexCommSummaryByGuid = _dc.GetComplexCommSummaryByGuid(pRt.pGuid).ToList();
                                _commStr = "";

                                foreach (var item in _ComplexCommSummaryByGuid.OrderBy(o => o.wLocation).ThenBy(o => o.wCurrCode)) {
                                    if (item.wTranType == "H_Paid")
                                        _commStr += "||" + item.wCurrCode + "," + item.wComm + "," + item.wLocationCName + "," + item.wLocation;
                                    else if (item.wTranType == "H_Paid_Rewards")
                                        _hasH_PaidRewards = true;
                                }

                                _SettleTranComplex.wWrittenLang = _agent.wWrittenLang;
                                _SettleTranComplex.wCageCName = pRt.pCageCName;
                                _SettleTranComplex.wCageEName = pRt.pCageEName;
                                _SettleTranComplex.wCommStr = _commStr;
                                _SettleTranComplex.wChipBalanceStr = _dc.GetSMSChipBalance(_SettleTranComplex.wAgentCodeIn).FirstOrDefault().wChipBalance;
                                _smsDataObj = _SettleTranComplex;

                                _globalModel.wGlobalUpdBy = _displayUserIdOnly ? _SettleTranComplex.wPaidByUsrId : (_SettleTranComplex.wPaidByUsrId + " " + _SettleTranComplex.wPaidByCName);
                                _globalModel.wGlobalAuthBy = _displayUserIdOnly ? _SettleTranComplex.wAuthByUsrId : (_SettleTranComplex.wAuthByUsrId + " " + _SettleTranComplex.wAuthByCName);

                                if (_hasH_PaidRewards) {
                                    SetTransferSMSRt _tmpRt = pRt;
                                    _tmpRt.pSMSType = pRt.pSMSType == SMSTemplateType.SMS_MONTH_END_SETTLE_COMPLEX ? SMSTemplateType.SMS_MONTH_END_SETTLE_REWARDS : SMSTemplateType.SMS_MONTH_END_SETTLE_CANCEL_REWARDS;
                                    _rtnSMSList = SetTransferSMS(_tmpRt, ref pMsg);
                                }
                                break;
                            #endregion
                            case SMSTemplateType.SMS_MONTH_END_SETTLE_REWARDS:
                            case SMSTemplateType.SMS_MONTH_END_SETTLE_CANCEL_REWARDS:
                                #region SMS_MONTH_END_SETTLE_REWARDS||SMS_MONTH_END_SETTLE_CANCEL_REWARDS
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _smsEbolaKey = "Settle";
                                _smsEbolaTemplateType = pRt.pSMSType == SMSTemplateType.SMS_MONTH_END_SETTLE_REWARDS ? TemplateType.SMS_MONTH_END_SETTLE_REWARDS : TemplateType.SMS_MONTH_END_SETTLE_CANCEL_REWARDS;
                                _smsTemplateType = pRt.pSMSType == SMSTemplateType.SMS_MONTH_END_SETTLE_REWARDS ? SMSTemplateType.SMS_MONTH_END_SETTLE_REWARDS : SMSTemplateType.SMS_MONTH_END_SETTLE_CANCEL_REWARDS;
                                _smsRecipientType = RecipientType.AGENT;
                                // pRt.pSMSSettleTranModel.wWrittenLang = _agent.wWrittenLang;
                                //_smsDataObj = pRt.pSMSSettleTranModel;

                                if (pRt.pSMSType == SMSTemplateType.SMS_MONTH_END_SETTLE_CANCEL_REWARDS)
                                    _SettleTranComplex = _dc.GetSMSSettleTranByGuid(pRt.pGuid).Where(s => s.wStatus == 'X').Select(s => s.CastWithPropertyNames<SMSSettleTranComplexModel>()).FirstOrDefault();
                                else
                                    _SettleTranComplex = _dc.GetSMSSettleTranByGuid(pRt.pGuid).Select(s => s.CastWithPropertyNames<SMSSettleTranComplexModel>()).FirstOrDefault();

                                _ComplexCommSummaryByGuid = _dc.GetComplexCommSummaryByGuid(pRt.pGuid).ToList();
                                _commStr = "";

                                foreach (var item in _ComplexCommSummaryByGuid.OrderBy(o => o.wLocation).ThenBy(o => o.wCurrCode)) {
                                    if (item.wTranType == "H_Paid_Rewards")
                                        _commStr += "||" + item.wCurrCode + "," + item.wComm + "," + item.wLocationCName + "," + item.wLocation;
                                }

                                _SettleTranComplex.wWrittenLang = _agent.wWrittenLang;
                                _SettleTranComplex.wCageCName = pRt.pCageCName;
                                _SettleTranComplex.wCageEName = pRt.pCageEName;
                                _SettleTranComplex.wCommStr = _commStr;
                                _SettleTranComplex.wChipBalanceStr = _dc.GetSMSChipBalance(_SettleTranComplex.wAgentCodeIn).FirstOrDefault().wChipBalance;
                                _smsDataObj = _SettleTranComplex;

                                _globalModel.wGlobalUpdBy = _displayUserIdOnly ? _SettleTranComplex.wPaidByUsrId : (_SettleTranComplex.wPaidByUsrId + " " + _SettleTranComplex.wPaidByCName);
                                _globalModel.wGlobalAuthBy = _displayUserIdOnly ? _SettleTranComplex.wAuthByUsrId : (_SettleTranComplex.wAuthByUsrId + " " + _SettleTranComplex.wAuthByCName);
                                break;
                            #endregion
                            case SMSTemplateType.SMS_SETTLE_TRAN_INSTANT:
                            case SMSTemplateType.SMS_SETTLE_TRAN_INSTANT_CANCEL:
                            case SMSTemplateType.SMS_SETTLE_TRAN_INSTANT_TO:
                            case SMSTemplateType.SMS_SETTLE_TRAN_INSTANT_CANCEL_TO:
                                #region SMS_SETTLE_TRAN_INSTANT||SMS_SETTLE_TRAN_INSTANT_TO
                                _SMSSettleTranInstant = _dc.GetSMSSettleTranInstant(pRt.pSettleTranNo).Select(s => s.CastWithPropertyNames<SMSSettleTranInstantModel>()).FirstOrDefault();

                                if (pRt.pSMSType == SMSTemplateType.SMS_SETTLE_TRAN_INSTANT_TO || pRt.pSMSType == SMSTemplateType.SMS_SETTLE_TRAN_INSTANT_CANCEL_TO) {
                                    _SMSSettleTranInstant.wIsInstantTo = "Y";
                                    _agent = _dc.GetAgent_ByKey(_SMSSettleTranInstant.wToAgentCodeIn).FirstOrDefault();
                                } else {
                                    _SMSSettleTranInstant.wIsInstantTo = "N";
                                    _agent = _dc.GetAgent_ByKey(_SMSSettleTranInstant.wAgentCodeIn).FirstOrDefault();
                                }

                                _SMSSettleTranInstant.wAgentCode_Display = _agent.wAgentCode_Display;
                                _SMSSettleTranInstant.wAgentCName = _agent.wCName;
                                _SMSSettleTranInstant.wAgentNickName = _agent.wNickName;


                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _smsEbolaKey = "SettleInstant";
                                _smsEbolaTemplateType = pRt.pSMSType == SMSTemplateType.SMS_SETTLE_TRAN_INSTANT || pRt.pSMSType == SMSTemplateType.SMS_SETTLE_TRAN_INSTANT_TO ?
                                                        TemplateType.SMS_SETTLE_TRAN_INSTANT : TemplateType.SMS_SETTLE_TRAN_INSTANT_CANCEL;
                                _smsTemplateType = pRt.pSMSType == SMSTemplateType.SMS_SETTLE_TRAN_INSTANT || pRt.pSMSType == SMSTemplateType.SMS_SETTLE_TRAN_INSTANT_TO ?
                                                        SMSTemplateType.SMS_SETTLE_TRAN_INSTANT : SMSTemplateType.SMS_SETTLE_TRAN_INSTANT_CANCEL;
                                _smsRecipientType = RecipientType.AGENT;
                                _SMSSettleTranInstant.wWrittenLang = _agent.wWrittenLang;
                                _SMSSettleTranInstant.wCageCName = pRt.pCageCName;
                                _SMSSettleTranInstant.wCageEName = pRt.pCageEName;
                                _smsDataObj = _SMSSettleTranInstant;

                                _globalModel.wGlobalUpdBy = _displayUserIdOnly ? _SMSSettleTranInstant.wPaidByUsrId : (_SMSSettleTranInstant.wPaidByUsrId + " " + _SMSSettleTranInstant.wPaidByCName);
                                _globalModel.wGlobalAuthBy = _displayUserIdOnly ? _SMSSettleTranInstant.wAuthByUsrId : (_SMSSettleTranInstant.wAuthByUsrId + " " + _SMSSettleTranInstant.wAuthByCName);

                                //OP#44563 現金客實時回贈即出佣金 即出訊息
                                if (pRt.pSMSType == SMSTemplateType.SMS_SETTLE_TRAN_INSTANT && _SMSSettleTranInstant.wIsCashCust == "Y") {
                                    ManageSMSTypeList.Add(_smsType);
                                    _SMSAgentFollow = _dc.GetSMSAgentFollow(pRt.pSMSType.ToString(), pRt.pRowID, _agent.wAgentCodeIn, "DEVELOP", "Y").ToList();
                                    _agentFollowLst = _SMSAgentFollow.Select(s => s.CastWithPropertyNames<SMSAgentFollowModel>()).ToList();
                                    _SMSSettleTranInstant.wSMSAgentFollowList = _agentFollowLst;
                                }

                                break;
                            #endregion
                            case SMSTemplateType.SMS_FOREIGN_OPEN:
                            case SMSTemplateType.SMS_FOREIGN_OPENCONT:
                            case SMSTemplateType.SMS_FOREIGN_CLOSE:
                            case SMSTemplateType.SMS_FOREIGN_CLOSECONT:
                            case SMSTemplateType.SMS_FOREIGN_ADDCAPITAL:
                            case SMSTemplateType.SMS_FOREIGN_SETTLE_CU:
                            case SMSTemplateType.SMS_FOREIGN_OPENCONTADDCAPITAL:
                                #region SMS_FOREIGN_OPEN || SMS_FOREIGN_OPENCONT || SMS_FOREIGN_CLOSE || SMS_FOREIGN_CLOSECONT || SMS_FOREIGN_ADDCAPITAL || SMS_FOREIGN_SETTLE_CU || SMS_FOREIGN_OPENCONTADDCAPITAL
                                _ForeignCustStatus = _dc.GetSMSForeignCustStatus(pRt.pRowID).Select(s => s.CastWithPropertyNames<SMSForeignCustStatusModel>()).FirstOrDefault();
                                _ForeignShareTelLst = _dc.GetSMSForeignShareTelLst(pRt.pRowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSForeignShareTelModel>()).ToList();
                                _ForeignCustStatus.wForeignTranDtlLst = _dc.GetSMSForeignTranDtlList(pRt.pRowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSForeignTranDtlModel>()).ToList();
                                _agent = _dc.GetAgent_ByKey(_ForeignCustStatus.wAgentCodeIn).FirstOrDefault();
                                _SMSAgentAuthBoss = _dc.GetSMSAgentAuth_BOSS(pRt.pRowID, "MDBOSS", "FOREIGN").ToList();

                                _smsEbolaKey = "fogstatus";
                                _AgentLevelLstList = _dc.GetAgentLevelLst_ByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                                _SMSLineIOUOutstanding = _dc.GetSMSLineIOUOutstanding(0, "", "", pRt.pAgentCodeIn, "", "", "", "").ToList();
                                _SMSLineIOUOutstanding = _SMSLineIOUOutstanding.Where(q => q.wGroupType == "UP").OrderByDescending(q => q.wAgentLevel).ToList();
                                _noUplevelFlow = false;
                                _ForeignCustStatus.wResend = pRt.pResend;

                                switch (pRt.pSMSType) {
                                    case SMSTemplateType.SMS_FOREIGN_OPEN:
                                        _smsEbolaTemplateType = TemplateType.SMS_FOREIGN_OPEN;
                                        _smsTemplateType = SMSTemplateType.SMS_FOREIGN_OPEN;
                                        break;
                                    case SMSTemplateType.SMS_FOREIGN_OPENCONT:
                                        _smsEbolaTemplateType = TemplateType.SMS_FOREIGN_OPENCONT;
                                        _smsTemplateType = SMSTemplateType.SMS_FOREIGN_OPENCONT;
                                        break;
                                    case SMSTemplateType.SMS_FOREIGN_CLOSE:
                                        _smsEbolaTemplateType = TemplateType.SMS_FOREIGN_CLOSE;
                                        _smsTemplateType = SMSTemplateType.SMS_FOREIGN_CLOSE;
                                        break;
                                    case SMSTemplateType.SMS_FOREIGN_CLOSECONT:
                                        _smsEbolaTemplateType = TemplateType.SMS_FOREIGN_CLOSECONT;
                                        _smsTemplateType = SMSTemplateType.SMS_FOREIGN_CLOSECONT;
                                        break;
                                    case SMSTemplateType.SMS_FOREIGN_ADDCAPITAL:
                                        _smsEbolaTemplateType = TemplateType.SMS_FOREIGN_ADDCAPITAL;
                                        _smsTemplateType = SMSTemplateType.SMS_FOREIGN_ADDCAPITAL;
                                        break;
                                    case SMSTemplateType.SMS_FOREIGN_SETTLE_CU:
                                        _smsEbolaTemplateType = TemplateType.SMS_FOREIGN_SETTLE_CU;
                                        _smsTemplateType = SMSTemplateType.SMS_FOREIGN_SETTLE_CU;
                                        break;
                                    case SMSTemplateType.SMS_FOREIGN_OPENCONTADDCAPITAL:
                                        _smsEbolaTemplateType = TemplateType.SMS_FOREIGN_OPENCONTADDCAPITAL;
                                        _smsTemplateType = SMSTemplateType.SMS_FOREIGN_OPENCONTADDCAPITAL;
                                        break;
                                }

                                _smsRecipientType = RecipientType.AGENT;
                                _smsDataObj = _ForeignCustStatus;

                                //_globalModel.wGlobalUpdBy = _displayUserIdOnly ? _ForeignCustStatus.wUsrId : (_ForeignCustStatus.wUsrId + " " + _ForeignCustStatus.wUpdByCName);
                                //_globalModel.wGlobalAuthBy = _displayUserIdOnly ? _ForeignCustStatus.wAuthByUsrId : (_ForeignCustStatus.wAuthByUsrId + " " + _ForeignCustStatus.wAuthByCName);
                                break;
                            #endregion
                            case SMSTemplateType.SMS_ONETIME_PW:
                                #region SMS_ONETIME_PW
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                if (_agent == null)
                                    _agent = new GetAgent_ByKeyResult();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent == null ? "CHN" : _agent.wWrittenLang);
                                _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = pRt.pTelNo });
                                _oneTimePWModel = new SMSOneTimePWModel();
                                _oneTimePWModel.wAgentCName = _agent.wCName;
                                _oneTimePWModel.wAgentCode = _agent.wAgentCode;
                                _oneTimePWModel.wAgentCodeIn = _agent.wAgentCodeIn;
                                _oneTimePWModel.wAgentEName = _agent.wEName;
                                _oneTimePWModel.wCurDateTime = DateTime.UtcNow.AddHours(8);
                                _oneTimePWModel.wOneTimePassword = pRt.pResult;
                                if (pRt.pRowID.ToString().Length > 8) {
                                    _oneTimePWModel.wRequestID = pRt.pRowID.ToString().Substring(pRt.pRowID.ToString().Length - 8, 8);
                                } else
                                    _oneTimePWModel.wRequestID = pRt.pRowID.ToString();

                                _smsEbolaKey = "onetime";
                                _smsEbolaTemplateType = TemplateType.SMS_ONETIME_PW;
                                _smsTemplateType = SMSTemplateType.SMS_ONETIME_PW;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsDataObj = _oneTimePWModel;
                                break;
                            #endregion
                            //}
                            case SMSTemplateType.SMS_FIRST_ROLL_FOLLOW:
                                #region SMS_FIRST_ROLL_FOLLOW
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                _firstrollModel = pRt.pSMSFirstRollFollowModel;

                                _smsEbolaKey = "firstroll";
                                _smsEbolaTemplateType = TemplateType.SMS_FIRST_ROLL_FOLLOW;
                                _smsTemplateType = SMSTemplateType.SMS_FIRST_ROLL_FOLLOW;
                                _smsRecipientType = RecipientType.MANAGEMENT;
                                _smsDataObj = _firstrollModel;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_AGENT_FOLLOW_UPD:
                                #region SMS_AGENT_FOLLOW_UPD
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                _agentfollowupd = pRt.pSMSAgentFollowUpdModel;

                                _agentfollowupd.wAgentCode_Display = _agent.wAgentCode_Display;
                                _agentfollowupd.wAgentCName = _agent.wCName;
                                _agentfollowupd.wAgentType = _agent.wAgentType; // "<wtxtAgentType_" + (string.IsNullOrEmpty(_agent.wAgentType) ? "GAMBLERS" : _agent.wAgentType) + ">";
                                _agentfollowupd.wNickName = _agent.wNickName;

                                if (_agentfollowupd.wType == Lang.txtSMSAGENTFOLLOWUPD_DEL && string.IsNullOrEmpty(_agentfollowupd.wContent)) {
                                    var _content = _dc.GetSMSAccountStructure(pRt.pAgentCodeIn).FirstOrDefault();
                                    _agentfollowupd.wContent = _content != null ? _content.wGroupName : "";
                                }

                                _smsEbolaKey = "FollowUpd";
                                _smsEbolaTemplateType = TemplateType.SMS_AGENT_FOLLOW_UPD;
                                _smsTemplateType = SMSTemplateType.SMS_AGENT_FOLLOW_UPD;
                                _smsRecipientType = RecipientType.MANAGEMENT;
                                _smsDataObj = _agentfollowupd;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_SPECIAL_AGENT_CATEGORY://2018-03-06 R#44920,OP#16849 系統-->特批營運B數戶口設定管理，加/減戶口后需要發送SMS
                                _specialAgentCategoryModel = pRt.pSMSSpecialAgentCategoryModel;
                                GetUsr_ByRowIDResult _updbyResult = new GetUsr_ByRowIDResult();
                                _updbyResult = _dc.GetUsr_ByRowID(pRt.pUpdBy).FirstOrDefault();
                                _specialAgentCategoryModel.wUpdByCName = _updbyResult == null ? string.Empty : _updbyResult.wCName;
                                _specialAgentCategoryModel.wUpdByUsrId = _updbyResult == null ? string.Empty : _updbyResult.wUsrId;
                                _smsEbolaKey = "SpecialAgentCategory";
                                _smsEbolaTemplateType = TemplateType.SMS_SPECIAL_AGENT_CATEGORY;
                                _smsTemplateType = SMSTemplateType.SMS_SPECIAL_AGENT_CATEGORY;
                                _smsRecipientType = RecipientType.MANAGEMENT;

                                _smsDataObj = _specialAgentCategoryModel;
                                break;
                            case SMSTemplateType.SMS_INTRODUCE_FOLLOWSTAFF:
                                #region SMS_INTRODUCE_FOLLOWSTAFF
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                _introduceFollowStaffModel = _dc.GetSMSIntroduceFollowStaff(pRt.pAgentCodeIn).Select(s => s.CastWithPropertyNames<SMSIntroduceFollowStaffModel>()).FirstOrDefault();

                                _smsEbolaKey = "IntroduceFollowStaff";
                                switch (pRt.pResult) {
                                    case "SMS_INTRODUCE_FOLLOWSTAFF_AGNET_LVL3":
                                        _smsEbolaTemplateType = TemplateType.SMS_INTRODUCE_FOLLOWSTAFF_AGNET_LVL3;
                                        _smsTemplateType = SMSTemplateType.SMS_INTRODUCE_FOLLOWSTAFF_AGNET_LVL3;
                                        break;
                                    case "SMS_INTRODUCE_FOLLOWSTAFF_AGNET_LVL4TO9":
                                        _smsEbolaTemplateType = TemplateType.SMS_INTRODUCE_FOLLOWSTAFF_AGNET_LVL4TO9;
                                        _smsTemplateType = SMSTemplateType.SMS_INTRODUCE_FOLLOWSTAFF_AGNET_LVL4TO9;
                                        break;
                                    case "SMS_INTRODUCE_FOLLOWSTAFF_GAMBLERS_LVL3":
                                        _smsEbolaTemplateType = TemplateType.SMS_INTRODUCE_FOLLOWSTAFF_GAMBLERS_LVL3;
                                        _smsTemplateType = SMSTemplateType.SMS_INTRODUCE_FOLLOWSTAFF_GAMBLERS_LVL3;
                                        break;
                                    default://大部分情況下應該都是4-9層的，所以用於默認
                                        _smsEbolaTemplateType = TemplateType.SMS_INTRODUCE_FOLLOWSTAFF_AGNET_LVL4TO9;
                                        _smsTemplateType = SMSTemplateType.SMS_INTRODUCE_FOLLOWSTAFF_AGNET_LVL4TO9;
                                        break;
                                }

                                _smsRecipientType = RecipientType.AGENT;
                                _smsDataObj = _introduceFollowStaffModel;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_MD_TRIP:
                            case SMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2:
                                #region SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2 

                                var _thisWinLoss = new GetSMSCustWinLossTripResult();

                                if (string.IsNullOrEmpty(pRt.pSMSRecoveryModel?.wJsonContent)) { // Normal Flow
                                    _CustWinLossTripLst = _dc.GetSMSCustWinLossTrip(pRt.pRowID, pRt.pTripTableName, pRt.pSMSType, ref _TripRid).ToList();
                                    if (_CustWinLossTripLst == null || _CustWinLossTripLst.Count == 0) {
                                        return _rtnSMSList;
                                    }

                                    _SMSAgentAuthBoss = _dc.GetSMSAgentAuth_BOSS(pRt.pRowID, "MDBOSS", pRt.pTripTableName == "eCustWinLossTran" ? "PLACE" : "MDCONTACT").ToList();

                                    _thisWinLoss = _CustWinLossTripLst.Where(m => m.RowID == pRt.pRowID).FirstOrDefault();

                                    _ExpCategoryTripLst = _dc.GetSMSExpCategoryTrip(_thisWinLoss.wAgentCodeIn, _thisWinLoss.wTripStartDateTime, _thisWinLoss.wTripEndDateTime).ToList();
                                    _MDContactNotesTripLst = _dc.GetSMSMDContactNotesTrip(_thisWinLoss.wAgentCodeIn, _thisWinLoss.wTripStartDateTime, _thisWinLoss.wTripEndDateTime, _TripRid).ToList();
                                    _CustWinLossRemarkLst = _dc.GetSMSCustWinLossRemark(pRt.pRowID).ToList();
                                    _SMSAgentFollow = _dc.GetSMSAgentFollow(pRt.pSMSType, _thisWinLoss.RowID, "", "", "N").ToList();

                                    // Prepare Recovery Model
                                    _RecModel = new SMSWinLossTripRecoveryModel() {
                                        CustWinLossTripLst = _CustWinLossTripLst,
                                        SMSAgentAuthBoss = _SMSAgentAuthBoss,
                                        ExpCategoryTripLst = _ExpCategoryTripLst,
                                        MDContactNotesTripLst = _MDContactNotesTripLst,
                                        CustWinLossRemarkLst = _CustWinLossRemarkLst,
                                        SMSAgentFollow = _SMSAgentFollow
                                    };

                                } else { // Recovery Flow
                                    SMSWinLossTripRecoveryModel model = JsonConvert.DeserializeObject<SMSWinLossTripRecoveryModel>(pRt.pSMSRecoveryModel.wJsonContent);

                                    _CustWinLossTripLst = model.CustWinLossTripLst;
                                    _SMSAgentAuthBoss = model.SMSAgentAuthBoss;
                                    _ExpCategoryTripLst = model.ExpCategoryTripLst;
                                    _MDContactNotesTripLst = model.MDContactNotesTripLst;
                                    _CustWinLossRemarkLst = model.CustWinLossRemarkLst;
                                    _SMSAgentFollow = model.SMSAgentFollow;

                                    _thisWinLoss = _CustWinLossTripLst.Where(m => m.RowID == pRt.pRowID).FirstOrDefault();
                                }

                                if (string.IsNullOrEmpty(pRt.pCageCName)) {
                                    List<GetCageByCompNoLstResult> _cageByCompNoDataLst = _dc.GetCageByCompNoLst(pRt.pCompNo).Where(s => s.wCageCodeIn == pRt.pCageCodeIn).ToList();
                                    if (_cageByCompNoDataLst.Count > 0) {
                                        pRt.pCageCName = _cageByCompNoDataLst.FirstOrDefault().wCName;
                                        pRt.pCageEName = _cageByCompNoDataLst.FirstOrDefault().wEName;
                                    }
                                }

                                //_CustWinLoss.wAgentLine = _dc.GetAgentShareGrp(pRt.pAgentCodeIn).FirstOrDefault().wAgentLine;
                                //_WLTripHeader = _CustWinLossTripLst.Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSWinLossTripModel>()).FirstOrDefault();
                                _WLTripHeader = _thisWinLoss.CastWithPropertyNames<Share.Models.SMS.SMSWinLossTripModel>();


                                if (!string.IsNullOrEmpty(pRt.pAgentCodeIn))
                                    _WLTripHeader.wAgentCodeIn = pRt.pAgentCodeIn;

                                _WLTripHeader.wIsAddCapital = pRt.pIsAddCapital;
                                _WLTripHeader.wIsPreStatusAddCap = pRt.pIsPreStatusAddCap;
                                _WLTripHeader.wOrgCurrCode = _WLTripHeader.wCurrCode;
                                _WLTripHeader.wCurrCode = "HKD";
                                _WLTripHeader.wTableName = pRt.pTripTableName;

                                _WLTripHeader.wTripExpTransLst = new Dictionary<DateTime?, string>();
                                _WLTripHeader.wMDContactNotesRemarkLst = new List<string>();

                                _WLTripHeader.wCustName = _thisWinLoss.wCustName;
                                //_WLTripHeader.wCustName = string.Join(",", _CustWinLossTripLst.Select(s => s.wCustName).Distinct().Where(m => !string.IsNullOrEmpty(m)).ToArray());
                                //_WLTripHeader.wCheckInCount_O = _CustWinLossTripLst.Count(m => m.wStatus == "O");
                                //_WLTripHeader.wCheckInCount_C = _CustWinLossTripLst.Count(m => m.wStatus == "C");

                                foreach (var _item in _ExpCategoryTripLst) {
                                    if (_item.wDate != null && !_WLTripHeader.wTripExpTransLst.ContainsKey(_item.wDate))
                                        _WLTripHeader.wTripExpTransLst.Add(_item.wDate, _item.wExpCats);
                                }

                                if (!string.IsNullOrEmpty(_WLTripHeader.wContactRemark))
                                    _WLTripHeader.wMDContactNotesRemarkLst.Add(_WLTripHeader.wContactRemark);
                                if (!string.IsNullOrEmpty(_WLTripHeader.wOnSiteRemark))
                                    _WLTripHeader.wMDContactNotesRemarkLst.Add(_WLTripHeader.wOnSiteRemark);

                                foreach (var _item in _MDContactNotesTripLst) {
                                    if (!string.IsNullOrEmpty(_item.wContactRemark))
                                        _WLTripHeader.wMDContactNotesRemarkLst.Add(_item.wContactRemark);
                                    if (!string.IsNullOrEmpty(_item.wOnSiteRemark))
                                        _WLTripHeader.wMDContactNotesRemarkLst.Add(_item.wOnSiteRemark);
                                }


                                /**For Exception Testing**/
                                //int z = 0;
                                //var a = 1 / z;


                                newCapitalStr = "";
                                newLeaveStr = "";
                                //foreach (GetSMSCustWinLossRemarkResult custWinLossRemark in _CustWinLossRemarkLst) {
                                //    if (custWinLossRemark.wIsAddCapital == 'Y') {
                                //        newCapitalStr += (string.IsNullOrEmpty(newCapitalStr) ? "" : " + ") + string.Format(ConstantString.STR_AMT_FORMAT_SMS, custWinLossRemark.wAmt) + ConventRemark(custWinLossRemark.wAmtType, custWinLossRemark.wRemarkType);
                                //    } else if (custWinLossRemark.wRemarkType == "LEAVE") {
                                //        newLeaveStr += (string.IsNullOrEmpty(newLeaveStr) ? "" : " + ") + ConventRemarkAction(custWinLossRemark.wAction) + string.Format(ConstantString.STR_AMT_FORMAT_SMS, custWinLossRemark.wAmt) + ConventRemark(custWinLossRemark.wAmtType, custWinLossRemark.wRemarkType);
                                //    }
                                //}
                                _WLTripHeader.wCapitalRemark = newCapitalStr;
                                _WLTripHeader.wLeaveRemark = newLeaveStr;
                                _WLTripHeader.wPotentialCapitalAmt = pRt.pRolling;
                                _WLTripLatest = _CustWinLossTripLst.Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSWinLossTripModel>()).OrderByDescending(o => o.wUpdDt).FirstOrDefault();
                                _WLTripLatest.wActionType = pRt.wActionType;

                                var _recWithMaxDT = _CustWinLossTripLst.GroupBy(g => g.wRelateCustWLTranRID).Select(s => new { wRelateCustWLTranRID = s.Key, wEndTime = s.Max(g => g.wEndTime) }).ToList();

                                _WLTripHeader.wDataList = new List<SMSWinLossTripModel>();

                                foreach (var _rec in _recWithMaxDT) {
                                    foreach (var _wltx in _CustWinLossTripLst) {
                                        if (_wltx.wRelateCustWLTranRID == _rec.wRelateCustWLTranRID && _wltx.wEndTime == _rec.wEndTime) {
                                            _WLTripHeader.wDataList.Add(_wltx.CastWithPropertyNames<Share.Models.SMS.SMSWinLossTripModel>());
                                        }
                                    }
                                }

                                _WLTripHeader.wCheckInCount_O = _WLTripHeader.wDataList.Count(m => m.wStatus == "O");
                                _WLTripHeader.wCheckInCount_C = _WLTripHeader.wDataList.Count(m => m.wStatus == "C");


                                _WLTripHeader.wDataList.RemoveAll(s => s.RowID != pRt.pRowID);

                                foreach (SMSWinLossTripModel data in _WLTripHeader.wDataList) { // There is only one record in the list
                                    //_CustWinLossRemarkLst = _dc.GetSMSCustWinLossRemark(data.RowID).ToList();
                                    newCapitalStr = "";
                                    newLeaveStr = "";
                                    foreach (GetSMSCustWinLossRemarkResult custWinLossRemark in _CustWinLossRemarkLst) {
                                        if (custWinLossRemark.wIsAddCapital == 'Y') {
                                            newCapitalStr += (string.IsNullOrEmpty(newCapitalStr) ? "" : " + ") + string.Format(ConstantString.STR_AMT_FORMAT_SMS, custWinLossRemark.wAmt) + ConventRemark(custWinLossRemark.wAmtType, custWinLossRemark.wRemarkType);
                                        } else if (custWinLossRemark.wRemarkType == "LEAVE") {
                                            newLeaveStr += (string.IsNullOrEmpty(newLeaveStr) ? "" : " + ") + ConventRemarkAction(custWinLossRemark.wAction) + string.Format(ConstantString.STR_AMT_FORMAT_SMS, custWinLossRemark.wAmt) + ConventRemark(custWinLossRemark.wAmtType, custWinLossRemark.wRemarkType);
                                        }
                                    }
                                    data.wCapitalRemark = newCapitalStr;
                                    data.wLeaveRemark = newLeaveStr;
                                }

                                _WLTripHeader.wLatestStatus = _WLTripLatest.wStatus;

                                if (_WLTripLatest == null)
                                    _WLTripLatest = new SMSWinLossTripModel();

                                _SMSAgentIdentityLst = _dc.GetSMSAgentIdentityLst(pRt.pAgentCodeIn, 0).Where(m => m.wValue == "Y").ToList();

                                string _tripIdentityStr = "";
                                foreach (GetSMSAgentIdentityLstResult identityLst in _SMSAgentIdentityLst) {
                                    _tripIdentityStr += (_tripIdentityStr == "" ? "" : " ") + "[" + identityLst.wTitle + "]";
                                }
                                _WLTripHeader.wAgentIdentityLstStr = _tripIdentityStr;

                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                _smsEbolaKey = "WinLossHeader";
                                _smsEbolaTemplateType = TemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2;
                                _smsTemplateType = SMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2;
                                _smsRecipientType = RecipientType.MANAGEMENT;
                                _WLTripHeader.wAgentWrittenLang = __Lang.HKG;//_agent.wWrittenLang;

                                _WLTripHeader.wPrevStatus = pRt.pPrevStatus;

                                _WLTripHeader.wCageCName = pRt.pCageCName;
                                _WLTripHeader.wCustWinLossDiffStr = pRt.pCustWinLossDiffStr;

                                _agentFollowLst = _SMSAgentFollow.Select(s => s.CastWithPropertyNames<SMSAgentFollowModel>()).ToList();
                                _WLTripHeader.wSMSAgentFollowList = _agentFollowLst;
                                _agentAuthLst = _SMSAgentAuthBoss.Select(s => s.CastWithPropertyNames<SMSAgentAuthModel>()).ToList();
                                _WLTripHeader.wSMSAgentAuthLst = _agentAuthLst;

                                _smsDataObj = _WLTripHeader;

                                _globalModel.wGlobalUpdBy = _displayUserIdOnly ? ("[" + _WLTripHeader.wUsrID + "](user://" + _WLTripHeader.wUsrID + ")") : (_WLTripHeader.wUsrID + " " + _WLTripHeader.wUpdByCName + "(user://{" + _WLTripHeader.wUsrID + "})");
                                _globalModel.wGlobalAuthBy = "";
                                break;
                            #endregion
                            case SMSTemplateType.SMS_IOU_REJECT://OP#7072 出M不成功
                                #region SMS_IOU_REJECT                                
                                __IOURejectModel = pRt.pSMSIOURejectModel;

                                _agent = _dc.GetAgent_ByKey(__IOURejectModel.wAgentCodeIn).FirstOrDefault();

                                if (__IOURejectModel.wIsPreview == "Y") {
                                    __IOURejectModel.wCageName = pRt.pCageCName;
                                    __IOURejectModel.wAgentCName = _agent.wCName;
                                    __IOURejectModel.wAgentCode_Display = _agent.wAgentCode_Display;
                                    __IOURejectModel.wWrittenLang = "CHN";

                                    switch (__IOURejectModel.wRole) {
                                        case "CUSTOMER":
                                            GetCustomer_ByRowIDResult _cust = _dc.GetCustomer_ByRowID(__IOURejectModel.wCustomer).FirstOrDefault();
                                            if (_cust != null) {
                                                __IOURejectModel.wCustCName = _cust.wCustCName;
                                            }
                                            break;
                                        case "AUTH":
                                            GetAgent_ByKeyResult _agent_Auth = _dc.GetAgent_ByKey(__IOURejectModel.wAgentCodeIn_Auth).FirstOrDefault();
                                            __IOURejectModel.wAgentCodeIn_Auth_Display = _agent_Auth.wAgentCode_Display;
                                            break;
                                    }

                                    bool _isAgentDirectCreditAcc = false;
                                    if (__IOURejectModel.wShowCreditInfo == "Y") {
                                        GetAgentSummaryCredit_UpLvl_V2Result _agentResult = _dc.GetAgentSummaryCredit_UpLvl_V2(__IOURejectModel.wAgentCodeIn, 'N').FirstOrDefault();
                                        if (_agentResult.wIsDirectCreditAcc == 'Y') {
                                            _isAgentDirectCreditAcc = true;
                                            __IOURejectModel.wShowCreditInfoStr = "，" + _agentResult.wAgentCode_Display + Lang.txtSO + Share.Global.Func.SMSFormatAmtWithBillionString(Share.Global.Func.GetValueByBase(_agentResult.wCapitalAmt), __IOURejectModel.wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + "+" + Lang.RollSourceType_CREDIT + Share.Global.Func.SMSFormatAmtWithBillionString(Share.Global.Func.GetValueByBase(_agentResult.wCredit_Sum), __IOURejectModel.wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + "，" + Lang.txtRealOutstanding_Sum_ForIOUReject + Share.Global.Func.SMSFormatAmtWithBillionString(Share.Global.Func.GetValueByBase(_agentResult.wRealOutstanding_Sum), __IOURejectModel.wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
                                        } else {
                                            __IOURejectModel.wShowCreditInfoStr = "，" + _agentResult.wAgentCode_Display + Lang.RollSourceType_CREDIT + Share.Global.Func.SMSFormatAmtWithBillionString(Share.Global.Func.GetValueByBase(_agentResult.wCredit_Sum), __IOURejectModel.wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + "，" + Lang.txtRealOutstanding_Sum_ForIOUReject + Share.Global.Func.SMSFormatAmtWithBillionString(Share.Global.Func.GetValueByBase(_agentResult.wRealOutstanding_Sum), __IOURejectModel.wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
                                        }
                                    }

                                    if (__IOURejectModel.wShowUpLvlCreditInfo == "Y" && !_isAgentDirectCreditAcc) {
                                        List<GetAgentSummaryCredit_UpLvl_V2Result> _agentLvlResultLst = _dc.GetAgentSummaryCredit_UpLvl_V2(__IOURejectModel.wAgentCodeIn, 'Y').ToList();
                                        GetAgentSummaryCredit_UpLvl_V2Result _agentLvlResult = _agentLvlResultLst.Where(q => q.wIsDirectCreditAcc == 'Y').FirstOrDefault() ?? _agentLvlResultLst.OrderBy(q => q.wAgentLevel).FirstOrDefault();
                                        __IOURejectModel.wShowUpLvlCreditInfoStr = Environment.NewLine + "，" + Lang.txtUpper + _agentLvlResult.wAgentCode_Display + " " + _agentLvlResult.wCName + " " + Lang.txtSO + Share.Global.Func.SMSFormatAmtWithBillionString(Share.Global.Func.GetValueByBase(_agentLvlResult.wCapitalAmt), __IOURejectModel.wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + "+" + Lang.RollSourceType_CREDIT + Share.Global.Func.SMSFormatAmtWithBillionString(Share.Global.Func.GetValueByBase(_agentLvlResult.wCredit_Sum), __IOURejectModel.wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y') + "，" + Lang.txtRealOutstanding_Sum_ForIOUReject + Share.Global.Func.SMSFormatAmtWithBillionString(Share.Global.Func.GetValueByBase(_agentLvlResult.wRealOutstanding_Sum), __IOURejectModel.wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
                                    }
                                }

                                _smsEbolaKey = "iou";
                                _smsEbolaTemplateType = TemplateType.SMS_IOU_REJECT;
                                _smsTemplateType = SMSTemplateType.SMS_IOU_REJECT;
                                _smsRecipientType = RecipientType.MANAGEMENT;
                                _smsDataObj = __IOURejectModel;
                                #endregion
                                break;
                            case SMSTemplateType.SMS_CHANGEPWD:
                                #region SMS_CHANGEPWD
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                __changePwdModel.wAgentCodeIn = pRt.pAgentCodeIn;
                                __changePwdModel.wAgentString = _agent.wAgentCode + " " + _agent.wCName;
                                __changePwdModel.wType = _agent.wType;
                                _agent.wType = __SMSUserType.Agent; // In order to get auth tel only.

                                GetUsr_ByRowIDResult _updby = new GetUsr_ByRowIDResult();
                                //_updby = _dc.GetUsr_ByRowID(pRt.pUpdBy).FirstOrDefault();
                                _updby = _dc.GetUsr_ByRowID(_agent.wUpdBy).FirstOrDefault();
                                __changePwdModel.wUsrID = _updby == null ? string.Empty : _updby.wUsrId;
                                __changePwdModel.wUpdByCName = _updby == null ? string.Empty : _updby.wCName;
                                __changePwdModel.wCurDateTime = DateTime.UtcNow.AddHours(8);
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);

                                _smsEbolaKey = "agent";
                                _smsType = TemplateType.SMS_CHANGEPWD.ToString();
                                _smsEbolaTemplateType = TemplateType.SMS_CHANGEPWD;
                                _smsTemplateType = SMSTemplateType.SMS_CHANGEPWD;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsDataObj = __changePwdModel;
                                #endregion
                                break;
                            case SMSTemplateType.SMS_SCMV3_CUSTSTORE:
                                #region SMS_SCMV3_CUSTSTORE
                                _CustChipTranStore = _dc.GetSMSCustChip(pRt.pRowID).FirstOrDefault();
                                _agent = _dc.GetAgent_ByKey(_CustChipTranStore.wAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _telbCust = _dc.GetTelbCustomer_ByRowID(_CustChipTranStore.wCustomerRid).FirstOrDefault();
                                _custlang = LanguageUtils.CountryCodeToLangCode(_telbCust.wTelbWrittenLang);
                                _custWrittenLang = _telbCust.wTelbWrittenLang;
                                _smsEbolaKey = "custstore";
                                _smsEbolaTemplateType = TemplateType.SMS_SCMV3_CUSTSTORE;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsTemplateType = SMSTemplateType.SMS_SCMV3_CUSTSTORE;
                                _smsDataObj = _CustChipTranStore;

                                _globalModel.wGlobalUpdBy = _displayUserIdOnly ? _CustChipTranStore.wUsrID : (_CustChipTranStore.wUsrID + " " + _CustChipTranStore.wUpdByCName);
                                _globalModel.wGlobalAuthBy = _displayUserIdOnly ? _CustChipTranStore.wAuthByUsrId : (_CustChipTranStore.wAuthByUsrId + " " + _CustChipTranStore.wAuthByCName);
                                break;
                            #endregion
                            case SMSTemplateType.SMS_SCMV3_TELB_BUYCHIP:
                                #region SMS_SCMV3_TELB_BUYCHIP
                                SCMv3_GetSMSBuyChipResult _buyChipResult = _dc.SCMv3_GetSMSBuyChip(pRt.pRowID).FirstOrDefault();
                                _telbCust = _dc.GetTelbCustomer_ByRowID(_buyChipResult.wCustomerRID).FirstOrDefault();
                                _agent = _dc.GetAgent_ByKey(_telbCust.wAgentCodeIn).FirstOrDefault();
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _custlang = LanguageUtils.CountryCodeToLangCode(_telbCust.wTelbWrittenLang);
                                _custWrittenLang = _telbCust.wTelbWrittenLang;
                                _smsEbolaKey = "vwCustomer";
                                _smsEbolaTemplateType = TemplateType.SMS_SCMV3_TELB_BUYCHIP;
                                _smsRecipientType = RecipientType.CUSTOMER;
                                _smsTemplateType = SMSTemplateType.SMS_SCMV3_TELB_BUYCHIP;

                                _telbCust.wCageCName = _dc.GetCompanyLineGrp().Where(q => q.wCompNo == _buyChipResult.wCompNo && q.wExpireYearMth == "" && q.wLineGrp == "").Select(p => p.wLineGrpCompCName ?? "").FirstOrDefault();
                                _telbCust.wCageEName = _dc.GetCompanyLineGrp().Where(q => q.wCompNo == _buyChipResult.wCompNo && q.wExpireYearMth == "" && q.wLineGrp == "").Select(p => p.wLineGrpCompEName ?? "").FirstOrDefault();

                                if (_telbCust.wAgentCode_Old == _telb_LuckyStar_AgentCode || _telbCust.wAgentCode == _telb_LuckyStar_AgentCode) {
                                    _telbCust.wCageCName = _telbCust.wCageCName.Replace("太陽城", "");
                                    _telbCust.wCageEName = _telbCust.wCageEName.Replace("Suncity", "");
                                } else if (_telbCust.wAgentCode_Old == _telb_Elite_AgentCode || _telbCust.wAgentCode == _telb_Elite_AgentCode) {
                                    _telbCust.wCageCName = _telbCust.wCageCName.Replace("太陽城", "");
                                    _telbCust.wCageEName = _telbCust.wCageEName.Replace("Suncity", "");
                                } else if (_telbCust.wAgentCode_Old == _telb_JD_AgentCode || _telbCust.wAgentCode == _telb_JD_AgentCode) {
                                    _telbCust.wCageCName = _telbCust.wCageCName.Replace("太陽城", "");
                                    _telbCust.wCageEName = _telbCust.wCageEName.Replace("Suncity", "");
                                }

                                _telbCust.wAmount = _buyChipResult.wAmount;
                                _telbCust.wTelbCreditAvaliable = _buyChipResult.wTelbCreditAvaliable ?? 0;
                                _smsDataObj = _telbCust;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_SCMV3_TELB_FUND_OUT_TO_EASYBET://R#54745, OP#23490, [API+SP] 電投賬戶至好E投錢包（E城）
                                #region SMS_SCMV3_TELB_FUND_OUT_TO_EASYBET
                                SCMv3_GetSMSTelebetFundOutToEasyBetResult _SCMv3_SMSTelebetFundOutToEasyBetResult = _dc.SCMv3_GetSMSTelebetFundOutToEasyBet(pRt.pRowID).FirstOrDefault();
                                _agent = _dc.GetAgent_ByKey(_SCMv3_SMSTelebetFundOutToEasyBetResult.wAgentCodeIn).FirstOrDefault();
                                _lang = "zh-TW";//暫時只需要發給zh-TW，template暫時也只有 zh-TW
                                _smsEbolaKey = "fund";
                                _smsEbolaTemplateType = TemplateType.SMS_SCMV3_TELB_FUND_OUT_TO_EASYBET;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsTemplateType = SMSTemplateType.SMS_SCMV3_TELB_FUND_OUT_TO_EASYBET;
                                _smsDataObj = _SCMv3_SMSTelebetFundOutToEasyBetResult;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_AGENT_TIERS:
                                #region SMS_AGENT_TIERS
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                                Share.Models.SMS.SMSAgentAccountTiersModel _SMSAgentTiers = new Share.Models.SMS.SMSAgentAccountTiersModel();
                                pRt.pRowID = _agent.RowID;
                                _lang = LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                _SMSAgentFollow = _dc.GetSMSAgentFollow(pRt.pSMSType.ToString(), pRt.pRowID, "", "", "N").ToList();
                                _SMSAgentTiers.wAccountCardType = _agent.wAccountType.Substring(0, 1);
                                _SMSAgentTiers.wAgentNo = _agent.wAgentNo;
                                _SMSAgentTiers.wShareGrp = _agent.wShareGrp;
                                _SMSAgentTiers.wCName = _agent.wCName;
                                _SMSAgentTiers.wAgentCode = _agent.wAgentCode;
                                _SMSAgentTiers.wSMSAgentFollowList = _agentFollowLst;
                                _smsEbolaKey = "agent";
                                switch (_SMSAgentTiers.wAccountCardType) {
                                    case "A":
                                    case "G":
                                        _smsEbolaTemplateType = TemplateType.SMS_AGENT_TIERS_AG;
                                        break;
                                    case "N":
                                        _smsEbolaTemplateType = TemplateType.SMS_AGENT_TIERS_N;
                                        break;
                                    case "S":
                                        _smsEbolaTemplateType = TemplateType.SMS_AGENT_TIERS_S;
                                        break;
                                }
                                _smsTemplateType = SMSTemplateType.SMS_AGENT_TIERS;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsDataObj = _SMSAgentTiers;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_SCMV3_TELB_AGENT_BUYPOINT://電投買點（E城）
                                #region SMS_SCMV3_TELB_AGENT_BUYPOINT
                                SCMv3_GetSMSTelebeAgentBuyPointResult _SCMv3_GetSMSTelebeAgentBuyPointResult = _dc.SCMv3_GetSMSTelebeAgentBuyPoint(pRt.pRowID).FirstOrDefault();
                                _agent = _dc.GetAgent_ByKey(_SCMv3_GetSMSTelebeAgentBuyPointResult.wAgentCodeIn).FirstOrDefault();
                                _lang = "zh-TW";//暫時只需要發給zh-TW，template暫時也只有 zh-TW
                                _smsEbolaKey = "TelbAgentBuyChip";
                                _smsEbolaTemplateType = TemplateType.SMS_SCMV3_TELB_AGENT_BUYPOINT;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsTemplateType = SMSTemplateType.SMS_SCMV3_TELB_AGENT_BUYPOINT;
                                _smsDataObj = _SCMv3_GetSMSTelebeAgentBuyPointResult;
                                break;
                            #endregion
                            case SMSTemplateType.SMS_EXPENSE://OP#30626 卡消費管理增加發送信息功能
                                #region SMS_EXPENSE



                                //      SMSExpenseModel SMSExpenseModel = (SMSExpenseModel)pRt.pData;

                                // SCMv3_GetSMSTelebeAgentBuyPointResult _SCMv3_GetSMSTelebeAgentBuyPointResult = _dc.SCMv3_GetSMSTelebeAgentBuyPoint(pRt.pRowID).FirstOrDefault();
                                //  _agent = _dc.GetAgent_ByKey(_SCMv3_GetSMSTelebeAgentBuyPointResult.wAgentCodeIn).FirstOrDefault();
                                _lang = pRt.bLang;
                                _custlang = pRt.bLang;
                                _smsEbolaKey = "agent";
                                _smsEbolaTemplateType = TemplateType.SMS_EXPENSE;
                                _smsRecipientType = RecipientType.AGENT;
                                _smsTemplateType = SMSTemplateType.SMS_EXPENSE;
                                _smsDataObj = pRt.pSMSExpenseModel;
                                break;
                                #endregion
                        }
                        #region set sms ebola
                        GetSMSLvlTemplate(_smsTemplateType.ToString(), (int)_smsRecipientType, _lang, ref _l1List, ref _l2List, ref _l3List);
                        _se.SetRules(_l1List, _l2List, _l3List);
                        #region Global
                        //SMSGlobalModel _globalModel = new SMSGlobalModel();
                        List<GetCompEnquiryTelResult> CompEnquiryTelLst = new List<GetCompEnquiryTelResult>();
                        string _globalKey = "Global";
                        _globalModel.wLineGrpCompCName = pRt.pCageCName;
                        _globalModel.wLineGrpCompEName = pRt.pCageEName;
                        //OP#530 處理SE與EH合併 判斷wCompanyName呈現 星凱 or 星匯                    
                        _globalModel.wLocationGrp = _dc.GetCompany(null, Int32.MaxValue, 1, pRt.pCageCName).FirstOrDefault().wLocationGrp;

                        CompEnquiryTelLst = _dc.GetCompEnquiryTel(pRt.pCompNo).ToList();
                        if (pRt.pSMSType == SMSTemplateType.SMS_STORE_CRM_CASHTRANSFER || pRt.pSMSType == SMSTemplateType.SMS_STORE_CRM_CASHTRANSFER_REFUND) {
                            _globalModel.wEnquiryTel = _SpecialEnquiryTel;
                        } else if (pRt.pSMSType != SMSTemplateType.SMS_EASYBET_FUNDIN) {
                            if (CompEnquiryTelLst.Count > 0) {
                                foreach (GetCompEnquiryTelResult enquiryTel in CompEnquiryTelLst) {
                                    _globalModel.wEnquiryTel += (string.IsNullOrEmpty(_globalModel.wEnquiryTel) ? "" : ",") + enquiryTel.wTel;
                                }
                            } else
                                _globalModel.wEnquiryTel = "";

                            if (pRt.pSMSType == SMSTemplateType.SMS_TABLEROLL && pRt.pCompNo == 86) {
                                _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();

                                if (_agent.wLineGrp == "外OW")
                                    _globalModel.wEnquiryTel = "+853-28868800";
                            }
                        } else {
                            if (_easyBetComp == 30)//卡卡
                                _globalModel.wEnquiryTel += "+63 2299 1989";
                            else
                                _globalModel.wEnquiryTel += "+63 2299 1988";
                        }

                        if (pRt.pSMSType == SMSTemplateType.SMS_TABLEROLL && _agent.wLineGrp == "外OW") {
                            List<GetSMSCompanyLineGrpResult> compLineGrpLst = _dc.GetSMSCompanyLineGrp(pRt.pCompNo, pRt.pCageCodeIn, _agent.wLineGrp).ToList();
                            if (compLineGrpLst.Count() > 0) {
                                _globalModel.wLineGrpCompCName = compLineGrpLst.FirstOrDefault().wLineGrpCompCName;
                                _globalModel.wLineGrpCompEName = compLineGrpLst.FirstOrDefault().wLineGrpCompEName;
                            }
                        }
                        #endregion
                        // 呢堆SMS DEFAULT  *唔發*    管理層SMS 
                        // 有機會係自己SMS TYPE 加左 例如 SMSTemplateType.SMS_SETTLE_TRAN_INSTANT
                        if (pRt.pSMSType != SMSTemplateType.SMS_CUSTWINLOSS_OPEN && pRt.pSMSType != SMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP &&
                            pRt.pSMSType != SMSTemplateType.SMS_INTRODUCE_FOLLOWSTAFF && pRt.pSMSType != SMSTemplateType.SMS_BECOMESHAREHOLDER &&
                            pRt.pSMSType != SMSTemplateType.SMS_TELB_AGENT_WALLET && pRt.pSMSType != SMSTemplateType.SMS_CHANGEPWD &&
                            pRt.pSMSType != SMSTemplateType.SMS_SCMV3_CUSTSTORE && pRt.pSMSType != SMSTemplateType.SMS_SCMV3_TELB_WALLET &&
                            pRt.pSMSType != SMSTemplateType.SMS_SCMV3_TELB_BUYCHIP && pRt.pSMSType != SMSTemplateType.SMS_SCMV3_TELB_FUND_OUT_TO_EASYBET &&
                            pRt.pSMSType != SMSTemplateType.SMS_SCMV3_CUSTWINLOSS_OPEN && pRt.pSMSType != SMSTemplateType.SMS_SCMV3_TELB_AGENT_BUYPOINT &&
                            pRt.pSMSType != SMSTemplateType.SMS_EXPENSE &&
                            pRt.pSMSType != SMSTemplateType.SMS_SETTLE_TRAN_INSTANT
                            )
                            ManageSMSTypeList.Add(_smsType);

                        _SMSEbola = new SMSEbola() {
                            Lang = _lang,//pRt.bLang,
                            TemplateType = _smsEbolaTemplateType,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                            RecipientType = _smsRecipientType//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                        };
                        List<SMSMessage> _smsMessage = new List<SMSMessage>();
                        //只發送Agent & Customer, 不發送上線
                        //包管理層
                        /*
                        使用 SetBeforeProcessSMS(_agent, _rtnStrList[0], _smsMessage, pRt, _SMSTelDtl, _smsType, ref pMsg); 發送SMS
                        _rtnStrList[0] 系統顯示給職員用的中文MSG
                        _smsMessage 不同語言 的 MSG內容
                        _SMSTelDtl 不同電話使用 的 語言
                         */
                        string _CHN_Msg = "";
                        bool _isDirectlyInvolved = true;
                        #region 只發送Agent & Customer, 不發送上線
                        if (_noUplevelFlow) {
                            string _zhTW_Msg = "";
                            Share.Models.SMS.SMSLineIOUModel _trm = new SMSLineIOUModel();

                            _SMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);
                            _SMSEbola.Data.Add(_globalKey, _globalModel);
                            _SMSEbola.Data.Add(_upLevelKey, _trm);
                            if (pRt.pSMSType == SMSTemplateType.SMS_CUSTWINLOSS_OPEN || pRt.pSMSType == SMSTemplateType.SMS_SCMV3_CUSTWINLOSS_OPEN)
                                _SMSEbola.Data.Add("WinLossLatest", _dataLatest);
                            if (pRt.pSMSType == SMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP) {
                                _SMSEbola.Data.Add("WinLossLatest", _dataLatest);
                                _SMSEbola.Data.Add("TripHeader", _tripHeader);
                            }
                            if (pRt.pSMSType == SMSTemplateType.SMS_TABLEROLL) {
                                _trm.wIOUBody = "";
                                _SMSEbola.Data.Add("iou", _dataTableRollIOU);
                            }
                            if (pRt.pSMSType == SMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2 || pRt.pSMSType == SMSTemplateType.SMS_MD_TRIP)
                                _SMSEbola.Data.Add("WinLossLatest", _WLTripLatest);

                            if (_dataHeader.wCapitalIOU == 0) {
                                _trm.wBPlayAgentPortionStr = _dataHeader.wBPlayAgentPortionStr;
                                _trm.wBPlayCompAgentPortionStr = _dataHeader.wBPlayAgentPortionStr;
                            }

                            _trm.wIOUList = _SMSIOUList.Select(s => s.CastWithPropertyNames<SMSIOUModel>()).ToList();

                            //if (_dataHeader.wShowType == "BX") {
                            //    if (_trm.wIOUList.Where(w => w.wAgentCode == _dataHeader.wAgentCode).Any()) {
                            //        _trm.wIOUList.Where(w => w.wAgentCode == _dataHeader.wAgentCode).FirstOrDefault().wBPlayAgentPortionStr = "";
                            //    }
                            //}

                            _SMSEbola = _se.SMSEngineProcess(
                            _SMSEbola
                            , null);
                            _rtnStrList.Add(_SMSEbola.DebugStageList.Last().Content);
                            if (_lang == "zh-TW")
                                _zhTW_Msg = _rtnStrList[0];
                            if (_agent.wWrittenLang == "CHN" || (_upLvCustWrittenLang == "CHN" && _isUpLvCust)) {
                                _CHN_Msg = ChineseConverter.Convert(_rtnStrList[0], ChineseConversionDirection.TraditionalToSimplified);
                                _smsMessage.Add(new SMSMessage { wLang = (_isUpLvCust ? _upLvCustWrittenLang : _agent.wWrittenLang), wMessage = _CHN_Msg });
                            } else {
                                _smsMessage.Add(new SMSMessage { wLang = (_isUpLvCust ? _upLvCustWrittenLang : _agent.wWrittenLang), wMessage = _rtnStrList[0] });
                            }
                            //因為電投用發送客人,使用客人語言GEN MSG
                            if (pRt.pSMSType == SMSTemplateType.SMS_CUSTSTORE || pRt.pSMSType == SMSTemplateType.SMS_TELB_OTBUYCHIP || pRt.pSMSType == SMSTemplateType.SMS_TELB_STARTBET ||
                                pRt.pSMSType == SMSTemplateType.SMS_TELB_BUYCHIP || pRt.pSMSType == SMSTemplateType.SMS_TELB_RESENDPW || pRt.pSMSType == SMSTemplateType.SMS_TELB_EXIT ||
                                pRt.pSMSType == SMSTemplateType.SMS_SCMV3_CUSTSTORE || pRt.pSMSType == SMSTemplateType.SMS_SCMV3_TELB_BUYCHIP) {
                                //Get 電投客人 的電話號碼
                                _UsrSMSTelList = new List<GetUsrSMSTelResult>();
                                _UsrSMSTelList = _dc.GetUsrSMSTel("", _telbCust.RowID, __SMSUserType.Customer, "", _smsType).ToList();
                                foreach (GetUsrSMSTelResult _telRecord in _UsrSMSTelList) {
                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _telbCust.wTelbWrittenLang, wTelNo = _telRecord.wTel });
                                }

                                if (_custlang != _lang) {
                                    GetSMSLvlTemplate(_smsTemplateType.ToString(), (int)_smsRecipientType, _custlang, ref _l1List, ref _l2List, ref _l3List);
                                    _se.SetRules(_l1List, _l2List, _l3List);
                                    SMSEbola _CustSMSEbola = new SMSEbola() {
                                        Lang = _custlang,//pRt.bLang,
                                        TemplateType = _smsEbolaTemplateType,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                                        RecipientType = _smsRecipientType//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                                    };
                                    _CustSMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);
                                    _CustSMSEbola.Data.Add(_globalKey, _globalModel);
                                    _CustSMSEbola = _se.SMSEngineProcess(
                                    _CustSMSEbola
                                    , null);
                                    _rtnStrList = new List<string>();
                                    _rtnStrList.Add(_CustSMSEbola.DebugStageList.Last().Content);
                                    if (_custlang == "zh-TW")
                                        _zhTW_Msg = _rtnStrList[0];
                                    if (_telbCust.wTelbWrittenLang == "CHN") {
                                        _CHN_Msg = ChineseConverter.Convert(_rtnStrList[0], ChineseConversionDirection.TraditionalToSimplified);
                                        _smsMessage.Add(new SMSMessage { wLang = _custWrittenLang, wMessage = _CHN_Msg });
                                    } else {
                                        _smsMessage.Add(new SMSMessage { wLang = _custWrittenLang, wMessage = _rtnStrList[0] });
                                    }
                                }
                            }

                            //如果戶口人語言不是中文, 沒有中文語言MSG, 要GEN 中文 系統顯示用, SET _rtnStrList[0] 為中文
                            if (_lang != "zh-TW" || _zhTW_Msg == "") {
                                GetSMSLvlTemplate(_smsTemplateType.ToString(), (int)_smsRecipientType, "zh-TW", ref _l1List, ref _l2List, ref _l3List);
                                _se.SetRules(_l1List, _l2List, _l3List);
                                _ReturnSMSEbola = new SMSEbola() {
                                    Lang = "zh-TW",//pRt.bLang,
                                    TemplateType = _smsEbolaTemplateType,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                                    RecipientType = _smsRecipientType//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                                };

                                if (pRt.pSMSType == SMSTemplateType.SMS_BPLAY_SETTLEPROCESS) {
                                    (_smsDataObj as ChipTranStoreModel).wWrittenLang = __Lang.HKG;
                                }
                                //if(_smsDataObj.GetType())m
                                _smsDataObj = SetDataModelLang(_smsDataObj, pRt.pSMSType, __Lang.HKG);
                                _ReturnSMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);
                                _ReturnSMSEbola.Data.Add(_globalKey, _globalModel);
                                _ReturnSMSEbola.Data.Add(_upLevelKey, _trm);
                                if (pRt.pSMSType == SMSTemplateType.SMS_CUSTWINLOSS_OPEN || pRt.pSMSType == SMSTemplateType.SMS_SCMV3_CUSTWINLOSS_OPEN)
                                    _ReturnSMSEbola.Data.Add("WinLossLatest", _dataLatest);
                                if (pRt.pSMSType == SMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP)
                                    _ReturnSMSEbola.Data.Add("WinLossLatest", _dataLatest);
                                if (pRt.pSMSType == SMSTemplateType.SMS_TABLEROLL) {
                                    _trm.wIOUBody = "";
                                    _ReturnSMSEbola.Data.Add("iou", _dataTableRollIOU);
                                }
                                if (pRt.pSMSType == SMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2 || pRt.pSMSType == SMSTemplateType.SMS_MD_TRIP)
                                    _ReturnSMSEbola.Data.Add("WinLossLatest", _WLTripLatest);
                                _ReturnSMSEbola = _se.SMSEngineProcess(
                                _ReturnSMSEbola
                                , null);
                                _rtnStrList = new List<string>();
                                _rtnStrList.Add(_ReturnSMSEbola.DebugStageList.Last().Content);
                                _zhTW_Msg = _rtnStrList[0];
                            }


                            if (pRt.pSMSType == SMSTemplateType.SMS_EXPENSE) {
                                GetSMSLvlTemplate(_smsTemplateType.ToString(), (int)_smsRecipientType, pRt.bLang, ref _l1List, ref _l2List, ref _l3List);
                                _se.SetRules(_l1List, _l2List, _l3List);
                                _ReturnSMSEbola = new SMSEbola() {
                                    Lang = pRt.bLang,//pRt.bLang,
                                    TemplateType = _smsEbolaTemplateType,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                                    RecipientType = _smsRecipientType//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                                };

                                if (pRt.pSMSType == SMSTemplateType.SMS_BPLAY_SETTLEPROCESS) {
                                    (_smsDataObj as ChipTranStoreModel).wWrittenLang = __Lang.HKG;
                                }
                                //if(_smsDataObj.GetType())
                                _smsDataObj = SetDataModelLang(_smsDataObj, pRt.pSMSType, __Lang.HKG);
                                _ReturnSMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);
                                _ReturnSMSEbola.Data.Add(_globalKey, _globalModel);
                                _ReturnSMSEbola.Data.Add(_upLevelKey, _trm);
                                if (pRt.pSMSType == SMSTemplateType.SMS_CUSTWINLOSS_OPEN || pRt.pSMSType == SMSTemplateType.SMS_SCMV3_CUSTWINLOSS_OPEN)
                                    _ReturnSMSEbola.Data.Add("WinLossLatest", _dataLatest);
                                if (pRt.pSMSType == SMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP)
                                    _ReturnSMSEbola.Data.Add("WinLossLatest", _dataLatest);
                                if (pRt.pSMSType == SMSTemplateType.SMS_TABLEROLL) {
                                    _trm.wIOUBody = "";
                                    _ReturnSMSEbola.Data.Add("iou", _dataTableRollIOU);
                                }
                                if (pRt.pSMSType == SMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2 || pRt.pSMSType == SMSTemplateType.SMS_MD_TRIP)
                                    _ReturnSMSEbola.Data.Add("WinLossLatest", _WLTripLatest);
                                _ReturnSMSEbola = _se.SMSEngineProcess(
                                _ReturnSMSEbola
                                , null);
                                _rtnStrList = new List<string>();
                                _rtnStrList.Add(_ReturnSMSEbola.DebugStageList.Last().Content);
                                _zhTW_Msg = _rtnStrList[0];
                            }




                            //Get Agent 的電話號碼, Send Agent 及 客人, 但因為 SMS_CUSTWINLOSS_OPEN && SMS_OUTSTORE_LIMIT(OP#6336) & SMS_AGENTTYPE(OP#6392)是內部使用, 所以只send 管理層 & SMS_STORE_NEGATIVE(OP#6656)
                            if (pRt.pSMSType != SMSTemplateType.SMS_CUSTWINLOSS_OPEN && pRt.pSMSType != SMSTemplateType.SMS_SCMV3_CUSTWINLOSS_OPEN && pRt.pSMSType != SMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP &&
                                pRt.pSMSType != SMSTemplateType.SMS_OUTSTORE_LIMIT &&
                                pRt.pSMSType != SMSTemplateType.SMS_AGENTTYPE && pRt.pSMSType != SMSTemplateType.SMS_STORE_NEGATIVE &&
                                pRt.pSMSType != SMSTemplateType.SMS_FIRST_ROLL_FOLLOW && pRt.pSMSType != SMSTemplateType.SMS_AGENT_FOLLOW_UPD &&
                                pRt.pSMSType != SMSTemplateType.SMS_SPECIAL_AGENT_CATEGORY && pRt.pSMSType != SMSTemplateType.SMS_WELCOME_LVL4TO9 &&
                                pRt.pSMSType != SMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2 && pRt.pSMSType != SMSTemplateType.SMS_MD_TRIP &&
                                pRt.pSMSType != SMSTemplateType.SMS_IOU_REJECT && pRt.pSMSType != SMSTemplateType.SMS_AGENTUPD_MANAGE) {
                                //  幸運星 - 電投客人不需要收AGENT 開戶SMS
                                if (!((_agent.wAgentCode_Old == _telb_LuckyStar_AgentCode || _agent.wAgentCode_Old == _telb_Elite_AgentCode || _agent.wAgentCode_Old == _telb_JD_AgentCode) && pRt.pSMSType == SMSTemplateType.SMS_TELB_NEWCUSTOMER)) {

                                    if (_isUpLvCust) {
                                        _UsrSMSTelList = _dc.GetUsrSMSTel("", _telbCust.wUpLvlCustomerRid, __SMSUserType.Customer, "", _smsType).ToList();
                                        foreach (GetUsrSMSTelResult _telRecord in _UsrSMSTelList) {
                                            _SMSTelDtl.Add(new eSMSTelDtl { wLang = _upLvCustWrittenLang, wTelNo = _telRecord.wTel });
                                        }
                                        SetBeforeProcessSMS(_agent, _zhTW_Msg, _smsMessage, pRt, _SMSTelDtl, _smsType, __SMSUserType.Customer, pRt.pPreviewMode, ref pMsg);
                                    }
                                    //SMS_TELB_BUYCHIP || SMS_TELB_EXIT 只send 客人
                                    else if (pRt.pSMSType != SMSTemplateType.SMS_TELB_BUYCHIP && pRt.pSMSType != SMSTemplateType.SMS_TELB_RESENDPW && pRt.pSMSType != SMSTemplateType.SMS_TELB_EXIT && pRt.pSMSType != SMSTemplateType.SMS_SCMV3_TELB_BUYCHIP) {
                                        _UsrSMSTelList = new List<GetUsrSMSTelResult>();
                                        if (_agent.wType != "AUTH") {
                                            _UsrSMSTelList = _dc.GetUsrSMSTel(_agent.wAgentCodeIn, 0, __SMSUserType.Agent, "", _smsType).ToList();
                                            foreach (GetUsrSMSTelResult _telRecord in _UsrSMSTelList) {
                                                _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = _telRecord.wTel });
                                            }
                                        } else {
                                            List<GetUsrSMSTel_AgentAuthUpResult> _UsrSMSTelAuthList = new List<GetUsrSMSTel_AgentAuthUpResult>();
                                            _UsrSMSTelAuthList = _dc.GetUsrSMSTel_AgentAuthUp(_agent.wAgentCodeIn, 0, __SMSUserType.Agent, "", _smsType).ToList();
                                            foreach (GetUsrSMSTel_AgentAuthUpResult _telRecord in _UsrSMSTelAuthList) {
                                                _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = _telRecord.wTel });
                                            }
                                        }
                                        //發送給AGNET 及 CUSTOMER
                                        SetBeforeProcessSMS(_agent, _zhTW_Msg, _smsMessage, pRt, _SMSTelDtl, _smsType, __SMSUserType.Agent, pRt.pPreviewMode, ref pMsg);
                                    } else {
                                        //只發送給 CUSTOMER
                                        SetBeforeProcessSMS(_agent, _zhTW_Msg, _smsMessage, pRt, _SMSTelDtl, _smsType, __SMSUserType.Customer, pRt.pPreviewMode, ref pMsg);
                                    }
                                    _telStr = "";
                                    foreach (eSMSTelDtl _tel in _SMSTelDtl) {
                                        if (!string.IsNullOrEmpty(_telStr))
                                            _telStr += ", \r\n";
                                        _telStr += _tel.wTelNo;
                                    }
                                    //_rtnSMSList Popup SMS 顯示已發送的SMS
                                    _SMSResultModel = new Share.Models.SMS.SMSResultModel();
                                    _SMSResultModel.wAgentCName = _agent.wCName;
                                    _SMSResultModel.wAgentCodeIn = _agent.wAgentCodeIn;
                                    _SMSResultModel.wAgentCode = _agent.wAgentCode;
                                    _SMSResultModel.wAgentEName = _agent.wEName;
                                    _SMSResultModel.wTelNo = string.IsNullOrEmpty(pRt.pTelNo) ? _telStr : pRt.pTelNo;
                                    _SMSResultModel.wMessage = _rtnStrList[0];
                                    _rtnSMSList.Add(_SMSResultModel);

                                }
                            }
                            //發送管理層, 只有中文, 不分語言 _rtnStrList[0] 已是中文
                            #region 管理層 SMS
                            isSendBD = true;
                            string _ManageSMSLang = "zh-TW";
                            string _ManageLang = "HKG";
                            string[] _smsSpecialCustWinLossTemp = { SMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2,
                                                                    SMSTemplateType.SMS_PLACE_LOCATION,
                                                                    SMSTemplateType.SMS_PLACE_POTENTIAL_AGENT,
                                                                    SMSTemplateType.SMS_PLACE_POTENTIAL_FOREIGN_AGENT,
                                                                    SMSTemplateType.SMS_PLACE_POTENTIAL_FOREIGN_GAMBLERS,
                                                                    SMSTemplateType.SMS_PLACE_POTENTIAL_GAMBLERS,
                                                                    SMSTemplateType.SMS_IOU_REJECT };

                            foreach (string _manageSMSType in ManageSMSTypeList) {
                                #region  管理層 Template
                                _ManageSMSLang = "zh-TW";
                                _ManageLang = "HKG";
                                if (_smsSpecialCustWinLossTemp.Contains(_manageSMSType)) {
                                    _ManageSMSLang = "en-US";
                                    //_ManageLang = "ENG";
                                }

                                GetSMSLvlTemplate_Manage(_smsTemplateType.ToString(), (int)RecipientType.MANAGEMENT, _ManageSMSLang, ref _l1List, ref _l2List, ref _l3List);

                                _l1List.FirstOrDefault().wLang = "zh-TW";

                                _se.SetRules(_l1List, _l2List, _l3List);
                                _ReturnSMSEbola = new SMSEbola() {
                                    Lang = "zh-TW",//pRt.bLang,
                                    TemplateType = _smsEbolaTemplateType,
                                    RecipientType = RecipientType.MANAGEMENT
                                };
                                _ReturnSMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);
                                _ReturnSMSEbola.Data.Add(_globalKey, _globalModel);
                                _ReturnSMSEbola.Data.Add(_upLevelKey, _trm);
                                if (pRt.pSMSType == SMSTemplateType.SMS_CUSTWINLOSS_OPEN || pRt.pSMSType == SMSTemplateType.SMS_SCMV3_CUSTWINLOSS_OPEN)
                                    _ReturnSMSEbola.Data.Add("WinLossLatest", _dataLatest);
                                if (pRt.pSMSType == SMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP) {
                                    _ReturnSMSEbola.Data.Add("WinLossLatest", _dataLatest);
                                    _ReturnSMSEbola.Data.Add("TripHeader", _tripHeader);
                                    isSendBD = false;//玩家行程訊息暫時不需要發給跟進人和wADAccount
                                }
                                if (pRt.pSMSType == SMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2 || pRt.pSMSType == SMSTemplateType.SMS_MD_TRIP)
                                    _ReturnSMSEbola.Data.Add("WinLossLatest", _WLTripLatest);
                                if (pRt.pSMSType == SMSTemplateType.SMS_TABLEROLL) {
                                    _trm.wIOUBody = "";
                                    _ReturnSMSEbola.Data.Add("iou", _dataTableRollIOU);
                                }
                                if (pRt.pSMSType == SMSTemplateType.SMS_SPECIAL_AGENT_CATEGORY || pRt.pSMSType == SMSTemplateType.SMS_WELCOME_LVL4TO9) {
                                    //特批營運B數戶口設定管理 暫時不需要發給跟進人和wADAccount
                                    //2018-03-14 R#45510，OP#16177,新開戶及新會籍SMS,新開戶代理及股東下線（4-9層）新代理讯息, 暫時不需要發給跟進人和wADAccount
                                    isSendBD = false;
                                }
                                _ReturnSMSEbola = _se.SMSEngineProcess(
                                _ReturnSMSEbola
                                , null);
                                _rtnStrList = new List<string>();
                                _rtnStrList.Add(_ReturnSMSEbola.DebugStageList.Last().Content);
                                #endregion  管理層 Template
                                //SEARCH SMS 有管理層
                                List<GetUsrSMSGroupBySMSTypeResult> _GetUsrSMSGroupBySMSTypeLst = new List<GetUsrSMSGroupBySMSTypeResult>();
                                _GetUsrSMSGroupBySMSTypeLst = _dc.GetUsrSMSGroupBySMSType(__SMSUserType.Management, 0, _manageSMSType).ToList();
                                //如有管理層
                                if (_GetUsrSMSGroupBySMSTypeLst.Count > 0) {
                                    //管理層電話, 如果有2個管理層, 會所有管理層及電話以一個header 生成
                                    _ManageSMSTelList = new List<GetUsrSMSTel_ForManageResult>();
                                    _ManageSMSTelList = _dc.GetUsrSMSTel_ForManage(pRt.pLineGrp, _manageSMSType, _agent.wAgentCodeIn, pRt.pCompNo).ToList();

                                    _telStr = "";
                                    _SMSTelDtl = new List<eSMSTelDtl>();
                                    foreach (GetUsrSMSTel_ForManageResult _telRecord in _ManageSMSTelList) {
                                        _SMSTelDtl.Add(new eSMSTelDtl {
                                            wLang = __Lang.HKG,
                                            wTelNo = _telRecord.wTel,
                                            wSMSGrp = _telRecord.wSMSGrp,
                                            wIsIntApp = _telRecord.wIsIntApp,
                                            wIsSunPeople = _telRecord.wIsSunPeople,
                                            wIsSunPeopleID = _telRecord.wIsSunPeopleID,
                                            wIsUOApp = _telRecord.wIsUOApp,
                                            wIsUOSMS = _telRecord.wIsUOSMS
                                        });
                                        if (!string.IsNullOrEmpty(_telStr))
                                            _telStr += ", \r\n";
                                        _telStr += _telRecord.wTel;
                                    }

                                    AgentFollowLst = new List<GetSMSAgentFollowTelResult>();
                                    TeamFollowLst = new List<GetSMSAgentFollowTelResult>();

                                    if (isSendBD && !_smsSpecialCustWinLossTemp.Contains(_manageSMSType)) {
                                        //if (_SMSAgentFollow.Count > 0) {
                                        //    AgentFollowLst = _SMSAgentFollow; // _dc.GetSMSAgentFollow(pRt.pSMSType.ToString(), pRt.pRowID).ToList();
                                        //    TeamFollowLst = _SMSAgentFollow.Select(s => s.wTeamSunPeopleID).Distinct().ToList();
                                        //} else {
                                        //OP#11497
                                        if (_MDStaffFollowSMSLst.Contains(pRt.pSMSType.ToString()))
                                            _SMSAgentFollowTel = _dc.GetSMSAgentFollowTel(pRt.pSMSType.ToString(), pRt.pRowID, _agent.wAgentCodeIn, "DEVELOP", "Y").ToList();
                                        else if (pRt.pSMSType.ToString() == SMSTemplateType.SMS_FIRST_ROLL_FOLLOW.ToString())
                                            _SMSAgentFollowTel = _dc.GetSMSAgentFollowTel(pRt.pSMSType.ToString(), pRt.pRowID, _agent.wAgentCodeIn, "DEVELOP", "N").ToList();
                                        else
                                            _SMSAgentFollowTel = _dc.GetSMSAgentFollowTel(pRt.pSMSType.ToString(), pRt.pRowID, _agent.wAgentCodeIn, "", "N").ToList();

                                        AgentFollowLst = _SMSAgentFollowTel.Where(s => s.wIDType == "AD").ToList();
                                        TeamFollowLst = _SMSAgentFollowTel.Where(s => s.wIDType == "GROUP").ToList();
                                        //}

                                        if (_smsTypeToFollowStaff.Contains(pRt.pSMSType.ToString())) {

                                            foreach (GetSMSAgentFollowTelResult _followRecord in AgentFollowLst) {
                                                _SMSTelDtl.Add(new eSMSTelDtl {
                                                    wLang = __Lang.HKG,
                                                    wTelNo = _followRecord.wSunPeopleID,
                                                    wSMSGrp = "",
                                                    wIsIntApp = 'N',
                                                    wIsSunPeople = 'N',
                                                    wIsUOApp = 'N',
                                                    wIsUOSMS = 'N',
                                                    wIsSunPeopleID = 'A'
                                                });
                                                if (!string.IsNullOrEmpty(_telStr))
                                                    _telStr += ", \r\n";
                                                _telStr += _followRecord.wSunPeopleID;
                                            }
                                        }
                                        if (_smsTypeToFollowTeam.Contains(pRt.pSMSType.ToString())) {

                                            if (pRt.pSMSType == SMSTemplateType.SMS_ROLLING_CASH) {
                                                foreach (GetSMSAgentFollowTelResult _teamID in TeamFollowLst) {
                                                    _SMSTelDtl.Add(new eSMSTelDtl {
                                                        wLang = __Lang.HKG,
                                                        wTelNo = _teamID.wSunPeopleID,
                                                        wSMSGrp = "",
                                                        wIsIntApp = 'N',
                                                        wIsSunPeople = 'A',
                                                        wIsUOApp = 'N',
                                                        wIsUOSMS = 'N',
                                                        wIsSunPeopleID = 'N'
                                                    });
                                                    if (!string.IsNullOrEmpty(_telStr))
                                                        _telStr += ", \r\n";
                                                    _telStr += _teamID.wSunPeopleID;
                                                }

                                            } else {
                                                foreach (GetSMSAgentFollowTelResult _teamID in TeamFollowLst) {

                                                    string _SunPeopleID;
                                                    if (_SpecialTeamForTran.ContainsKey(_teamID.wTeamName)) {
                                                        _SunPeopleID = _SpecialTeamForTran[_teamID.wTeamName];
                                                    } else {
                                                        _SunPeopleID = _teamID.wSunPeopleID;
                                                    }

                                                    _SMSTelDtl.Add(new eSMSTelDtl {
                                                        wLang = __Lang.HKG,
                                                        wTelNo = _SunPeopleID,
                                                        wSMSGrp = "",
                                                        wIsIntApp = 'N',
                                                        wIsSunPeople = 'A',
                                                        wIsUOApp = 'N',
                                                        wIsUOSMS = 'N',
                                                        wIsSunPeopleID = 'N'
                                                    });
                                                    if (!string.IsNullOrEmpty(_telStr))
                                                        _telStr += ", \r\n";
                                                    _telStr += _teamID.wSunPeopleID;
                                                }
                                            }

                                        }

                                        if (_smsType == SMSTemplateType.SMS_AGENT_FOLLOW_UPD) {

                                            foreach (var _ad in pRt.pSMSAgentFollowUpdModel.wADAccounts) {
                                                _SMSTelDtl.Add(new eSMSTelDtl {
                                                    wLang = __Lang.HKG,
                                                    wTelNo = _ad.Value.ToString(),
                                                    wSMSGrp = "",
                                                    wIsIntApp = 'N',
                                                    wIsSunPeople = 'N',
                                                    wIsUOApp = 'N',
                                                    wIsUOSMS = 'N',
                                                    wIsSunPeopleID = 'A'
                                                });
                                                if (!string.IsNullOrEmpty(_telStr))
                                                    _telStr += ", \r\n";
                                                _telStr += _ad.Value.ToString();
                                            }
                                        }
                                        isSendBD = false;
                                    }
                                    _smsMessage = new List<SMSMessage>();
                                    _smsMessage.Add(new SMSMessage { wLang = "HKG", wMessage = _rtnStrList[0] });
                                    SetBeforeProcessSMS(new GetAgent_ByKeyResult(), _zhTW_Msg, _smsMessage, pRt, _SMSTelDtl, _smsType, __SMSUserType.Management, pRt.pPreviewMode, ref pMsg);
                                    //_rtnSMSList Popup SMS 顯示已發送的SMS
                                    if (pRt.pSMSType == SMSTemplateType.SMS_CUSTWINLOSS_OPEN || pRt.pSMSType == SMSTemplateType.SMS_SCMV3_CUSTWINLOSS_OPEN || pRt.pSMSType == SMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP ||
                                        pRt.pSMSType == SMSTemplateType.SMS_CUSTWINLOSS_EXIT || pRt.pSMSType == SMSTemplateType.SMS_OUTSTORE_LIMIT ||
                                        pRt.pSMSType == SMSTemplateType.SMS_AGENTTYPE || pRt.pSMSType == SMSTemplateType.SMS_STORE_NEGATIVE || pRt.pSMSType == SMSTemplateType.SMS_FIRST_ROLL_FOLLOW ||
                                        pRt.pSMSType == SMSTemplateType.SMS_AGENT_FOLLOW_UPD || pRt.pSMSType == SMSTemplateType.SMS_SPECIAL_AGENT_CATEGORY ||
                                        pRt.pSMSType == SMSTemplateType.SMS_WELCOME_LVL4TO9 || pRt.pSMSType == SMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2 ||
                                        pRt.pSMSType == SMSTemplateType.SMS_MD_TRIP ||
                                        pRt.pSMSType == SMSTemplateType.SMS_IOU_REJECT || pRt.pSMSType == SMSTemplateType.SMS_AGENTUPD_MANAGE) {
                                        _SMSResultModel = new Share.Models.SMS.SMSResultModel();
                                        _SMSResultModel.wAgentCName = _agent.wCName;
                                        _SMSResultModel.wAgentCodeIn = _agent.wAgentCodeIn;
                                        _SMSResultModel.wAgentCode = _agent.wAgentCode;
                                        _SMSResultModel.wAgentEName = _agent.wEName;
                                        _SMSResultModel.wTelNo = string.IsNullOrEmpty(pRt.pTelNo) ? _telStr : pRt.pTelNo;
                                        _SMSResultModel.wMessage = _rtnStrList[0];
                                        _rtnSMSList.Add(_SMSResultModel);
                                    }
                                }
                            }
                            #endregion
                            //只SEND給電投客人
                            #region 電投客人
                            if (pRt.pSMSType == SMSTemplateType.SMS_TELB_NEWCUSTOMER || pRt.pSMSType == SMSTemplateType.SMS_TELB_RESETPW || pRt.pSMSType == SMSTemplateType.SMS_TELB_OTBUYCHIP) {
                                GetSMSLvlTemplate(_smsTemplateType.ToString(), (int)RecipientType.CUSTOMER, _custlang, ref _l1List, ref _l2List, ref _l3List);
                                _se.SetRules(_l1List, _l2List, _l3List);

                                _SMSEbola = new SMSEbola() {
                                    Lang = _custlang,
                                    TemplateType = _smsEbolaTemplateType,
                                    RecipientType = RecipientType.CUSTOMER,
                                };
                                _SMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);
                                _SMSEbola.Data.Add(_globalKey, _globalModel);
                                _SMSEbola = _se.SMSEngineProcess(
                                _SMSEbola
                                , null);
                                _smsMessage = new List<SMSMessage>();
                                _rtnStrList = new List<string>();
                                _rtnStrList.Add(_SMSEbola.DebugStageList.Last().Content);

                                if (_telbCust.wTelbWrittenLang == "CHN") {
                                    _CHN_Msg = ChineseConverter.Convert(_rtnStrList[0], ChineseConversionDirection.TraditionalToSimplified);
                                    _smsMessage.Add(new SMSMessage { wLang = _custWrittenLang, wMessage = _CHN_Msg });
                                } else {
                                    _smsMessage.Add(new SMSMessage { wLang = _custWrittenLang, wMessage = _rtnStrList[0] });
                                }

                                _SMSTelDtl = new List<eSMSTelDtl>();
                                _UsrSMSTelList = new List<GetUsrSMSTelResult>();
                                long _telbCustomerID = 0;

                                _UsrSMSTelList = _dc.GetUsrSMSTel("", _telbCust.RowID, __SMSUserType.Customer, "", _smsType).ToList();
                                foreach (GetUsrSMSTelResult _telRecord in _UsrSMSTelList) {
                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _telbCust.wTelbWrittenLang, wTelNo = _telRecord.wTel });
                                }
                                //_SMSTelDtl.Add(new eSMSTelDtl { wLang = _custWrittenLang, wTelNo = _telbCust.wTelbSMS });

                                if (_custlang != "zh-TW") {
                                    GetSMSLvlTemplate(_smsTemplateType.ToString(), (int)RecipientType.CUSTOMER, "zh-TW", ref _l1List, ref _l2List, ref _l3List);
                                    _se.SetRules(_l1List, _l2List, _l3List);

                                    _SMSEbola = new SMSEbola() {
                                        Lang = "zh-TW",
                                        TemplateType = _smsEbolaTemplateType,
                                        RecipientType = RecipientType.CUSTOMER,
                                    };
                                    _SMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);
                                    _SMSEbola.Data.Add(_globalKey, _globalModel);
                                    _SMSEbola = _se.SMSEngineProcess(
                                    _SMSEbola
                                    , null);
                                    _rtnStrList = new List<string>();
                                    _rtnStrList.Add(_SMSEbola.DebugStageList.Last().Content);
                                }
                                SetBeforeProcessSMS(new GetAgent_ByKeyResult(), _rtnStrList[0], _smsMessage, pRt, _SMSTelDtl, _smsType, __SMSUserType.Customer, pRt.pPreviewMode, ref pMsg);
                                _telStr = "";
                                foreach (eSMSTelDtl _tel in _SMSTelDtl) {
                                    if (!string.IsNullOrEmpty(_telStr))
                                        _telStr += ", \r\n";
                                    _telStr += _tel.wTelNo;
                                }
                                _SMSResultModel = new Share.Models.SMS.SMSResultModel();
                                _SMSResultModel.wAgentCName = _agent.wCName;
                                _SMSResultModel.wAgentCodeIn = _agent.wAgentCodeIn;
                                _SMSResultModel.wAgentCode = _agent.wAgentCode;
                                _SMSResultModel.wAgentEName = _agent.wEName;
                                _SMSResultModel.wTelNo = string.IsNullOrEmpty(pRt.pTelNo) ? _telStr : pRt.pTelNo;
                                _SMSResultModel.wMessage = _rtnStrList[0];
                                _rtnSMSList.Add(_SMSResultModel);
                            }
                            #endregion
                            //}
                            #endregion
                            //上線FLOW: Send agent, 上線, 管理層 SMS
                            #region 上線FLOW: Send agent, 上線, 管理層 SMS
                        } else {
                            int _smsLevel = 1;
                            //海外管理訊息
                            #region 海外管理訊息
                            if (pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_OPEN || pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_OPENCONT ||
                                                pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_CLOSE || pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_CLOSECONT ||
                                                pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_ADDCAPITAL || pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_SETTLE_CU ||
                                                pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_OPENCONTADDCAPITAL) {
                                foreach (Share.Models.SMS.SMSForeignShareTelModel _tel in _ForeignShareTelLst) {
                                    if (_tel.rowID != 999999) {
                                        if (_tel.wIsManagement == "Y") {
                                            _tel.wSMSAgentAuthLst = _SMSAgentAuthBoss.Select(s => s.CastWithPropertyNames<SMSAgentAuthModel>()).ToList();

                                            if (pRt.pSMSType != SMSTemplateType.SMS_FOREIGN_SETTLE_CU) {
                                                GetSMSLvlTemplate(_smsTemplateType.ToString(), (int)RecipientType.MANAGEMENT, _lang, ref _l1List, ref _l2List, ref _l3List);
                                                _se.SetRules(_l1List, _l2List, _l3List);

                                                _SMSEbola = new SMSEbola() {
                                                    Lang = "zh-TW",
                                                    TemplateType = _smsEbolaTemplateType,
                                                    RecipientType = RecipientType.MANAGEMENT,
                                                };
                                                _ForeignCustStatus.wWrittenLang = __Lang.HKG;
                                                _SMSEbola.Data.Add("fogstatus", _ForeignCustStatus);
                                                _SMSEbola.Data.Add("telRec", _tel);
                                                _SMSEbola.Data.Add(_globalKey, _globalModel);
                                                _SMSEbola = _se.SMSEngineProcess(
                                                _SMSEbola
                                                , null);

                                                _rtnStrList = new List<string>();
                                                _rtnStrList.Add(_SMSEbola.DebugStageList.Last().Content);
                                                _smsMessage.Add(new SMSMessage { wLang = __Lang.HKG, wMessage = _rtnStrList[0] });
                                                //New Tel Table for SunPeople OP#6206
                                                _ManageSMSTelList = new List<GetUsrSMSTel_ForManageResult>();
                                                if (_ForeignCustStatus.wGameSite == "203" || _ForeignCustStatus.wGameSite == "205") {
                                                    _ManageSMSTelList = _dc.GetUsrSMSTel_ForManage(pRt.pLineGrp, "SMS_PLACE_LOCATION", _ForeignCustStatus.wAgentCodeIn, 31).ToList();
                                                } else {
                                                    _ManageSMSTelList = _dc.GetUsrSMSTel_ForManage(pRt.pLineGrp, "SMS_FOREIGN_MANAGE", _ForeignCustStatus.wAgentCodeIn, pRt.pCompNo).ToList();
                                                }
                                                _telStr = "";
                                                _SMSTelDtl = new List<eSMSTelDtl>();
                                                foreach (GetUsrSMSTel_ForManageResult _telRecord in _ManageSMSTelList) {
                                                    _SMSTelDtl.Add(new eSMSTelDtl {
                                                        wLang = __Lang.HKG,
                                                        wTelNo = _telRecord.wTel,
                                                        wSMSGrp = _telRecord.wSMSGrp,
                                                        wIsIntApp = _telRecord.wIsIntApp,
                                                        wIsSunPeople = _telRecord.wIsSunPeople,
                                                        wIsSunPeopleID = _telRecord.wIsSunPeopleID,
                                                        wIsUOApp = _telRecord.wIsUOApp,
                                                        wIsUOSMS = _telRecord.wIsUOSMS
                                                    });
                                                    if (!string.IsNullOrEmpty(_telStr))
                                                        _telStr += ", \r\n";
                                                    _telStr += _telRecord.wTel;
                                                }
                                                //End SunPeople
                                                string[] _foreignTelLst = _tel.wTelSMS.Split(',');
                                                foreach (string _foreignTel in _foreignTelLst) {
                                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = _foreignTel });
                                                    if (!string.IsNullOrEmpty(_telStr))
                                                        _telStr += ", \r\n";
                                                    _telStr += _foreignTel;
                                                }

                                                SetBeforeProcessSMS(new GetAgent_ByKeyResult(), _rtnStrList[0], _smsMessage, pRt, _SMSTelDtl, _smsType, __SMSUserType.Management, pRt.pPreviewMode, ref pMsg);
                                                //string _a = _esms.DebugStageList.Last().Str.ToString();
                                            }
                                        }
                                    }
                                }
                            }
                            #endregion
                            //_upLevelKey = "upiou";
                            Share.Models.SMS.SMSForeignShareTelModel _telRec = new SMSForeignShareTelModel();
                            List<iouOutStanding> _upBodyList = new List<iouOutStanding>();

                            //如沒有上線使用中文語言
                            if (_SMSLineIOUOutstanding.Where(q => q.wWrittenLang == __Lang.HKG).Count() == 0) {
                                _upBodyList.Add(new iouOutStanding() { wLang = __Lang.HKG, wUpBody = "" });
                            }
                            //loop 所有上線語言
                            foreach (GetSMSLineIOUOutstandingResult _IOU in _SMSLineIOUOutstanding) {
                                _upBodyList.Add(new iouOutStanding() { wLang = _IOU.wWrittenLang, wUpBody = "" });
                            }
                            //loop 上線以生成SMS
                            string _finalBPlayAgentPortionStr = string.Empty;
                            string exclude_sms_OrgBody = _dc.GetSysTable_ByItemCode_SMS("EXCLUDE_SMS_IOU_DETAIL_LINE").Select(s => s.wValue).FirstOrDefault();
                            foreach (GetSMSLineIOUOutstandingResult _IOU in _SMSLineIOUOutstanding) {
                                try {
                                    /*
                                    使用 SetBeforeProcessSMS(_agent, _rtnStrList[0], _smsMessage, pRt, _SMSTelDtl, _smsType, ref pMsg); 發送SMS
                                    _rtnStrList[0] 系統顯示給職員用的中文MSG
                                    _smsMessage 不同語言 的 MSG內容
                                    _SMSTelDtl 不同電話使用 的 語言
                                     */

                                    // OP#7782, 只有現金轉碼才會發其他線, 因為_SMSLineIOUOutstanding會包含不是上線的B數佔成
                                    if (pRt.pSMSType != SMSTemplateType.SMS_ROLLING_CASH && pRt.pSMSType != SMSTemplateType.SMS_ROLLING_CASH_RTN && _IOU.wIsSameLineGrp == "N") {
                                        continue;
                                    }

                                    if (_ForeignShareTelLst.Where(q => q.wType == "A" && q.wIsManagement == "N").Any())
                                        _telRec = _ForeignShareTelLst.Where(q => (q.wType == "A" || q.wType == "AU") && q.wIsManagement == "N" && q.wAgentCodeIn == _IOU.wAgentCodeIn).FirstOrDefault();
                                    _SMSTelDtl = new List<eSMSTelDtl>();
                                    _smsMessage = new List<SMSMessage>();
                                    _lang = LanguageUtils.CountryCodeToLangCode(_IOU.wWrittenLang);
                                    Share.Models.SMS.SMSLineIOUModel _trm = _IOU.CastWithPropertyNames<Share.Models.SMS.SMSLineIOUModel>();

                                    _trm.wIsIOUV2 = "N";
                                    if (_IS_SMS_IOU_V2 == "Y") {
                                        bool isGetAgentSummaryCredit_UpLvl_V2 = true;
                                        if (pRt.pSMSType == SMSTemplateType.SMS_TABLEROLL) {
                                            isGetAgentSummaryCredit_UpLvl_V2 = false;
                                            if (_dataTableRollIOU != null)
                                                if (_dataTableRollIOU.wIsIOUV2 == "Y")
                                                    isGetAgentSummaryCredit_UpLvl_V2 = true;
                                        }
                                        if (isGetAgentSummaryCredit_UpLvl_V2) {
                                            GetAgentSummaryCredit_UpLvl_V2Result _V2Result = _dc.GetAgentSummaryCredit_UpLvl_V2(_IOU.wAgentCodeIn, 'N').FirstOrDefault();
                                            _trm = SetSMSLineIOUOutstandingV2(_trm, _V2Result);
                                        }
                                    }
                                    //_lang = "zh-TW";

                                    _trm.wIOUList = _SMSIOUList.Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSIOUModel>()).ToList();
                                    _SMSIOUResult.wWrittenLang = _IOU.wWrittenLang;

                                    GetSMSLvlTemplate(_smsTemplateType.ToString(), (int)RecipientType.AGENT, _lang, ref _l1List, ref _l2List, ref _l3List);
                                    _se.SetRules(_l1List, _l2List, _l3List);

                                    _SMSEbola = new SMSEbola() {
                                        Lang = _lang,//pRt.bLang,
                                        TemplateType = _smsEbolaTemplateType,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                                        RecipientType = RecipientType.AGENT//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                                    };

                                    _SMSIOUResult.wBPlayAgentPortionStr = string.Empty;
                                    if (_IOU.wAgentCodeIn != _SMSIOUResult.wAgentCodeIn && (pRt.pSMSType == SMSTemplateType.SMS_IOU || pRt.pSMSType == SMSTemplateType.SMS_IOURTN)) {
                                        //一定係下至上兩層, _SMSIOUResult 下線, _IOU 上線
                                        if (!String.IsNullOrEmpty(_IOU.wBPlayAgentPortionStr)) {
                                            //hanled spqGetSMSBPlayShareTelLst returns unstable, 股東時有時無 下線&自己 的佔成
                                            if (!_IOU.wBPlayAgentPortionStr.Contains(_finalBPlayAgentPortionStr) || String.IsNullOrEmpty(_finalBPlayAgentPortionStr)) {
                                                _finalBPlayAgentPortionStr += _IOU.wBPlayAgentPortionStr;
                                            }
                                            _SMSIOUResult.wBPlayAgentPortionStr = _finalBPlayAgentPortionStr + (String.IsNullOrEmpty(_finalBPlayAgentPortionStr) ? "" : Environment.NewLine);
                                        }
                                    }

                                    //if (_agent.wAgentLevel == 3 && (pRt.pSMSType == SMSTemplateType.SMS_IOU || pRt.pSMSType == SMSTemplateType.SMS_IOURTN))
                                    //    _SMSIOUResult.wBPlayAgentPortionStr = _IOU.wBPlayCompAgentPortionStr;

                                    if (pRt.pSMSType == SMSTemplateType.SMS_ROLLING_CASH || pRt.pSMSType == SMSTemplateType.SMS_ROLLING_CASH_RTN) {
                                        (_smsDataObj as SMSRollingCashModel).wWrittenLang = _IOU.wWrittenLang;
                                    }
                                    if (pRt.pSMSType == SMSTemplateType.SMS_TABLEROLL) {
                                        (_smsDataObj as SMSRollingModel).wWrittenLang = _IOU.wWrittenLang;
                                    }

                                    if (pRt.pSMSType == SMSTemplateType.SMS_CREDIT) {
                                        (_smsDataObj as SMSCreditModel).wWrittenLang = _IOU.wWrittenLang;
                                    }
                                    if (pRt.pSMSType == SMSTemplateType.SMS_CREDIT_PRESET) {
                                        (_smsDataObj as SMSCreditPresetModel).wWrittenLang = _IOU.wWrittenLang;
                                    }
                                    if (pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_OPEN || pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_OPENCONT ||
                                           pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_CLOSE || pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_CLOSECONT ||
                                           pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_ADDCAPITAL || pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_SETTLE_CU ||
                                           pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_OPENCONTADDCAPITAL) {
                                        (_smsDataObj as SMSForeignCustStatusModel).wWrittenLang = _IOU.wWrittenLang;
                                        _SMSEbola.Data.Add("telRec", _telRec);
                                    }
                                    if (pRt.pSMSType == SMSTemplateType.SMS_WELCOME_UPAGENT_NOTICE) {
                                        (_smsDataObj as SMSAgentWelcomeUpNoticeModel).wUpAgentCode_Display = _IOU.wAgentCode_Display;
                                        (_smsDataObj as SMSAgentWelcomeUpNoticeModel).wUpAgentCName = _IOU.wAgentCName;
                                        (_smsDataObj as SMSAgentWelcomeUpNoticeModel).wUpAgentEName = _IOU.wAgentEName;
                                    }

                                    _SMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);

                                    _trm.wCageName = pRt.bLineGrpCompCName;
                                    _trm.wAgentList = _SMSLineIOUOutstanding.
                                        Where(m =>
                                            (m.wIsSameLineGrp == "Y" && _trm.wIsSameLineGrp == "Y") ||
                                            (_trm.wIsSameLineGrp == "N" && m.wAgentCodeIn == pRt.pAgentCodeIn)
                                        ).
                                        Select(s => new Share.Models.SMS.AgentModel() {
                                            wAgentCode = s.wAgentCode,
                                            wCName = s.wAgentCName,
                                            wGroupNo = s.wGroupNo,
                                            wAgentNo = s.wAgentNo,
                                            wUseCode = s.wAgentCode + (s.wAgentLevel == 2 ? "" : (" " + Utils.GetSMSMaskClientName(s.wAgentCName)))
                                        }).ToList();

                                    //_trm.wAgentList = _SMSLineIOUOutstanding.Select(s => new Share.Models.SMS.AgentModel() {
                                    //    wAgentCode = s.wAgentCode,
                                    //    wCName = s.wAgentCName,
                                    //    wGroupNo = s.wGroupNo,
                                    //    wAgentNo = s.wAgentNo,
                                    //    wUseCode = s.wAgentCode + (s.wAgentLevel == 2 ? "" : (" " + s.wAgentCName))
                                    //}).ToList();

                                    _trm.wIOUList = _SMSIOUList.Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSIOUModel>()).ToList();

                                    // other line
                                    if (_trm.wIsSameLineGrp == "N") {
                                        _isDirectlyInvolved = true;
                                    }

                                    _trm.wCageName = pRt.pCageCName;
                                    _trm.wIsDirectlyInvolved = _isDirectlyInvolved;
                                    _trm.wSMSLevel = _smsLevel;
                                    _trm.wExculeAgent = pRt.pExcludeAgent ?? "";

                                    _trm.wUpBody = "";

                                    foreach (iouOutStanding _iouUp in _upBodyList) {
                                        _trm.wWrittenLang = _iouUp.wLang;                                       

                                        // OP#530 SMS_IOU UpBody 上線需要只顯示一筆資料
                                        if (!exclude_sms_OrgBody.Contains(_trm.wLineGrp) || (_trm.wAgentLevel != 1 && _trm.wAgentLevel != 2))
                                            _iouUp.wUpBody = _trm.wUpBodyOrg;

                                        //if (!exclude_sms_OrgBody.Contains(_trm.wLineGrp) || (_trm.wAgentLevel != 1 && _trm.wAgentLevel != 2))
                                        //    _iouUp.wUpBody += _trm.wUpBodyOrg;
                                    }

                                    _trm.wWrittenLang = _IOU.wWrittenLang;
                                    _trm.wUpBody = _upBodyList.Where(q => q.wLang == _IOU.wWrittenLang).FirstOrDefault().wUpBody;

                                    _SMSEbola.Data.Add(_upLevelKey, _trm);
                                    _SMSEbola.Data.Add(_globalKey, _globalModel);
                                    if (pRt.pSMSType == SMSTemplateType.SMS_TABLEROLL)
                                        _SMSEbola.Data.Add("iou", _dataTableRollIOU);
                                    //wCageName
                                    _SMSEbola = _se.SMSEngineProcess(
                                        _SMSEbola
                                        , null);

                                    _rtnStrList = new List<string>();
                                    _rtnStrList.Add(_SMSEbola.DebugStageList.Last().Content);

                                    //加入訊息到 _smsMessage
                                    if (_IOU.wWrittenLang == "CHN") {
                                        _CHN_Msg = ChineseConverter.Convert(_SMSEbola.DebugStageList.Last().Content, ChineseConversionDirection.TraditionalToSimplified);
                                        _smsMessage.Add(new SMSMessage { wLang = _IOU.wWrittenLang, wMessage = _CHN_Msg });
                                    } else {
                                        _smsMessage.Add(new SMSMessage { wLang = _IOU.wWrittenLang, wMessage = _SMSEbola.DebugStageList.Last().Content });
                                    }

                                    //loop上線之戶口
                                    _agent = _dc.GetAgent_ByKey(_IOU.wAgentCodeIn).FirstOrDefault();

                                    //如果戶口人語言不是中文, 沒有中文語言MSG, 要GEN 中文 系統顯示用
                                    #region
                                    if (_lang != "zh-TW") {
                                        _lang = "zh-TW";

                                        GetSMSLvlTemplate(_smsTemplateType.ToString(), (int)_smsRecipientType, "zh-TW", ref _l1List, ref _l2List, ref _l3List);
                                        _se.SetRules(_l1List, _l2List, _l3List);

                                        _ReturnSMSEbola = new SMSEbola() {
                                            Lang = _lang,//pRt.bLang,
                                            TemplateType = _smsEbolaTemplateType,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                                            RecipientType = _smsRecipientType//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                                        };
                                        _trm.wWrittenLang = __Lang.HKG;
                                        _SMSIOUResult.wWrittenLang = __Lang.HKG;

                                        if (pRt.pSMSType == SMSTemplateType.SMS_ROLLING_CASH || pRt.pSMSType == SMSTemplateType.SMS_ROLLING_CASH_RTN) {
                                            (_smsDataObj as SMSRollingCashModel).wWrittenLang = __Lang.HKG;
                                        }
                                        if (pRt.pSMSType == SMSTemplateType.SMS_CREDIT) {
                                            (_smsDataObj as SMSCreditModel).wWrittenLang = __Lang.HKG;
                                        }
                                        if (pRt.pSMSType == SMSTemplateType.SMS_CREDIT_PRESET) {
                                            (_smsDataObj as SMSCreditPresetModel).wWrittenLang = __Lang.HKG;
                                        }
                                        if (pRt.pSMSType == SMSTemplateType.SMS_TABLEROLL) {
                                            (_smsDataObj as SMSRollingModel).wWrittenLang = __Lang.HKG;
                                        }
                                        if (pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_OPEN || pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_OPENCONT ||
                                          pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_CLOSE || pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_CLOSECONT ||
                                          pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_ADDCAPITAL || pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_SETTLE_CU ||
                                          pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_OPENCONTADDCAPITAL) {
                                            _ReturnSMSEbola.Data.Add("telRec", _telRec);
                                            _ForeignCustStatus.wWrittenLang = __Lang.HKG;
                                        }
                                        if (pRt.pSMSType == SMSTemplateType.SMS_IOURTN || pRt.pSMSType == SMSTemplateType.SMS_IOU ||
                                            pRt.pSMSType == SMSTemplateType.SMS_IOURTN_FOREIGN || pRt.pSMSType == SMSTemplateType.SMS_IOU_FOREIGN ||
                                            pRt.pSMSType == SMSTemplateType.SMS_IOURTN_OPERATE || pRt.pSMSType == SMSTemplateType.SMS_IOU_OPERATE) {
                                            _trm.wUpBody = _upBodyList.Where(q => q.wLang == __Lang.HKG).FirstOrDefault().wUpBody;
                                        }
                                        _ReturnSMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);

                                        _ReturnSMSEbola.Data.Add(_upLevelKey, _trm);
                                        _ReturnSMSEbola.Data.Add(_globalKey, _globalModel);
                                        if (pRt.pSMSType == SMSTemplateType.SMS_TABLEROLL)
                                            _ReturnSMSEbola.Data.Add("iou", _dataTableRollIOU);
                                        _ReturnSMSEbola = _se.SMSEngineProcess(
                                           _ReturnSMSEbola
                                           , null);
                                        _rtnStrList = new List<string>();
                                        _rtnStrList.Add(_ReturnSMSEbola.DebugStageList.Last().Content);
                                    }
                                    #endregion

                                    _UsrSMSTelList = new List<GetUsrSMSTelResult>();
                                    _UsrSMSTelList = _dc.GetUsrSMSTel(_agent.wAgentCodeIn, 0, __SMSUserType.Agent, "", _smsType).ToList();
                                    _telStr = "";
                                    foreach (GetUsrSMSTelResult _telRecord in _UsrSMSTelList) {
                                        _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = _telRecord.wTel });
                                        if (!string.IsNullOrEmpty(_telStr))
                                            _telStr += ", \r\n";
                                        _telStr += _telRecord.wTel;
                                    }

                                    // 更改戶口電話時加發信息給舊電話
                                    if (_smsType == SMSTemplateType.SMS_AGENTUPD && pRt.pAgentCodeIn == _agent.wAgentCodeIn) {
                                        foreach (var _orgTel in pRt.pOrgSMSTel) {
                                            if (!_UsrSMSTelList.Where(m => m.wSMSGrp == "SMS_GRP_ACCOUNT" && m.wTel == _orgTel).Any()) {
                                                _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = _orgTel });
                                                if (!string.IsNullOrEmpty(_telStr))
                                                    _telStr += ", \r\n";
                                                _telStr += _orgTel;
                                            }
                                        }
                                    }

                                    #region check send sms
                                    bool smsSend = true;
                                    //如果不是股東組, 公司(share group) 就需要收到SMS
                                    //2019-08-27 OP#30229,OP#33119 股東下線設定 接收現金開工信息(股東本戶設定了收，就要發給股東本戶，下線獨立戶口設定了收，就要發給股東) 和 wRollSMSUnderAgent編輯戶口裡面的接收下線訊息（轉碼和上下數）是OR的關係
                                    if (_IOU.wRollSMSUnderAgent == 'N') {
                                        if (_IOU.wIsShareGrp == 'Y' /*|| _IOU.wAgentLevel == 1*/) {
                                            smsSend = false;
                                        }
                                        //如果ROLLING CASH 沒有欠MARKER, 又沒有佔成B單, 不發送, 除level3
                                        if (pRt.pSMSType == SMSTemplateType.SMS_ROLLING_CASH) {
                                            if ((_smsDataObj as SMSRollingCashModel).wOutStandingAmt == 0 &&
                                                _IOU.wAgentCodeIn != pRt.pAgentCodeIn &&
                                                !_SMSLineBPlayList.Where(s => s.wRatio > 0).Select(s => s.wAgentCodeIn).Contains(_IOU.wAgentCodeIn) /*&&
                                                (_IOU.wAgentLevel != 3 || (_SMSLineBPlayList.Count() == 0 && _IOU.wAgentLevel == 3))*/) {
                                                smsSend = false;
                                            }

                                            //2019-08-27 R#61729,OP#30229 如果股東設定了下線獨立戶口接收現金開工信息,就需要發給股東
                                            if (smsSend == false && _CheckInSMSSet.UpLvlAgentCodeIn == _IOU.wAgentCodeIn && _CheckInSMSSet.IsReceiveCashCheckInSMS == "Y") {
                                                smsSend = true;
                                            }
                                        }
                                        if (pRt.pSMSType == SMSTemplateType.SMS_TABLEROLL) {
                                            if ((_smsDataObj as SMSRollingModel).wOutStandingAmt == 0 && (_smsDataObj as SMSRollingModel).wCapitalCIOU == 0 &&
                                                (_smsDataObj as SMSRollingModel).wCapitalIOU == 0 && (_smsDataObj as SMSRollingModel).wCapitalShare == 0 &&
                                                (_smsDataObj as SMSRollingModel).wCapitalMIOU == 0 &&
                                                _IOU.wAgentCodeIn != pRt.pAgentCodeIn &&
                                                !_SMSLineBPlayList.Where(s => s.wRatio > 0).Select(s => s.wAgentCodeIn).Contains(_IOU.wAgentCodeIn) /*&&
                                                (_IOU.wAgentLevel != 3 || (_SMSLineBPlayList.Count() == 0 && _IOU.wAgentLevel == 3))*/) {
                                                smsSend = false;
                                            }
                                        }
                                    }
                                    #endregion check send sms

                                    if (smsSend) {
                                        SetBeforeProcessSMS(_agent, _rtnStrList[0], _smsMessage, pRt, _SMSTelDtl, _smsType, __SMSUserType.Agent, pRt.pPreviewMode, ref pMsg);
                                        _SMSResultModel = new Share.Models.SMS.SMSResultModel();
                                        _SMSResultModel.wAgentCName = _agent.wCName;
                                        _SMSResultModel.wAgentCodeIn = _agent.wAgentCodeIn;
                                        _SMSResultModel.wAgentCode = _agent.wAgentCode;
                                        _SMSResultModel.wAgentEName = _agent.wEName;
                                        _SMSResultModel.wTelNo = _telStr;
                                        _SMSResultModel.wMessage = _rtnStrList[0];
                                        _rtnSMSList.Add(_SMSResultModel);

                                    }
                                    //管理層, 只收取LEVEL 3 的上線SMS 
                                    if (_agent.wAgentLevel == 3) {
                                        #region 管理層 Template
                                        GetSMSLvlTemplate(_smsTemplateType.ToString(), (int)RecipientType.MANAGEMENT, "zh-TW", ref _l1List, ref _l2List, ref _l3List);
                                        _se.SetRules(_l1List, _l2List, _l3List);

                                        _ReturnSMSEbola = new SMSEbola() {
                                            Lang = "zh-TW",//pRt.bLang,
                                            TemplateType = _smsEbolaTemplateType,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                                            RecipientType = RecipientType.MANAGEMENT//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                                        };
                                        if (pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_OPEN || pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_OPENCONT ||
                                          pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_CLOSE || pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_CLOSECONT ||
                                          pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_ADDCAPITAL || pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_SETTLE_CU ||
                                          pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_OPENCONTADDCAPITAL) {
                                            _ReturnSMSEbola.Data.Add("telRec", _telRec);
                                        }
                                        _ReturnSMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);
                                        _ReturnSMSEbola.Data.Add(_upLevelKey, _trm);
                                        _ReturnSMSEbola.Data.Add(_globalKey, _globalModel);
                                        if (pRt.pSMSType == SMSTemplateType.SMS_TABLEROLL)
                                            _ReturnSMSEbola.Data.Add("iou", _dataTableRollIOU);
                                        _ReturnSMSEbola = _se.SMSEngineProcess(
                                           _ReturnSMSEbola
                                           , null);
                                        _rtnStrList = new List<string>();
                                        _rtnStrList.Add(_ReturnSMSEbola.DebugStageList.Last().Content);

                                        //#region OP#33678
                                        //if (_smsTypeToIOURelatedAgentLst.Contains(pRt.pSMSType)) {
                                        //    var _thisAgentCreditlabel = _dc.GetSMSAgentCreditLabel(_SMSIOUResult.wAgentCodeIn).ToList();

                                        //    foreach (GetSMSAgentRelation_DisplayResult agentRelation in _agentRelationLst) {
                                        //        var _creditlabelLsts = _dc.GetSMSAgentCreditLabel(agentRelation.wAgentCodeIn).ToList();

                                        //        if (_creditlabelLsts.Count > 0 || _thisAgentCreditlabel.Count > 0) {
                                        //            _IsSendToRelatedAgentFollower = true;
                                        //            break;
                                        //        }
                                        //    }

                                        //    // OP#33781
                                        //    if (_IsSendToRelatedAgentFollower && _thisAgentCreditlabel.Count == 0 &&
                                        //        (_smsType == SMSTemplateType.SMS_IOU || _smsType == SMSTemplateType.SMS_IOU_FOREIGN || _smsType == SMSTemplateType.SMS_IOU_OPERATE)) {
                                        //        ManageSMSTypeList.Add(SMSTemplateType.SMS_IOU_RELATED_AGENT);
                                        //    }
                                        //}
                                        //#endregion

                                        #endregion 管理層 Template
                                        foreach (string _manageSMSType in ManageSMSTypeList) {
                                            //SEARCH SMS 有管理層
                                            List<GetUsrSMSGroupBySMSTypeResult> _GetUsrSMSGroupBySMSTypeLst = new List<GetUsrSMSGroupBySMSTypeResult>();
                                            _GetUsrSMSGroupBySMSTypeLst = _dc.GetUsrSMSGroupBySMSType(__SMSUserType.Management, 0, _manageSMSType).ToList();
                                            //如有管理層
                                            if (_GetUsrSMSGroupBySMSTypeLst.Count > 0) {
                                                //管理層電話, 如果有2個管理層, 會所以管理層及電話以一個header 生成
                                                _ManageSMSTelList = new List<GetUsrSMSTel_ForManageResult>();
                                                _ManageSMSTelList = _dc.GetUsrSMSTel_ForManage(pRt.pLineGrp, _manageSMSType, _agent.wAgentCodeIn, pRt.pCompNo).ToList();
                                                _telStr = "";
                                                _SMSTelDtl = new List<eSMSTelDtl>();
                                                foreach (GetUsrSMSTel_ForManageResult _telRecord in _ManageSMSTelList) {
                                                    _SMSTelDtl.Add(new eSMSTelDtl {
                                                        wLang = __Lang.HKG,
                                                        wTelNo = _telRecord.wTel,
                                                        wSMSGrp = _telRecord.wSMSGrp,
                                                        wIsIntApp = _telRecord.wIsIntApp,
                                                        wIsSunPeople = _telRecord.wIsSunPeople,
                                                        wIsSunPeopleID = _telRecord.wIsSunPeopleID,
                                                        wIsUOApp = _telRecord.wIsUOApp,
                                                        wIsUOSMS = _telRecord.wIsUOSMS
                                                    });
                                                    if (!string.IsNullOrEmpty(_telStr))
                                                        _telStr += ", \r\n";
                                                    _telStr += _telRecord.wTel;
                                                }
                                                _smsMessage = new List<SMSMessage>();
                                                _smsMessage.Add(new SMSMessage { wLang = "HKG", wMessage = _rtnStrList[0] });
                                                SetBeforeProcessSMS(new GetAgent_ByKeyResult(), _rtnStrList[0], _smsMessage, pRt, _SMSTelDtl, _smsType, __SMSUserType.Management, pRt.pPreviewMode, ref pMsg);
                                            }
                                        }
                                    }

                                    #region MD Follow SMS OP#11497
                                    if (_smsTypeToFollowStaff.Contains(pRt.pSMSType.ToString()) || _smsTypeToFollowTeam.Contains(pRt.pSMSType.ToString())) {
                                        if ((_FollowLevel3Lst.Contains(pRt.pSMSType.ToString()) && _agent.wAgentLevel == 3) ||
                                            (_FollowNoUpLevelLst.Contains(pRt.pSMSType.ToString()) && _IOU.wAgentCodeIn == pRt.pAgentCodeIn) ||
                                            (!_FollowLevel3Lst.Contains(pRt.pSMSType.ToString()) && !_FollowNoUpLevelLst.Contains(pRt.pSMSType.ToString()))
                                            ) {
                                            #region 管理層 Template
                                            GetSMSLvlTemplate(_smsTemplateType.ToString(), (int)RecipientType.MANAGEMENT, "zh-TW", ref _l1List, ref _l2List, ref _l3List);
                                            _se.SetRules(_l1List, _l2List, _l3List);

                                            _ReturnSMSEbola = new SMSEbola() {
                                                Lang = "zh-TW",//pRt.bLang,
                                                TemplateType = _smsEbolaTemplateType,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                                                RecipientType = RecipientType.MANAGEMENT//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                                            };
                                            if (pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_OPEN || pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_OPENCONT ||
                                              pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_CLOSE || pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_CLOSECONT ||
                                              pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_ADDCAPITAL || pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_SETTLE_CU ||
                                              pRt.pSMSType == SMSTemplateType.SMS_FOREIGN_OPENCONTADDCAPITAL) {
                                                _ReturnSMSEbola.Data.Add("telRec", _telRec);
                                            }
                                            _ReturnSMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);
                                            _ReturnSMSEbola.Data.Add(_upLevelKey, _trm);
                                            _ReturnSMSEbola.Data.Add(_globalKey, _globalModel);
                                            if (pRt.pSMSType == SMSTemplateType.SMS_TABLEROLL)
                                                _ReturnSMSEbola.Data.Add("iou", _dataTableRollIOU);
                                            _ReturnSMSEbola = _se.SMSEngineProcess(
                                               _ReturnSMSEbola
                                               , null);
                                            _rtnStrList = new List<string>();
                                            _rtnStrList.Add(_ReturnSMSEbola.DebugStageList.Last().Content);
                                            #endregion 管理層 Template
                                            _telStr = "";
                                            _SMSTelDtl = new List<eSMSTelDtl>();
                                            AgentFollowLst = new List<GetSMSAgentFollowTelResult>();
                                            TeamFollowLst = new List<GetSMSAgentFollowTelResult>();
                                            //OP#11497
                                            if (_MDStaffFollowSMSLst.Contains(pRt.pSMSType.ToString()))
                                                _SMSAgentFollowTel = _dc.GetSMSAgentFollowTel(pRt.pSMSType.ToString(), pRt.pRowID, _IOU.wAgentCodeIn, "DEVELOP", "Y").ToList();
                                            else
                                                _SMSAgentFollowTel = _dc.GetSMSAgentFollowTel(pRt.pSMSType.ToString(), pRt.pRowID, _IOU.wAgentCodeIn, "", "N").ToList();

                                            //#region OP#33678
                                            //if (_smsTypeToIOURelatedAgentLst.Contains(pRt.pSMSType)) {
                                            //    _SMSAgentFollow.AddRange(_dc.GetSMSAgentFollow(pRt.pSMSType.ToString(), pRt.pRowID, _IOU.wAgentCodeIn, "CENTRALCREDIT", "Y").ToList());

                                            //    if (_IsSendToRelatedAgentFollower) {
                                            //        var _tmpFollowLst = new List<GetSMSAgentFollowResult>();

                                            //        foreach (GetSMSAgentRelation_DisplayResult agentRelation in _agentRelationLst) {
                                            //            _tmpFollowLst = _dc.GetSMSAgentFollow(pRt.pSMSType.ToString(), pRt.pRowID, agentRelation.wAgentCodeIn, "", "Y").ToList();

                                            //            _SMSAgentFollow.AddRange(_tmpFollowLst.Where(m => !_SMSAgentFollow.Select(s => s.wADAccount).Contains(m.wADAccount) && (m.wDeptCode == "DEVELOP" || m.wDeptCode == "CENTRALCREDIT")).ToList());
                                            //        }
                                            //    }
                                            //}
                                            //#endregion

                                            AgentFollowLst = _SMSAgentFollowTel.Where(s => s.wIDType == "AD").ToList();
                                            TeamFollowLst = _SMSAgentFollowTel.Where(s => s.wIDType == "GROUP").ToList();

                                            if (_smsTypeToFollowStaff.Contains(pRt.pSMSType.ToString())) {

                                                foreach (GetSMSAgentFollowTelResult _followRecord in AgentFollowLst) {
                                                    _SMSTelDtl.Add(new eSMSTelDtl {
                                                        wLang = __Lang.HKG,
                                                        wTelNo = _followRecord.wSunPeopleID,
                                                        wSMSGrp = "",
                                                        wIsIntApp = 'N',
                                                        wIsSunPeople = 'N',
                                                        wIsUOApp = 'N',
                                                        wIsUOSMS = 'N',
                                                        wIsSunPeopleID = 'A'
                                                    });
                                                    if (!string.IsNullOrEmpty(_telStr))
                                                        _telStr += ", \r\n";
                                                    _telStr += _followRecord.wSunPeopleID;
                                                }
                                            }
                                            if (_smsTypeToFollowTeam.Contains(pRt.pSMSType.ToString())) {
                                                if (pRt.pSMSType == SMSTemplateType.SMS_ROLLING_CASH) {
                                                    foreach (GetSMSAgentFollowTelResult _teamID in TeamFollowLst) {
                                                        _SMSTelDtl.Add(new eSMSTelDtl {
                                                            wLang = __Lang.HKG,
                                                            wTelNo = _teamID.wSunPeopleID,
                                                            wSMSGrp = "",
                                                            wIsIntApp = 'N',
                                                            wIsSunPeople = 'A',
                                                            wIsUOApp = 'N',
                                                            wIsUOSMS = 'N',
                                                            wIsSunPeopleID = 'N'
                                                        });
                                                        if (!string.IsNullOrEmpty(_telStr))
                                                            _telStr += ", \r\n";
                                                        _telStr += _teamID.wSunPeopleID;
                                                    }
                                                } else {
                                                    foreach (GetSMSAgentFollowTelResult _teamID in TeamFollowLst) {
                                                        string _SunPeopleID;
                                                        if (_SpecialTeamForTran.ContainsKey(_teamID.wTeamName)) {
                                                            _SunPeopleID = _SpecialTeamForTran[_teamID.wTeamName];
                                                        } else {
                                                            _SunPeopleID = _teamID.wSunPeopleID;
                                                        }

                                                        _SMSTelDtl.Add(new eSMSTelDtl {
                                                            wLang = __Lang.HKG,
                                                            wTelNo = _SunPeopleID,
                                                            wSMSGrp = "",
                                                            wIsIntApp = 'N',
                                                            wIsSunPeople = 'A',
                                                            wIsUOApp = 'N',
                                                            wIsUOSMS = 'N',
                                                            wIsSunPeopleID = 'N'
                                                        });
                                                        if (!string.IsNullOrEmpty(_telStr))
                                                            _telStr += ", \r\n";
                                                        _telStr += _teamID.wSunPeopleID;
                                                    }
                                                }
                                            }
                                            _smsMessage = new List<SMSMessage>();
                                            _smsMessage.Add(new SMSMessage { wLang = "HKG", wMessage = _rtnStrList[0] });
                                            SetBeforeProcessSMS(new GetAgent_ByKeyResult(), _rtnStrList[0], _smsMessage, pRt, _SMSTelDtl, _smsType, __SMSUserType.Management, pRt.pPreviewMode, ref pMsg);

                                        }
                                    }
                                    #endregion MD Follow SMS OP#11497
                                    _isDirectlyInvolved = false;

                                    pMsg = "";


                                } catch (Exception _ex) {
                                    //AcsUtils.WriteEvtLog("", _ex);
                                    AcsUtils.WriteEvtLog("SMSInfo", new Exception(pRt.pRowID + " " + pRt.pSMSType.ToString() + " " + _ex.Message));
                                } finally {
                                    _smsLevel++;
                                }
                            } // End _SMSLineIOUOutstanding foreach

                        }
                        #endregion
                        #endregion set sms ebola

                    }
                }

                return _rtnSMSList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                switch (pRt.pSMSType) {
                    case SMSTemplateType.SMS_CUSTWINLOSS_OPEN:
                    case SMSTemplateType.SMS_SCMV3_CUSTWINLOSS_OPEN:
                    case SMSTemplateType.SMS_CUSTWINLOSS_EXIT:
                    case SMSTemplateType.SMS_MD_TRIP:
                    case SMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2:
                        SendErrorAlert(pRt.pRowID, pRt.pSMSType, _ex.Message, ref pMsg);
                        break;
                }

                AcsUtils.WriteEvtLog("SMSInfo", new Exception(pRt.pRowID + " " + pRt.pSMSType.ToString() + " " + _ex.Message + " " + pMsg));
                if (orgRt.pSMSRecoveryModel == null)
                    SetSMSRecoveryModel(orgRt, _RecModel, orgRt.pRowID, orgRt.pSMSType);
                throw new Exception(_ex.Message);
            }
        }


        public List<RollsMary.Share.Models.SMS.SMSResultModel> SetTransferSMSCentre(SetTransferSMSCentreRt pRt, ref string pMsg) {
            List<string> _rtnStrList = new List<string>();
            List<RollsMary.Share.Models.SMS.SMSResultModel> _rtnSMSList = new List<RollsMary.Share.Models.SMS.SMSResultModel>();
            RollsMary.Share.Models.SMS.SMSResultModel _SMSResultModel = new Share.Models.SMS.SMSResultModel();
            try {
                using (SMSEngineCore _se = new SMSEngineCore()) {
                    using (SMSDataContext _dc = new SMSDataContext(connectionString)) {
                        string _lang = "zh-TW";
                        SMSEbola _SMSEbola;
                        SMSEbola _ReturnSMSEbola;
                        Dictionary<string, object> smsDataObjDict = new Dictionary<string, object>();
                        List<SMSStage1Model> _l1List = new List<SMSStage1Model>();
                        List<SMSStage2Model> _l2List = new List<SMSStage2Model>();
                        List<SMSStage3Model> _l3List = new List<SMSStage3Model>();
                        TemplateType _smsEbolaTemplateType = new TemplateType();
                        RecipientType _smsRecipientType = new RecipientType();
                        string _smsType = pRt.pSMSType.ToString();
                        bool _displayUserIdOnly = _dc.GetSysTable_ByItemCode_SMS("SMS_DISPLAYUSERIDONLY").Select(s => s.wValue).FirstOrDefault() == "Y";

                        //Transfer - GUID + AgentCodeIn
                        List<GetTransferAllTran_SMSResult> _TransferAllTranLst = new List<GetTransferAllTran_SMSResult>();
                        bool hasIOUTran = false;

                        //data set
                        SMSCentreModel smsCentreModel = new SMSCentreModel();
                        smsCentreModel.wStoreAmtDict = new Dictionary<string, decimal>();
                        smsCentreModel.wStoreAmtDictByType = new Dictionary<string, Dictionary<string, decimal>>();
                        smsCentreModel.wStoreChangeAmtDict = new Dictionary<string, decimal>();
                        smsCentreModel.wChipIAmtDict = new Dictionary<string, decimal>();
                        smsCentreModel.wCapitalFAmtDict = new Dictionary<string, decimal>();
                        smsCentreModel.wCapitalMAmtDict = new Dictionary<string, decimal>();
                        smsCentreModel.wCapitalHAmtDict = new Dictionary<string, decimal>();
                        smsCentreModel.wCapitalCAmtDict = new Dictionary<string, decimal>();
                        smsCentreModel.wCapitalSAmtDict = new Dictionary<string, decimal>();
                        smsCentreModel.wCapitalOAmtDict = new Dictionary<string, decimal>();
                        smsCentreModel.wCapitalGAmtDict = new Dictionary<string, decimal>();
                        List<GetAgentLevelLst_ByAgentCodeInResult> _AgentLevelLstList = new List<GetAgentLevelLst_ByAgentCodeInResult>();
                        GetAgent_ByKeyResult _agent = new GetAgent_ByKeyResult();
                        Share.Models.SMS.ChipTranStoreModel _ChipTranStore = null;
                        Share.Models.SMS.SMSCapitalTranModel _SMSCapitalTran = null;
                        Share.Models.SMS.SMSCapitalTranModel _SMSCapitalFTran = null;
                        Share.Models.SMS.SMSCapitalTranModel _SMSCapitalMTran = null;
                        Share.Models.SMS.SMSCapitalTranModel _SMSCapitalSTran = null;
                        Share.Models.SMS.SMSCapitalTranModel _SMSCapitalCTran = null;
                        Share.Models.SMS.SMSCapitalTranModel _SMSCapitalOTran = null;
                        Share.Models.SMS.SMSCapitalTranModel _SMSCapitalHTran = null;
                        Share.Models.SMS.SMSCapitalTranModel _SMSCapitalGTran = null;
                        SMSIOUModel _SMSIOUResult = new SMSIOUModel();
                        List<SMSIOUModel> _SMSIOUList = new List<SMSIOUModel>();
                        List<GetSMSLineIOUOutstandingResult> _SMSLineIOUOutstanding = new List<GetSMSLineIOUOutstandingResult>();
                        List<GetSMSLineBPlayResult> _SMSLineBPlayList = new List<GetSMSLineBPlayResult>();
                        List<GetSMSIOURefNoResult> _SMSIOURefNo = new List<GetSMSIOURefNoResult>();
                        List<string> ManageSMSTypeList = new List<string>();

                        /*
                        使用 SetBeforeProcessSMS(_agent, _rtnStrList[0], _smsMessage, pRt, _SMSTelDtl, _smsType, ref pMsg); 發送SMS
                        _rtnStrList[0] 系統顯示給職員用的中文MSG
                        _smsMessage 不同語言 的 MSG內容
                        _SMSTelDtl 不同電話使用 的 語言
                         */
                        List<eSMSTelDtl> _SMSTelDtl = new List<eSMSTelDtl>();
                        List<SMSMessage> _smsMessage = new List<SMSMessage>();

                        List<GetUsrSMSTelResult> _UsrSMSTelList = new List<GetUsrSMSTelResult>();
                        List<GetUsrSMSTel_ForManageResult> _ManageSMSTelList = new List<GetUsrSMSTel_ForManageResult>();

                        // OP#38966, C-Team & D-Team信息分流優化 for 交易動態
                        Dictionary<string, string> _SpecialTeamForTran = new Dictionary<string, string>();
                        _SpecialTeamForTran.Add("客戶推廣-C", "=bw6k7");
                        _SpecialTeamForTran.Add("客戶推廣D-A1", "=bw6k8");
                        _SpecialTeamForTran.Add("客戶推廣D-P1", "=bw6k8");
                        _SpecialTeamForTran.Add("客戶推廣D-A2", "=bw6k8");
                        _SpecialTeamForTran.Add("客戶推廣D-P2", "=bw6k8");
                        _SpecialTeamForTran.Add("客戶推廣D-A3", "=bw6k8");
                        _SpecialTeamForTran.Add("客戶推廣D-P3", "=bw6k8");

                        string _telStr = "";
                        #region Data
                        _smsEbolaTemplateType = TemplateType.SMS_TRANSFER_CENTRE;
                        _smsRecipientType = RecipientType.AGENT;
                        _TransferAllTranLst = _dc.GetTransferAllTran_SMS(pRt.pGuid, pRt.pAgentCodeIn).ToList();
                        _AgentLevelLstList = _dc.GetAgentLevelLst_ByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                        if (_TransferAllTranLst.Any()) {
                            foreach (GetTransferAllTran_SMSResult transferResult in _TransferAllTranLst) {
                                smsCentreModel.wIsVoid = pRt.pIsVoid;
                                if (transferResult.wTransferType == TransferType.CHIP.ToString() && pRt.pSMSType != SMSTemplateType.SMS_IOU_HOLDCARD) {
                                    #region Chip Transation Data
                                    _ChipTranStore = _dc.GetSMSChip(transferResult.RowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.ChipTranStoreModel>()).FirstOrDefault();

                                    decimal? _ratio = null;
                                    if (pRt.pFlowCd == "EasyBetWallet_V3" || pRt.pFlowCd == "SCMv3_EasyBet") {
                                        var _u = _dc.SCMv3_GetTelebetWalletTranByRowID(pRt.pTelebetWalletRowID).FirstOrDefault();
                                        _ratio = _u?.Ratio;
                                    } else {
                                        var _u = _dc.GetTelebetAgentWalletTranByRowID(pRt.pTelebetWalletRowID).FirstOrDefault();
                                        _ratio = _u?.wRatio;
                                    }

                                    if (string.IsNullOrEmpty(smsCentreModel.wAgentCode)) {
                                        smsCentreModel.wAgentCode = _ChipTranStore.wAgentCode;
                                        smsCentreModel.wAgentCodeIn = _ChipTranStore.wAgentCodeIn;
                                        smsCentreModel.wAgentLine = _ChipTranStore.wAgentLine;
                                        smsCentreModel.wAgentCName = _ChipTranStore.wAgentCName;
                                        smsCentreModel.wAgentEName = _ChipTranStore.wAgentEName;
                                        smsCentreModel.wCurDateTime = _ChipTranStore.wCurDateTime;
                                        smsCentreModel.wUpdBy = _ChipTranStore.wUpdBy;
                                        smsCentreModel.wUsrId = _ChipTranStore.wUsrId;
                                        smsCentreModel.wUpdByCName = transferResult.wRemittanceRID != 0 ? "" : _ChipTranStore.wUpdByCName;
                                        smsCentreModel.wAuthByUsrId = _ChipTranStore.wAuthByUsrId;
                                        smsCentreModel.wAuthByCName = transferResult.wRemittanceRID != 0 ? "" : _ChipTranStore.wAuthByCName;
                                        smsCentreModel.wDepositor = _ChipTranStore.wDepositor;
                                        smsCentreModel.wRemark = _ChipTranStore.wRemarkStr;
                                        smsCentreModel.wMthInterestAmtStr = _ChipTranStore.wMthInterestAmtStr;
                                        smsCentreModel.wCFLabel = _ChipTranStore.wCFLabel;
                                        pRt.pRowID = transferResult.RowID;
                                        smsCentreModel.wRatioStr = _ratio == null ? "" : "- " + Convert.ToInt32(_ratio).ToString() + "%"; //2018-10-08,OP#21377, 代理存取錢包優化SMS,加占成
                                    }
                                    if (transferResult.wType == "B") {
                                        if (!smsDataObjDict.ContainsKey("ChipB"))
                                            smsDataObjDict.Add("ChipB", _ChipTranStore);
                                        if (transferResult.wPrtPage == 1) {
                                            if (!smsCentreModel.wStoreAmtDict.ContainsKey(transferResult.wCurrCode)) {
                                                smsCentreModel.wStoreAmtDict.Add(transferResult.wCurrCode, decimal.Zero);
                                            }
                                            smsCentreModel.wStoreAmtDict[transferResult.wCurrCode] += ((transferResult.wAmount ?? 0) * (transferResult.wTranType == "CS" ? 1 : -1));

                                            if (!smsCentreModel.wStoreAmtDictByType.ContainsKey(transferResult.wCurrCode)) {
                                                smsCentreModel.wStoreAmtDictByType.Add(transferResult.wCurrCode, new Dictionary<string, decimal>());

                                            }
                                            if (!smsCentreModel.wStoreAmtDictByType[transferResult.wCurrCode].ContainsKey(transferResult.wSubTypeGrp)) {
                                                smsCentreModel.wStoreAmtDictByType[transferResult.wCurrCode].Add(transferResult.wSubTypeGrp, decimal.Zero);
                                            }

                                            smsCentreModel.wStoreAmtDictByType[transferResult.wCurrCode][transferResult.wSubTypeGrp] += ((transferResult.wAmount ?? 0) * (transferResult.wTranType == "CS" ? 1 : -1));

                                        } else {
                                            if (!smsCentreModel.wStoreChangeAmtDict.ContainsKey(transferResult.wCurrCode))
                                                smsCentreModel.wStoreChangeAmtDict.Add(transferResult.wCurrCode, decimal.Zero);
                                            smsCentreModel.wStoreChangeAmtDict[transferResult.wCurrCode] += ((transferResult.wAmount ?? 0) * (transferResult.wTranType == "CS" ? 1 : -1));
                                        }
                                    } else if (transferResult.wType == "I") {
                                        if (!smsCentreModel.wChipIAmtDict.ContainsKey(transferResult.wCurrCode))
                                            smsCentreModel.wChipIAmtDict.Add(transferResult.wCurrCode, decimal.Zero);
                                        smsCentreModel.wChipIAmtDict[transferResult.wCurrCode] += ((transferResult.wAmount ?? 0) * (transferResult.wTranType == "CS" ? 1 : -1));
                                    }
                                    #endregion Chip Transation Data
                                } else if (transferResult.wTransferType == TransferType.CAPITAL.ToString()) {
                                    //Handle Level - w2ChipBBalanceLocal
                                    if (!smsDataObjDict.ContainsKey("ChipB"))
                                        smsDataObjDict.Add("ChipB", new ChipTranStoreModel());
                                    #region Capital Transation Data
                                    if (string.IsNullOrEmpty(smsCentreModel.wAgentCode)) {
                                        _SMSCapitalTran = _dc.GetSMSCapital(transferResult.RowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSCapitalTranModel>()).FirstOrDefault();
                                        smsCentreModel.wAgentCode = _SMSCapitalTran.wAgentCode;
                                        smsCentreModel.wAgentCodeIn = _SMSCapitalTran.wAgentCodeIn;
                                        smsCentreModel.wAgentLine = _SMSCapitalTran.wAgentLine;
                                        smsCentreModel.wAgentCName = _SMSCapitalTran.wAgentCName;
                                        smsCentreModel.wAgentEName = _SMSCapitalTran.wAgentEName;
                                        smsCentreModel.wCurDateTime = _SMSCapitalTran.wCurDateTime;
                                        smsCentreModel.wUpdBy = _SMSCapitalTran.wUpdBy;
                                        smsCentreModel.wUsrId = _SMSCapitalTran.wUsrId;
                                        smsCentreModel.wUpdByCName = _SMSCapitalTran.wUpdByCName;
                                        smsCentreModel.wAuthByUsrId = _SMSCapitalTran.wAuthByUsrId;
                                        smsCentreModel.wAuthByCName = _SMSCapitalTran.wAuthByCName;
                                        smsCentreModel.wDepositor = _SMSCapitalTran.wDepositor;
                                        smsCentreModel.wRemark = _SMSCapitalTran.wType.Value == 'H' ? string.Join("\r\n", _TransferAllTranLst.Where(m => m.wTransferType == TransferType.CAPITAL.ToString() && m.wType == "H").Select(s => s.wRemark).ToList()) : _SMSCapitalTran.wRemark;
                                        smsCentreModel.wCFLabel = _SMSCapitalTran.wCFLabel;
                                        pRt.pRowID = transferResult.RowID;
                                    }
                                    switch (transferResult.wType) {
                                        case "F":
                                            if (!smsCentreModel.wCapitalFAmtDict.ContainsKey(transferResult.wCurrCode))
                                                smsCentreModel.wCapitalFAmtDict.Add(transferResult.wCurrCode, decimal.Zero);
                                            smsCentreModel.wCapitalFAmtDict[transferResult.wCurrCode] += ((transferResult.wAmount ?? 0) * (transferResult.wTranType == "CS" ? 1 : -1));
                                            if (_SMSCapitalFTran == null) {
                                                if (_SMSCapitalTran != null)
                                                    _SMSCapitalFTran = _SMSCapitalTran;
                                                else
                                                    _SMSCapitalFTran = _dc.GetSMSCapital(transferResult.RowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSCapitalTranModel>()).FirstOrDefault();
                                                _SMSCapitalFTran.wType = 'F';
                                                if (!smsDataObjDict.ContainsKey("CapitalF"))
                                                    smsDataObjDict.Add("CapitalF", _SMSCapitalFTran);
                                            }
                                            break;
                                        case "M":
                                            if (!smsCentreModel.wCapitalMAmtDict.ContainsKey(transferResult.wCurrCode))
                                                smsCentreModel.wCapitalMAmtDict.Add(transferResult.wCurrCode, decimal.Zero);
                                            smsCentreModel.wCapitalMAmtDict[transferResult.wCurrCode] += ((transferResult.wAmount ?? 0) * (transferResult.wTranType == "CS" ? 1 : -1));
                                            if (_SMSCapitalMTran == null) {
                                                if (_SMSCapitalTran != null)
                                                    _SMSCapitalMTran = _SMSCapitalTran;
                                                else
                                                    _SMSCapitalMTran = _dc.GetSMSCapital(transferResult.RowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSCapitalTranModel>()).FirstOrDefault();
                                                _SMSCapitalMTran.wType = 'M';
                                                if (!smsDataObjDict.ContainsKey("CapitalM"))
                                                    smsDataObjDict.Add("CapitalM", _SMSCapitalMTran);
                                                smsCentreModel.wMthInterestAmtStr = _SMSCapitalMTran.wMthInterestAmtStr;
                                            }
                                            break;
                                        case "S":
                                            if (!smsCentreModel.wCapitalSAmtDict.ContainsKey(transferResult.wCurrCode))
                                                smsCentreModel.wCapitalSAmtDict.Add(transferResult.wCurrCode, decimal.Zero);
                                            smsCentreModel.wCapitalSAmtDict[transferResult.wCurrCode] += ((transferResult.wAmount ?? 0) * (transferResult.wTranType == "CS" ? 1 : -1));
                                            if (_SMSCapitalSTran == null) {
                                                if (_SMSCapitalTran != null)
                                                    _SMSCapitalSTran = _SMSCapitalTran;
                                                else
                                                    _SMSCapitalSTran = _dc.GetSMSCapital(transferResult.RowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSCapitalTranModel>()).FirstOrDefault();
                                                _SMSCapitalSTran.wType = 'S';
                                                if (!smsDataObjDict.ContainsKey("CapitalS"))
                                                    smsDataObjDict.Add("CapitalS", _SMSCapitalSTran);
                                            }
                                            break;
                                        case "C":
                                            if (!smsCentreModel.wCapitalCAmtDict.ContainsKey(transferResult.wCurrCode))
                                                smsCentreModel.wCapitalCAmtDict.Add(transferResult.wCurrCode, decimal.Zero);
                                            smsCentreModel.wCapitalCAmtDict[transferResult.wCurrCode] += ((transferResult.wAmount ?? 0) * (transferResult.wTranType == "CS" ? 1 : -1));
                                            if (_SMSCapitalCTran == null) {
                                                if (_SMSCapitalTran != null)
                                                    _SMSCapitalCTran = _SMSCapitalTran;
                                                else
                                                    _SMSCapitalCTran = _dc.GetSMSCapital(transferResult.RowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSCapitalTranModel>()).FirstOrDefault();
                                                _SMSCapitalCTran.wType = 'C';
                                                if (!smsDataObjDict.ContainsKey("CapitalC"))
                                                    smsDataObjDict.Add("CapitalC", _SMSCapitalCTran);
                                            }
                                            break;
                                        case "H":
                                            if (pRt.pSMSType == SMSTemplateType.SMS_IOU_HOLDCARD) {
                                                if (!smsCentreModel.wCapitalHAmtDict.ContainsKey(transferResult.wCurrCode))
                                                    smsCentreModel.wCapitalHAmtDict.Add(transferResult.wCurrCode, decimal.Zero);
                                                smsCentreModel.wCapitalHAmtDict[transferResult.wCurrCode] += ((transferResult.wAmount ?? 0) * (transferResult.wTranType == "CS" ? 1 : -1));
                                                if (_SMSCapitalHTran == null) {
                                                    if (_SMSCapitalTran != null)
                                                        _SMSCapitalHTran = _SMSCapitalTran;
                                                    else
                                                        _SMSCapitalHTran = _dc.GetSMSCapital(transferResult.RowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSCapitalTranModel>()).FirstOrDefault();
                                                    _SMSCapitalHTran.wType = 'H';
                                                    smsCentreModel.wBPlayAgentPortionStr = _SMSCapitalHTran.wBPlayAgentPortionStr;
                                                    if (!smsDataObjDict.ContainsKey("CapitalH"))
                                                        smsDataObjDict.Add("CapitalH", _SMSCapitalHTran);
                                                }
                                                foreach (GetTransferAllTran_SMSResult _tmpTransferResult in _TransferAllTranLst) {
                                                    if (_tmpTransferResult.wTransferType == TransferType.IOU.ToString() || _tmpTransferResult.wTransferType == TransferType.SPIOU.ToString()) {
                                                        if (_tmpTransferResult.wTranType.EndsWith("O"))
                                                            _smsType = SMSTemplateType.SMS_IOU_HOLDCARD.ToString();
                                                        else if (_tmpTransferResult.wTranType.EndsWith("R"))
                                                            _smsType = SMSTemplateType.SMS_IOURTN_HOLDCARD.ToString();
                                                    }
                                                }
                                            }
                                            break;
                                        case "O":
                                            if (!smsCentreModel.wCapitalOAmtDict.ContainsKey(transferResult.wCurrCode))
                                                smsCentreModel.wCapitalOAmtDict.Add(transferResult.wCurrCode, decimal.Zero);
                                            smsCentreModel.wCapitalOAmtDict[transferResult.wCurrCode] += ((transferResult.wAmount ?? 0) * (transferResult.wTranType == "CS" ? 1 : -1));
                                            if (_SMSCapitalOTran == null) {
                                                if (_SMSCapitalTran != null)
                                                    _SMSCapitalOTran = _SMSCapitalTran;
                                                else
                                                    _SMSCapitalOTran = _dc.GetSMSCapital(transferResult.RowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSCapitalTranModel>()).FirstOrDefault();
                                                _SMSCapitalOTran.wType = 'O';
                                                if (!smsDataObjDict.ContainsKey("CapitalO"))
                                                    smsDataObjDict.Add("CapitalO", _SMSCapitalOTran);
                                            }
                                            break;
                                        case "G":
                                            if (!smsCentreModel.wCapitalGAmtDict.ContainsKey(transferResult.wCurrCode))
                                                smsCentreModel.wCapitalGAmtDict.Add(transferResult.wCurrCode, decimal.Zero);
                                            smsCentreModel.wCapitalGAmtDict[transferResult.wCurrCode] += ((transferResult.wAmount ?? 0) * (transferResult.wTranType == "CS" ? 1 : -1));
                                            if (_SMSCapitalGTran == null) {
                                                if (_SMSCapitalTran != null)
                                                    _SMSCapitalGTran = _SMSCapitalTran;
                                                else
                                                    _SMSCapitalGTran = _dc.GetSMSCapital(transferResult.RowID).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSCapitalTranModel>()).FirstOrDefault();
                                                _SMSCapitalGTran.wType = 'G';
                                                if (!smsDataObjDict.ContainsKey("CapitalG"))
                                                    smsDataObjDict.Add("CapitalG", _SMSCapitalGTran);
                                            }
                                            break;
                                    }
                                    #endregion Capital Transation Data
                                } else if (transferResult.wTransferType == TransferType.IOU.ToString()) {
                                    hasIOUTran = true;
                                } else if (transferResult.wTransferType == TransferType.SPIOU.ToString()) {
                                    hasIOUTran = true;
                                }
                            }
                            #endregion Data
                            //if (hasIOUTran)
                            if (pRt.pSMSType == SMSTemplateType.SMS_IOU_HOLDCARD)
                                smsCentreModel.wIOULst = _dc.GetSMSCentreIOUAmount(pRt.pGuid, "", "HOLD_STORE", "").Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSCentreIOUAmountModel>()).ToList();
                            else
                                smsCentreModel.wIOULst = _dc.GetSMSCentreIOUAmount(pRt.pGuid, "", "", "").Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSCentreIOUAmountModel>()).ToList();

                            ManageSMSTypeList.Add(SMSTemplateType.SMS_TRANSFER_CENTRE);
                            #region Global
                            SMSGlobalModel _globalModel = new SMSGlobalModel();
                            List<GetCompEnquiryTelResult> CompEnquiryTelLst = new List<GetCompEnquiryTelResult>();
                            string _globalKey = "Global";
                            _globalModel.wLineGrpCompCName = pRt.pCageCName;
                            _globalModel.wLineGrpCompEName = pRt.pCageEName;
                            //OP#530 處理SE與EH合併 判斷wCompanyName呈現 星凱 or 星匯
                            _globalModel.wLocationGrp = _dc.GetCompany(null, Int32.MaxValue, 1, pRt.pCageCName).FirstOrDefault().wLocationGrp;

                            CompEnquiryTelLst = _dc.GetCompEnquiryTel(pRt.pCompNo).ToList();
                            if (CompEnquiryTelLst.Count > 0) {
                                foreach (GetCompEnquiryTelResult enquiryTel in CompEnquiryTelLst) {
                                    _globalModel.wEnquiryTel += (string.IsNullOrEmpty(_globalModel.wEnquiryTel) ? "" : ",") + enquiryTel.wTel;
                                }
                            } else
                                _globalModel.wEnquiryTel = "";

                            _globalModel.wGlobalUpdBy = _displayUserIdOnly ? smsCentreModel.wUsrId : (smsCentreModel.wUsrId + " " + smsCentreModel.wUpdByCName);
                            _globalModel.wGlobalAuthBy = _displayUserIdOnly ? smsCentreModel.wAuthByUsrId : (smsCentreModel.wAuthByUsrId + " " + smsCentreModel.wAuthByCName);

                            smsDataObjDict.Add(_globalKey, _globalModel);
                            #endregion
                            #region Send flow
                            int _smsLevel = 1;
                            bool _isDirectlyInvolved = true;
                            List<iouOutStanding> _upBodyList = new List<iouOutStanding>();
                            if (_AgentLevelLstList.Where(q => q.wWrittenLang == __Lang.HKG).Count() == 0) {
                                _upBodyList.Add(new iouOutStanding() { wLang = __Lang.HKG, wUpBody = "" });
                            }
                            //loop 所有上線語言
                            foreach (GetAgentLevelLst_ByAgentCodeInResult _agentLevel in _AgentLevelLstList) {
                                _upBodyList.Add(new iouOutStanding() { wLang = _agentLevel.wWrittenLang, wUpBody = "" });
                            }
                            //loop 上線以生成SMS
                            string _finalBPlayAgentPortionStr = string.Empty;
                            string exclude_sms_OrgBody = _dc.GetSysTable_ByItemCode_SMS("EXCLUDE_SMS_IOU_DETAIL_LINE").Select(s => s.wValue).FirstOrDefault();
                            foreach (GetAgentLevelLst_ByAgentCodeInResult agentLevelResult in _AgentLevelLstList) {
                                if (agentLevelResult.wLvlAgentCodeIn == pRt.pAgentCodeIn || smsCentreModel.wHasIOU == "Y") {
                                    try {
                                        string _CHN_Msg = "";
                                        _agent = _dc.GetAgent_ByKey(agentLevelResult.wLvlAgentCodeIn).FirstOrDefault();

                                        smsCentreModel.wWrittenLang = agentLevelResult.wWrittenLang;
                                        if (agentLevelResult.wLvlAgentCodeIn != pRt.pAgentCodeIn)
                                            smsCentreModel.wIsUpAgent = "Y";
                                        _SMSTelDtl = new List<eSMSTelDtl>();
                                        _smsMessage = new List<SMSMessage>();
                                        _lang = LanguageUtils.CountryCodeToLangCode(agentLevelResult.wWrittenLang);

                                        GetSMSLvlTemplate(_smsEbolaTemplateType.ToString(), (int)RecipientType.AGENT, _lang, ref _l1List, ref _l2List, ref _l3List);
                                        _se.SetRules(_l1List, _l2List, _l3List);

                                        _SMSEbola = new SMSEbola() {
                                            Lang = _lang,
                                            TemplateType = _smsEbolaTemplateType,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                                            RecipientType = RecipientType.AGENT//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                                        };
                                        #region IOU Body
                                        GetSMSLineIOUOutstandingResult _IOU = _SMSLineIOUOutstanding.Where(s => s.wAgentCodeIn == agentLevelResult.wLvlAgentCodeIn).FirstOrDefault();
                                        Share.Models.SMS.SMSLineIOUModel _trm = new SMSLineIOUModel();
                                        if (_IOU != null)
                                            _trm = _IOU.CastWithPropertyNames<Share.Models.SMS.SMSLineIOUModel>();
                                        if (smsCentreModel.wHasIOU == "Y") {
                                            _SMSIOUResult.wBPlayAgentPortionStr = string.Empty;
                                            _SMSIOUResult.wWrittenLang = agentLevelResult.wWrittenLang;

                                            _trm.wCageName = pRt.bLineGrpCompCName;
                                            _trm.wAgentList = _SMSLineIOUOutstanding.Select(s => new Share.Models.SMS.AgentModel() {
                                                wAgentCode = s.wAgentCode,
                                                wCName = s.wAgentCName,
                                                wGroupNo = s.wGroupNo,
                                                wAgentNo = s.wAgentNo,
                                                wUseCode = s.wAgentCode + " " + Utils.GetSMSMaskClientName(s.wAgentCName)
                                            }).ToList();
                                            _trm.wIOUList = _SMSIOUList.Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSIOUModel>()).ToList();

                                            if (_IOU.wAgentCodeIn != _SMSIOUResult.wAgentCodeIn && (pRt.pSMSType == SMSTemplateType.SMS_IOU || pRt.pSMSType == SMSTemplateType.SMS_IOURTN)) {
                                                //一定係下至上兩層, _SMSIOUResult 下線, _IOU 上線
                                                if (!String.IsNullOrEmpty(_IOU.wBPlayAgentPortionStr)) {
                                                    //hanled spqGetSMSBPlayShareTelLst returns unstable, 股東時有時無 下線&自己 的佔成
                                                    if (!_IOU.wBPlayAgentPortionStr.Contains(_finalBPlayAgentPortionStr) || String.IsNullOrEmpty(_finalBPlayAgentPortionStr)) {
                                                        _finalBPlayAgentPortionStr += _IOU.wBPlayAgentPortionStr;
                                                    }
                                                    _SMSIOUResult.wBPlayAgentPortionStr = _finalBPlayAgentPortionStr + (String.IsNullOrEmpty(_finalBPlayAgentPortionStr) ? "" : Environment.NewLine);
                                                }
                                            }
                                            _trm.wCageName = pRt.pCageCName;
                                            _trm.wIsDirectlyInvolved = _isDirectlyInvolved;
                                            _trm.wSMSLevel = _smsLevel;
                                            _trm.wExculeAgent = pRt.pExcludeAgent ?? "";

                                            _trm.wUpBody = "";

                                            foreach (iouOutStanding _iouUp in _upBodyList) {
                                                _trm.wWrittenLang = _iouUp.wLang;
                                                if (!exclude_sms_OrgBody.Contains(_trm.wLineGrp) || (_trm.wAgentLevel != 1 && _trm.wAgentLevel != 2))
                                                    _iouUp.wUpBody += _trm.wUpBodyOrg;
                                            }

                                            _trm.wWrittenLang = agentLevelResult.wWrittenLang;
                                            _trm.wUpBody = _upBodyList.Where(q => q.wLang == agentLevelResult.wWrittenLang).FirstOrDefault().wUpBody;

                                            _SMSEbola.Data.Add("upiou", _trm);
                                        }
                                        #endregion IOU Body
                                        #region EBola Gen Data
                                        foreach (string dataKey in smsDataObjDict.Keys) {
                                            if (dataKey == "ChipB")
                                                (smsDataObjDict[dataKey] as ChipTranStoreModel).wWrittenLang = agentLevelResult.wWrittenLang;
                                            else if (dataKey == "CapitalF" || dataKey == "CapitalM" || dataKey == "CapitalH" || dataKey == "CapitalS" || dataKey == "CapitalC" || dataKey == "CapitalO")
                                                (smsDataObjDict[dataKey] as SMSCapitalTranModel).wWrittenLang = agentLevelResult.wWrittenLang;
                                            _SMSEbola.Data.Add(dataKey, smsDataObjDict[dataKey]);
                                        }
                                        _SMSEbola.Data.Add("centre", smsCentreModel);
                                        _SMSEbola = _se.SMSEngineProcess(_SMSEbola, null);

                                        _rtnStrList = new List<string>();
                                        _rtnStrList.Add(_SMSEbola.DebugStageList.Last().Content);
                                        #endregion EBola Gen Data

                                        #region 加入訊息到 _smsMessage
                                        if (agentLevelResult.wWrittenLang == "CHN") {
                                            _CHN_Msg = ChineseConverter.Convert(_SMSEbola.DebugStageList.Last().Content, ChineseConversionDirection.TraditionalToSimplified);
                                            _smsMessage.Add(new SMSMessage { wLang = agentLevelResult.wWrittenLang, wMessage = _CHN_Msg });
                                        } else {
                                            _smsMessage.Add(new SMSMessage { wLang = agentLevelResult.wWrittenLang, wMessage = _SMSEbola.DebugStageList.Last().Content });
                                        }
                                        #endregion 加入訊息到 _smsMessage

                                        #region 如果戶口人語言不是中文, 沒有中文語言MSG, 要GEN 中文 系統顯示用
                                        if (_lang != "zh-TW") {
                                            _lang = "zh-TW";

                                            GetSMSLvlTemplate(_smsEbolaTemplateType.ToString(), (int)_smsRecipientType, "zh-TW", ref _l1List, ref _l2List, ref _l3List);
                                            _se.SetRules(_l1List, _l2List, _l3List);

                                            _ReturnSMSEbola = new SMSEbola() {
                                                Lang = _lang,//pRt.bLang,
                                                TemplateType = _smsEbolaTemplateType,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                                                RecipientType = _smsRecipientType//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                                            };
                                            _trm.wWrittenLang = __Lang.HKG;
                                            smsCentreModel.wWrittenLang = __Lang.HKG;
                                            _SMSIOUResult.wWrittenLang = __Lang.HKG;
                                            if (smsCentreModel.wHasIOU == "Y") {
                                                _trm.wUpBody = _upBodyList.Where(q => q.wLang == __Lang.HKG).FirstOrDefault().wUpBody;
                                            }
                                            foreach (string dataKey in smsDataObjDict.Keys) {
                                                if (dataKey == "ChipB")
                                                    (smsDataObjDict[dataKey] as ChipTranStoreModel).wWrittenLang = __Lang.HKG;
                                                else if (dataKey == "CapitalF" || dataKey == "CapitalM" || dataKey == "CapitalH" || dataKey == "CapitalS" || dataKey == "CapitalC" || dataKey == "CapitalO")
                                                    (smsDataObjDict[dataKey] as SMSCapitalTranModel).wWrittenLang = __Lang.HKG;
                                                _ReturnSMSEbola.Data.Add(dataKey, smsDataObjDict[dataKey]);
                                            }
                                            _ReturnSMSEbola.Data.Add("centre", smsCentreModel);
                                            if (smsCentreModel.wHasIOU == "Y") {
                                                _ReturnSMSEbola.Data.Add("upiou", _trm);
                                            }
                                            _ReturnSMSEbola = _se.SMSEngineProcess(
                                              _ReturnSMSEbola
                                              , null);
                                            _rtnStrList = new List<string>();
                                            _rtnStrList.Add(_ReturnSMSEbola.DebugStageList.Last().Content);
                                        }
                                        #endregion

                                        #region Get Agent Tel
                                        _UsrSMSTelList = new List<GetUsrSMSTelResult>();
                                        _UsrSMSTelList = _dc.GetUsrSMSTel(_agent.wAgentCodeIn, 0, __SMSUserType.Agent, "", _smsType).ToList();
                                        _telStr = "";
                                        foreach (GetUsrSMSTelResult _telRecord in _UsrSMSTelList) {
                                            _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = _telRecord.wTel });
                                            if (!string.IsNullOrEmpty(_telStr))
                                                _telStr += ", \r\n";
                                            _telStr += _telRecord.wTel;
                                        }
                                        #endregion Get Agent Tel

                                        #region check & send agent sms
                                        bool smsSend = true;
                                        //如果不是股東組, 公司(share group) 就需要收到SMS
                                        if (agentLevelResult.wIsShareGrp == 'Y' /*|| _IOU.wAgentLevel == 1*/) {
                                            smsSend = false;
                                        }

                                        if (smsSend) {
                                            SetBeforeProcessSMSCentre(_agent, _rtnStrList[0], _smsMessage, pRt, _SMSTelDtl, _smsType, __SMSUserType.Agent, pRt.pPreviewMode, ref pMsg);
                                            _SMSResultModel = new Share.Models.SMS.SMSResultModel();
                                            _SMSResultModel.wAgentCName = _agent.wCName;
                                            _SMSResultModel.wAgentCodeIn = _agent.wAgentCodeIn;
                                            _SMSResultModel.wAgentCode = _agent.wAgentCode;
                                            _SMSResultModel.wAgentEName = _agent.wEName;
                                            _SMSResultModel.wTelNo = _telStr;
                                            _SMSResultModel.wMessage = _rtnStrList[0];
                                            _rtnSMSList.Add(_SMSResultModel);
                                        }
                                        #endregion check & send agent sms

                                        //管理層, 只收取LEVEL 3 的上線SMS 
                                        if ((_agent.wAgentLevel == 3 && smsCentreModel.wHasIOU == "Y") || smsDataObjDict.ContainsKey("ChipB")) {
                                            #region 管理層 Template
                                            GetSMSLvlTemplate(_smsEbolaTemplateType.ToString(), (int)RecipientType.MANAGEMENT, "zh-TW", ref _l1List, ref _l2List, ref _l3List);
                                            _se.SetRules(_l1List, _l2List, _l3List);

                                            _ReturnSMSEbola = new SMSEbola() {
                                                Lang = "zh-TW",//pRt.bLang,
                                                TemplateType = _smsEbolaTemplateType,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                                                RecipientType = RecipientType.MANAGEMENT//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                                            };
                                            _ReturnSMSEbola.Data.Add("centre", smsCentreModel);
                                            foreach (string dataKey in smsDataObjDict.Keys) {
                                                _ReturnSMSEbola.Data.Add(dataKey, smsDataObjDict[dataKey]);
                                            }
                                            _ReturnSMSEbola.Data.Add("upiou", _trm);
                                            _ReturnSMSEbola = _se.SMSEngineProcess(
                                               _ReturnSMSEbola
                                               , null);
                                            _rtnStrList = new List<string>();
                                            _rtnStrList.Add(_ReturnSMSEbola.DebugStageList.Last().Content);
                                            #endregion 管理層 Template
                                            foreach (string _manageSMSType in ManageSMSTypeList) {
                                                //SEARCH SMS 有管理層
                                                List<GetUsrSMSGroupBySMSTypeResult> _GetUsrSMSGroupBySMSTypeLst = new List<GetUsrSMSGroupBySMSTypeResult>();
                                                _GetUsrSMSGroupBySMSTypeLst = _dc.GetUsrSMSGroupBySMSType(__SMSUserType.Management, 0, _manageSMSType).ToList();
                                                //如有管理層
                                                if (_GetUsrSMSGroupBySMSTypeLst.Count > 0) {
                                                    //管理層電話, 如果有2個管理層, 會所以管理層及電話以一個header 生成
                                                    _ManageSMSTelList = new List<GetUsrSMSTel_ForManageResult>();
                                                    _ManageSMSTelList = _dc.GetUsrSMSTel_ForManage(pRt.pLineGrp, _manageSMSType, _agent.wAgentCodeIn, pRt.pCompNo).ToList();
                                                    _telStr = "";
                                                    _SMSTelDtl = new List<eSMSTelDtl>();
                                                    foreach (GetUsrSMSTel_ForManageResult _telRecord in _ManageSMSTelList) {
                                                        _SMSTelDtl.Add(new eSMSTelDtl {
                                                            wLang = __Lang.HKG,
                                                            wTelNo = _telRecord.wTel,
                                                            wSMSGrp = _telRecord.wSMSGrp,
                                                            wIsIntApp = _telRecord.wIsIntApp,
                                                            wIsSunPeople = _telRecord.wIsSunPeople,
                                                            wIsSunPeopleID = _telRecord.wIsSunPeopleID,
                                                            wIsUOApp = _telRecord.wIsUOApp,
                                                            wIsUOSMS = _telRecord.wIsUOSMS
                                                        });
                                                        if (!string.IsNullOrEmpty(_telStr))
                                                            _telStr += ", \r\n";
                                                        _telStr += _telRecord.wTel;
                                                    }
                                                    _smsMessage = new List<SMSMessage>();
                                                    _smsMessage.Add(new SMSMessage { wLang = "HKG", wMessage = _rtnStrList[0] });
                                                    SetBeforeProcessSMSCentre(new GetAgent_ByKeyResult(), _rtnStrList[0], _smsMessage, pRt, _SMSTelDtl, _smsType, __SMSUserType.Management, pRt.pPreviewMode, ref pMsg);
                                                }
                                            }
                                        }
                                        #region MD Follow SMS OP#11497
                                        if (smsDataObjDict.ContainsKey("ChipB")) {
                                            #region 管理層 Template
                                            GetSMSLvlTemplate(_smsEbolaTemplateType.ToString(), (int)RecipientType.MANAGEMENT, "zh-TW", ref _l1List, ref _l2List, ref _l3List);
                                            _se.SetRules(_l1List, _l2List, _l3List);

                                            _ReturnSMSEbola = new SMSEbola() {
                                                Lang = "zh-TW",//pRt.bLang,
                                                TemplateType = _smsEbolaTemplateType,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                                                RecipientType = RecipientType.MANAGEMENT//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                                            };
                                            foreach (string dataKey in smsDataObjDict.Keys) {
                                                _ReturnSMSEbola.Data.Add(dataKey, smsDataObjDict[dataKey]);
                                            }
                                            _ReturnSMSEbola.Data.Add("upiou", _trm);
                                            _ReturnSMSEbola.Data.Add("centre", smsCentreModel);
                                            _ReturnSMSEbola = _se.SMSEngineProcess(
                                               _ReturnSMSEbola
                                               , null);
                                            _rtnStrList = new List<string>();
                                            _rtnStrList.Add(_ReturnSMSEbola.DebugStageList.Last().Content);
                                            #endregion 管理層 Template
                                            _telStr = "";
                                            _SMSTelDtl = new List<eSMSTelDtl>();
                                            List<GetSMSAgentFollowTelResult> _SMSAgentFollowTel = new List<GetSMSAgentFollowTelResult>();
                                            List<GetSMSAgentFollowTelResult> AgentFollowLst = new List<GetSMSAgentFollowTelResult>();
                                            List<GetSMSAgentFollowTelResult> TeamFollowLst = new List<GetSMSAgentFollowTelResult>();
                                            //OP#11497
                                            //if (_MDStaffFollowSMSLst.Contains(pRt.pSMSType.ToString()))
                                            _SMSAgentFollowTel = _dc.GetSMSAgentFollowTel(pRt.pSMSType.ToString(), pRt.pRowID, _agent.wAgentCodeIn, "DEVELOP", "Y").ToList();
                                            //else
                                            //    _SMSAgentFollow = _dc.GetSMSAgentFollow(pRt.pSMSType.ToString(), pRt.pRowID, _IOU.wAgentCodeIn, "", "N").ToList();

                                            AgentFollowLst = _SMSAgentFollowTel.Where(s => s.wIDType == "AD").ToList();
                                            TeamFollowLst = _SMSAgentFollowTel.Where(s => s.wIDType == "GROUP").ToList();

                                            //if (_smsTypeToFollowStaff.Contains(pRt.pSMSType.ToString())) {

                                            foreach (GetSMSAgentFollowTelResult _followRecord in AgentFollowLst) {
                                                _SMSTelDtl.Add(new eSMSTelDtl {
                                                    wLang = __Lang.HKG,
                                                    wTelNo = _followRecord.wSunPeopleID,
                                                    wSMSGrp = "",
                                                    wIsIntApp = 'N',
                                                    wIsSunPeople = 'N',
                                                    wIsUOApp = 'N',
                                                    wIsUOSMS = 'N',
                                                    wIsSunPeopleID = 'A'
                                                });
                                                if (!string.IsNullOrEmpty(_telStr))
                                                    _telStr += ", \r\n";
                                                _telStr += _followRecord.wSunPeopleID;
                                            }
                                            //}
                                            //if (_smsTypeToFollowTeam.Contains(pRt.pSMSType.ToString())) {

                                            foreach (GetSMSAgentFollowTelResult _teamID in TeamFollowLst) {

                                                string _SunPeopleID;
                                                if (_SpecialTeamForTran.ContainsKey(_teamID.wTeamName)) {
                                                    _SunPeopleID = _SpecialTeamForTran[_teamID.wTeamName];
                                                } else {
                                                    _SunPeopleID = _teamID.wSunPeopleID;
                                                }

                                                _SMSTelDtl.Add(new eSMSTelDtl {
                                                    wLang = __Lang.HKG,
                                                    wTelNo = _SunPeopleID,
                                                    wSMSGrp = "",
                                                    wIsIntApp = 'N',
                                                    wIsSunPeople = 'A',
                                                    wIsUOApp = 'N',
                                                    wIsUOSMS = 'N',
                                                    wIsSunPeopleID = 'N'
                                                });
                                                if (!string.IsNullOrEmpty(_telStr))
                                                    _telStr += ", \r\n";
                                                _telStr += _teamID.wSunPeopleID;
                                            }
                                            //}
                                            _smsMessage = new List<SMSMessage>();
                                            _smsMessage.Add(new SMSMessage { wLang = "HKG", wMessage = _rtnStrList[0] });
                                            SetBeforeProcessSMSCentre(new GetAgent_ByKeyResult(), _rtnStrList[0], _smsMessage, pRt, _SMSTelDtl, _smsType, __SMSUserType.Management, pRt.pPreviewMode, ref pMsg);
                                        }
                                        #endregion MD Follow SMS OP#11497
                                        _isDirectlyInvolved = false;


                                    } catch (Exception _ex) {
                                        AcsUtils.WriteEvtLog("SMSInfo", new Exception("Guid:" + pRt.pGuid + " " + pRt.pSMSType.ToString() + " " + _ex.Message));
                                    } finally {
                                        _smsLevel++;
                                    }
                                }
                            }
                            #endregion Send flow
                        }
                    }
                }

                return _rtnSMSList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SMSInfo", new Exception("Guid:" + pRt.pGuid + " " + pRt.pSMSType.ToString() + " " + _ex.Message));
                throw new Exception(_ex.Message);
            }
        }

        public void SendErrorAlert(long pRowID, string pSMSType, string pMessage, ref string pMsg) {
            try {
                using (SMSDataContext _dc = new SMSDataContext(connectionString)) {
                    string _emailTo = string.Empty;
                    string _emailSubject = "EMAIL_FAILSMS";
                    string _msgBody = string.Empty;
                    string _smsTo = string.Empty;
                    int? pErrCode = null;

                    _msgBody = pRowID + " " + pSMSType + " " + pMessage;

                    _emailTo = _dc.GetSysTable_ByItemCode_SMS("EMAIL_FAILSMS").Select(s => s.wValue).FirstOrDefault();
                    _smsTo = _dc.GetSysTable_ByItemCode_SMS("SMS_FAILSMS").Select(s => s.wValue).FirstOrDefault();

                    _dc.SetSendEmail(_emailTo, _emailSubject, _msgBody);

                    _dc.SetSendSysSMS(_smsTo, "SMS_FAIL", _msgBody);
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public object SetDataModelLang(object dataModel, string smsType, string lang) {
            switch (smsType) {
                //case SMSTemplateType.SMS_STORE:
                //case SMSTemplateType.SMS_CUSTSTORE:
                //case SMSTemplateType.SMS_TELB_NEWCUSTOMER:
                //case SMSTemplateType.SMS_TELB_RESETPW:
                //case SMSTemplateType.SMS_TELB_RESET_SH_PW:
                //case SMSTemplateType.SMS_TELB_OTBUYCHIP:
                //case SMSTemplateType.SMS_TELB_BUYCHIP:
                //case SMSTemplateType.SMS_TELB_EXIT:
                //case SMSTemplateType.SMS_TELB_STARTBET:
                case SMSTemplateType.SMS_CAPITAL:
                    Share.Models.SMS.SMSCapitalTranModel _SMSCapitalTranModel = dataModel.CastWithPropertyNames<Share.Models.SMS.SMSCapitalTranModel>();
                    _SMSCapitalTranModel.wWrittenLang = lang;
                    dataModel = _SMSCapitalTranModel;
                    break;
                case SMSTemplateType.SMS_EASYBET_FUNDIN:
                    Share.Models.SMS.SMSTelebetFundInModel _SMSTelebetFundInModel = dataModel.CastWithPropertyNames<Share.Models.SMS.SMSTelebetFundInModel>();
                    _SMSTelebetFundInModel.wWrittenLang = lang;
                    dataModel = _SMSTelebetFundInModel;
                    break;
                //case SMSTemplateType.SMS_IOU:
                //case SMSTemplateType.SMS_IOURTN:
                //case SMSTemplateType.SMS_IOURTN_FOREIGN:
                //case SMSTemplateType.SMS_IOURTN_OPERATE:
                //case SMSTemplateType.SMS_IOU_FOREIGN:
                //case SMSTemplateType.SMS_IOU_OPERATE:
                //case SMSTemplateType.SMS_ROLLDAILY:
                //case SMSTemplateType.SMS_ROLLDAILYSHARE:
                //case SMSTemplateType.SMS_WELCOME:
                //case SMSTemplateType.SMS_AGENTUPD:
                case SMSTemplateType.SMS_CREDIT:
                    SMSCreditModel _SMSCreditModel = dataModel.CastWithPropertyNames<SMSCreditModel>();
                    _SMSCreditModel.wWrittenLang = lang;
                    dataModel = _SMSCreditModel;
                    break;
                case SMSTemplateType.SMS_ROLLING_CASH:
                    SMSRollingCashModel _SMSRollingCashModel = dataModel.CastWithPropertyNames<SMSRollingCashModel>();
                    _SMSRollingCashModel.wWrittenLang = lang;
                    dataModel = _SMSRollingCashModel;
                    break;
                    //case SMSTemplateType.SMS_MONTH_END_SETTLE:
                    //case SMSTemplateType.SMS_MONTH_END_SETTLE_CANCEL:
                    //case SMSTemplateType.SMS_SETTLE_TRAN_INSTANT:
                    //    break;
            }
            return dataModel;
        }

        public void SetBeforeProcessSMS(GetAgent_ByKeyResult agentResult, string smsMsg, List<SMSMessage> lstMsg, SetTransferSMSRt pRt, List<eSMSTelDtl> smsTelDtl, string smsType, string pSendType, bool pPreviewMode, ref string pMsg) {
            string _telStr = "";
            #region Special for AA1
            bool requestNotSend = false;
            //Special for AA1 不收RollingCash & TableRoll SMS, Status 會轉做新加入R = Request Not Send
            if ((pRt.pSMSType == SMSTemplateType.SMS_ROLLING_CASH || pRt.pSMSType == SMSTemplateType.SMS_TABLEROLL)
                && pRt.pAgentCodeIn != agentResult.wAgentCodeIn && agentResult.wAgentCodeIn == "1000010180") {
                requestNotSend = true;
            }
            #endregion
            //OP#25436 以下10 Team 的所有SMS 都係Gen多一條去   "id": "=bw5PE", "name": "D-Team 入場總大群"
            //string[] _DTeamLst = { "=bw5Sx", "=bw5RX", "=bw5Sa", "=bw5Sb", "=bw5Sc", "=bw5RV", "=bw5RW", "=bw5RY", "=bw5RZ", "=bw5RG" };

            if (!pPreviewMode) {
                //bool isDTeam = false;
                //foreach (eSMSTelDtl _telRecord in smsTelDtl) {
                //    if (_DTeamLst.Contains(_telRecord.wTelNo)) {
                //        isDTeam = true;
                //    }
                //}
                //if (isDTeam) {
                //    smsTelDtl.Add(new eSMSTelDtl {
                //        wLang = __Lang.HKG,
                //        wTelNo = "=bw5PE",
                //        wSMSGrp = "",
                //        wIsIntApp = 'N',
                //        wIsSunPeople = 'A',
                //        wIsUOApp = 'N',
                //        wIsUOSMS = 'N',
                //        wIsSunPeopleID = 'N'
                //    });
                //}

                foreach (eSMSTelDtl _telRecord in smsTelDtl.OrderBy(q => q.wTelNo)) {
                    if (!string.IsNullOrEmpty(_telStr))
                        _telStr += ",";
                    _telStr += _telRecord.wTelNo;
                }

                List<Share.Models.SMS.eSMSExten> _sms = new List<Share.Models.SMS.eSMSExten>();
                List<Share.Models.SMS.eSMSMessage> _smsMsg = new List<Share.Models.SMS.eSMSMessage>();
                Share.Models.SMS.eSMSExten _data = new Share.Models.SMS.eSMSExten() {
                    RowID = 0,
                    wCompNo = pRt.pCompNo,
                    wCageCodeIn = pRt.pCageCodeIn,
                    wLineGrp = agentResult.wLineGrp ?? pRt.pLineGrp, //Share.Global.LoginInfo.wLineGrp
                    wDate = DateTime.UtcNow.AddHours(8),
                    wCurDateTime = DateTime.UtcNow.AddHours(8),
                    wMessage = smsMsg,
                    wSendGrp = (string.IsNullOrEmpty(agentResult.wAgentCodeIn) ? _telStr : agentResult.wAgentCodeIn) + ";",
                    wAgentLevel = agentResult.wAgentLevel == 0 ? 99 : agentResult.wAgentLevel,
                    wRelatedAgentCodeIn = "",
                    wSendDateTime = DateTime.UtcNow.AddHours(8),
                    wShift = pRt.wShift ?? "",
                    wType = smsType,
                    wStatus = (pRt.pNotSendMode ? "C" : (requestNotSend ? "R" : "Q")),
                    wRoomId = __roomId == 0 ? null : __roomId,
                    wIsSentUpLvl = 'N',
                    wBatchNo = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_TRAN_BATCHNO),
                    //wReferRid = agentResult.RowID,
                    wReferRid = pRt.pRowID,
                    wActionDt = null,
                    wUpdBy = pRt.pUpdBy,
                    wUpdDt = DateTime.UtcNow.AddHours(8),
                    wSendType = pSendType
                };
                _sms.Add(_data);
                foreach (SMSMessage data in lstMsg) {
                    Share.Models.SMS.eSMSMessage _msgData = new Share.Models.SMS.eSMSMessage() {
                        wLang = data.wLang,
                        wRefRowID = 0,
                        wMessage = data.wMessage
                    };
                    _smsMsg.Add(_msgData);
                }


                Share.Models.SMS.SetProcessSMSModel _setRt = new Share.Models.SMS.SetProcessSMSModel() {
                    pDataSMS = _sms,
                    pDataSMSMsg = _smsMsg,
                    pDataSMSTelDtl = smsTelDtl,
                    pMainCompNo = pRt.bMainCompNo,
                    pActionType = pRt.bActionType,
                    pNonceToken = pRt.bNonceToken
                };
                int? pErrCode = null;
                SetProcessSMS(_setRt, ref pErrCode, ref pMsg);
                if (pErrCode == 0) {
                    pMsg = "OK";
                }
            }
        }

        public void SetBeforeProcessSMSCRM(GetAgent_ByKeyResult agentResult, string smsMsg, List<SMSMessage> lstMsg, SetTransferSMSCRMRt pRt, List<eSMSTelDtl> smsTelDtl, string smsType, string pSendType, bool pPreviewMode, ref string pMsg) {
            string _telStr = "";
            #region Special for AA1
            bool requestNotSend = false;
            //Special for AA1 不收RollingCash & TableRoll SMS, Status 會轉做新加入R = Request Not Send
            if ((pRt.pSMSType == SMSTemplateType.SMS_ROLLING_CASH || pRt.pSMSType == SMSTemplateType.SMS_TABLEROLL)
                && pRt.pAgentCodeIn != agentResult.wAgentCodeIn && agentResult.wAgentCodeIn == "1000010180") {
                requestNotSend = true;
            }
            #endregion
            if (!pPreviewMode) {
                foreach (eSMSTelDtl _telRecord in smsTelDtl.OrderBy(q => q.wTelNo)) {
                    if (!string.IsNullOrEmpty(_telStr))
                        _telStr += ",";
                    _telStr += _telRecord.wTelNo;
                }
                List<Share.Models.SMS.eSMSExten> _sms = new List<Share.Models.SMS.eSMSExten>();
                List<Share.Models.SMS.eSMSMessage> _smsMsg = new List<Share.Models.SMS.eSMSMessage>();
                Share.Models.SMS.eSMSExten _data = new Share.Models.SMS.eSMSExten() {
                    RowID = 0,
                    wCompNo = pRt.pCompNo,
                    wCageCodeIn = pRt.pCageCodeIn,
                    wLineGrp = agentResult.wLineGrp ?? pRt.pLineGrp, //Share.Global.LoginInfo.wLineGrp
                    wDate = DateTime.UtcNow.AddHours(8),
                    wCurDateTime = DateTime.UtcNow.AddHours(8),
                    wMessage = smsMsg,
                    wSendGrp = (!string.IsNullOrEmpty(_telStr) ? _telStr : agentResult.wAgentCodeIn) + ";",
                    wAgentLevel = agentResult.wAgentLevel == 0 ? 99 : agentResult.wAgentLevel,
                    wRelatedAgentCodeIn = "",
                    wSendDateTime = DateTime.UtcNow.AddHours(8),
                    wShift = pRt.wShift ?? "",
                    wType = smsType,
                    wStatus = (pRt.pNotSendMode ? "C" : (requestNotSend ? "R" : "Q")),
                    wRoomId = __roomId == 0 ? null : __roomId,
                    wIsSentUpLvl = 'N',
                    wBatchNo = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_TRAN_BATCHNO),
                    //wReferRid = agentResult.RowID,
                    wReferRid = pRt.pRowID,
                    wActionDt = null,
                    wUpdBy = pRt.pUpdBy,
                    wUpdDt = DateTime.UtcNow.AddHours(8),
                    wSendType = pSendType
                };
                _sms.Add(_data);
                foreach (SMSMessage data in lstMsg) {
                    Share.Models.SMS.eSMSMessage _msgData = new Share.Models.SMS.eSMSMessage() {
                        wLang = data.wLang,
                        wRefRowID = 0,
                        wMessage = data.wMessage
                    };
                    _smsMsg.Add(_msgData);
                }


                Share.Models.SMS.SetProcessSMSModel _setRt = new Share.Models.SMS.SetProcessSMSModel() {
                    pDataSMS = _sms,
                    pDataSMSMsg = _smsMsg,
                    pDataSMSTelDtl = smsTelDtl,
                    pMainCompNo = pRt.bMainCompNo,
                    pActionType = pRt.bActionType,
                    pNonceToken = pRt.bNonceToken
                };
                int? pErrCode = null;
                if (!string.IsNullOrEmpty(smsMsg)) {
                    SetProcessSMS(_setRt, ref pErrCode, ref pMsg);
                }
                if (pErrCode == 0) {
                    pMsg = "OK";
                }
            }
        }
        public void SetBeforeProcessSMSCentre(GetAgent_ByKeyResult agentResult, string smsMsg, List<SMSMessage> lstMsg, SetTransferSMSCentreRt pRt, List<eSMSTelDtl> smsTelDtl, string smsType, string pSendType, bool pPreviewMode, ref string pMsg) {
            string _telStr = "";
            #region Special for AA1
            bool requestNotSend = false;
            //Special for AA1 不收RollingCash & TableRoll SMS, Status 會轉做新加入R = Request Not Send
            if ((pRt.pSMSType == SMSTemplateType.SMS_ROLLING_CASH || pRt.pSMSType == SMSTemplateType.SMS_TABLEROLL)
                && pRt.pAgentCodeIn != agentResult.wAgentCodeIn && agentResult.wAgentCodeIn == "1000010180") {
                requestNotSend = true;
            }
            #endregion
            if (!pPreviewMode) {
                foreach (eSMSTelDtl _telRecord in smsTelDtl.OrderBy(q => q.wTelNo)) {
                    if (!string.IsNullOrEmpty(_telStr))
                        _telStr += ",";
                    _telStr += _telRecord.wTelNo;
                }
                List<Share.Models.SMS.eSMSExten> _sms = new List<Share.Models.SMS.eSMSExten>();
                List<Share.Models.SMS.eSMSMessage> _smsMsg = new List<Share.Models.SMS.eSMSMessage>();
                Share.Models.SMS.eSMSExten _data = new Share.Models.SMS.eSMSExten() {
                    RowID = 0,
                    wCompNo = pRt.pCompNo,
                    wCageCodeIn = pRt.pCageCodeIn,
                    wLineGrp = agentResult.wLineGrp ?? pRt.pLineGrp, //Share.Global.LoginInfo.wLineGrp
                    wDate = DateTime.UtcNow.AddHours(8),
                    wCurDateTime = DateTime.UtcNow.AddHours(8),
                    wMessage = smsMsg,
                    wSendGrp = (string.IsNullOrEmpty(agentResult.wAgentCodeIn) ? _telStr : agentResult.wAgentCodeIn) + ";",
                    wAgentLevel = agentResult.wAgentLevel == 0 ? 99 : agentResult.wAgentLevel,
                    wRelatedAgentCodeIn = "",
                    wSendDateTime = DateTime.UtcNow.AddHours(8),
                    wShift = pRt.pShift,
                    wType = smsType,
                    wStatus = (pRt.pNotSendMode ? "C" : (requestNotSend ? "R" : "Q")),
                    wRoomId = null,
                    wIsSentUpLvl = 'N',
                    wBatchNo = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_TRAN_BATCHNO),
                    //wReferRid = agentResult.RowID,
                    wReferRid = pRt.pRowID,
                    wActionDt = null,
                    wUpdBy = pRt.pUpdBy,
                    wUpdDt = DateTime.UtcNow.AddHours(8),
                    wSendType = pSendType
                };
                _sms.Add(_data);
                foreach (SMSMessage data in lstMsg) {
                    Share.Models.SMS.eSMSMessage _msgData = new Share.Models.SMS.eSMSMessage() {
                        wLang = data.wLang,
                        wRefRowID = 0,
                        wMessage = data.wMessage
                    };
                    _smsMsg.Add(_msgData);
                }


                Share.Models.SMS.SetProcessSMSModel _setRt = new Share.Models.SMS.SetProcessSMSModel() {
                    pDataSMS = _sms,
                    pDataSMSMsg = _smsMsg,
                    pDataSMSTelDtl = smsTelDtl,
                    pMainCompNo = pRt.bMainCompNo,
                    pActionType = pRt.bActionType,
                    pNonceToken = pRt.bNonceToken
                };
                int? pErrCode = null;
                SetProcessSMS(_setRt, ref pErrCode, ref pMsg);
                if (pErrCode == 0) {
                    pMsg = "OK";
                }
            }
        }

        public List<RollsMary.Share.Models.SMS.SMSResultModel> SetTransferSMSCRM(SetTransferSMSCRMRt pRt, ref string pMsg) {
            //List<string> _rtnStrList = new List<string>();
            List<RollsMary.Share.Models.SMS.SMSResultModel> _rtnSMSList = new List<RollsMary.Share.Models.SMS.SMSResultModel>();
            RollsMary.Share.Models.SMS.SMSResultModel _SMSResultModel = new Share.Models.SMS.SMSResultModel();
            try {
                using (SMSEngineCore _se = new SMSEngineCore()) {
                    using (SMSDataContext _dc = new SMSDataContext(connectionString)) {
                        string _lang = "zh-TW";
                        SMSEbola _SMSEbola;
                        SMSEbola _ReturnSMSEbola;
                        string _upLevelKey = "upiou";
                        List<SMSStage1Model> _l1List = new List<SMSStage1Model>();
                        List<SMSStage2Model> _l2List = new List<SMSStage2Model>();
                        List<SMSStage3Model> _l3List = new List<SMSStage3Model>();
                        TemplateType _smsEbolaTemplateType = new TemplateType();
                        string _smsTemplateType = "";
                        RecipientType _smsRecipientType = new RecipientType();
                        string _smsEbolaKey = "";
                        GetAgent_ByKeyResult _agent = new GetAgent_ByKeyResult();

                        object _smsDataObj = new object();

                        List<SMSEbola> _SMSList = new List<SMSEbola>();
                        List<eSMSTelDtl> _SMSTelDtl = new List<eSMSTelDtl>();
                        List<eSMSTelDtl> _SMSExtraTelDtl = new List<eSMSTelDtl>();
                        List<GetUsrSMSTelResult> _UsrSMSTelList = new List<GetUsrSMSTelResult>();
                        SymCryptography _symCrpt = new SymCryptography();
                        List<string> ManageSMSTypeList = new List<string>();
                        string _routeFrom = "";
                        string _routeTo = "";
                        string _fareClass = "";

                        switch (pRt.pSMSType) {
                            case SMSTemplateType.SMS_CRM_RESTAURANTBOOKING:
                            case SMSTemplateType.SMS_CRM_RESTAURANTBOOKING_CANCEL:
                                GetSMSRestaurantBookingResult _smsDataSet = GetSMSRestaurantBooking(new GetSMSRestaurantBookingRt() {
                                    pBookingRid = pRt.pRowID,
                                    pGuid = pRt.pGuid,
                                    pLangCd = pRt.bLang
                                });
                                if (_smsDataSet != null) {
                                    _agent = _dc.GetAgent_ByKey(_smsDataSet.wReqAgentCodeIn).FirstOrDefault();
                                    _lang = !string.IsNullOrEmpty(pRt.bLang) ? pRt.bLang : LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                    _smsEbolaKey = "SMS";

                                    // Get Lookup
                                    List<GetCRMDBLookupResult> _lookup = GetCRMLookup(_lang);

                                    if (_lookup.Where(q => q.wType == "DINING_AREA" && q.wCode == _smsDataSet.wDiningArea).Any())
                                        _smsDataSet.wDiningAreaName = _lookup.Where(q => q.wType == "DINING_AREA" && q.wCode == _smsDataSet.wDiningArea).FirstOrDefault().wTitle;

                                    if (pRt.pSMSType == SMSTemplateType.SMS_CRM_RESTAURANTBOOKING)
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_RESTAURANTBOOKING;
                                    else if (pRt.pSMSType == SMSTemplateType.SMS_CRM_RESTAURANTBOOKING_CANCEL)
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_RESTAURANTBOOKING_CANCEL;

                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _lang, wTelNo = _smsDataSet.wAssBookerTel });
                                    _smsTemplateType = pRt.pSMSType;
                                    _smsRecipientType = RecipientType.AGENT;

                                    char[] telStrList = _smsDataSet.wReservePhoneNo.ToCharArray();
                                    string encodedTel = "";
                                    bool isDial = false;
                                    for (int i = telStrList.Length - 1; i >= 0; i--) {
                                        if (telStrList[i] == '-') {
                                            isDial = true;
                                        }
                                        if (i < telStrList.Length - 4 && isDial == false) {
                                            encodedTel = "X" + encodedTel;
                                        } else {
                                            encodedTel = telStrList[i] + encodedTel;
                                        }
                                    }

                                    _smsDataSet.wReservePhoneNo = encodedTel;
                                    _smsDataObj = _smsDataSet;
                                }
                                break;

                            case SMSTemplateType.SMS_CRM_FERRYBOOKING:
                            case SMSTemplateType.SMS_CRM_FERRYBOOKING_CANCEL:
                                GetSMSFerryBookingResult _smsFerryDataSet = GetSMSFerryBooking(new GetSMSFerryBookingRt() {
                                    pBookingRid = pRt.pRowID,
                                    pGuid = pRt.pGuid,
                                    pLangCd = pRt.bLang
                                });

                                if (_smsFerryDataSet != null) {
                                    string _tickTypeName = "";
                                    _agent = _dc.GetAgent_ByKey(_smsFerryDataSet.wReqAgentCodeIn).FirstOrDefault();
                                    _lang = !string.IsNullOrEmpty(pRt.bLang) ? pRt.bLang : LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);

                                    // Get Lookup
                                    List<GetCRMDBLookupResult> _lookup = GetCRMLookup(_lang);

                                    if (_lookup.Where(q => q.wType == "FERRY_CLASS" && q.wCode == _smsFerryDataSet.wClassCd).Any()) {
                                        _fareClass = _lookup.Where(q => q.wType == "FERRY_CLASS" && q.wCode == _smsFerryDataSet.wClassCd).FirstOrDefault().wTitle;
                                    }

                                    if (_lookup.Where(q => q.wType == "FERRY_TICKET_TYPE" && q.wCode == _smsFerryDataSet.wTicketType).Any()) {
                                        _tickTypeName = _lookup.Where(q => q.wType == "FERRY_TICKET_TYPE" && q.wCode == _smsFerryDataSet.wTicketType).FirstOrDefault().wTitle;
                                    }

                                    // wTicketTypeInfo

                                    if (_smsFerryDataSet.wTicketType == "SC" || _smsFerryDataSet.wTicketType == "L") {
                                        //類型：
                                        _smsFerryDataSet.wTicketTypeInfo = "\r\n<wtxtTicketType>" + _tickTypeName;

                                    } else {
                                        if (_lookup.Where(q => q.wType == "FERRY_ROUTE_LOCATION" && q.wCode == _smsFerryDataSet.wRouteFrom).Any()) {
                                            _routeFrom = _lookup.Where(q => q.wType == "FERRY_ROUTE_LOCATION" && q.wCode == _smsFerryDataSet.wRouteFrom).FirstOrDefault().wTitle;
                                        }
                                        if (_lookup.Where(q => q.wType == "FERRY_ROUTE_LOCATION" && q.wCode == _smsFerryDataSet.wRouteTo).Any()) {
                                            _routeTo = _lookup.Where(q => q.wType == "FERRY_ROUTE_LOCATION" && q.wCode == _smsFerryDataSet.wRouteTo).FirstOrDefault().wTitle;
                                        }
                                        //航線：                                        
                                        _smsFerryDataSet.wTicketTypeInfo += "\r\n<wtxtRoute>" + _routeFrom + ((!string.IsNullOrEmpty(_routeFrom) && !string.IsNullOrEmpty(_routeTo)) ? (_smsFerryDataSet.wIsTwoWay == 'Y' ? "<wtxtFromTo>" : " <wtxtTo>") : "") + _routeTo;
                                        // 航班時間：
                                        _smsFerryDataSet.wTicketTypeInfo += "\r\n<wtxtRouteDateTime>" + (_smsFerryDataSet.wDepartDt != null ? _smsFerryDataSet.wDepartDt.Value.ToString("yyyy-MM-dd HH:mm") : "");
                                    }


                                    //wClass
                                    _smsFerryDataSet.wClass = _fareClass + _smsFerryDataSet.wQuantity.ToString() + ((_smsFerryDataSet.wClassCd == "E" || _smsFerryDataSet.wClassCd == "S" || _smsFerryDataSet.wClassCd == "P") ? "<wtxtUnit_PCS>" : "<wtxtUnit_SET>");


                                    _smsEbolaKey = "SMS";

                                    if (pRt.pSMSType == SMSTemplateType.SMS_CRM_FERRYBOOKING) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_FERRYBOOKING;
                                    } else {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_FERRYBOOKING_CANCEL;
                                    }
                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _lang, wTelNo = _smsFerryDataSet.wAssBookerTel });
                                    _smsTemplateType = pRt.pSMSType;
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = _smsFerryDataSet;
                                }
                                break;

                            case SMSTemplateType.SMS_CRM_HELIBOOKING:
                            case SMSTemplateType.SMS_CRM_HELIBOOKING_UPDATE:
                            case SMSTemplateType.SMS_CRM_HELIBOOKING_REFUND:
                            case SMSTemplateType.SMS_CRM_HELIBOOKING_CHARTER:
                            case SMSTemplateType.SMS_CRM_HELIBOOKING_CHARTER_UPDATE:
                            case SMSTemplateType.SMS_CRM_HELIBOOKING_CHARTER_REFUND:
                                GetSMSHeliBookingResult _smsHeliDataSet = GetSMSHeliBooking(new GetSMSHeliBookingRt() {
                                    pBookingRid = pRt.pRowID,
                                    pGuid = pRt.pGuid,
                                    pLangCd = pRt.bLang
                                });
                                if (_smsHeliDataSet != null) {
                                    _agent = _dc.GetAgent_ByKey(_smsHeliDataSet.wReqAgentCodeIn).FirstOrDefault();
                                    _lang = !string.IsNullOrEmpty(pRt.bLang) ? pRt.bLang : LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);

                                    // Get Lookup
                                    List<GetCRMDBLookupResult> _lookup = GetCRMLookup(_lang);
                                    if (_lookup.Where(q => q.wType == "HELICOPTER_ROUTE_LOCATION" && q.wCode == _smsHeliDataSet.wRouteFrom).Any()) {
                                        _routeFrom = _lookup.Where(q => q.wType == "HELICOPTER_ROUTE_LOCATION" && q.wCode == _smsHeliDataSet.wRouteFrom).FirstOrDefault().wTitle;
                                    }
                                    if (_lookup.Where(q => q.wType == "HELICOPTER_ROUTE_LOCATION" && q.wCode == _smsHeliDataSet.wRouteTo).Any()) {
                                        _routeTo = _lookup.Where(q => q.wType == "HELICOPTER_ROUTE_LOCATION" && q.wCode == _smsHeliDataSet.wRouteTo).FirstOrDefault().wTitle;
                                    }
                                    _smsHeliDataSet.wRoute = _routeFrom + "<wtxtTo>" + _routeTo;
                                    _smsEbolaKey = "SMS";

                                    if (pRt.pSMSType == SMSTemplateType.SMS_CRM_HELIBOOKING) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_HELIBOOKING;
                                    } else if (pRt.pSMSType == SMSTemplateType.SMS_CRM_HELIBOOKING_UPDATE) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_HELIBOOKING_UPDATE;
                                    } else if (pRt.pSMSType == SMSTemplateType.SMS_CRM_HELIBOOKING_REFUND) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_HELIBOOKING_REFUND;
                                    } else if (pRt.pSMSType == SMSTemplateType.SMS_CRM_HELIBOOKING_CHARTER) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_HELIBOOKING_CHARTER;
                                    } else if (pRt.pSMSType == SMSTemplateType.SMS_CRM_HELIBOOKING_CHARTER_UPDATE) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_HELIBOOKING_CHARTER_UPDATE;
                                    } else if (pRt.pSMSType == SMSTemplateType.SMS_CRM_HELIBOOKING_CHARTER_REFUND) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_HELIBOOKING_CHARTER_REFUND;
                                    }

                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _lang, wTelNo = _smsHeliDataSet.wAssBookerTel });
                                    _smsTemplateType = pRt.pSMSType;
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = _smsHeliDataSet;
                                }
                                break;

                            case SMSTemplateType.SMS_CRM_CHECKINBOOKING:
                            case SMSTemplateType.SMS_CRM_CHECKINBOOKING_CANCEL:
                                GetSMSCheckInBookingResult _smsCheckInDataSet = GetSMSCheckInBooking(new GetSMSCheckInBookingRt() {
                                    pBookingRid = pRt.pRowID,
                                    pGuid = pRt.pGuid,
                                    pLangCd = pRt.bLang
                                });
                                if (_smsCheckInDataSet != null) {
                                    _agent = _dc.GetAgent_ByKey(_smsCheckInDataSet.wReqAgentCodeIn).FirstOrDefault();
                                    _lang = !string.IsNullOrEmpty(pRt.bLang) ? pRt.bLang : LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                    _smsEbolaKey = "SMS";

                                    if (pRt.pSMSType == SMSTemplateType.SMS_CRM_CHECKINBOOKING) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_CHECKINBOOKING;
                                    } else if (pRt.pSMSType == SMSTemplateType.SMS_CRM_CHECKINBOOKING_CANCEL) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_CHECKINBOOKING_CANCEL;
                                    }
                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _lang, wTelNo = _smsCheckInDataSet.wAssBookerTel });
                                    _smsTemplateType = pRt.pSMSType;
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = _smsCheckInDataSet;
                                }
                                break;
                            case SMSTemplateType.SMS_CRM_SHOWBOOKING:
                            case SMSTemplateType.SMS_CRM_SHOWBOOKING_REFUND:
                            case SMSTemplateType.SMS_CRM_SHOWBOOKING_REMIND:
                                List<GetSMSShowBookingResult> _smsShowDataLstSet = GetSMSShowBooking(new GetSMSShowBookingRt() {
                                    pBookingRid = pRt.pRowID,
                                    pGuid = pRt.pGuid,
                                    pLangCd = pRt.bLang
                                });


                                if (_smsShowDataLstSet != null && _smsShowDataLstSet.Count > 0) {

                                    string _regionAndClass = "";
                                    string _className = "";
                                    string _classAndQty = "";
                                    int _totalTicketQty = 0;
                                    GetSMSShowBookingResult _smsShowDataSet = _smsShowDataLstSet.FirstOrDefault();

                                    _agent = _dc.GetAgent_ByKey(_smsShowDataSet.wReqAgentCodeIn).FirstOrDefault();
                                    _lang = !string.IsNullOrEmpty(pRt.bLang) ? pRt.bLang : LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);

                                    // Get Lookup
                                    List<GetCRMDBLookupResult> _lookup = GetCRMLookup(_lang);

                                    // Loop the Details
                                    string _tmpRegion = "";
                                    string _tmpClass = "";
                                    string _tmpVenue = "";

                                    // Test
                                    //_smsShowDataLstSet.ForEach(i => i.wTicketType ="ST");
                                    //_smsShowDataLstSet.ForEach(i => i.wClassCd = "E");

                                    if (_lookup.Where(q => q.wType == "REGION" && q.wCode == _smsShowDataSet.wVenue).Any())
                                        _tmpVenue = _lookup.Where(q => q.wType == "REGION" && q.wCode == _smsShowDataSet.wVenue).FirstOrDefault().wTitle ?? "";

                                    _smsShowDataSet.wVenueName = _tmpVenue;


                                    foreach (var _rec in _smsShowDataLstSet.GroupBy(x => new { x.wTicketType, x.wClassCd })
                                                                           .Select(group => new { group.Key.wTicketType, group.Key.wClassCd })
                                                                           .ToList()) {
                                        _tmpRegion = "";
                                        _tmpClass = "";
                                        if (_lookup.Where(q => q.wType == "SHOW_CATEGORY" && q.wCode == _rec.wTicketType).Any())
                                            _tmpRegion = _lookup.Where(q => q.wType == "SHOW_CATEGORY" && q.wCode == _rec.wTicketType).FirstOrDefault().wTitle ?? "";
                                        if (_lookup.Where(q => q.wType == "SHOW_CLASS" && q.wCode == _rec.wClassCd).Any())
                                            _tmpClass = _lookup.Where(q => q.wType == "SHOW_CLASS" && q.wCode == _rec.wClassCd).FirstOrDefault().wTitle ?? "";

                                        if (!string.IsNullOrEmpty(_tmpRegion) && !string.IsNullOrEmpty(_tmpClass)) {
                                            _regionAndClass += "," + _tmpRegion + "/" + _tmpClass;
                                        } else if (string.IsNullOrEmpty(_tmpRegion) && !string.IsNullOrEmpty(_tmpClass)) {
                                            _regionAndClass += "," + _tmpClass;
                                        } else if (!string.IsNullOrEmpty(_tmpRegion) && string.IsNullOrEmpty(_tmpClass)) {
                                            _regionAndClass += "," + _tmpRegion;
                                        }
                                    }
                                    int _cnt = 1;
                                    foreach (var _rec in _smsShowDataLstSet.Where(x => x.wShowTicketQuantity > 0).ToList()) {
                                        // Class 
                                        _className += (!string.IsNullOrEmpty(_className) ? "," : "") + (_rec.wTicketPriceTypeName ?? "");

                                        // Class And Quantity
                                        _classAndQty += (_rec.wTicketPriceTypeName ?? "") + _rec.wShowTicketQuantity.ToString() + "<wtxtUnit_PCS>";

                                        if (_cnt < _smsShowDataLstSet.Where(x => x.wShowTicketQuantity > 0).ToList().Count())
                                            _classAndQty += "<wtxtComma>";

                                        _totalTicketQty += _rec.wShowTicketQuantity ?? 0;
                                        _cnt++;
                                    }
                                    _smsShowDataSet.wRegionAndClass = _regionAndClass;
                                    _smsShowDataSet.wClassName = _className;
                                    _smsShowDataSet.wClassAndQty = _classAndQty;
                                    _smsShowDataSet.wTotalTicketQty = _totalTicketQty;

                                    if (_smsShowDataSet.wShowDt != null && _smsShowDataSet.wIsFullDay == 'Y') {
                                        _smsShowDataSet.wShowDtStr = _smsShowDataSet.wShowDt.ToString("yyyy-MM-dd");
                                    } else if (_smsShowDataSet.wShowDt != null) {
                                        _smsShowDataSet.wShowDtStr = _smsShowDataSet.wShowDt.ToString("yyyy-MM-dd HH:mm");
                                    }

                                    if (pRt.pSMSType == SMSTemplateType.SMS_CRM_SHOWBOOKING) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_SHOWBOOKING;
                                    } else if (pRt.pSMSType == SMSTemplateType.SMS_CRM_SHOWBOOKING_REFUND) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_SHOWBOOKING_REFUND;
                                    } else if (pRt.pSMSType == SMSTemplateType.SMS_CRM_SHOWBOOKING_REMIND) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_SHOWBOOKING_REMIND;
                                    }

                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _lang, wTelNo = _smsShowDataSet.wAssBookerTel });
                                    _smsEbolaKey = "SMS";
                                    _smsTemplateType = pRt.pSMSType;
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = _smsShowDataSet;
                                }
                                break;

                            case SMSTemplateType.SMS_CRM_ADDITIONALEXPENSESBOOKING:
                            case SMSTemplateType.SMS_CRM_ADDITIONALEXPENSESBOOKING_REFUND:
                                GetSMSAdditionalExpensesBookingResult _smsAdditionalExpensesDataSet = GetSMSAdditionalExpensesBooking(new GetSMSAdditionalExpensesBookingRt() {
                                    pBookingRid = pRt.pRowID,
                                    pGuid = pRt.pGuid,
                                    pLangCd = pRt.bLang
                                });
                                if (_smsAdditionalExpensesDataSet != null) {
                                    _agent = _dc.GetAgent_ByKey(_smsAdditionalExpensesDataSet.wReqAgentCodeIn).FirstOrDefault();
                                    _lang = !string.IsNullOrEmpty(pRt.bLang) ? pRt.bLang : LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);

                                    // Get Lookup
                                    List<GetCRMDBLookupResult> _lookup = GetCRMLookup(_lang);

                                    _smsEbolaKey = "SMS";

                                    if (pRt.pSMSType == SMSTemplateType.SMS_CRM_ADDITIONALEXPENSESBOOKING) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_ADDITIONALEXPENSESBOOKING;
                                    } else if (pRt.pSMSType == SMSTemplateType.SMS_CRM_ADDITIONALEXPENSESBOOKING_REFUND) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_ADDITIONALEXPENSESBOOKING_REFUND;
                                    }

                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _lang, wTelNo = _smsAdditionalExpensesDataSet.wAssBookerTel });
                                    _smsTemplateType = pRt.pSMSType;
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = _smsAdditionalExpensesDataSet;
                                }
                                break;

                            case SMSTemplateType.SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY:
                            case SMSTemplateType.SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY_CANCEL:
                            case SMSTemplateType.SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY:
                            case SMSTemplateType.SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY_CANCEL:
                            case SMSTemplateType.SMS_CRM_ROOMBOOKING_COLLECTKEY:
                                GetSMSRoomBookingResult _smsRoomBookingDataSet = GetSMSRoomBooking(new GetSMSRoomBookingRt() {
                                    pBookingRoomRowID = pRt.pRowID,
                                    pGuid = pRt.pGuid,
                                    pLangCd = pRt.bLang
                                });
                                if (_smsRoomBookingDataSet != null) {

                                    if (!string.IsNullOrEmpty(pRt.pRefNoBPlay)) {
                                        if (Convert.ToDecimal(pRt.pRefNoBPlay) > 0) {
                                            _smsRoomBookingDataSet.wChargeAmount = Convert.ToDecimal(pRt.pRefNoBPlay);
                                        }
                                    }
                                    _agent = _dc.GetAgent_ByKey(_smsRoomBookingDataSet.wReqAgentCodeIn).FirstOrDefault();
                                    _lang = !string.IsNullOrEmpty(pRt.bLang) ? pRt.bLang : LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);

                                    _smsEbolaKey = "SMS";

                                    if (pRt.pSMSType == SMSTemplateType.SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY;

                                    } else if (pRt.pSMSType == SMSTemplateType.SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY_CANCEL) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY_CANCEL;

                                    } else if (pRt.pSMSType == SMSTemplateType.SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY;

                                    } else if (pRt.pSMSType == SMSTemplateType.SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY_CANCEL) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY_CANCEL;
                                    } else if (pRt.pSMSType == SMSTemplateType.SMS_CRM_ROOMBOOKING_COLLECTKEY) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_ROOMBOOKING_COLLECTKEY;
                                    }

                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _lang, wTelNo = _smsRoomBookingDataSet.wAssBookerTel });
                                    _smsTemplateType = pRt.pSMSType;
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = _smsRoomBookingDataSet;
                                }
                                break;

                            case SMSTemplateType.SMS_CRM_HOTELCHANGE:
                                GetSMSHotelChangeResult _smsHotelChangeDataSet = GetSMSHotelChange(new GetSMSHotelChangeRt() {
                                    pHotelChangeRowId = pRt.pRowID,
                                    pGuid = pRt.pGuid,
                                    pLangCd = pRt.bLang
                                });
                                if (_smsHotelChangeDataSet != null) {
                                    string[] _typeLst = pRt.pExtNo.Replace(SMSTemplateType.SMS_CRM_HOTELCHANGE.ToString() + "_", "").Split('_');
                                    //int _noOfClient = 0;

                                    // Get Lookup
                                    _agent = _dc.GetAgent_ByKey(_smsHotelChangeDataSet.wReqAgentCodeIn).FirstOrDefault();
                                    _lang = !string.IsNullOrEmpty(pRt.bLang) ? pRt.bLang : LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                    List<GetCRMDBLookupResult> _lookup = GetCRMLookup(_lang);

                                    _smsEbolaKey = "SMS";
                                    _smsEbolaTemplateType = TemplateType.SMS_CRM_HOTELCHANGE;

                                    /*
                                    if (!string.IsNullOrEmpty(_smsHotelChangeDataSet.wClientName)) {
                                        string[] _clientLst = _smsHotelChangeDataSet.wClientName.Split(',');
                                        _noOfClient = _clientLst.Count();
                                    }
                                    _smsHotelChangeDataSet.wQuantity = _noOfClient;
                                    */

                                    if (!string.IsNullOrEmpty(pRt.pRefNoBPlay)) {
                                        if (Convert.ToDecimal(pRt.pRefNoBPlay) > 0) {
                                            _smsHotelChangeDataSet.wChargeAmount = Convert.ToDecimal(pRt.pRefNoBPlay);
                                        }
                                    }
                                    _smsHotelChangeDataSet.wQuantity = 1;

                                    _smsHotelChangeDataSet.wCheckInOutType = _typeLst[1];
                                    _smsHotelChangeDataSet.wCollectKeyLocation = _typeLst[0];
                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _lang, wTelNo = _smsHotelChangeDataSet.wAssBookerTel });

                                    _smsTemplateType = pRt.pSMSType;
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = _smsHotelChangeDataSet;
                                }
                                break;

                            case SMSTemplateType.SMS_CRM_AIRTICKETBOOKING:
                            case SMSTemplateType.SMS_CRM_AIRTICKETBOOKING_UPDATE:
                            case SMSTemplateType.SMS_CRM_AIRTICKETBOOKING_CANCEL:
                                List<GetSMSAirTicketBookingResult> _smsAirTicketDataList = GetSMSAirTicketBooking(new GetSMSAirTicketBookingRt() {
                                    pBookingRid = pRt.pRowID,
                                    pGuid = pRt.pGuid,
                                    pLangCd = pRt.bLang
                                });
                                if (_smsAirTicketDataList != null) {
                                    GetSMSAirTicketBookingResult _smsAirTicketDataSet = _smsAirTicketDataList.FirstOrDefault();
                                    string _smsTripInfo = "";
                                    int _count = 1;
                                    string _smsAirlineName = "";
                                    string _smsAirClassName = "";
                                    int _noOfClient = 0;

                                    // Get Lookup
                                    _agent = _dc.GetAgent_ByKey(_smsAirTicketDataSet.wReqAgentCodeIn).FirstOrDefault();
                                    _lang = !string.IsNullOrEmpty(pRt.bLang) ? pRt.bLang : LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                    List<GetCRMDBLookupResult> _lookup = GetCRMLookup(_lang);
                                    if (_smsAirTicketDataSet.wBookingFlightType.ToUpper() == "ONEWAY") {
                                        _smsTripInfo = "";
                                        _smsAirlineName = "";
                                        _smsAirClassName = "";


                                        // Look Up
                                        if (_lookup.Where(q => q.wType == "AIRLINES" && q.wCode == _smsAirTicketDataSet.wAirline).Any())
                                            _smsAirlineName = _lookup.Where(q => q.wType == "AIRLINES" && q.wCode == _smsAirTicketDataSet.wAirline).FirstOrDefault().wTitle;


                                        // 行程
                                        _smsTripInfo += "<wtxtTrip>" + _smsAirTicketDataSet.wDepartureCityName + "<wtxtTo>" + _smsAirTicketDataSet.wArrivalCityName;

                                        // 起飛時間
                                        if (_smsAirTicketDataSet.wTakeOffDateTime == DateTime.MinValue) {
                                            _smsTripInfo += "\r\n<wtxtDepartDt>" + "<wtxtNotConfirmDate>";
                                        } else {
                                            _smsTripInfo += "\r\n<wtxtDepartDt>" + _smsAirTicketDataSet.wTakeOffDateTime.ToString("yyyy-MM-dd HH:mm");
                                        }

                                        if (_lookup.Where(q => q.wType == "AIR_CLASS" && q.wCode == _smsAirTicketDataSet.wClassCd).Any())
                                            _smsAirClassName = _lookup.Where(q => q.wType == "AIR_CLASS" && q.wCode == _smsAirTicketDataSet.wClassCd).FirstOrDefault().wTitle;

                                        // 艙等
                                        _smsTripInfo += "\r\n<wtxtSeatClass>" + _smsAirClassName;

                                        if (!string.IsNullOrEmpty(_smsAirTicketDataSet.wPassengerName)) {
                                            string[] _paxLst = _smsAirTicketDataSet.wPassengerName.Split(',');
                                            string[] _paxTicketNoLst = _smsAirTicketDataList.FirstOrDefault().wPassengerTicketNo.Split(',');
                                            _noOfClient = _paxLst.Count();
                                            if (_noOfClient > 0 && _paxLst.Count() == _paxTicketNoLst.Count()) {
                                                string _mergeStr = "";
                                                for (int i = 0; i < _noOfClient; i++) {
                                                    _mergeStr += _paxLst[i] + "(" + _paxTicketNoLst[i] + ")" + (i < (_noOfClient - 1) ? "<wtxtBackSlopComma>" : "");
                                                }
                                                _smsAirTicketDataSet.wPassengerName = _mergeStr;
                                            }
                                        }
                                        // x 張
                                        _smsTripInfo += _noOfClient.ToString() + "<wtxtQuantity>";

                                        // 航班資料
                                        var _flightInfo = string.Join("<wtxtComma>", new[] { _smsAirTicketDataSet.wDepartFlightNo, _smsAirlineName, _smsAirTicketDataSet.wDepartureTerminal }.Where(item => !string.IsNullOrWhiteSpace(item)));
                                        _smsTripInfo += string.IsNullOrWhiteSpace(_flightInfo) ? string.Empty : "\r\n<wtxtFlightInfo>" + _flightInfo;

                                        // 航班編號
                                        //_smsTripInfo += "\r\n<wtxtFlightNo>" + _smsAirTicketDataSet.wDepartFlightNo;

                                        /*
                                        if (!string.IsNullOrEmpty(_smsAirTicketDataSet.wDepartureTerminal)) {
                                            // 航站樓
                                            _smsTripInfo += "<wtxtTerminalName>" + _smsAirTicketDataSet.wDepartureTerminal + "<wtxtComma>";
                                        }*/

                                        // 航空公司
                                        //_smsTripInfo += "\r\n<wtxtAirlineName>" + _smsAirlineName;


                                        /*
                                        // 票號
                                        if (!string.IsNullOrEmpty(_smsAirTicketDataSet.wPNRNo)) {
                                            _smsTripInfo += _smsAirTicketDataSet.wPNRNo + "<wtxtComma>";
                                        }*/

                                    } else if (_smsAirTicketDataSet.wBookingFlightType.ToUpper() == "ROUND") {
                                        string _smsOutboundAirlineName = "";
                                        string _smsOutboundAirClassName = "";
                                        string _smsReturnAirlineName = "";
                                        string _smsReturnAirClassName = "";

                                        // Outbound Flight
                                        GetSMSAirTicketBookingResult _OutboundFlight = _smsAirTicketDataList.OrderBy(q => q.wLine).FirstOrDefault();

                                        // Return Flight
                                        GetSMSAirTicketBookingResult _ReturnFlight = _smsAirTicketDataList.OrderByDescending(q => q.wLine).FirstOrDefault();

                                        //_smsTripInfo = "<wtxtRoundTrip>";


                                        _smsTripInfo += "<wtxtTrip>";

                                        // Look Up
                                        if (_lookup.Where(q => q.wType == "AIRLINES" && q.wCode == _OutboundFlight.wAirline).Any())
                                            _smsOutboundAirlineName = _lookup.Where(q => q.wType == "AIRLINES" && q.wCode == _OutboundFlight.wAirline).FirstOrDefault().wTitle;

                                        if (_lookup.Where(q => q.wType == "AIRLINES" && q.wCode == _ReturnFlight.wAirline).Any())
                                            _smsReturnAirlineName = _lookup.Where(q => q.wType == "AIRLINES" && q.wCode == _ReturnFlight.wAirline).FirstOrDefault().wTitle;

                                        if (_lookup.Where(q => q.wType == "AIR_CLASS" && q.wCode == _OutboundFlight.wClassCd).Any())
                                            _smsOutboundAirClassName = _lookup.Where(q => q.wType == "AIR_CLASS" && q.wCode == _OutboundFlight.wClassCd).FirstOrDefault().wTitle;

                                        if (_lookup.Where(q => q.wType == "AIR_CLASS" && q.wCode == _ReturnFlight.wClassCd).Any())
                                            _smsReturnAirClassName = _lookup.Where(q => q.wType == "AIR_CLASS" && q.wCode == _ReturnFlight.wClassCd).FirstOrDefault().wTitle;

                                        _smsTripInfo += _OutboundFlight.wDepartureCityName + "<wtxtFromTo>" + _OutboundFlight.wArrivalCityName;




                                        if (!string.IsNullOrEmpty(_OutboundFlight.wPassengerName)) {
                                            string[] _paxLst = _OutboundFlight.wPassengerName.Split(',');
                                            string[] _paxTicketNoLst = _smsAirTicketDataList.FirstOrDefault().wPassengerTicketNo.Split(',');
                                            _noOfClient = _paxLst.Count();
                                            if (_noOfClient > 0 && _paxLst.Count() == _paxTicketNoLst.Count()) {
                                                string _mergeStr = "";
                                                for (int i = 0; i < _noOfClient; i++) {
                                                    _mergeStr += _paxLst[i] + "(" + _paxTicketNoLst[i] + ")" + (i < (_noOfClient - 1) ? "<wtxtBackSlopComma>" : "");
                                                }
                                                _smsAirTicketDataSet.wPassengerName = _mergeStr;
                                            }
                                        }


                                        // 去程起飛時間
                                        if (_OutboundFlight.wTakeOffDateTime == DateTime.MinValue) {
                                            _smsTripInfo += "\r\n<wtxtOutboundFlightDt>" + "<wtxtNotConfirmDate>";
                                        } else {
                                            _smsTripInfo += "\r\n<wtxtOutboundFlightDt>" + _OutboundFlight.wTakeOffDateTime.ToString("yyyy-MM-dd HH:mm");
                                        }


                                        // 艙等
                                        _smsTripInfo += "\r\n<wtxtSeatClass>" + _smsOutboundAirClassName;

                                        // x 張
                                        _smsTripInfo += _noOfClient.ToString() + "<wtxtQuantity>";

                                        // 航班資料
                                        var _flightInfo = string.Join("<wtxtComma>", new[] { _OutboundFlight.wDepartFlightNo, _smsOutboundAirlineName, _OutboundFlight.wDepartureTerminal }.Where(item => !string.IsNullOrWhiteSpace(item)));
                                        _smsTripInfo += string.IsNullOrWhiteSpace(_flightInfo) ? string.Empty : "\r\n<wtxtFlightInfo>" + _flightInfo;

                                        // 航班編號
                                        // _smsTripInfo += "\r\n<wtxtFlightNo>" + _OutboundFlight.wDepartFlightNo;


                                        /*
                                        if (!string.IsNullOrEmpty(_OutboundFlight.wDepartureTerminal)) {
                                            _smsTripInfo += "<wtxtTerminalName>" + _OutboundFlight.wDepartureTerminal;
                                        }*/

                                        // 航空公司                                        
                                        //if (string.IsNullOrEmpty(_smsOutboundAirlineName)) {
                                        //    _smsTripInfo += "\r\n<wtxtAirlineName>";
                                        //} else if (_smsOutboundAirlineName != _smsReturnAirlineName && !string.IsNullOrEmpty(_smsOutboundAirlineName)) {
                                        //    _smsTripInfo += "\r\n<wtxtAirlineName>" + _smsOutboundAirlineName;
                                        //}

                                        // 回程起飛時間
                                        if (_ReturnFlight.wTakeOffDateTime == DateTime.MinValue) {
                                            _smsTripInfo += "\r\n<wtxtReturnFlightDt>" + "<wtxtNotConfirmDate>";
                                        } else {
                                            _smsTripInfo += "\r\n<wtxtReturnFlightDt>" + _ReturnFlight.wTakeOffDateTime.ToString("yyyy-MM-dd HH:mm");
                                        }


                                        // 艙等
                                        _smsTripInfo += "\r\n<wtxtSeatClass>" + _smsReturnAirClassName;

                                        // x 張
                                        _smsTripInfo += _noOfClient.ToString() + "<wtxtQuantity>";

                                        // 航班資料
                                        _flightInfo = string.Join("<wtxtComma>", new[] { _ReturnFlight.wDepartFlightNo, _smsReturnAirlineName, _ReturnFlight.wDepartureTerminal }.Where(item => !string.IsNullOrWhiteSpace(item)));
                                        _smsTripInfo += string.IsNullOrWhiteSpace(_flightInfo) ? string.Empty : "\r\n<wtxtFlightInfo>" + _flightInfo;

                                        // 航班編號
                                        // _smsTripInfo += "\r\n<wtxtFlightNo>" + _ReturnFlight.wDepartFlightNo;

                                        /*if (!string.IsNullOrEmpty(_ReturnFlight.wDepartureTerminal)) {
                                            _smsTripInfo += "<wtxtTerminalName>" + _ReturnFlight.wDepartureTerminal + "<wtxtComma>";
                                        }*/

                                        // 航空公司                                        
                                        // _smsTripInfo += "\r\n<wtxtAirlineName>" + _smsReturnAirlineName;

                                        // 票號
                                        /*if (!string.IsNullOrEmpty(_OutboundFlight.wPNRNo)) {
                                            _smsTripInfo += _OutboundFlight.wPNRNo + "<wtxtComma>";
                                        }*/


                                    } else if (_smsAirTicketDataSet.wBookingFlightType.ToUpper() == "MULTI") {

                                        //_smsTripInfo = "<wtxtMultiCityTrip>";

                                        if (!string.IsNullOrEmpty(_smsAirTicketDataList.FirstOrDefault().wPassengerName)) {
                                            string[] _paxLst = _smsAirTicketDataList.FirstOrDefault().wPassengerName.Split(',');
                                            string[] _paxTicketNoLst = _smsAirTicketDataList.FirstOrDefault().wPassengerTicketNo.Split(',');
                                            _noOfClient = _paxLst.Count();
                                            if (_noOfClient > 0 && _paxLst.Count() == _paxTicketNoLst.Count()) {
                                                string _mergeStr = "";
                                                for (int i = 0; i < _noOfClient; i++) {
                                                    _mergeStr += _paxLst[i] + "(" + _paxTicketNoLst[i] + ")" + (i < (_noOfClient - 1) ? "<wtxtBackSlopComma>" : "");
                                                }
                                                _smsAirTicketDataSet.wPassengerName = _mergeStr;
                                            }
                                        }
                                        //_smsTripInfo += _noOfClient.ToString() + "<wtxtQuantity>";

                                        string _airlineName = "";
                                        string _airlineTickeNo = "";
                                        bool _isAllinSameAirLine = true;

                                        var grpAirline = _smsAirTicketDataList.GroupBy(g => g.wAirline).Select(x => new { group = x.Key }).ToList();
                                        if (grpAirline != null && grpAirline.Count() > 1) {
                                            _isAllinSameAirLine = false;
                                        }

                                        foreach (GetSMSAirTicketBookingResult resultDtl in _smsAirTicketDataList.OrderBy(q => q.wLine)) {
                                            if (resultDtl.wLine > 1) {
                                                _smsTripInfo += "\r\n";
                                            }
                                            _smsTripInfo += "<wtxtPrefixTrip>" + resultDtl.wLine.ToString() + "<wtxtSubfixTrip>";
                                            _smsAirlineName = "";
                                            _smsAirClassName = "";

                                            // Look Up
                                            if (_lookup.Where(q => q.wType == "AIRLINES" && q.wCode == resultDtl.wAirline).Any())
                                                _smsAirlineName = _lookup.Where(q => q.wType == "AIRLINES" && q.wCode == resultDtl.wAirline).FirstOrDefault().wTitle;

                                            if (_lookup.Where(q => q.wType == "AIR_CLASS" && q.wCode == resultDtl.wClassCd).Any())
                                                _smsAirClassName = _lookup.Where(q => q.wType == "AIR_CLASS" && q.wCode == resultDtl.wClassCd).FirstOrDefault().wTitle;

                                            _smsTripInfo += resultDtl.wDepartureCityName + "<wtxtTo>" + resultDtl.wArrivalCityName;

                                            //_smsTripInfo += "<wtxtAirTicket>" + resultDtl.wQuantity.ToString() + "<wtxtQuantity>";
                                            if (resultDtl.wTakeOffDateTime == DateTime.MinValue) {
                                                _smsTripInfo += "\r\n<wtxtDepartDt>" + "<wtxtNotConfirmDate>";
                                            } else {
                                                _smsTripInfo += "\r\n<wtxtDepartDt>" + resultDtl.wTakeOffDateTime.ToString("yyyy-MM-dd HH:mm");
                                            }

                                            // 艙等 + x 張
                                            _smsTripInfo += "\r\n<wtxtSeatClass>" + _smsAirClassName + resultDtl.wQuantity.ToString() + "<wtxtQuantity>";

                                            // 航班資料
                                            var _flightInfo = string.Join("<wtxtComma>", new[] { resultDtl.wDepartFlightNo, _smsAirlineName, resultDtl.wDepartureTerminal }.Where(item => !string.IsNullOrWhiteSpace(item)));
                                            _smsTripInfo += string.IsNullOrWhiteSpace(_flightInfo) ? string.Empty : "\r\n<wtxtFlightInfo>" + _flightInfo;

                                            // 航班編號
                                            // _smsTripInfo += "\r\n<wtxtFlightNo>" + resultDtl.wDepartFlightNo;

                                            // 航空公司                                        
                                            //if (_count == _smsAirTicketDataList.Count() || !_isAllinSameAirLine) {
                                            //    _smsTripInfo += "\r\n<wtxtAirlineName>" + _smsAirlineName;
                                            //}

                                            /*
                                            if (!string.IsNullOrEmpty(resultDtl.wDepartureTerminal)) {
                                                _smsTripInfo += "<wtxtTerminalName>" + resultDtl.wDepartureTerminal;
                                            }

                                            if (resultDtl.wLine == 1) {
                                                _airlineName = _smsAirlineName;
                                                _airlineTickeNo = resultDtl.wPNRNo;
                                            }*/

                                            _count++;
                                        }

                                        //_smsTripInfo += "\r\n<wtxtAirlineName>" + _airlineName + "<wtxtComma>";
                                        //_smsTripInfo += _airlineTickeNo;
                                    }

                                    if (pRt.pSMSType == SMSTemplateType.SMS_CRM_AIRTICKETBOOKING) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_AIRTICKETBOOKING;
                                    } else if (pRt.pSMSType == SMSTemplateType.SMS_CRM_AIRTICKETBOOKING_CANCEL) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_AIRTICKETBOOKING_CANCEL;
                                    } else if (pRt.pSMSType == SMSTemplateType.SMS_CRM_AIRTICKETBOOKING_UPDATE) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_AIRTICKETBOOKING_UPDATE;
                                    }

                                    //_smsTripInfo += "\r\n";

                                    _smsAirTicketDataSet.wTripInfoDtl = _smsTripInfo;


                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _lang, wTelNo = _smsAirTicketDataSet.wAssBookerTel });


                                    _smsEbolaKey = "SMS";
                                    _smsTemplateType = pRt.pSMSType;
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = _smsAirTicketDataSet;
                                }
                                break;

                            case SMSTemplateType.SMS_CRM_AIRTICKETSTANDBY:
                                List<GetSMSAirTicketStandbyResult> _smsAirTicketPassengerDataList = GetSMSAirTicketStandby(new GetSMSAirTicketStandbyRt() {
                                    pPassengerBookingRid = pRt.pRowID,
                                    pGuid = pRt.pGuid,
                                    pLangCd = pRt.bLang
                                });
                                if (_smsAirTicketPassengerDataList != null) {
                                    GetSMSAirTicketStandbyResult _smsAirTicketPassengerDataSet = _smsAirTicketPassengerDataList.FirstOrDefault();
                                    string _smsTripInfo = "";
                                    int _count = 1;
                                    string _smsAirlineName = "";
                                    string _smsAirClassName = "";
                                    int _noOfClient = 0;

                                    // Get Lookup
                                    _agent = _dc.GetAgent_ByKey(_smsAirTicketPassengerDataSet.wReqAgentCodeIn).FirstOrDefault();
                                    _lang = !string.IsNullOrEmpty(pRt.bLang) ? pRt.bLang : LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                    List<GetCRMDBLookupResult> _lookup = GetCRMLookup(_lang);
                                    if (_smsAirTicketPassengerDataSet.wBookingFlightType.ToUpper() == "ONEWAY") {
                                        _smsTripInfo = "<wtxtOneWayTrip>";
                                        _smsAirlineName = "";
                                        _smsAirClassName = "";


                                        if (!string.IsNullOrEmpty(_smsAirTicketPassengerDataSet.wPassengerName)) {
                                            string[] _paxLst = _smsAirTicketPassengerDataSet.wPassengerName.Split(',');
                                            string[] _paxTicketNoLst = _smsAirTicketPassengerDataList.FirstOrDefault().wPassengerTicketNo.Split(',');
                                            _noOfClient = _paxLst.Count();
                                            if (_noOfClient > 0 && _paxLst.Count() == _paxTicketNoLst.Count()) {
                                                string _mergeStr = "";
                                                for (int i = 0; i < _noOfClient; i++) {
                                                    _mergeStr += _paxLst[i] + "(<wtxtPassengerTicketNo>" + _paxTicketNoLst[i] + ")" + (i < (_noOfClient - 1) ? "<wtxtComma>" : "");
                                                }
                                                _smsAirTicketPassengerDataSet.wPassengerName = _mergeStr;
                                            }
                                        }
                                        _smsTripInfo += _noOfClient.ToString() + "<wtxtQuantity><wtxtComma>";
                                        _smsTripInfo += "\r\n<wtxtTrip>";

                                        // Look Up
                                        if (_lookup.Where(q => q.wType == "AIRLINES" && q.wCode == _smsAirTicketPassengerDataSet.wAirline).Any())
                                            _smsAirlineName = _lookup.Where(q => q.wType == "AIRLINES" && q.wCode == _smsAirTicketPassengerDataSet.wAirline).FirstOrDefault().wTitle;

                                        if (_lookup.Where(q => q.wType == "AIR_CLASS" && q.wCode == _smsAirTicketPassengerDataSet.wClassCd).Any())
                                            _smsAirClassName = _lookup.Where(q => q.wType == "AIR_CLASS" && q.wCode == _smsAirTicketPassengerDataSet.wClassCd).FirstOrDefault().wTitle;

                                        // 行程
                                        _smsTripInfo += _smsAirTicketPassengerDataSet.wDepartureCityName + "<wtxtTo>" + _smsAirTicketPassengerDataSet.wArrivalCityName;

                                        // 起飛時間 , 等級 
                                        _smsTripInfo += "\r\n<wtxtDepartDt>" + ((_smsAirTicketPassengerDataSet.wTakeOffDateTime != null && _smsAirTicketPassengerDataSet.wTakeOffDateTime != DateTime.MinValue) ? _smsAirTicketPassengerDataSet.wTakeOffDateTime.Value.ToString("yyyy-MM-dd HH:mm") : "<wtxtNotConfirmDate>") + "<wtxtComma>" + _smsAirClassName;

                                        // 航班資料
                                        var _flightInfo = string.Join("<wtxtComma>", new[] { _smsAirTicketPassengerDataSet.wDepartFlightNo, _smsAirlineName, _smsAirTicketPassengerDataSet.wDepartureTerminal }.Where(item => !string.IsNullOrWhiteSpace(item)));
                                        _smsTripInfo += string.IsNullOrWhiteSpace(_flightInfo) ? string.Empty : "\r\n<wtxtFlightInfo>" + _flightInfo;

                                        // 航班編號
                                        //_smsTripInfo += "<wtxtFlightNo>" + _smsAirTicketPassengerDataSet.wDepartFlightNo + "<wtxtComma>";
                                        //if (!string.IsNullOrEmpty(_smsAirTicketPassengerDataSet.wDepartureTerminal)) {
                                        //    // 航站樓
                                        //    _smsTripInfo += "<wtxtTerminalName>" + _smsAirTicketPassengerDataSet.wDepartureTerminal + "<wtxtComma>";
                                        //}

                                        //// 航空公司
                                        //_smsTripInfo += "\r\n<wtxtAirlineName>" + _smsAirlineName + "<wtxtComma>";

                                        // 票號
                                        if (!string.IsNullOrEmpty(_smsAirTicketPassengerDataSet.wPNRNo)) {
                                            _smsTripInfo += _smsAirTicketPassengerDataSet.wPNRNo + "<wtxtComma>";
                                        }

                                    } else if (_smsAirTicketPassengerDataSet.wBookingFlightType.ToUpper() == "ROUND") {
                                        string _smsOutboundAirlineName = "";
                                        string _smsOutboundAirClassName = "";
                                        string _smsReturnAirlineName = "";
                                        string _smsReturnAirClassName = "";

                                        // Outbound Flight
                                        GetSMSAirTicketStandbyResult _OutboundFlight = _smsAirTicketPassengerDataList.OrderBy(q => q.wLine).FirstOrDefault();

                                        // Return Flight
                                        GetSMSAirTicketStandbyResult _ReturnFlight = _smsAirTicketPassengerDataList.OrderByDescending(q => q.wLine).FirstOrDefault();

                                        _smsTripInfo = "<wtxtRoundTrip>";

                                        if (!string.IsNullOrEmpty(_OutboundFlight.wPassengerName)) {
                                            string[] _paxLst = _OutboundFlight.wPassengerName.Split(',');
                                            string[] _paxTicketNoLst = _smsAirTicketPassengerDataList.FirstOrDefault().wPassengerTicketNo.Split(',');
                                            _noOfClient = _paxLst.Count();
                                            if (_noOfClient > 0 && _paxLst.Count() == _paxTicketNoLst.Count()) {
                                                string _mergeStr = "";
                                                for (int i = 0; i < _noOfClient; i++) {
                                                    _mergeStr += _paxLst[i] + "(<wtxtPassengerTicketNo>" + _paxTicketNoLst[i] + ")" + (i < (_noOfClient - 1) ? "<wtxtComma>" : "");
                                                }
                                                _smsAirTicketPassengerDataSet.wPassengerName = _mergeStr;
                                            }
                                        }
                                        _smsTripInfo += _noOfClient.ToString() + "<wtxtQuantity>";
                                        _smsTripInfo += "\r\n<wtxtTrip>";

                                        // Look Up
                                        if (_lookup.Where(q => q.wType == "AIRLINES" && q.wCode == _OutboundFlight.wAirline).Any())
                                            _smsOutboundAirlineName = _lookup.Where(q => q.wType == "AIRLINES" && q.wCode == _OutboundFlight.wAirline).FirstOrDefault().wTitle;

                                        if (_lookup.Where(q => q.wType == "AIRLINES" && q.wCode == _ReturnFlight.wAirline).Any())
                                            _smsReturnAirlineName = _lookup.Where(q => q.wType == "AIRLINES" && q.wCode == _ReturnFlight.wAirline).FirstOrDefault().wTitle;

                                        if (_lookup.Where(q => q.wType == "AIR_CLASS" && q.wCode == _OutboundFlight.wClassCd).Any())
                                            _smsOutboundAirClassName = _lookup.Where(q => q.wType == "AIR_CLASS" && q.wCode == _OutboundFlight.wClassCd).FirstOrDefault().wTitle;

                                        if (_lookup.Where(q => q.wType == "AIR_CLASS" && q.wCode == _ReturnFlight.wClassCd).Any())
                                            _smsReturnAirClassName = _lookup.Where(q => q.wType == "AIR_CLASS" && q.wCode == _ReturnFlight.wClassCd).FirstOrDefault().wTitle;

                                        _smsTripInfo += _OutboundFlight.wDepartureCityName + "<wtxtFromTo>" + _OutboundFlight.wArrivalCityName;


                                        _smsTripInfo += "\r\n<wtxtOutboundFlightDt>" + ((_OutboundFlight.wTakeOffDateTime != null && _OutboundFlight.wTakeOffDateTime != DateTime.MinValue) ? _OutboundFlight.wTakeOffDateTime.Value.ToString("yyyy-MM-dd HH:mm") : "<wtxtNotConfirmDate>") + "<wtxtComma>" + _smsOutboundAirClassName;

                                        // 航班資料
                                        var _flightInfo = string.Join("<wtxtComma>", new[] { _OutboundFlight.wDepartFlightNo, _smsOutboundAirlineName, _OutboundFlight.wDepartureTerminal }.Where(item => !string.IsNullOrWhiteSpace(item)));
                                        _smsTripInfo += string.IsNullOrWhiteSpace(_flightInfo) ? string.Empty : "\r\n<wtxtFlightInfo>" + _flightInfo;

                                        //_smsTripInfo += "<wtxtFlightNo>" + _OutboundFlight.wDepartFlightNo;

                                        //if (!string.IsNullOrEmpty(_OutboundFlight.wDepartureTerminal)) {
                                        //    _smsTripInfo += "<wtxtTerminalName>" + _OutboundFlight.wDepartureTerminal;
                                        //}

                                        _smsTripInfo += "\r\n<wtxtReturnFlightDt>" + ((_ReturnFlight.wTakeOffDateTime != null && _ReturnFlight.wTakeOffDateTime != DateTime.MinValue) ? _ReturnFlight.wTakeOffDateTime.Value.ToString("yyyy-MM-dd HH:mm") : "<wtxtNotConfirmDate>") + "<wtxtComma>" + _smsReturnAirClassName;

                                        // 航班資料
                                        _flightInfo = string.Join("<wtxtComma>", new[] { _ReturnFlight.wDepartFlightNo, _smsReturnAirlineName, _ReturnFlight.wDepartureTerminal }.Where(item => !string.IsNullOrWhiteSpace(item)));
                                        _smsTripInfo += string.IsNullOrWhiteSpace(_flightInfo) ? string.Empty : "\r\n<wtxtFlightInfo>" + _flightInfo;

                                        //_smsTripInfo += "<wtxtFlightNo>" + _ReturnFlight.wDepartFlightNo + "<wtxtComma>";

                                        //if (!string.IsNullOrEmpty(_ReturnFlight.wDepartureTerminal)) {
                                        //    _smsTripInfo += "<wtxtTerminalName>" + _ReturnFlight.wDepartureTerminal + "<wtxtComma>";
                                        //}

                                        // 航空公司
                                        //if (!string.IsNullOrEmpty(_smsOutboundAirlineName)) {
                                        //    _smsTripInfo += "\r\n<wtxtAirlineName>" + _smsOutboundAirlineName + "<wtxtComma>";
                                        //}

                                        // 票號
                                        if (!string.IsNullOrEmpty(_OutboundFlight.wPNRNo)) {
                                            _smsTripInfo += _OutboundFlight.wPNRNo + "<wtxtComma>";
                                        }

                                    } else if (_smsAirTicketPassengerDataSet.wBookingFlightType.ToUpper() == "MULTI") {

                                        _smsTripInfo = "<wtxtMultiCityTrip>";

                                        if (!string.IsNullOrEmpty(_smsAirTicketPassengerDataList.FirstOrDefault().wPassengerName)) {
                                            string[] _paxLst = _smsAirTicketPassengerDataList.FirstOrDefault().wPassengerName.Split(',');
                                            string[] _paxTicketNoLst = _smsAirTicketPassengerDataList.FirstOrDefault().wPassengerTicketNo.Split(',');
                                            _noOfClient = _paxLst.Count();
                                            if (_noOfClient > 0 && _paxLst.Count() == _paxTicketNoLst.Count()) {
                                                string _mergeStr = "";
                                                for (int i = 0; i < _noOfClient; i++) {
                                                    _mergeStr += _paxLst[i] + "(<wtxtPassengerTicketNo>" + _paxTicketNoLst[i] + ")" + (i < (_noOfClient - 1) ? "<wtxtComma>" : "");
                                                }
                                                _smsAirTicketPassengerDataSet.wPassengerName = _mergeStr;
                                            }
                                        }
                                        _smsTripInfo += _noOfClient.ToString() + "<wtxtQuantity><wtxtComma>";

                                        string _airlineName = "";
                                        string _airlineTickeNo = "";
                                        foreach (GetSMSAirTicketStandbyResult resultDtl in _smsAirTicketPassengerDataList.OrderBy(q => q.wLine)) {
                                            _smsTripInfo += "\r\n<wtxtPrefixTrip>" + resultDtl.wLine.ToString() + "<wtxtSubfixTrip>";
                                            _smsAirlineName = "";
                                            _smsAirClassName = "";

                                            // Look Up
                                            if (_lookup.Where(q => q.wType == "AIRLINES" && q.wCode == resultDtl.wAirline).Any())
                                                _smsAirlineName = _lookup.Where(q => q.wType == "AIRLINES" && q.wCode == resultDtl.wAirline).FirstOrDefault().wTitle;

                                            if (_lookup.Where(q => q.wType == "AIR_CLASS" && q.wCode == resultDtl.wClassCd).Any())
                                                _smsAirClassName = _lookup.Where(q => q.wType == "AIR_CLASS" && q.wCode == resultDtl.wClassCd).FirstOrDefault().wTitle;

                                            _smsTripInfo += resultDtl.wDepartureCityName + "<wtxtTo>" + resultDtl.wArrivalCityName;

                                            //_smsTripInfo += "<wtxtAirTicket>" + resultDtl.wQuantity.ToString() + "<wtxtQuantity>";
                                            _smsTripInfo += "\r\n<wtxtDepartDt>" + ((resultDtl.wTakeOffDateTime != null && resultDtl.wTakeOffDateTime != DateTime.MinValue) ? resultDtl.wTakeOffDateTime.Value.ToString("yyyy-MM-dd HH:mm") : "<wtxtNotConfirmDate>") + "<wtxtComma>" + _smsAirClassName;

                                            var _flightInfo = string.Join("<wtxtComma>", new[] { resultDtl.wDepartFlightNo, _smsAirlineName, resultDtl.wDepartureTerminal }.Where(item => !string.IsNullOrWhiteSpace(item)));
                                            _smsTripInfo += string.IsNullOrWhiteSpace(_flightInfo) ? string.Empty : "\r\n<wtxtFlightInfo>" + _flightInfo;

                                            //_smsTripInfo += "<wtxtFlightNo>" + resultDtl.wDepartFlightNo + "<wtxtComma>";

                                            //if (!string.IsNullOrEmpty(resultDtl.wDepartureTerminal)) {
                                            //    _smsTripInfo += "<wtxtTerminalName>" + resultDtl.wDepartureTerminal;
                                            //}

                                            if (resultDtl.wLine == 1) {
                                                _airlineName = _smsAirlineName;
                                                _airlineTickeNo = resultDtl.wPNRNo;
                                            }
                                            _count++;

                                            //if (_count <= _smsAirTicketPassengerDataList.Count())
                                            //    _smsTripInfo += "<wtxtSemicolon>";
                                        }

                                        //_smsTripInfo += "\r\n<wtxtAirlineName>" + _airlineName + "<wtxtComma>";
                                        _smsTripInfo += _airlineTickeNo;
                                    }

                                    if (pRt.pSMSType == SMSTemplateType.SMS_CRM_AIRTICKETSTANDBY) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_AIRTICKETSTANDBY;
                                    }


                                    _smsAirTicketPassengerDataSet.wTripInfoDtl = _smsTripInfo;


                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _lang, wTelNo = _smsAirTicketPassengerDataSet.wAssBookerTel });


                                    _smsEbolaKey = "SMS";
                                    _smsTemplateType = pRt.pSMSType;
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = _smsAirTicketPassengerDataSet;
                                }
                                break;

                            case SMSTemplateType.SMS_CRM_PRIVATEPLANEBOOKING:
                            case SMSTemplateType.SMS_CRM_PRIVATEPLANEBOOKING_CANCEL:
                            case SMSTemplateType.SMS_CRM_PRIVATEPLANEBOOKING_UPDATE:
                                List<GetSMSPrivatePlaneBookingResult> _smsPrivatePlaneDataList = GetSMSPrivatePlaneBooking(new GetSMSPrivatePlaneBookingRt() {
                                    pBookingRid = pRt.pRowID,
                                    pGuid = pRt.pGuid,
                                    pLangCd = pRt.bLang
                                });
                                if (_smsPrivatePlaneDataList != null) {
                                    GetSMSPrivatePlaneBookingResult _smsPrivatePlaneDataSet = _smsPrivatePlaneDataList.FirstOrDefault();
                                    string _smsTripInfo = "";
                                    // Get Lookup
                                    _agent = _dc.GetAgent_ByKey(_smsPrivatePlaneDataSet.wReqAgentCodeIn).FirstOrDefault();
                                    _lang = !string.IsNullOrEmpty(pRt.bLang) ? pRt.bLang : LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                    List<GetCRMDBLookupResult> _lookup = GetCRMLookup(_lang);

                                    //-----------------------------------------------------------------------------------------------------------------------

                                    if (_smsPrivatePlaneDataList.Select(s => s.wFlightType).FirstOrDefault() == "ONEWAY") {
                                        //_smsTripInfo = "<wtxtOneWayTrip>";
                                        _smsTripInfo += "\r\n<wtxtTrip>";
                                        _smsTripInfo += _smsPrivatePlaneDataSet.wGoDepartureCityName + "<wtxtTo>" + _smsPrivatePlaneDataSet.wGoArrivalCityName;
                                        _smsTripInfo += "\r\n<wtxtDepartDt>" + (_smsPrivatePlaneDataSet.wGoDepartTime != null ? _smsPrivatePlaneDataSet.wGoDepartTime.Value.ToString("yyyy-MM-dd HH:mm") : "");
                                        //_smsTripInfo += "\r\n<wtxtArrivalDt>" + (_smsPrivatePlaneDataSet.wGoArrivalTime != null ? _smsPrivatePlaneDataSet.wGoArrivalTime.Value.ToString("yyyy-MM-dd HH:mm") : "");
                                        //_smsTripInfo += "\r\n<wtxtFlightTypeName>" + _smsPrivatePlaneDataSet.wPlaneModel;

                                    } else if (_smsPrivatePlaneDataList.Select(s => s.wFlightType).FirstOrDefault() == "ROUND") {
                                        // Outbound Flight
                                        //GetSMSPrivatePlaneBookingResult _OutboundFlight = _smsPrivatePlaneDataList.OrderBy(q => q.wGoDepartTime).FirstOrDefault();
                                        GetSMSPrivatePlaneBookingResult _OutboundFlight = _smsPrivatePlaneDataList.FirstOrDefault(obj => obj.wIsReturn == 'N');

                                        // Return Flight
                                        //GetSMSPrivatePlaneBookingResult _ReturnFlight = _smsPrivatePlaneDataList.OrderByDescending(q => q.wGoDepartTime).FirstOrDefault();
                                        GetSMSPrivatePlaneBookingResult _ReturnFlight = _smsPrivatePlaneDataList.FirstOrDefault(obj => obj.wIsReturn == 'Y');

                                        //_smsTripInfo = "<wtxtRoundTrip>";
                                        _smsTripInfo += "\r\n<wtxtTrip>";
                                        _smsTripInfo += _smsPrivatePlaneDataSet.wGoDepartureCityName + "<wtxtFromTo>" + _smsPrivatePlaneDataSet.wGoArrivalCityName;

                                        // Go
                                        _smsTripInfo += "\r\n<wtxtOutboundFlightDt>" + (_OutboundFlight.wGoDepartTime != null ? _OutboundFlight.wGoDepartTime.Value.ToString("yyyy-MM-dd HH:mm") : "");
                                        //_smsTripInfo += "\r\n<wtxtOutboundFlightArrivalDt>" + (_OutboundFlight.wReturnDepartTime != null ? _OutboundFlight.wReturnDepartTime.Value.ToString("yyyy-MM-dd HH:mm") : "");
                                        //_smsTripInfo += "\r\n<wtxtFlightTypeName>" + _OutboundFlight.wPlaneModel;

                                        // Return
                                        _smsTripInfo += "\r\n<wtxtReturnFlightDt>" + (_ReturnFlight.wGoDepartTime != null ? _ReturnFlight.wGoDepartTime.Value.ToString("yyyy-MM-dd HH:mm") : "");
                                        //_smsTripInfo += "\r\n<wtxtReturnFlightArrivalDt>" + (_OutboundFlight.wReturnDepartTime != null ? _ReturnFlight.wReturnDepartTime.Value.ToString("yyyy-MM-dd HH:mm") : "");
                                        //_smsTripInfo += "\r\n<wtxtFlightTypeName>" + _ReturnFlight.wPlaneModel;

                                    } else if (_smsPrivatePlaneDataList.Select(s => s.wFlightType).FirstOrDefault() == "MULTI") {
                                        int _count = 1;
                                        //_smsTripInfo = "<wtxtMultiCityTrip>";

                                        foreach (GetSMSPrivatePlaneBookingResult resultDtl in _smsPrivatePlaneDataList.OrderBy(q => q.wGoDepartTime)) {

                                            _smsTripInfo += "\r\n" + ((pRt.pSMSType == SMSTemplateType.SMS_CRM_PRIVATEPLANEBOOKING_UPDATE && _count == 1) ? "<wtxtMultiCityTrip_Subfix>" : "");
                                            _smsTripInfo += "<wtxtPrefixTrip>" + _count.ToString() + "<wtxtSubfixTrip>";
                                            _smsTripInfo += resultDtl.wGoDepartureCityName + "<wtxtTo>" + resultDtl.wGoArrivalCityName;
                                            _smsTripInfo += "\r\n<wtxtDepartDt>" + (resultDtl.wGoDepartTime != null ? resultDtl.wGoDepartTime.Value.ToString("yyyy-MM-dd HH:mm") : "");
                                            //_smsTripInfo += "\r\n<wtxtArrivalDt>" + (resultDtl.wGoArrivalTime != null ? resultDtl.wGoArrivalTime.Value.ToString("yyyy-MM-dd HH:mm") : "");
                                            //_smsTripInfo += "\r\n<wtxtFlightTypeName>" + resultDtl.wPlaneModel;
                                            _count++;

                                            //if (_count <= _smsPrivatePlaneDataList.Count())
                                            //    _smsTripInfo += "<wtxtSemicolon>";
                                        }

                                    }
                                    _smsPrivatePlaneDataSet.wTripInfoDtl = _smsTripInfo;



                                    if (pRt.pSMSType == SMSTemplateType.SMS_CRM_PRIVATEPLANEBOOKING) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_PRIVATEPLANEBOOKING;
                                    } else if (pRt.pSMSType == SMSTemplateType.SMS_CRM_PRIVATEPLANEBOOKING_CANCEL) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_PRIVATEPLANEBOOKING_CANCEL;
                                    } else if (pRt.pSMSType == SMSTemplateType.SMS_CRM_PRIVATEPLANEBOOKING_UPDATE) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_PRIVATEPLANEBOOKING_UPDATE;
                                    }

                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _lang, wTelNo = _smsPrivatePlaneDataSet.wAssBookerTel });
                                    _smsEbolaKey = "SMS";
                                    _smsTemplateType = pRt.pSMSType;
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = _smsPrivatePlaneDataSet;

                                }
                                break;
                            case SMSTemplateType.SMS_CRM_LEADINGBOOKING:
                            case SMSTemplateType.SMS_CRM_LEADINGBOOKING_REFUND:
                                GetSMSLeadingBookingResult _smsLeadingDataSet = GetSMSLeadingBooking(new GetSMSLeadingBookingRt() {
                                    pBookingRid = pRt.pRowID,
                                    pGuid = pRt.pGuid,
                                    pLangCd = pRt.bLang
                                });
                                if (_smsLeadingDataSet != null) {
                                    _agent = _dc.GetAgent_ByKey(_smsLeadingDataSet.wReqAgentCodeIn).FirstOrDefault();
                                    _lang = !string.IsNullOrEmpty(pRt.bLang) ? pRt.bLang : LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);

                                    if (pRt.pSMSType == SMSTemplateType.SMS_CRM_LEADINGBOOKING) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_LEADINGBOOKING;
                                    } else if (pRt.pSMSType == SMSTemplateType.SMS_CRM_LEADINGBOOKING_REFUND) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_LEADINGBOOKING_REFUND;
                                    }

                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _lang, wTelNo = _smsLeadingDataSet.wAssBookerTel });
                                    _smsEbolaKey = "SMS";
                                    _smsTemplateType = pRt.pSMSType;
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = _smsLeadingDataSet;
                                }
                                break;

                            case SMSTemplateType.SMS_CRM_VISABOOKING:
                            case SMSTemplateType.SMS_CRM_VISABOOKING_REFUND:
                                GetSMSVisaBookingResult _smsVisaDataSet = GetSMSVisaBooking(new GetSMSVisaBookingRt() {
                                    pBookingRid = pRt.pRowID,
                                    pGuid = pRt.pGuid,
                                    pLangCd = pRt.bLang
                                });
                                if (_smsVisaDataSet != null) {
                                    string _smsPlaceOfIssueName = "";

                                    // Get Lookup
                                    _lang = !string.IsNullOrEmpty(pRt.bLang) ? pRt.bLang : LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);


                                    // Look Up
                                    List<GetCRMDBLookupResult> _lookup = GetCRMLookup(_lang);
                                    if (_lookup.Where(q => q.wType == "ID_ISSUE_PLACE" && q.wCode == _smsVisaDataSet.wPlaceOfIssue).Any())
                                        _smsPlaceOfIssueName = _lookup.Where(q => q.wType == "ID_ISSUE_PLACE" && q.wCode == _smsVisaDataSet.wPlaceOfIssue).FirstOrDefault().wTitle;

                                    int _noOfClient = 0;
                                    if (!string.IsNullOrEmpty(_smsVisaDataSet.wClientName)) {
                                        string[] _clientLst = _smsVisaDataSet.wClientName.Split('、');
                                        _noOfClient = _clientLst.Count();
                                    }
                                    _smsVisaDataSet.wQuantity = _noOfClient;
                                    _smsVisaDataSet.wPlaceOfIssueName = _smsPlaceOfIssueName;

                                    _agent = _dc.GetAgent_ByKey(_smsVisaDataSet.wReqAgentCodeIn).FirstOrDefault();
                                    _lang = !string.IsNullOrEmpty(pRt.bLang) ? pRt.bLang : LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                    if (pRt.pSMSType == SMSTemplateType.SMS_CRM_VISABOOKING) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_VISABOOKING;
                                    } else if (pRt.pSMSType == SMSTemplateType.SMS_CRM_VISABOOKING_REFUND) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_VISABOOKING_REFUND;
                                    }
                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _lang, wTelNo = _smsVisaDataSet.wAssBookerTel });
                                    _smsEbolaKey = "SMS";
                                    _smsTemplateType = pRt.pSMSType;
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = _smsVisaDataSet;
                                }
                                break;

                            case SMSTemplateType.SMS_CRM_PICKUPDROPOFFBOOKING:
                            case SMSTemplateType.SMS_CRM_PICKUPDROPOFFBOOKING_REFUND:
                                GetSMSPickupDropOffBookingResult _smsPickupDropOffDataSet = GetSMSPickupDropOffBooking(new GetSMSPickupDropOffBookingRt() {
                                    pBookingRid = pRt.pRowID,
                                    pGuid = pRt.pGuid,
                                    pLangCd = pRt.bLang
                                });
                                if (_smsPickupDropOffDataSet != null) {
                                    // string _smsRegionName = "";
                                    //string _smsCity = "";
                                    //string _smsAirportName = "";
                                    int _noOfClient = 0;
                                    if (_smsPickupDropOffDataSet.wPassengerName != null) {
                                        string[] _paxLst = _smsPickupDropOffDataSet.wPassengerName.Split(',');
                                        _noOfClient = _paxLst.Count();
                                    }

                                    _smsPickupDropOffDataSet.wNoOfPeople = _noOfClient;

                                    // Get Lookup
                                    _lang = !string.IsNullOrEmpty(pRt.bLang) ? pRt.bLang : LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);

                                    // Look Up
                                    /*
                                    List<GetCRMDBLookupResult> _lookup = GetCRMLookup(_lang);

                                    if (_smsPickupDropOffDataSet.wServiceType == "PU") {
                                        _smsCity = _smsPickupDropOffDataSet.wDepartureCity;
                                        _smsAirportName = _smsPickupDropOffDataSet.wDepartureAirportName;
                                    } else {
                                        _smsCity = _smsPickupDropOffDataSet.wArrivalCity;
                                        _smsAirportName = _smsPickupDropOffDataSet.wArrivalAirportName;
                                    }

                                    if (_lookup.Where(q => q.wType == "CITY" && q.wCode == _smsCity).Any() && _smsCity != "")
                                        _smsRegionName = _lookup.Where(q => q.wType == "CITY" && q.wCode == _smsCity).FirstOrDefault().wTitle;

                                    _smsRegionName += _smsAirportName;

                                    _smsPickupDropOffDataSet.wRegionName = _smsRegionName;
                                    */

                                    _smsPickupDropOffDataSet.wTripInfo = string.Join("<wtxtTo>", new[] { _smsPickupDropOffDataSet.wDepartureAirportName, _smsPickupDropOffDataSet.wArrivalAirportName }.Where(item => !string.IsNullOrWhiteSpace(item)));

                                    _agent = _dc.GetAgent_ByKey(_smsPickupDropOffDataSet.wReqAgentCodeIn).FirstOrDefault();
                                    _lang = !string.IsNullOrEmpty(pRt.bLang) ? pRt.bLang : LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);

                                    if (pRt.pSMSType == SMSTemplateType.SMS_CRM_PICKUPDROPOFFBOOKING) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_PICKUPDROPOFFBOOKING;
                                    } else if (pRt.pSMSType == SMSTemplateType.SMS_CRM_PICKUPDROPOFFBOOKING_REFUND) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_PICKUPDROPOFFBOOKING_REFUND;
                                    }

                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _lang, wTelNo = _smsPickupDropOffDataSet.wAssBookerTel });
                                    _smsEbolaKey = "SMS";
                                    _smsTemplateType = pRt.pSMSType;
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = _smsPickupDropOffDataSet;
                                }
                                break;

                            case SMSTemplateType.SMS_CRM_TRAVELPACKAGEBOOKING:
                            case SMSTemplateType.SMS_CRM_TRAVELPACKAGEBOOKING_REFUND:
                                GetSMSTravelPackageBookingResult _smsTravelPackageDataSet = GetSMSTravelPackageBooking(new GetSMSTravelPackageBookingRt() {
                                    pBookingRid = pRt.pRowID,
                                    pGuid = pRt.pGuid,
                                    pLangCd = pRt.bLang
                                });
                                if (_smsTravelPackageDataSet != null) {
                                    _agent = _dc.GetAgent_ByKey(_smsTravelPackageDataSet.wReqAgentCodeIn).FirstOrDefault();
                                    _lang = !string.IsNullOrEmpty(pRt.bLang) ? pRt.bLang : LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);

                                    if (pRt.pSMSType == SMSTemplateType.SMS_CRM_TRAVELPACKAGEBOOKING) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_TRAVELPACKAGEBOOKING;
                                    } else if (pRt.pSMSType == SMSTemplateType.SMS_CRM_TRAVELPACKAGEBOOKING_REFUND) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_TRAVELPACKAGEBOOKING_REFUND;
                                    }

                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _lang, wTelNo = _smsTravelPackageDataSet.wAssBookerTel });
                                    _smsEbolaKey = "SMS";
                                    _smsTemplateType = pRt.pSMSType;
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = _smsTravelPackageDataSet;
                                }
                                break;

                            case SMSTemplateType.SMS_CRM_TOURGUIDEBOOKING:
                            case SMSTemplateType.SMS_CRM_TOURGUIDEBOOKING_REFUND:
                                GetSMSTourGuideBookingResult _smsTourGuideDataSet = GetSMSTourGuideBooking(new GetSMSTourGuideBookingRt() {
                                    pBookingRid = pRt.pRowID,
                                    pGuid = pRt.pGuid,
                                    pLangCd = pRt.bLang
                                });
                                if (_smsTourGuideDataSet != null) {
                                    _agent = _dc.GetAgent_ByKey(_smsTourGuideDataSet.wReqAgentCodeIn).FirstOrDefault();
                                    _lang = !string.IsNullOrEmpty(pRt.bLang) ? pRt.bLang : LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);

                                    // Get Lookup
                                    List<GetCRMDBLookupResult> _lookup = GetCRMLookup(_lang);

                                    // Look Up
                                    if (_lookup.Where(q => q.wType == "REGION" && q.wCode == _smsTourGuideDataSet.wRegion).Any())
                                        _smsTourGuideDataSet.wRegionName = _lookup.Where(q => q.wType == "REGION" && q.wCode == _smsTourGuideDataSet.wRegion).FirstOrDefault().wTitle;


                                    if (pRt.pSMSType == SMSTemplateType.SMS_CRM_TOURGUIDEBOOKING) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_TOURGUIDEBOOKING;
                                    } else if (pRt.pSMSType == SMSTemplateType.SMS_CRM_TOURGUIDEBOOKING_REFUND) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_TOURGUIDEBOOKING_REFUND;
                                    }

                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _lang, wTelNo = _smsTourGuideDataSet.wAssBookerTel });
                                    _smsEbolaKey = "SMS";
                                    _smsTemplateType = pRt.pSMSType;
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = _smsTourGuideDataSet;
                                }
                                break;

                            case SMSTemplateType.SMS_CRM_AIRTICKETCLIENT:
                            case SMSTemplateType.SMS_CRM_AIRTICKETCLIENT_REFUND:
                            case SMSTemplateType.SMS_CRM_AIRTICKETCLIENT_WAIT:

                                List<GetSMSAirTicketChangeResult> _smsAirTicketChangeDataList = GetSMSAirTicketChange(new GetSMSAirTicketChangeRt() {
                                    pBookingRid = pRt.pRowID,
                                    pDataLst = pRt.pExtNo,
                                    pGuid = pRt.pGuid,
                                    pLangCd = pRt.bLang
                                });
                                if (_smsAirTicketChangeDataList != null) {
                                    GetSMSAirTicketChangeResult _smsAirTicketChangeDataSet = _smsAirTicketChangeDataList.FirstOrDefault();
                                    string _smsTripInfo = "";
                                    int _count = 1;
                                    string _smsAirlineName = "";
                                    string _smsAirClassName = "";
                                    int _noOfClient = 0;

                                    // Get Lookup
                                    _agent = _dc.GetAgent_ByKey(_smsAirTicketChangeDataSet.wReqAgentCodeIn).FirstOrDefault();
                                    _lang = !string.IsNullOrEmpty(pRt.bLang) ? pRt.bLang : LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                    List<GetCRMDBLookupResult> _lookup = GetCRMLookup(_lang);
                                    if (_smsAirTicketChangeDataSet.wBookingFlightType.ToUpper() == "ONEWAY") {
                                        _smsTripInfo = "";
                                        _smsAirlineName = "";
                                        _smsAirClassName = "";

                                        //_smsTripInfo += _smsAirTicketChangeDataList.Count().ToString() + "<wtxtQuantity>";

                                        List<GetSMSAirTicketChangeResult> _dataList = new List<GetSMSAirTicketChangeResult>();
                                        if (_smsAirTicketChangeDataSet.wIsCommonRoute == "N") {
                                            _dataList = _smsAirTicketChangeDataList;
                                        } else {
                                            _dataList.Add(_smsAirTicketChangeDataSet);
                                        }
                                        foreach (GetSMSAirTicketChangeResult _rec in _dataList) {
                                            _smsTripInfo += "\r\n<wtxtTrip>";
                                            // Look Up
                                            if (_lookup.Where(q => q.wType == "AIRLINES" && q.wCode == _rec.wAirline).Any())
                                                _smsAirlineName = _lookup.Where(q => q.wType == "AIRLINES" && q.wCode == _rec.wAirline).FirstOrDefault().wTitle;

                                            if (_lookup.Where(q => q.wType == "AIR_CLASS" && q.wCode == _rec.wClassCd).Any())
                                                _smsAirClassName = _lookup.Where(q => q.wType == "AIR_CLASS" && q.wCode == _rec.wClassCd).FirstOrDefault().wTitle;

                                            // 行程
                                            _smsTripInfo += _rec.wDepartureCityName + "<wtxtTo>" + _rec.wArrivalCityName;

                                            // 起飛時間 
                                            if (_rec.wIsWaiting == 'Y')
                                                _smsTripInfo += "\r\n<wtxtDepartDt><wtxtNotConfirmDate>";
                                            else
                                                _smsTripInfo += "\r\n<wtxtDepartDt>" + ((_rec.wTakeOffDateTime != null && _rec.wTakeOffDateTime != DateTime.MinValue) ? _rec.wTakeOffDateTime.Value.ToString("yyyy-MM-dd HH:mm") : "<wtxtNotConfirmDate>");

                                            // 艙等
                                            _smsTripInfo += "\r\n<wtxtSeatClass>" + _smsAirClassName + _smsAirTicketChangeDataList.Count().ToString() + "<wtxtQuantity>";

                                            // 航班資料
                                            var _flightInfo = string.Join("<wtxtComma>", new[] { _rec.wDepartFlightNo, _smsAirlineName, _rec.wDepartureTerminal }.Where(item => !string.IsNullOrWhiteSpace(item)));
                                            _smsTripInfo += string.IsNullOrWhiteSpace(_flightInfo) ? string.Empty : "\r\n<wtxtFlightInfo>" + _flightInfo;

                                            // 航班編號
                                            // _smsTripInfo += "\r\n<wtxtFlightNo>" + _rec.wDepartFlightNo;

                                            /*if (!string.IsNullOrEmpty(_rec.wDepartureTerminal)) {
                                                // 航站樓
                                                _smsTripInfo += "<wtxtTerminalName>" + _rec.wDepartureTerminal + "<wtxtComma>";
                                            }*/

                                            // 航空公司
                                            // _smsTripInfo += "\r\n<wtxtAirlineName>" + _smsAirlineName;

                                            // 乘客姓名
                                            if (_smsAirTicketChangeDataSet.wIsCommonRoute == "N") {
                                                _smsTripInfo += "\r\n<wtxtPassengerName>" + _rec.wPassengerName + "(" + _rec.wPassengerTicketNo + ")";
                                            }
                                        }

                                        if (_smsAirTicketChangeDataSet.wIsCommonRoute == "Y") {
                                            string _lst = "";
                                            int _cnt = 1;
                                            foreach (GetSMSAirTicketChangeResult _rec in _smsAirTicketChangeDataList) {
                                                _lst += _rec.wPassengerName + "(" + _rec.wPassengerTicketNo + ")";
                                                if (_count < _smsAirTicketChangeDataList.Count)
                                                    _lst += "<wtxtBackSlopComma>";
                                                _cnt++;
                                            }
                                            _smsAirTicketChangeDataSet.wPassengerName = _lst;
                                        } else {
                                            _smsAirTicketChangeDataSet.wPassengerName = "";
                                        }


                                        //// 票號
                                        //if (!string.IsNullOrEmpty(_smsAirTicketChangeDataSet.wPNRNo)) {
                                        //    _smsTripInfo += _smsAirTicketChangeDataSet.wPNRNo + "<wtxtComma>";
                                        //}

                                    } else if (_smsAirTicketChangeDataSet.wBookingFlightType.ToUpper() == "ROUND") {
                                        string _smsOutboundAirlineName = "";
                                        string _smsOutboundAirClassName = "";
                                        string _smsReturnAirlineName = "";
                                        string _smsReturnAirClassName = "";

                                        var _passengerLst = _smsAirTicketChangeDataList.Where(s => (s.wPassengerBookingRid == _smsAirTicketChangeDataSet.wPassengerBookingRid && _smsAirTicketChangeDataSet.wIsCommonRoute == "Y") ||
                                                                         _smsAirTicketChangeDataSet.wIsCommonRoute == "N").GroupBy(g => g.wPassengerBookingRid).OrderBy(o => o.Key).Select(x => new { group = x.Key }).ToList();

                                        _smsTripInfo = "";
                                        //_smsTripInfo += _passengerLst.Count().ToString() + "<wtxtQuantity>";

                                        string[,] _routeAndPassengerLst = new string[_passengerLst.Count, 2];
                                        string _line = "";
                                        string _name = "";
                                        string _airlineName = "";
                                        int _passengerLstCount = 0;

                                        foreach (var _rec in _passengerLst) {
                                            // Outbound Flight
                                            GetSMSAirTicketChangeResult _OutboundFlight = _smsAirTicketChangeDataList.Where(s => s.wPassengerBookingRid == _rec.group).OrderBy(q => q.wLine).FirstOrDefault();

                                            // Return Flight
                                            GetSMSAirTicketChangeResult _ReturnFlight = _smsAirTicketChangeDataList.Where(s => s.wPassengerBookingRid == _rec.group).OrderByDescending(q => q.wLine).FirstOrDefault();

                                            _line += "\r\n<wtxtTrip>";

                                            // Look Up
                                            if (_lookup.Where(q => q.wType == "AIRLINES" && q.wCode == _OutboundFlight.wAirline).Any())
                                                _smsOutboundAirlineName = _lookup.Where(q => q.wType == "AIRLINES" && q.wCode == _OutboundFlight.wAirline).FirstOrDefault().wTitle;

                                            if (_lookup.Where(q => q.wType == "AIRLINES" && q.wCode == _ReturnFlight.wAirline).Any())
                                                _smsReturnAirlineName = _lookup.Where(q => q.wType == "AIRLINES" && q.wCode == _ReturnFlight.wAirline).FirstOrDefault().wTitle;

                                            if (_lookup.Where(q => q.wType == "AIR_CLASS" && q.wCode == _OutboundFlight.wClassCd).Any())
                                                _smsOutboundAirClassName = _lookup.Where(q => q.wType == "AIR_CLASS" && q.wCode == _OutboundFlight.wClassCd).FirstOrDefault().wTitle;

                                            if (_lookup.Where(q => q.wType == "AIR_CLASS" && q.wCode == _ReturnFlight.wClassCd).Any())
                                                _smsReturnAirClassName = _lookup.Where(q => q.wType == "AIR_CLASS" && q.wCode == _ReturnFlight.wClassCd).FirstOrDefault().wTitle;

                                            _line += _OutboundFlight.wDepartureCityName + "<wtxtFromTo>" + _OutboundFlight.wArrivalCityName;

                                            if (_OutboundFlight.wIsWaiting == 'Y')
                                                _line += "\r\n<wtxtOutboundFlightDt><wtxtNotConfirmDate>";
                                            else
                                                _line += "\r\n<wtxtOutboundFlightDt>" + ((_OutboundFlight.wTakeOffDateTime != null && _OutboundFlight.wTakeOffDateTime != DateTime.MinValue) ? _OutboundFlight.wTakeOffDateTime.Value.ToString("yyyy-MM-dd HH:mm") : "<wtxtNotConfirmDate>");

                                            // 艙等
                                            _line += "\r\n<wtxtSeatClass>" + _smsOutboundAirClassName + _passengerLst.Count().ToString() + "<wtxtQuantity>";

                                            // 航班資料
                                            var _flightInfo = string.Join("<wtxtComma>", new[] { _OutboundFlight.wDepartFlightNo, _smsOutboundAirlineName, _OutboundFlight.wDepartureTerminal }.Where(item => !string.IsNullOrWhiteSpace(item)));
                                            _line += string.IsNullOrWhiteSpace(_flightInfo) ? string.Empty : "\r\n<wtxtFlightInfo>" + _flightInfo;

                                            //航班編號
                                            // _line += "<wtxtFlightNo>" + _OutboundFlight.wDepartFlightNo;

                                            // 航空公司
                                            //if (_smsReturnAirlineName == _smsOutboundAirlineName || string.IsNullOrEmpty(_smsOutboundAirlineName)) {
                                            //    _line += "\r\n<wtxtAirlineName>";
                                            //} else if (_smsReturnAirlineName != _smsOutboundAirlineName) {
                                            //    _line += "\r\n<wtxtAirlineName>" + _smsOutboundAirlineName;
                                            //}

                                            /*if (!string.IsNullOrEmpty(_OutboundFlight.wDepartureTerminal)) {
                                                _smsTripInfo += "<wtxtTerminalName>" + _OutboundFlight.wDepartureTerminal;
                                            }*/

                                            // 回程起飛時間

                                            if (_ReturnFlight.wIsWaiting == 'Y')
                                                _line += "\r\n<wtxtReturnFlightDt><wtxtNotConfirmDate>";
                                            else
                                                _line += "\r\n<wtxtReturnFlightDt>" + ((_ReturnFlight.wTakeOffDateTime != null && _ReturnFlight.wTakeOffDateTime != DateTime.MinValue) ? _ReturnFlight.wTakeOffDateTime.Value.ToString("yyyy-MM-dd HH:mm") : "<wtxtNotConfirmDate>");

                                            // 艙等
                                            _line += "\r\n<wtxtSeatClass>" + _smsReturnAirClassName + _passengerLst.Count().ToString() + "<wtxtQuantity>";

                                            // 航班資料
                                            _flightInfo = string.Join("<wtxtComma>", new[] { _ReturnFlight.wDepartFlightNo, _smsReturnAirlineName, _ReturnFlight.wDepartureTerminal }.Where(item => !string.IsNullOrWhiteSpace(item)));
                                            _line += string.IsNullOrWhiteSpace(_flightInfo) ? string.Empty : "\r\n<wtxtFlightInfo>" + _flightInfo;

                                            //航班編號
                                            // _line += "<wtxtFlightNo>" + _ReturnFlight.wDepartFlightNo;

                                            /*if (!string.IsNullOrEmpty(_ReturnFlight.wDepartureTerminal)) {
                                                _smsTripInfo += "<wtxtTerminalName>" + _ReturnFlight.wDepartureTerminal + "<wtxtComma>";
                                            }*/

                                            // 航空公司
                                            //if (!string.IsNullOrEmpty(_smsReturnAirlineName)) {
                                            // _line += "\r\n<wtxtAirlineName>" + _smsReturnAirlineName;
                                            //}


                                            // 乘客姓名
                                            if (_smsAirTicketChangeDataSet.wIsCommonRoute == "N") {
                                                _name += "\r\n<wtxtPassengerName>" + _OutboundFlight.wPassengerName + "(" + _OutboundFlight.wPassengerTicketNo + ")";
                                            }

                                            _routeAndPassengerLst[_passengerLstCount, 0] = _line;
                                            _routeAndPassengerLst[_passengerLstCount, 1] = _name;
                                            _line = "";
                                            _name = "";
                                            _passengerLstCount++;
                                        }
                                        for (int i = 0; i < _passengerLst.Count(); i++) {
                                            for (int j = i + 1; j < _passengerLst.Count(); j++) {
                                                if (_routeAndPassengerLst[j, 0] == _routeAndPassengerLst[i, 0]) {
                                                    _routeAndPassengerLst[i, 1] += "、" + _routeAndPassengerLst[j, 1].Substring(21);
                                                    _routeAndPassengerLst[j, 0] = null;
                                                }

                                            }

                                        }
                                        for (int i = 0; i < _passengerLst.Count(); i++) {
                                            if (_routeAndPassengerLst[i, 0] != null) {
                                                _smsTripInfo += _routeAndPassengerLst[i, 0];
                                                _smsTripInfo += _routeAndPassengerLst[i, 1];
                                            }
                                        }

                                        if (_smsAirTicketChangeDataSet.wIsCommonRoute == "Y") {
                                            string _lst = "";
                                            foreach (GetSMSAirTicketChangeResult _rec in _smsAirTicketChangeDataList.Where(s => s.wLine == 1)) {
                                                _lst += _rec.wPassengerName + "(" + _rec.wPassengerTicketNo + ")";
                                                if (_count < _smsAirTicketChangeDataList.Count) {
                                                    _lst += "<wtxtBackSlopComma>";
                                                }
                                            }
                                            _smsAirTicketChangeDataSet.wPassengerName = _lst;
                                        } else {
                                            _smsAirTicketChangeDataSet.wPassengerName = "";
                                        }

                                    } else if (_smsAirTicketChangeDataSet.wBookingFlightType.ToUpper() == "MULTI") {
                                        bool _isSameAirline = true;
                                        _smsTripInfo = "";

                                        /*
                                        if (!string.IsNullOrEmpty(_smsAirTicketChangeDataList.FirstOrDefault().wPassengerName)) {
                                            string[] _paxLst = _smsAirTicketChangeDataList.FirstOrDefault().wPassengerName.Split(',');
                                            string[] _paxTicketNoLst = _smsAirTicketChangeDataList.FirstOrDefault().wPassengerTicketNo.Split(',');
                                            _noOfClient = _paxLst.Count();
                                            if (_noOfClient > 0 && _paxLst.Count() == _paxTicketNoLst.Count()) {
                                                string _mergeStr = "";
                                                for (int i = 0; i < _noOfClient; i++) {
                                                    _mergeStr += _paxLst[i] + "(<wtxtPassengerTicketNo>" + _paxTicketNoLst[i] + ")" + (i < (_noOfClient - 1) ? "<wtxtComma>" : "");
                                                }
                                                _smsAirTicketChangeDataSet.wPassengerName = _mergeStr;
                                            }
                                        }*/


                                        //_smsTripInfo += _smsAirTicketChangeDataList.Where(s => s.wLine == 1).Count().ToString() + "<wtxtQuantity>";

                                        //string _airlineName = "";
                                        //string _airlineTickeNo = "";

                                        var _passengerLst = _smsAirTicketChangeDataList.Where(s => (s.wPassengerBookingRid == _smsAirTicketChangeDataSet.wPassengerBookingRid && _smsAirTicketChangeDataSet.wIsCommonRoute == "Y") ||
                                                                         _smsAirTicketChangeDataSet.wIsCommonRoute == "N").GroupBy(g => g.wPassengerBookingRid).OrderBy(o => o.Key).Select(x => new { group = x.Key }).ToList();

                                        var _grpAirline = _smsAirTicketChangeDataList.GroupBy(g => g.wAirline).Select(x => new { group = x.Key }).ToList();

                                        if (_grpAirline != null && _grpAirline.Count > 1) {
                                            _isSameAirline = false;
                                        }

                                        string[,] _routeAndPassengerLst = new string[_passengerLst.Count, 2];
                                        string _line = "";
                                        string _name = "";
                                        int _passengerLstCount = 0;

                                        foreach (var _rec in _passengerLst) {
                                            foreach (GetSMSAirTicketChangeResult resultDtl in _smsAirTicketChangeDataList.Where(s => s.wPassengerBookingRid == _rec.group).OrderBy(q => q.wLine)) {

                                                _smsAirlineName = "";
                                                _smsAirClassName = "";

                                                _line += "\r\n<wtxtPrefixTrip>" + resultDtl.wLine.ToString() + "<wtxtSubfixTrip>";

                                                // Look Up
                                                if (_lookup.Where(q => q.wType == "AIRLINES" && q.wCode == resultDtl.wAirline).Any())
                                                    _smsAirlineName = _lookup.Where(q => q.wType == "AIRLINES" && q.wCode == resultDtl.wAirline).FirstOrDefault().wTitle;

                                                if (_lookup.Where(q => q.wType == "AIR_CLASS" && q.wCode == resultDtl.wClassCd).Any())
                                                    _smsAirClassName = _lookup.Where(q => q.wType == "AIR_CLASS" && q.wCode == resultDtl.wClassCd).FirstOrDefault().wTitle;

                                                _line += resultDtl.wDepartureCityName + "<wtxtTo>" + resultDtl.wArrivalCityName;


                                                // 起飛時間
                                                if (resultDtl.wIsWaiting == 'Y')
                                                    _line += "\r\n<wtxtDepartDt><wtxtNotConfirmDate>";
                                                else
                                                    _line += "\r\n<wtxtDepartDt>" + ((resultDtl.wTakeOffDateTime != null && resultDtl.wTakeOffDateTime != DateTime.MinValue) ? resultDtl.wTakeOffDateTime.Value.ToString("yyyy-MM-dd HH:mm") : "<wtxtNotConfirmDate>");



                                                // 艙等
                                                _line += "\r\n<wtxtSeatClass>" + _smsAirClassName + resultDtl.wQuantity.ToString() + "<wtxtQuantity>";

                                                // 航班資料
                                                var _flightInfo = string.Join("<wtxtComma>", new[] { resultDtl.wDepartFlightNo, _smsAirlineName, resultDtl.wDepartureTerminal }.Where(item => !string.IsNullOrWhiteSpace(item)));
                                                _line += string.IsNullOrWhiteSpace(_flightInfo) ? string.Empty : "\r\n<wtxtFlightInfo>" + _flightInfo;

                                                //航班編號
                                                // _line += "\r\n<wtxtFlightNo>" + resultDtl.wDepartFlightNo;

                                                // 航空公司
                                                //if (!_isSameAirline || _count == _smsAirTicketChangeDataList.Count()) {
                                                // _line += "\r\n<wtxtAirlineName>" + _smsAirlineName;
                                                // }

                                                /*if (!string.IsNullOrEmpty(resultDtl.wDepartureTerminal)) {
                                                    _smsTripInfo += "<wtxtTerminalName>" + resultDtl.wDepartureTerminal;
                                                }*/

                                                /*if (resultDtl.wLine == 1) {
                                                    _airlineName = _smsAirlineName;
                                                    _airlineTickeNo = resultDtl.wPNRNo;
                                                }*/

                                                _count++;

                                                //if (_count <= _smsAirTicketChangeDataList.Count())
                                                //    _smsTripInfo += "<wtxtSemicolon>";
                                            }

                                            // 乘客姓名
                                            if (_smsAirTicketChangeDataSet.wIsCommonRoute == "N") {
                                                GetSMSAirTicketChangeResult _rc = _smsAirTicketChangeDataList.Where(s => s.wPassengerBookingRid == _rec.group).FirstOrDefault();
                                                _name += "\r\n<wtxtPassengerName>" + _rc.wPassengerName + "(" + _rc.wPassengerTicketNo + ")";
                                            }

                                            _routeAndPassengerLst[_passengerLstCount, 0] = _line;
                                            _routeAndPassengerLst[_passengerLstCount, 1] = _name;
                                            _line = "";
                                            _name = "";
                                            _passengerLstCount++;
                                            /*
                                            // 有效期為
                                            if (_smsAirTicketChangeDataSet.wIsCommonRoute == "N" && _smsAirTicketChangeDataSet.wChangeActionType == "WT") {
                                                GetSMSAirTicketChangeResult _rc = _smsAirTicketChangeDataList.Where(s => s.wPassengerBookingRid == _rec.group).FirstOrDefault();
                                                _smsTripInfo += "\r\n<wtxtExpiryDate>" + _rc.wExpiryDate.ToString("yyyy-MM-dd") + "<wtxtComma>";
                                            }
                                            */
                                        }

                                        for (int i = 0; i < _passengerLst.Count(); i++) {
                                            for (int j = i + 1; j < _passengerLst.Count(); j++) {
                                                if (_routeAndPassengerLst[j, 0] == _routeAndPassengerLst[i, 0]) {
                                                    _routeAndPassengerLst[i, 1] += "、" + _routeAndPassengerLst[j, 1].Substring(21);
                                                    _routeAndPassengerLst[j, 0] = null;
                                                }

                                            }

                                        }
                                        for (int i = 0; i < _passengerLst.Count(); i++) {
                                            if (_routeAndPassengerLst[i, 0] != null) {
                                                _smsTripInfo += _routeAndPassengerLst[i, 0];
                                                _smsTripInfo += _routeAndPassengerLst[i, 1];
                                            }
                                        }
                                        //_smsTripInfo += "\r\n<wtxtAirlineName>" + _airlineName + "<wtxtComma>";

                                        if (_smsAirTicketChangeDataSet.wIsCommonRoute == "Y") {
                                            string _lst = "";
                                            foreach (GetSMSAirTicketChangeResult _rec in _smsAirTicketChangeDataList.Where(s => s.wLine == 1)) {
                                                _lst += _rec.wPassengerName + "(" + _rec.wPassengerTicketNo + ")";
                                                if (_count < _smsAirTicketChangeDataList.Count) {
                                                    _lst += "<wtxtBackSlopComma>";
                                                }
                                            }
                                            _smsAirTicketChangeDataSet.wPassengerName = _lst;
                                        } else {
                                            _smsAirTicketChangeDataSet.wPassengerName = "";
                                        }

                                        /*
                                        // 有效期為 if Is common Route
                                        if (_smsAirTicketChangeDataSet.wIsCommonRoute == "N" && _smsAirTicketChangeDataSet.wChangeActionType == "WT") {
                                            _smsAirTicketChangeDataSet.wExpiryDate = Convert.ToDateTime("1900-01-01");
                                        }
                                        //_smsTripInfo += _airlineTickeNo;
                                        */

                                    }
                                    _smsAirTicketChangeDataSet.wTripInfoDtl = _smsTripInfo;

                                    _smsAirTicketChangeDataSet.wTotalAmt = _smsAirTicketChangeDataList.Where(s => s.wLine == 1).Sum(s => s.wAmount ?? 0);

                                    if (pRt.pSMSType == SMSTemplateType.SMS_CRM_AIRTICKETCLIENT) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_AIRTICKETCLIENT;
                                    } else if (pRt.pSMSType == SMSTemplateType.SMS_CRM_AIRTICKETCLIENT_REFUND) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_AIRTICKETCLIENT_REFUND;
                                    } else if (pRt.pSMSType == SMSTemplateType.SMS_CRM_AIRTICKETCLIENT_WAIT) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_AIRTICKETCLIENT_WAIT;
                                    }

                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _lang, wTelNo = _smsAirTicketChangeDataSet.wAssBookerTel });
                                    _smsEbolaKey = "SMS";
                                    _smsTemplateType = pRt.pSMSType;
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = _smsAirTicketChangeDataSet;
                                }

                                break;

                            case SMSTemplateType.SMS_CRM_HELICLIENT:
                            case SMSTemplateType.SMS_CRM_HELICLIENT_REFUND:
                                List<GetSMSHeliChangeResult> _smsHeliChangeDataList = GetSMSHeliChange(new GetSMSHeliChangeRt() {
                                    pBookingRid = pRt.pRowID,
                                    pDataLst = pRt.pExtNo,
                                    pGuid = pRt.pGuid,
                                    pLangCd = pRt.bLang
                                });
                                if (_smsHeliChangeDataList != null) {
                                    GetSMSHeliChangeResult _smsHeliChangeDataSet = _smsHeliChangeDataList.FirstOrDefault();

                                    _agent = _dc.GetAgent_ByKey(_smsHeliChangeDataSet.wReqAgentCodeIn).FirstOrDefault();
                                    _lang = !string.IsNullOrEmpty(pRt.bLang) ? pRt.bLang : LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);
                                    // Get Lookup
                                    List<GetCRMDBLookupResult> _lookup = GetCRMLookup(_lang);
                                    var _passengerLst = _smsHeliChangeDataList.Where(s => (s.wPassengerBookingRid == _smsHeliChangeDataSet.wPassengerBookingRid && _smsHeliChangeDataSet.wIsCommonRoute == "Y") ||
                                                                 _smsHeliChangeDataSet.wIsCommonRoute == "N").GroupBy(g => g.wPassengerBookingRid).OrderBy(o => o.Key).Select(x => new { group = x.Key }).ToList();

                                    string _tripInfo = "";
                                    _routeFrom = "";
                                    _routeTo = "";
                                    foreach (var _rec in _passengerLst) {
                                        GetSMSHeliChangeResult _sDataSet = _smsHeliChangeDataList.Where(s => s.wPassengerBookingRid == _rec.group).FirstOrDefault();
                                        int _qty = _smsHeliChangeDataList.Where(s => s.wPassengerBookingRid == _rec.group).Count();
                                        //_tripInfo += "\r\n" + (_sDataSet.wChangeActionType == "CO" ? "<wtxtDepartureDt" : "") + _sDataSet.wTakeOffDt.ToString("yyyy-MM-dd HH:mm");

                                        _tripInfo += "\r\n" + "<wtxtDepartureDt>" + _sDataSet.wTakeOffDt.ToString("yyyy-MM-dd HH:mm");

                                        if (_lookup.Where(q => q.wType == "HELICOPTER_ROUTE_LOCATION" && q.wCode == _sDataSet.wRouteFrom).Any()) {
                                            _routeFrom = _lookup.Where(q => q.wType == "HELICOPTER_ROUTE_LOCATION" && q.wCode == _sDataSet.wRouteFrom).FirstOrDefault().wTitle;
                                        }
                                        if (_lookup.Where(q => q.wType == "HELICOPTER_ROUTE_LOCATION" && q.wCode == _sDataSet.wRouteTo).Any()) {
                                            _routeTo = _lookup.Where(q => q.wType == "HELICOPTER_ROUTE_LOCATION" && q.wCode == _sDataSet.wRouteTo).FirstOrDefault().wTitle;
                                        }

                                        _tripInfo += "\r\n<wtxtTrip>" + _routeFrom + "<wtxtTo>" + _routeTo;
                                        _tripInfo += "\r\n<wtxtQty>" + _qty.ToString() + "<wtxtQuantity>";
                                        _tripInfo += (_sDataSet.wIsCommonRoute == "N" ? ("\r\n<wtxtPassengerName>" + _sDataSet.wPassengerName) : "");
                                    }

                                    if (_smsHeliChangeDataSet.wIsCommonRoute == "Y") {
                                        string _lst = "";
                                        int _cnt = 1;
                                        foreach (GetSMSHeliChangeResult _rec in _smsHeliChangeDataList) {
                                            _lst += _rec.wPassengerName;
                                            if (_cnt < _smsHeliChangeDataList.Count())
                                                _lst += "<wtxtBackSlopComma>";
                                        }
                                        _smsHeliChangeDataSet.wPassengerName = _lst;
                                    } else {
                                        _smsHeliChangeDataSet.wPassengerName = "";
                                    }

                                    //_smsHeliChangeDataSet.wQuantityStr = _smsHeliChangeDataSet.wIsCharteredFlight == 'Y' ? "<wtxtCharter>" : (_smsHeliChangeDataList.Count().ToString() + "<wtxtQuantity>");
                                    _smsHeliChangeDataSet.wRoute = _tripInfo;

                                    if (_smsHeliChangeDataSet.wChangeActionType == "RF") {
                                        _smsHeliChangeDataSet.wTotalAmt = _smsHeliChangeDataList.Sum(s => s.wUnitAmt);
                                    }

                                    _smsEbolaKey = "SMS";


                                    if (pRt.pSMSType == SMSTemplateType.SMS_CRM_HELICLIENT) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_HELICLIENT;
                                    } else if (pRt.pSMSType == SMSTemplateType.SMS_CRM_HELICLIENT_REFUND) {
                                        _smsEbolaTemplateType = TemplateType.SMS_CRM_HELICLIENT_REFUND;
                                    }

                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _lang, wTelNo = _smsHeliChangeDataSet.wAssBookerTel });
                                    _smsEbolaKey = "SMS";
                                    _smsTemplateType = pRt.pSMSType;
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = _smsHeliChangeDataSet;
                                }
                                break;
                            case SMSTemplateType.SMS_CRM_INVENTORY_PURCHASE:
                                List<GetSMSInventoryPurchaseResult> _smsPurchaseDataList = GetSMSInventoryPurchase(new GetSMSInventoryPurchaseRt() {
                                    pPurchaseRid = pRt.pRowID,
                                    pGuid = pRt.pGuid,
                                    pLangCd = pRt.bLang
                                });
                                if (_smsPurchaseDataList != null) {
                                    GetSMSInventoryPurchaseResult _smsPurchaseData = _smsPurchaseDataList.FirstOrDefault();
                                    string _smsContextInfo = "";
                                    // Get Lookup
                                    _agent = _dc.GetAgent_ByKey(_smsPurchaseData.wAgentCodeIn).FirstOrDefault();
                                    _lang = !string.IsNullOrEmpty(pRt.bLang) ? pRt.bLang : LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);

                                    foreach (var item in _smsPurchaseDataList) {
                                        if (item.wQty > 0) {
                                            _smsContextInfo += string.Format("{0} : {1}{2}", Lang.wExpensesType, item.wExpensesType, "\r\n");
                                            _smsContextInfo += string.Format("{0} : {1}{2}", Lang.wProductCategory, item.wCategoryName, "\r\n");
                                            _smsContextInfo += string.Format("{0} : {1}{2}", Lang.wProductDetail, item.wItemName, "\r\n");
                                            _smsContextInfo += string.Format("{0} : {1}{2}", Lang.txtQueryQuantity, item.wQty, "\r\n");
                                            _smsContextInfo += string.Format("{0}HKD ： {1}{2}", Lang.wAmount, item.wTotal, "\r\n");
                                            _smsContextInfo += "\r\n";
                                        }
                                    }
                                    _smsPurchaseData.wContent = _smsContextInfo;
                                    string _tmpTel = string.Empty;
                                    if (string.IsNullOrEmpty(_smsPurchaseData.wFollowByTel)) {
                                        _tmpTel = _smsPurchaseData.wTelNo;
                                    } else {
                                        _tmpTel = _smsPurchaseData.wFollowByTel + "," + _smsPurchaseData.wTelNo;
                                    }
                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _lang, wTelNo = _tmpTel });
                                    _smsEbolaTemplateType = TemplateType.SMS_CRM_INVENTORY_PURCHASE;
                                    _smsEbolaKey = "SMS";
                                    _smsTemplateType = pRt.pSMSType;
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = _smsPurchaseData;

                                }
                                break;
                            case SMSTemplateType.SMS_CRM_INV_CUSTWINLOSS_OPEN:
                                List<GetSMSCustwinlossOpenResult> _smsDataList = GetSMSCustwinlossOpen(new GetSMSCustwinlossOpenRt() {
                                    pAgentCodeIn = pRt.pAgentCodeIn,
                                    pCompNo = pRt.pCompNo.ToString(),
                                    pLangCd = pRt.bLang
                                });
                                if (_smsDataList != null) {
                                    GetSMSCustwinlossOpenResult _smsData = _smsDataList.FirstOrDefault();
                                    //_agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();

                                    _smsEbolaKey = "SMS";
                                    _smsEbolaTemplateType = TemplateType.SMS_CRM_INV_CUSTWINLOSS_OPEN;
                                    _smsTemplateType = SMSTemplateType.SMS_CRM_INV_CUSTWINLOSS_OPEN;
                                    _smsRecipientType = RecipientType.MANAGEMENT;
                                    _smsDataObj = _smsData;
                                }
                                break;

                            case SMSTemplateType.SMS_CRM_PURCHASE_REMINDER:
                                GetSMSPurchase_ReminderResult _smsPurchaseDataSet = GetSMSPurchase_Reminder(new GetSMSPurchase_ReminderRt() {
                                    pPurchaseRid = pRt.pRowID,
                                    pGuid = pRt.pGuid,
                                    pLangCd = pRt.bLang
                                });
                                if (_smsPurchaseDataSet != null) {
                                    _agent = _dc.GetAgent_ByKey(_smsPurchaseDataSet.wAgentCodeIn).FirstOrDefault();
                                    _lang = !string.IsNullOrEmpty(pRt.bLang) ? pRt.bLang : LanguageUtils.CountryCodeToLangCode(_agent.wWrittenLang);

                                    _smsPurchaseDataSet.wServiceCounterTel = pRt.pRefNoBPlay;

                                    if (!string.IsNullOrWhiteSpace(_smsPurchaseDataSet.wTelephone))
                                        _SMSTelDtl.Add(new eSMSTelDtl { wLang = _lang, wTelNo = _smsPurchaseDataSet.wTelephone });
                                    _smsEbolaKey = "SMS";
                                    _smsEbolaTemplateType = TemplateType.SMS_CRM_PURCHASE_REMINDER;
                                    _smsTemplateType = SMSTemplateType.SMS_CRM_PURCHASE_REMINDER;
                                    _smsRecipientType = RecipientType.AGENT;
                                    _smsDataObj = _smsPurchaseDataSet;

                                }
                                break;
                        }

                        // May be SP return null 
                        if (string.IsNullOrEmpty(_smsTemplateType.ToString())) {
                            throw new Exception("CRM SMS Error by Template" + pRt.pSMSType + ":" + pRt.pRowID.ToString());
                        }
                        GetSMSLvlTemplate(_smsTemplateType.ToString(), (int)_smsRecipientType, _lang, ref _l1List, ref _l2List, ref _l3List);
                        _se.SetRules(_l1List, _l2List, _l3List);
                        #region Global
                        SMSGlobalModel _globalModel = new SMSGlobalModel();
                        List<GetCompEnquiryTelResult> CompEnquiryTelLst = new List<GetCompEnquiryTelResult>();
                        string _globalKey = "Global";
                        _globalModel.wLineGrpCompCName = pRt.pCageCName;
                        _globalModel.wLineGrpCompEName = pRt.pCageEName;
                        //OP#530 處理SE與EH合併 判斷wCompanyName呈現 星凱 or 星匯
                        _globalModel.wLocationGrp = _dc.GetCompany(null, Int32.MaxValue, 1, pRt.pCageCName).FirstOrDefault().wLocationGrp;
                        CompEnquiryTelLst = _dc.GetCompEnquiryTel(pRt.pCompNo).ToList();
                        if (CompEnquiryTelLst.Count > 0) {
                            foreach (GetCompEnquiryTelResult enquiryTel in CompEnquiryTelLst) {
                                _globalModel.wEnquiryTel += (string.IsNullOrEmpty(_globalModel.wEnquiryTel) ? "" : ",") + enquiryTel.wTel;
                            }
                        } else
                            _globalModel.wEnquiryTel = "";
                        #endregion

                        _SMSEbola = new SMSEbola() {
                            Lang = _lang,//pRt.bLang,
                            TemplateType = _smsEbolaTemplateType,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                            RecipientType = _smsRecipientType//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                        };
                        List<SMSMessage> _smsMessage = new List<SMSMessage>();

                        string _zhTW_Msg = "";
                        Share.Models.SMS.SMSLineIOUModel _trm = new SMSLineIOUModel();

                        _SMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);
                        _SMSEbola.Data.Add(_globalKey, _globalModel);
                        _SMSEbola.Data.Add(_upLevelKey, _trm);

                        _SMSEbola = _se.SMSEngineProcess(
                                _SMSEbola
                                 , null);

                        string _bookerTelStr = "";
                        foreach (eSMSTelDtl _telRecord in _SMSTelDtl) {
                            if (!string.IsNullOrEmpty(_bookerTelStr))
                                _bookerTelStr += ",";
                            _bookerTelStr += _telRecord.wTelNo;
                        }
                        //if (pRt.pSMSType != SMSTemplateType.SMS_CRM_PURCHASE_REMINDER)
                        //    _bookerTelStr = !string.IsNullOrEmpty(_bookerTelStr) ? _bookerTelStr : _agent.wTelSMS;

                        //--------------------------------------------------------------------
                        //2017-10-26: For CRM 亦要發送給在sms 設定上剔了要收「消費及積分」的人電話
                        /*List<GetUsrSMSTel_ByUserResult> _smsExtraTelDataList = GetUsrSMSTel_ByUser(new GetUsrSMSTel_ByUserRt() {
                            pAgentCodeIn = _agent.wAgentCodeIn,
                           
                            pCustomerRid = null
                        });*/

                        string _bookerExtraTelStr = "";
                        string _msg = "";
                        List<GetUsrSMSTelResult> _smsExtraTelDataList = GetUsrSMSTel(new GetUsrSMSTelRt() {
                            pAgentCodeIn = _agent.wAgentCodeIn,
                            pCustomerRid = 0,
                            pType = "AGENT",
                            pSMSType = pRt.pSMSType.ToString(),
                            pUserLineGrp = pRt.pLineGrp
                        }, ref _msg);


                        if (_msg == "OK") {
                            if (_smsExtraTelDataList?.Count() > 0) {
                                if (pRt.pSMSType.StartsWith("SMS_CRM") && !new[] { "SMS_CRM_INV_CUSTWINLOSS_OPEN", "SMS_CRM_INVENTORY_PURCHASE", "SMS_CRM_PURCHASE_REMINDER" }.Contains(pRt.pSMSType)) {
                                    foreach (GetUsrSMSTelResult _rec in _smsExtraTelDataList.Where(q => q.wSMSGrp == "SMS_GRP_BOOKING").ToList()) {
                                        _SMSExtraTelDtl.Add(new eSMSTelDtl { wLang = _lang, wTelNo = _rec.wTel });
                                    }
                                } else {
                                    foreach (GetUsrSMSTelResult _rec in _smsExtraTelDataList.Where(q => q.wSMSGrp == "SMS_GRP_EXPENSE").ToList()) {
                                        _SMSExtraTelDtl.Add(new eSMSTelDtl { wLang = _lang, wTelNo = _rec.wTel });
                                    }
                                }
                            }

                            int _count = 1;
                            foreach (eSMSTelDtl _telRecord in _SMSExtraTelDtl) {
                                if (!string.IsNullOrEmpty(_bookerExtraTelStr) && _count <= _SMSExtraTelDtl.Count())
                                    _bookerExtraTelStr += ",";

                                _bookerExtraTelStr += _telRecord.wTelNo;
                                _count++;
                            }
                        }
                        if (pRt.pSMSType != SMSTemplateType.SMS_CRM_PURCHASE_REMINDER)
                            _bookerTelStr = !string.IsNullOrEmpty(_bookerTelStr) ? _bookerTelStr : _bookerExtraTelStr;

                        //--------------------------------------------------------------------


                        _rtnSMSList.Add(new Share.Models.SMS.SMSResultModel {
                            wAgentCName = _agent.wCName,
                            wAgentCode = _agent.wAgentCode,
                            wAgentCodeIn = _agent.wAgentCodeIn,
                            wAgentEName = _agent.wEName,
                            wTelNo = _bookerTelStr,
                            wExtraTelNo = _bookerExtraTelStr,
                            wCurDateTime = DateTime.UtcNow.AddHours(8),
                            wMessage = _SMSEbola.DebugStageList.Last().Content,
                            wLang = _lang,
                            wAgentCode_Display = _agent.wAgentCode_Display
                        });
                        if (_lang == "zh-TW") {
                            _zhTW_Msg = _rtnSMSList[0].wMessage;
                        } else {
                            _smsMessage.Add(new SMSMessage { wLang = _agent.wWrittenLang, wMessage = _rtnSMSList[0].wMessage });
                        }

                        //如果戶口人語言不是中文, 沒有中文語言MSG, 要GEN 中文 系統顯示用, SET _rtnStrList[0] 為中文
                        if (_lang != "zh-TW" || _zhTW_Msg == "") {
                            GetSMSLvlTemplate(_smsTemplateType.ToString(), (int)_smsRecipientType, "zh-TW", ref _l1List, ref _l2List, ref _l3List);
                            _se.SetRules(_l1List, _l2List, _l3List);
                            _ReturnSMSEbola = new SMSEbola() {
                                Lang = "zh-TW",//pRt.bLang,
                                TemplateType = _smsEbolaTemplateType,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                                RecipientType = _smsRecipientType//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                            };

                            //if(_smsDataObj.GetType())
                            _smsDataObj = SetDataModelLang(_smsDataObj, pRt.pSMSType, __Lang.HKG);
                            _ReturnSMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);
                            _ReturnSMSEbola.Data.Add(_globalKey, _globalModel);
                            _ReturnSMSEbola.Data.Add(_upLevelKey, _trm);

                            _ReturnSMSEbola = _se.SMSEngineProcess(
                            _ReturnSMSEbola
                            , null);
                            _smsMessage.Add(new SMSMessage { wLang = _agent.wWrittenLang, wMessage = _ReturnSMSEbola.DebugStageList.Last().Content });
                            _zhTW_Msg = _ReturnSMSEbola.DebugStageList.Last().Content;
                        }
                        //發送給AGNET
                        SetBeforeProcessSMSCRM(_agent, _zhTW_Msg, _smsMessage, pRt, _SMSTelDtl, pRt.pSMSType.ToString(), __SMSUserType.Agent, pRt.pPreviewMode, ref pMsg);

                    }
                }

                return _rtnSMSList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SMSInfo", new Exception(pRt.pRowID + " " + pRt.pSMSType.ToString() + " " + _ex.Message));
                throw new Exception(_ex.Message);
            }
        }
        public string ConventRemark(string wAmtType, string remarkType) {
            string _amtType = "";
            //_amtType = (RemarkType == "CAPITAL")
            //        ? (Share.Global.OptionLst.CapitalRemarkTypeLst.Options.Where(w => w.Key == wAmtType).Select(s => s.Title).FirstOrDefault() ?? "")
            //        : (Share.Global.OptionLst.LeaveRemarkTypeLst.Options.Where(w => w.Key == wAmtType).Select(s => s.Title).FirstOrDefault() ?? "");

            _amtType = "<wtxtRemark_" + wAmtType + ">";
            return _amtType;
        }

        public string ConventRemarkAction(string actionType) {
            string _amtType = "";
            //_amtType = (RemarkType == "CAPITAL")
            //        ? (Share.Global.OptionLst.CapitalRemarkTypeLst.Options.Where(w => w.Key == wAmtType).Select(s => s.Title).FirstOrDefault() ?? "")
            //        : (Share.Global.OptionLst.LeaveRemarkTypeLst.Options.Where(w => w.Key == wAmtType).Select(s => s.Title).FirstOrDefault() ?? "");

            _amtType = "<wtxtRemarkAction_" + actionType + ">";
            return _amtType;
        }

        /// <summary>
        /// 更新SMSOperateCustStatus在RollsMary的Db
        /// </summary>
        /// <param name="pSMSOp"></param>
        public void UpdateOpValue_SMSOperateCustStatus(ref Share.Models.SMS.SMSOperateCustStatusModel pSMSOp) {
            if (pSMSOp != null) {
                List<OpTableCodeKeyModel> _list = new List<OpTableCodeKeyModel>();
                _list.Add(new OpTableCodeKeyModel() { wKey = pSMSOp.wAgentCodeIn, wTableName = OpValue_Table_SMSOpCust.mAgent.ToString() });
                _list.Add(new OpTableCodeKeyModel() { wKey = pSMSOp.wIntroducerCodeIn, wTableName = OpValue_Table_SMSOpCust.mAgent_m2.ToString() });
                string _msg = string.Empty;
                List<GetOpValue_SMSOperateCustStatus_ByKeyListResult> _resultList = GetOpValue_SMSOperateCustStatus_ByKeyList(new RequestModels.Operate.GetOp_ByTableCodeKeyListRt() { pOpTableKeyList = _list }, ref _msg);
                if (_resultList != null) {
                    pSMSOp.wAgentCode_Display = _resultList.Where(s => s.wTableName == OpValue_Table_SMSOpCust.mAgent.ToString()).Select(s => s.wValue).FirstOrDefault();
                    pSMSOp.wAgentCName = _resultList.Where(s => s.wTableName == OpValue_Table_SMSOpCust.mAgent.ToString()).Select(s => s.wValue2).FirstOrDefault();
                    pSMSOp.wIntroAgentCode_Display = _resultList.Where(s => s.wTableName == OpValue_Table_SMSOpCust.mAgent_m2.ToString()).Select(s => s.wValue).FirstOrDefault();
                    pSMSOp.wIntroAgentCName = _resultList.Where(s => s.wTableName == OpValue_Table_SMSOpCust.mAgent_m2.ToString()).Select(s => s.wValue2).FirstOrDefault();
                }
            }
        }

        public List<GetOpValue_SMSOperateCustStatus_ByKeyListResult> GetOpValue_SMSOperateCustStatus_ByKeyList(RequestModels.Operate.GetOp_ByTableCodeKeyListRt pRt, ref string pMsg) {
            List<GetOpValue_SMSOperateCustStatus_ByKeyListResult> _rtnList = new List<GetOpValue_SMSOperateCustStatus_ByKeyListResult>();
            try {
                using (SMSDataContext _dc = new SMSDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXML;
                    string _pXMLStr = Transform.ToXML<Share.Models.OpTableCodeKeyModel>(pRt.pOpTableKeyList).InnerXml;
                    _pXML = XElement.Parse(_pXMLStr);
                    _rtnList = _dc.GetOpValue_SMSOperateCustStatus_ByKeyList(_pXML).ToList();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetUsrSMSTelResult> GetUsrSMSTel(GetUsrSMSTelRt pRt, ref string pMsg) {
            List<GetUsrSMSTelResult> _rtnList = new List<GetUsrSMSTelResult>();
            try {
                using (SMSDataContext _dc = new SMSDataContext(connectionString)) {
                    _rtnList = _dc.GetUsrSMSTel(pRt.pAgentCodeIn, pRt.pCustomerRid, pRt.pType, pRt.pUserLineGrp, pRt.pSMSType).ToList();
                    pMsg = ConstantString.STR_OK;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }

        public class iouOutStanding {
            public string wLang { get; set; }
            public string wUpBody { get; set; }
        }

        public Share.Models.SMS.SMSIOUModel SetSMSIOUV2(Share.Models.SMS.SMSIOUModel pSMSIOUResult, GetAgentSummaryCredit_UpLvl_V2Result _V2Result) {
            pSMSIOUResult.wIsIOUV2 = "Y";
            pSMSIOUResult.wOutstanding_CAP = _V2Result.wOutstanding_CAPITAL;
            pSMSIOUResult.wOutstanding_IO = _V2Result.wOutstanding_IO;
            pSMSIOUResult.wOutstanding_CH = _V2Result.wOutstanding_CH;
            pSMSIOUResult.wOutstanding_F_loan = _V2Result.wOutstanding_F_loan;
            pSMSIOUResult.wOutstanding_F_NSettle = _V2Result.wOutstanding_F_NSettle;
            pSMSIOUResult.wOutstanding_Y_loan = _V2Result.wOutstanding_Y_loan;
            pSMSIOUResult.wOutstanding_Y_NSettle = _V2Result.wOutstanding_Y_NSettle;
            pSMSIOUResult.wTTLIOUFreezeAmt = _V2Result.wTTLIOUFreezeAmt;
            pSMSIOUResult.wTTLOutstanding_CAP = _V2Result.wTTLOutstanding_CAPITAL;
            pSMSIOUResult.wTTLOutstanding_IO = _V2Result.wTTLOutstanding_IO;
            pSMSIOUResult.wTTLOutstanding_CH = _V2Result.wTTLOutstanding_CH;
            pSMSIOUResult.wTTLOutstanding_F_loan = _V2Result.wTTLOutstanding_F_loan;
            pSMSIOUResult.wTTLOutstanding_F_NSettle = _V2Result.wTTLOutstanding_F_NSettle;
            pSMSIOUResult.wTTLOutstanding_Y_loan = _V2Result.wTTLOutstanding_Y_loan;
            pSMSIOUResult.wTTLOutstanding_Y_NSettle = _V2Result.wTTLOutstanding_Y_NSettle;

            return pSMSIOUResult;
        }

        public Share.Models.SMS.SMSLineIOUModel SetSMSLineIOUOutstandingV2(Share.Models.SMS.SMSLineIOUModel pIOU, GetAgentSummaryCredit_UpLvl_V2Result _V2Result) {
            pIOU.wIsIOUV2 = "Y";
            //pSMSIOUResult.wOutstanding_CAP = _V2Result.wOutstanding_CAP ?? 0;
            //pSMSIOUResult.wOutstanding_IO = _V2Result.wOutstanding_IO ?? 0;
            //pSMSIOUResult.wOutstanding_CH = _V2Result.wOutstanding_CH ?? 0;
            //pSMSIOUResult.wOutstanding_F_loan = _V2Result.wOutstanding_F_loan ?? 0;
            //pSMSIOUResult.wOutstanding_F_NSettle = _V2Result.wOutstanding_F_NSettle ?? 0;
            //pSMSIOUResult.wOutstanding_Y_loan = _V2Result.wOutstanding_Y_loan ?? 0;
            //pSMSIOUResult.wOutstanding_Y_NSettle = _V2Result.wOutstanding_Y_NSettle ?? 0;
            pIOU.wTTLIOUFreezeAmt = _V2Result.wTTLIOUFreezeAmt;
            pIOU.wTTLOutstanding_CAP = _V2Result.wTTLOutstanding_CAPITAL;
            pIOU.wTTLOutstanding_IO = _V2Result.wTTLOutstanding_IO;
            pIOU.wTTLOutstanding_CH = _V2Result.wTTLOutstanding_CH;
            pIOU.wTTLOutstanding_F_loan = _V2Result.wTTLOutstanding_F_loan;
            pIOU.wTTLOutstanding_F_NSettle = _V2Result.wTTLOutstanding_F_NSettle;
            pIOU.wTTLOutstanding_Y_loan = _V2Result.wTTLOutstanding_Y_loan;
            pIOU.wTTLOutstanding_Y_NSettle = _V2Result.wTTLOutstanding_Y_NSettle;

            return pIOU;
        }

        private GetSMSRestaurantBookingResult GetSMSRestaurantBooking(GetSMSRestaurantBookingRt pRt) {
            GetSMSRestaurantBookingResult _result = null;
            try {
                using (CRMSMSDataContext _dc = new CRMSMSDataContext(crmDbConnectionString)) {
                    _result = _dc.GetSMSRestaurantBooking(pRt.pBookingRid, pRt.pGuid, pRt.pLangCd).FirstOrDefault();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetSMSRestaurantBooking", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }
        private GetSMSFerryBookingResult GetSMSFerryBooking(GetSMSFerryBookingRt pRt) {
            GetSMSFerryBookingResult _result = null;
            try {
                using (CRMSMSDataContext _dc = new CRMSMSDataContext(crmDbConnectionString)) {
                    _result = _dc.GetSMSFerryBooking(pRt.pBookingRid, pRt.pGuid, pRt.pLangCd).FirstOrDefault();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetSMSFerryBooking", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        private List<GetCRMDBLookupResult> GetCRMLookup(string pLangCd) {
            List<GetCRMDBLookupResult> _result = null;
            try {
                using (CRMDataContext _dc = new CRMDataContext(crmDbConnectionString)) {
                    _result = _dc.GetCRMDBLookup(pLangCd).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetCRMDBLookup", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        private GetSMSHeliBookingResult GetSMSHeliBooking(GetSMSHeliBookingRt pRt) {
            GetSMSHeliBookingResult _result = null;
            try {
                using (CRMSMSDataContext _dc = new CRMSMSDataContext(crmDbConnectionString)) {
                    _result = _dc.GetSMSHeliBooking(pRt.pBookingRid, pRt.pGuid, pRt.pLangCd).FirstOrDefault();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetSMSHeliBooking", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        private GetSMSCheckInBookingResult GetSMSCheckInBooking(GetSMSCheckInBookingRt pRt) {
            GetSMSCheckInBookingResult _result = null;
            try {
                using (CRMSMSDataContext _dc = new CRMSMSDataContext(crmDbConnectionString)) {
                    _result = _dc.GetSMSCheckInBooking(pRt.pBookingRid, pRt.pGuid, pRt.pLangCd).FirstOrDefault();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetSMSCheckInBooking", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }
        private List<GetSMSShowBookingResult> GetSMSShowBooking(GetSMSShowBookingRt pRt) {
            List<GetSMSShowBookingResult> _result = null;
            try {
                using (CRMSMSDataContext _dc = new CRMSMSDataContext(crmDbConnectionString)) {
                    _result = _dc.GetSMSShowBooking(pRt.pBookingRid, pRt.pGuid, pRt.pLangCd).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetSMSShowBooking", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }
        private GetSMSAdditionalExpensesBookingResult GetSMSAdditionalExpensesBooking(GetSMSAdditionalExpensesBookingRt pRt) {
            GetSMSAdditionalExpensesBookingResult _result = null;
            try {
                using (CRMSMSDataContext _dc = new CRMSMSDataContext(crmDbConnectionString)) {
                    _result = _dc.GetSMSAdditionalExpensesBooking(pRt.pBookingRid, pRt.pGuid, pRt.pLangCd).FirstOrDefault();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetSMSAdditionalExpensesBooking", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        private GetSMSRoomBookingResult GetSMSRoomBooking(GetSMSRoomBookingRt pRt) {
            GetSMSRoomBookingResult _result = null;
            try {
                using (CRMSMSDataContext _dc = new CRMSMSDataContext(crmDbConnectionString)) {
                    _result = _dc.GetSMSRoomBooking(pRt.pBookingRoomRowID, pRt.pGuid, pRt.pLangCd).FirstOrDefault();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetSMSRoomBooking", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        private GetSMSHotelChangeResult GetSMSHotelChange(GetSMSHotelChangeRt pRt) {
            GetSMSHotelChangeResult _result = null;
            try {
                using (CRMSMSDataContext _dc = new CRMSMSDataContext(crmDbConnectionString)) {
                    _result = _dc.GetSMSHotelChange(pRt.pHotelChangeRowId, pRt.pGuid, pRt.pLangCd).FirstOrDefault();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetSMSHotelChange", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        private List<GetSMSAirTicketBookingResult> GetSMSAirTicketBooking(GetSMSAirTicketBookingRt pRt) {
            List<GetSMSAirTicketBookingResult> _result = null;
            try {
                using (CRMSMSDataContext _dc = new CRMSMSDataContext(crmDbConnectionString)) {
                    _result = _dc.GetSMSAirTicketBooking(pRt.pBookingRid, pRt.pGuid, pRt.pLangCd).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetSMSAirTicketBooking", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        private List<GetSMSAirTicketStandbyResult> GetSMSAirTicketStandby(GetSMSAirTicketStandbyRt pRt) {
            List<GetSMSAirTicketStandbyResult> _result = null;
            try {
                using (CRMSMSDataContext _dc = new CRMSMSDataContext(crmDbConnectionString)) {
                    _result = _dc.GetSMSAirTicketStandby(pRt.pPassengerBookingRid, pRt.pGuid, pRt.pLangCd).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetSMSAirTicketStandby", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        private List<GetSMSPrivatePlaneBookingResult> GetSMSPrivatePlaneBooking(GetSMSPrivatePlaneBookingRt pRt) {
            List<GetSMSPrivatePlaneBookingResult> _result = new List<GetSMSPrivatePlaneBookingResult>();
            try {
                using (CRMSMSDataContext _dc = new CRMSMSDataContext(crmDbConnectionString)) {
                    _result = _dc.GetSMSPrivatePlaneBooking(pRt.pBookingRid, pRt.pGuid, pRt.pLangCd).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetSMSPrivatePlaneBooking", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        private GetSMSLeadingBookingResult GetSMSLeadingBooking(GetSMSLeadingBookingRt pRt) {
            GetSMSLeadingBookingResult _result = null;
            try {
                using (CRMSMSDataContext _dc = new CRMSMSDataContext(crmDbConnectionString)) {
                    _result = _dc.GetSMSLeadingBooking(pRt.pBookingRid, pRt.pGuid, pRt.pLangCd).FirstOrDefault();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetSMSLeadingBooking", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        private GetSMSVisaBookingResult GetSMSVisaBooking(GetSMSVisaBookingRt pRt) {
            GetSMSVisaBookingResult _result = null;
            try {
                using (CRMSMSDataContext _dc = new CRMSMSDataContext(crmDbConnectionString)) {
                    _result = _dc.GetSMSVisaBooking(pRt.pBookingRid, pRt.pGuid, pRt.pLangCd).FirstOrDefault();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetSMSVisaBooking", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        private GetSMSPickupDropOffBookingResult GetSMSPickupDropOffBooking(GetSMSPickupDropOffBookingRt pRt) {
            GetSMSPickupDropOffBookingResult _result = null;
            try {
                using (CRMSMSDataContext _dc = new CRMSMSDataContext(crmDbConnectionString)) {
                    _result = _dc.GetSMSPickupDropOffBooking(pRt.pBookingRid, pRt.pGuid, pRt.pLangCd).FirstOrDefault();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetSMSPickupDropOffBooking", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        private GetSMSTravelPackageBookingResult GetSMSTravelPackageBooking(GetSMSTravelPackageBookingRt pRt) {
            GetSMSTravelPackageBookingResult _result = null;
            try {
                using (CRMSMSDataContext _dc = new CRMSMSDataContext(crmDbConnectionString)) {
                    _result = _dc.GetSMSTravelPackageBooking(pRt.pBookingRid, pRt.pGuid, pRt.pLangCd).FirstOrDefault();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetSMSTravelPackageBooking", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }
        private GetSMSTourGuideBookingResult GetSMSTourGuideBooking(GetSMSTourGuideBookingRt pRt) {
            GetSMSTourGuideBookingResult _result = null;
            try {
                using (CRMSMSDataContext _dc = new CRMSMSDataContext(crmDbConnectionString)) {
                    _result = _dc.GetSMSTourGuideBooking(pRt.pBookingRid, pRt.pGuid, pRt.pLangCd).FirstOrDefault();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetSMSTourGuideBooking", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }
        public void WebSMSCentre(List<SMSTransferCentreModel> pTransferCentreResult) {
            List<SetTransferSMSCentreRt> smsCentreRtList = new List<SetTransferSMSCentreRt>();
            List<long> _excludeTranIDLst = new List<long>();
            List<string> agentList = new List<string>();
            string _SMSType = "";

            foreach (SMSTransferCentreModel _result in pTransferCentreResult) {
                long _RowIDForSetSMS = (long)_result.RowID;
                Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                SetTransferSMSCentreRt _smsCentreRt = new SetTransferSMSCentreRt();
                if (!_excludeTranIDLst.Contains(_RowIDForSetSMS)) {
                    if (_result.wTransferType != TransferType.IOUSTORE.ToString() && _result.wTranType != "UPDATE") {
                        if ((!agentList.Contains(_result.wTranAgentCodeIn) && _result.wIsInternalTran != 'Y') || (_result.wType == "H")) {
                            int IOUTranCount = 0;
                            agentList.Add(_result.wTranAgentCodeIn);
                            if (_result.wType != "H" || (_result.wType == "H" && IOUTranCount > 0)) {
                                _SMSType = SMSTemplateType.SMS_TRANSFER_CENTRE;
                                if (_result.wType == "H") {
                                    _SMSType = SMSTemplateType.SMS_IOU_HOLDCARD;
                                }
                                _smsCentreRt.pSMSType = _SMSType;
                                _smsCentreRt.bMainCompNo = _result.wCompNo;
                                _smsCentreRt.pCompNo = _result.wCompNo ?? 95;
                                _smsCentreRt.pCageCName = "太陽城中央賬房";
                                _smsCentreRt.pCageEName = "Suncity Macau Centre";
                                _smsCentreRt.pShift = "1";
                                _smsCentreRt.pLineGrp = "";
                                _smsCentreRt.bActionType = 'I';
                                _smsCentreRt.pUpdBy = 0;
                                _smsCentreRt.pGuid = _result.wGuid;
                                _smsCentreRt.pAgentCodeIn = _result.wTranAgentCodeIn;
                                _smsCentreRt.pIsVoid = _result.wTransferTranType == TransferTranType.VOID.ToString() ? "Y" : "N";
                                smsCentreRtList.Add(_smsCentreRt);
                            }
                        }
                    }
                }
            }
            string _msg = "";
            foreach (SetTransferSMSCentreRt pRt in smsCentreRtList) {
                SetTransferSMSCentre(pRt, ref _msg);
            }
        }

        public void GetMonthlyInterest_MissingSMS(GetMonthlyInterest_MissingSMSRt pRt, ref string pMsg) {
            List<GetMonthlyInterest_MissingSMSResult> _rtnList = new List<GetMonthlyInterest_MissingSMSResult>();
            try {
                using (SMSDataContext _dc = new SMSDataContext(connectionString)) {
                    _rtnList = _dc.GetMonthlyInterest_MissingSMS(pRt.pYearMth).ToList();
                    foreach (GetMonthlyInterest_MissingSMSResult data in _rtnList) {
                        SetTransferSMSRt _smsRt = new SetTransferSMSRt();
                        _smsRt.pRowID = data.RowID;
                        _smsRt.pCompNo = pRt.pCompNo;
                        _smsRt.pCageCodeIn = pRt.pCageCodeIn;
                        _smsRt.pCageCName = pRt.pCageCName;
                        _smsRt.pCageEName = pRt.pCageEName;
                        _smsRt.pLineGrp = pRt.pLineGrp;
                        _smsRt.pUpdBy = pRt.pUpdBy;
                        _smsRt.wShift = pRt.wShift;
                        _smsRt.pSMSType = pRt.pSMSType;

                        SetTransferSMS(_smsRt, ref pMsg);
                    }
                    pMsg = ConstantString.STR_OK;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        private List<GetSMSAirTicketChangeResult> GetSMSAirTicketChange(GetSMSAirTicketChangeRt pRt) {
            XElement _XML = null;
            List<GetSMSAirTicketChangeResult> _result = new List<GetSMSAirTicketChangeResult>();
            try {
                using (CRMSMSDataContext _dc = new CRMSMSDataContext(crmDbConnectionString)) {
                    //string _pXML = Transform.ToXML(pRt.pLst).InnerXml;
                    _XML = XElement.Parse(pRt.pDataLst);
                    _result = _dc.GetSMSAirTicketChange(pRt.pBookingRid, _XML, pRt.pGuid, pRt.pLangCd).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetSMSAirTicketChange", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        private List<GetSMSHeliChangeResult> GetSMSHeliChange(GetSMSHeliChangeRt pRt) {
            XElement _XML = null;
            List<GetSMSHeliChangeResult> _result = new List<GetSMSHeliChangeResult>();
            try {
                using (CRMSMSDataContext _dc = new CRMSMSDataContext(crmDbConnectionString)) {
                    //string _pXML = Transform.ToXML(pRt.pLst).InnerXml;
                    _XML = XElement.Parse(pRt.pDataLst);
                    _result = _dc.GetSMSHeliChange(pRt.pBookingRid, _XML, pRt.pGuid, pRt.pLangCd).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetSMSHeliChange", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        private List<GetUsrSMSTel_ByUserResult> GetUsrSMSTel_ByUser(GetUsrSMSTel_ByUserRt pRt) {
            List<GetUsrSMSTel_ByUserResult> _result = new List<GetUsrSMSTel_ByUserResult>();
            try {
                using (SMSDataContext _dc = new SMSDataContext(connectionString)) {
                    _result = _dc.GetUsrSMSTel_ByUser(pRt.pAgentCodeIn, pRt.pCustomerRid).ToList();

                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetUsrSMSTel_ByUserResult", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }
        private List<GetSMSInventoryPurchaseResult> GetSMSInventoryPurchase(GetSMSInventoryPurchaseRt pRt) {
            List<GetSMSInventoryPurchaseResult> _result = new List<GetSMSInventoryPurchaseResult>();
            try {
                using (CRMSMSDataContext _dc = new CRMSMSDataContext(crmDbConnectionString)) {
                    _result = _dc.GetSMSInventoryPurchase(pRt.pPurchaseRid, pRt.pGuid, pRt.pLangCd).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetSMSHeliChange", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }
        private List<GetSMSCustwinlossOpenResult> GetSMSCustwinlossOpen(GetSMSCustwinlossOpenRt pRt) {
            List<GetSMSCustwinlossOpenResult> _result = new List<GetSMSCustwinlossOpenResult>();
            try {
                using (CRMSMSDataContext _dc = new CRMSMSDataContext(crmDbConnectionString)) {
                    _result = _dc.GetSMSCustwinlossOpen(pRt.pAgentCodeIn, pRt.pCompNo, pRt.pLangCd).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetSMSCustwinlossOpen", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        private GetSMSPurchase_ReminderResult GetSMSPurchase_Reminder(GetSMSPurchase_ReminderRt pRt) {
            GetSMSPurchase_ReminderResult _result = null;
            try {
                using (CRMSMSDataContext _dc = new CRMSMSDataContext(crmDbConnectionString)) {
                    _result = _dc.GetSMSPurchase_Reminder(pRt.pPurchaseRid, 0, pRt.pGuid, pRt.pLangCd).FirstOrDefault();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetSMSPurchase_Reminder", _ex);
                throw new Exception(_ex.Message);
            }
            return _result;
        }

        private string SetSMSRecoveryModel(SetTransferSMSRt request, SMSRecoveryBaseModel model, long referRid = 0, string smsType = "") {
            int? pErrCode = 0;
            string pMsg = string.Empty;

            SetSMSRecoveryRt pRt = new SetSMSRecoveryRt();
            List<GetSMSRecoveryResult> setLst = new List<GetSMSRecoveryResult>();

            string jsonRequest = JsonConvert.SerializeObject(request);
            string jsonContent = JsonConvert.SerializeObject(model);

            GetSMSRecoveryResult data = new GetSMSRecoveryResult() {
                RowID = 0,
                wJsonRequest = jsonRequest,
                wJsonContent = jsonContent,
                wReferRid = referRid,
                wType = smsType,
                wIsRecovered = 'N',
                wCurDateTime = DateTime.UtcNow.AddHours(8),
                wRecoverDateTime = null,
                RecordState = "I"
            };

            setLst.Add(data);

            pRt.pData = setLst;

            return SetSMSRecovery(pRt, ref pErrCode, ref pMsg);

        }

        public string SetSMSRecovery(SetSMSRecoveryRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetSMSRecoveryResult> _rtnLst = null;

            try {
                using (SMSDataContext _dc = new SMSDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetSMSRecoveryResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetSMSRecovery(pXML, 99, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return pMsg;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetSMSRecovery", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string SendBaseSunERPSMSResult(SendBaseSunERPSMSResultRt pRt, ref string pMsg) {


            string _rtn = string.Empty;
            string _res = string.Empty;
            string _syncURL = string.Empty;
            int? pErrCode = 0;
            int? __ApierrorCode = 0;
            string __ApierrMsg = "";

            try {
                using (SMSDataContext _dc = new SMSDataContext(connectionString)) {
                    _syncURL = _dc.GetSysTable_ByItemCode_SMS("SMS_API_URL").ToList().FirstOrDefault().wValue;
                    _syncURL += "/ApiSMS/v1/Send";
                    _res = Utils.PostDataToRESTSimple(_syncURL, JsonConvert.SerializeObject(pRt), "SendSunERPSMSResult", 5000, true, "PostDataToRESTSimple");

                    if (!_res.StartsWith("[Err]")) {

                        _rtn = _res;

                    } else {
                        pErrCode = 999;
                        pMsg = _res;
                    }
                    return _rtn;
                }
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("SendBaseSunERPSMSResult", _ex);
                throw new Exception(_ex.Message);
            }
        }
    }
}
