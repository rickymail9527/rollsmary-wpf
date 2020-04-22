using AcsFabric.Data.Helper;
using Microsoft.International.Converters.TraditionalChineseToSimplifiedConverter;
using RollsMary.Data.DataContext.SMSOperateDbContext;
using RollsMary.Data.RequestModels.SMSOperateDb;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Models.SMS;
using SMSEngine;
using SMSEngine.Models;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Xml;
using System.Xml.Linq;


namespace RollsMary.Data.Infos.SMSOperateDb {
    public class SMSOperateDbInfo {
        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMary_OperateConnectionString;
        private struct __SMSUserType {
            public const string Agent = "AGENT";
            public const string Customer = "CUST";
            public const string Management = "MANAGE";
        }
        private struct __Lang {
            public const string HKG = "HKG";
        }


        //SMS Operate營運
        #region "SMS Operate 營運"
        public List<RollsMary.Share.Models.SMS.SMSResultModel> SetTransferSMS_Operate(SetTransferSMSRt pRt, ref string pMsg, bool pIsSMSResend = false, bool pIsSMSPreview = false) {
            List<string> _rtnStrList = new List<string>();
            List<RollsMary.Share.Models.SMS.SMSResultModel> _rtnSMSList = new List<RollsMary.Share.Models.SMS.SMSResultModel>();
            RollsMary.Share.Models.SMS.SMSResultModel _SMSResultModel = new Share.Models.SMS.SMSResultModel();
            string _checkStep = "0";
            try {
                using (SMSEngineCore _se = new SMSEngineCore()) {
                    using (SMSOperateDbDataContext _dc = new SMSOperateDbDataContext(connectionString)) {
                        string _lang = "zh-TW";
                        string _custlang = "zh-TW";
                        SMSEbola _SMSEbola;
                        SMSEbola _ReturnSMSEbola;
                        WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                        List<SMSStage1Model> _l1List = new List<SMSStage1Model>();
                        List<SMSStage2Model> _l2List = new List<SMSStage2Model>();
                        List<SMSStage3Model> _l3List = new List<SMSStage3Model>();
                        TemplateType _smsEbolaTemplateType = new TemplateType();
                        string _smsTemplateType = "";
                        RecipientType _smsRecipientType = new RecipientType();
                        string _smsEbolaKey = "";
                        WS_OP.OP_GetAgent_ByKeyResult _agent = new WS_OP.OP_GetAgent_ByKeyResult();
                        object _smsDataObj = new object();
                        string _smsType = pRt.pSMSType.ToString();
                        List<SMSEbola> _SMSList = new List<SMSEbola>();
                        List<WS_OP.OP_GetAgentLevelLst_ByAgentCodeInResult> _AgentLevelLstList = new List<WS_OP.OP_GetAgentLevelLst_ByAgentCodeInResult>();

                        List<eSMSTelDtl> _SMSTelDtl = new List<eSMSTelDtl>();
                        //List<WS_OP.OP_GetUsrSMSTelResult> _UsrSMSTelList = new List<WS_OP.OP_GetUsrSMSTelResult>();
                        List<WS_OP.OP_GetUsrSMSTel_ForManageResult> _ManageSMSTelList = new List<WS_OP.OP_GetUsrSMSTel_ForManageResult>();
                        //Operate
                        //股東, 管理層，來貨人, 注：目前股東&管理層從Db取得的數據是一樣的
                        Share.Models.SMS.SMSOperateCustStatusModel _OperateCustShareStatus = new SMSOperateCustStatusModel();
                        Share.Models.SMS.SMSOperateCustStatusModel _OperateCustAdminStatus = new SMSOperateCustStatusModel();
                        Share.Models.SMS.SMSOperateCustStatusModel _OperateCustIntroduceStatus = new SMSOperateCustStatusModel();
                        List<Share.Models.SMS.SMSOperateShareTelModel> _OperateShareTelLst = new List<SMSOperateShareTelModel>();
                        List<GetOpSMSShareTotalAmtResult> _OpSMSShareTotalAmtList = new List<GetOpSMSShareTotalAmtResult>();
                        SMSOperateShareTelModel _OpsManTel = new SMSOperateShareTelModel();
                        List<string> ManageSMSTypeList = new List<string>();
                        string _custWrittenLang = "zh-TW";
                        string _OpsManWrittenLang = "zh-TW";
                        string _telStr = "";
                        string _isEnable_OperateShareSMS_NewSeqNo = "N";
                        switch (pRt.pSMSType) {
                            case SMSTemplateType.SMS_OPERATE_RM_OPEN:
                            case SMSTemplateType.SMS_OPERATE_RM_OPENCONT:
                            case SMSTemplateType.SMS_OPERATE_RM_CLOSE:
                            case SMSTemplateType.SMS_OPERATE_RM_CLOSECONT:
                            case SMSTemplateType.SMS_OPERATE_RM_ADDCAPITAL:
                            case SMSTemplateType.SMS_OPERATE_RM_SETTLE_CU:
                            case SMSTemplateType.SMS_OPERATE_RM_UPRATIO:
                                #region SMS_OPERATE_RM_OPEN || SMS_OPERATE_RM_OPENCONT || SMS_OPERATE_RM_CLOSE || SMS_OPERATE_RM_CLOSECONT || SMS_OPERATE_RM_ADDCAPITAL || SMS_OPERATE_RM_SETTLE_CU || SMS_OPERATE_RM_UPRATIO     

                                List<GetSMSOperateCustStatusResult> _operateCustStatusList = new List<GetSMSOperateCustStatusResult>();
                                if (pIsSMSResend) {
                                    _operateCustStatusList = _dc.GetSMSOperateCustStatus_Resend(pRt.pSMSType.ToString(), pRt.pRowID, pRt.pSectionNo, pRt.pIsUpdateRatio).Select(s => s.CastWithPropertyNames<GetSMSOperateCustStatusResult>()).ToList();
                                } else {
                                    _operateCustStatusList = _dc.GetSMSOperateCustStatus(pRt.pSMSType.ToString(), pRt.pRowID, pRt.pSectionNo, pRt.pIsUpdateRatio).ToList();
                                }

                                _OpSMSShareTotalAmtList = _dc.GetOpSMSShareTotalAmt(pRt.pSMSType.ToString(), pRt.pRowID, pRt.pSectionNo, pRt.pIsUpdateRatio).ToList();

                                _checkStep = "1";
                                _OperateCustAdminStatus = _operateCustStatusList.Where(s => s.wRecipientType == (int)RecipientType.MANAGEMENT).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSOperateCustStatusModel>()).FirstOrDefault();
                                _checkStep = "2";
                                _OperateCustShareStatus = _operateCustStatusList.Where(s => s.wRecipientType == (int)RecipientType.MANAGEMENT).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSOperateCustStatusModel>()).FirstOrDefault();
                                _checkStep = "3";
                                _OperateCustShareStatus.wRecipientType = (int)RecipientType.SHARE;
                                _OperateCustIntroduceStatus = _operateCustStatusList.Where(s => s.wRecipientType == (int)RecipientType.INTRODUCER).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSOperateCustStatusModel>()).FirstOrDefault();
                                _checkStep = "4";
                                UpdateOpValue_SMSOperateCustStatus(ref _OperateCustShareStatus);
                                UpdateOpValue_SMSOperateCustStatus(ref _OperateCustAdminStatus);
                                UpdateOpValue_SMSOperateCustStatus(ref _OperateCustIntroduceStatus);
                                _checkStep = "4.5";
                                //營運管理的管理層出碼本金跟著來貨人
                                _OperateCustAdminStatus.wOnTableCapitalAmt = _OperateCustIntroduceStatus.wOnTableCapitalAmt;
                                _OperateCustAdminStatus.wOnTableCapitalAmtHKD = _OperateCustIntroduceStatus.wOnTableCapitalAmtHKD;

                                _OperateShareTelLst = GetSMSOperateShareTelLst(pRt.pSMSType.ToString(), pRt.pRowID, pRt.pSectionNo, pRt.pIsUpdateRatio, pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_UPRATIO ? pRt.pDelCompRIDLst : null, ref pMsg, pIsSMSResend).Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSOperateShareTelModel>()).ToList();

                                string _msg = string.Empty;
                                _agent = _os.OP_GetAgent_ByKey(new WS_OP.OP_GetAgent_ByKeyRt() { pAgentCodeIn = _OperateCustShareStatus.wIntroducerCodeIn }, ref _msg).FirstOrDefault();
                                _OpsManWrittenLang = _agent.wWrittenLang;//為了send manage sms for sunpeople opsman   R#39820 營運管理 層訊息發送到OPSMAN
                                _smsEbolaKey = "opstatus";
                                _AgentLevelLstList = _os.OP_GetAgentLevelLst_ByAgentCodeIn(new WS_OP.OP_GetAgentLevelLst_ByAgentCodeInRt() { pAgentCodeIn = pRt.pAgentCodeIn }, ref pMsg).ToList();
                                List<WS_OP.OP_GetSysTable_ByItemCodeResult> _sysTableLst = _os.OP_GetSysTable_ByItemCode(new WS_OP.OP_GetSysTable_ByItemCodeRt() { pItemCode = "IS_ENABLE_OPERATESHARESMS_NEWSEQNO" }, ref pMsg).ToList();
                                if (_sysTableLst != null && _sysTableLst.Count > 0) {
                                    _isEnable_OperateShareSMS_NewSeqNo = _sysTableLst.Select(s => s.wValue).FirstOrDefault();
                                }
                                _checkStep = "5";
                                switch (pRt.pSMSType) {
                                    case SMSTemplateType.SMS_OPERATE_RM_OPEN:
                                        _smsEbolaTemplateType = TemplateType.SMS_OPERATE_RM_OPEN;
                                        _smsTemplateType = SMSTemplateType.SMS_OPERATE_RM_OPEN;
                                        break;
                                    case SMSTemplateType.SMS_OPERATE_RM_OPENCONT:
                                        _smsEbolaTemplateType = TemplateType.SMS_OPERATE_RM_OPENCONT;
                                        _smsTemplateType = SMSTemplateType.SMS_OPERATE_RM_OPENCONT;
                                        break;
                                    case SMSTemplateType.SMS_OPERATE_RM_CLOSE:
                                        _smsEbolaTemplateType = TemplateType.SMS_OPERATE_RM_CLOSE;
                                        _smsTemplateType = SMSTemplateType.SMS_OPERATE_RM_CLOSE;
                                        break;
                                    case SMSTemplateType.SMS_OPERATE_RM_CLOSECONT:
                                        _smsEbolaTemplateType = TemplateType.SMS_OPERATE_RM_CLOSECONT;
                                        _smsTemplateType = SMSTemplateType.SMS_OPERATE_RM_CLOSECONT;
                                        break;
                                    case SMSTemplateType.SMS_OPERATE_RM_ADDCAPITAL:
                                        _smsEbolaTemplateType = TemplateType.SMS_OPERATE_RM_ADDCAPITAL;
                                        _smsTemplateType = SMSTemplateType.SMS_OPERATE_RM_ADDCAPITAL;
                                        break;
                                    case SMSTemplateType.SMS_OPERATE_RM_SETTLE_CU:
                                        _smsEbolaTemplateType = TemplateType.SMS_OPERATE_RM_SETTLE_CU;
                                        _smsTemplateType = SMSTemplateType.SMS_OPERATE_RM_SETTLE_CU;
                                        break;
                                    case SMSTemplateType.SMS_OPERATE_RM_UPRATIO:
                                        _smsEbolaTemplateType = TemplateType.SMS_OPERATE_RM_UPRATIO;
                                        _smsTemplateType = SMSTemplateType.SMS_OPERATE_RM_UPRATIO;
                                        break;
                                }

                                _smsRecipientType = RecipientType.INTRODUCER;
                                _smsDataObj = _OperateCustIntroduceStatus;
                                break;
                                #endregion
                                //}
                        }
                        #region set sms ebola
                        GetSMSLvlTemplate(_smsTemplateType.ToString(), (int)_smsRecipientType, _lang, ref _l1List, ref _l2List, ref _l3List);
                        _se.SetRules(_l1List, _l2List, _l3List);
                        #region Global
                        SMSGlobalModel _globalModel = new SMSGlobalModel();
                        List<WS_OP.OP_GetCompEnquiryTelResult> CompEnquiryTelLst = new List<WS_OP.OP_GetCompEnquiryTelResult>();
                        string _globalKey = "Global";
                        _globalModel.wLineGrpCompCName = pRt.pCageCName;
                        _globalModel.wLineGrpCompEName = pRt.pCageEName;
                        CompEnquiryTelLst = _os.OP_GetCompEnquiryTel(new WS_OP.OP_GetCompEnquiryTelRt() { pCompNo = pRt.pCompNo }, ref pMsg).ToList();
                        if (CompEnquiryTelLst.Count > 0) {
                            foreach (WS_OP.OP_GetCompEnquiryTelResult enquiryTel in CompEnquiryTelLst) {
                                _globalModel.wEnquiryTel += (string.IsNullOrEmpty(_globalModel.wEnquiryTel) ? "" : ",") + enquiryTel.wTel;
                            }
                        } else
                            _globalModel.wEnquiryTel = "";
                        #endregion
                        ManageSMSTypeList.Add(_smsType);
                        _checkStep = "6";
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
                        //上線FLOW: Send agent, 上線, 管理層 SMS
                        #region 上線FLOW: Send agent, 上線, 管理層 SMS         
                        bool _isDirectlyInvolved = true;
                        int _smsLevel = 1;
                        //營運管理訊息
                        #region 營運管理訊息
                        if (pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_OPEN || pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_OPENCONT ||
                                            pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_CLOSE || pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_CLOSECONT ||
                                            pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_ADDCAPITAL || pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_SETTLE_CU
                                            || pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_UPRATIO) {
                            foreach (Share.Models.SMS.SMSOperateShareTelModel _tel in _OperateShareTelLst) {
                                if (_tel.rowID != 999999) {
                                    if (_tel.wIsManagement == "Y" && (pRt.pSMSType != SMSTemplateType.SMS_OPERATE_RM_UPRATIO || (pRt.pRatioChgCompIDLst != null && pRt.pRatioChgCompIDLst.Contains(_tel.wOperateCompRID ?? 0)))) {

                                        if (pRt.pSMSType != SMSTemplateType.SMS_OPERATE_RM_SETTLE_CU) {
                                            if (!_OperateCustAdminStatus.wIsNeedSendAdmin) {
                                                continue;
                                            }
                                            GetSMSLvlTemplate(_smsTemplateType.ToString(), (int)RecipientType.MANAGEMENT, _lang, ref _l1List, ref _l2List, ref _l3List);
                                            _se.SetRules(_l1List, _l2List, _l3List);

                                            _SMSEbola = new SMSEbola() {
                                                Lang = "zh-TW",
                                                TemplateType = _smsEbolaTemplateType,
                                                RecipientType = RecipientType.MANAGEMENT,
                                            };
                                            _OperateCustShareStatus.wWrittenLang = __Lang.HKG;
                                            _OperateCustAdminStatus.wIsNewOpen = _tel.wIsNewOpen;
                                            _SMSEbola.Data.Add("opstatus", _OperateCustAdminStatus);
                                            _SMSEbola.Data.Add("telRec", _tel);
                                            _SMSEbola.Data.Add(_globalKey, _globalModel);
                                            _SMSEbola = _se.SMSEngineProcess(
                                            _SMSEbola
                                            , null);
                                            _checkStep = "7";
                                            _rtnStrList = new List<string>();
                                            _rtnStrList.Add(_SMSEbola.DebugStageList.Last().Content);
                                            _smsMessage.Add(new SMSMessage { wLang = __Lang.HKG, wMessage = _rtnStrList[0] });
                                            //_ManageSMSTelList = new List<GetUsrSMSTel_ForManageResult>();
                                            //_ManageSMSTelList = _dc.GetUsrSMSTel_ForManage(pRt.pLineGrp, _smsType, _ForeignCustStatus.wAgentCodeIn, pRt.pCompNo).ToList();
                                            _OpsManTel = _tel;//為了send manage sms for sunpeople opsman   R#39820 營運管理 層訊息發送到OPSMAN
                                            _telStr = "";
                                            _SMSTelDtl = new List<eSMSTelDtl>();

                                            string[] _operateTelLst = _tel.wTelSMS.Split(',');
                                            foreach (string _operateTel in _operateTelLst) {
                                                _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = _operateTel });
                                                if (!string.IsNullOrEmpty(_telStr))
                                                    _telStr += ", \r\n";
                                                _telStr += _operateTel;
                                            }
                                            if (!pIsSMSPreview) {       //Task #35272 營運重發 增加預覽功能 20170816
                                                SetBeforeProcessSMS_Operate(new WS_OP.OP_GetAgent_ByKeyResult(), _rtnStrList[0], _smsMessage, pRt, _SMSTelDtl, _smsType, __SMSUserType.Management, pRt.pPreviewMode, ref pMsg);
                                            } else {
                                                //2017-08-17 預覽需要顯示到
                                                _SMSResultModel = new Share.Models.SMS.SMSResultModel();
                                                _SMSResultModel.wAgentCName = _agent.wCName;
                                                _SMSResultModel.wAgentCodeIn = _agent.wAgentCodeIn;
                                                _SMSResultModel.wAgentCode = _agent.wAgentCode;
                                                _SMSResultModel.wAgentEName = _agent.wEName;
                                                _SMSResultModel.wTelNo = _telStr;
                                                _SMSResultModel.wMessage = _rtnStrList[0];
                                                _rtnSMSList.Add(_SMSResultModel);
                                            }

                                            //string _a = _esms.DebugStageList.Last().Str.ToString();
                                        }
                                    }
                                }
                            }
                        }
                        #endregion
                        Share.Models.SMS.SMSOperateShareTelModel _telRec = new SMSOperateShareTelModel();

                        //loop 上線以生成SMS
                        string _finalBPlayAgentPortionStr = string.Empty;

                        foreach (SMSOperateShareTelModel _opTel in _OperateShareTelLst) {
                            try {
                                if (_opTel.wOperateCompRID == 999999 || string.IsNullOrEmpty(_opTel.wAgentCodeIn) || //沒戶口的管理層不需要發給股東
                                    (pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_UPRATIO && _opTel.wType == "S" && (pRt.pRatioChgCompIDLst == null || !pRt.pRatioChgCompIDLst.Contains(_opTel.wOperateCompRID ?? 0))) ||
                                    ((pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_CLOSE || pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_CLOSECONT) && pRt.pIsUpdateRatio == true && _opTel.wType != "S")//要求修改佔成時的離場，來貨人不需要收，Task #26335
                                    ) {
                                    continue;
                                }
                                if (pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_SETTLE_CU && _opTel.wType == "S") { continue; }

                                _telRec = _opTel;
                                /*
                                _smsMessage 不同語言 的 MSG內容
                                _SMSTelDtl 不同電話使用 的 語言
                                 */
                                // S is 股東 ,I is 交貨人

                                _SMSTelDtl = new List<eSMSTelDtl>();
                                _smsMessage = new List<SMSMessage>();

                                //_lang = "zh-TW";
                                //股東
                                RecipientType _recipientType = RecipientType.INTRODUCER;
                                if (_telRec.wType == "S") {
                                    _recipientType = RecipientType.SHARE;
                                    _OperateCustShareStatus.wIsNewOpen = _opTel.wIsNewOpen;
                                    //R#41059,OP#11281營運新食貨公司獨立處理場次, 從修改佔成開始算場次 2017-12-28
                                    //if (_isEnable_OperateShareSMS_NewSeqNo == "Y") {
                                    //    if ((_opTel.wNewSeqNo ?? 0) > 0) {
                                    //        _OperateCustShareStatus.wSeqNo = _opTel.wNewSeqNo;
                                    //    }
                                    //}
                                    if (_OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Count() > 0) {//R#38527 2017-10-13佔成公司的股東總轉碼和總上下數需要跟單個公司修改佔成開始算
                                        _OperateCustShareStatus.wTotalRolling = _OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Select(p => p.wTotalRolling ?? 0).FirstOrDefault();
                                        _OperateCustShareStatus.wTotalRollingHKD = _OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Select(p => p.wTotalRollingHKD ?? 0).FirstOrDefault();
                                        _OperateCustShareStatus.wTotalRollingHKD_Comp = _OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Select(p => p.wTotalRollingHKD_Comp ?? 0).FirstOrDefault();
                                        _OperateCustShareStatus.wTotalWinLoss = _OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Select(p => p.wTotalWinLoss ?? 0).FirstOrDefault();
                                        _OperateCustShareStatus.wTotalWinLossHKD = _OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Select(p => p.wTotalWinLossHKD ?? 0).FirstOrDefault();
                                        _OperateCustShareStatus.wTotalWinLossHKD_Comp = _OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Select(p => p.wTotalWinLossHKD_Comp ?? 0).FirstOrDefault();

                                        //2020-1-7 R#61966,OP#27923 營運新增及修改問題，股東的SMS有修改佔成或者是新加入的公司，金額和場次全部Reset，佔成不變的公司，不發離場和開場訊息，如果有加彩，發加彩訊息
                                        if (_isEnable_OperateShareSMS_NewSeqNo == "Y") {
                                            _OperateCustShareStatus.wCapitalSMSStr = _OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Select(p => p.wCapitalSMSStr).FirstOrDefault();
                                            _OperateCustShareStatus.wCapitalSMS_HKDStr = _OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Select(p => p.wCapitalSMS_HKDStr).FirstOrDefault();
                                            _OperateCustShareStatus.wCapitalSMS_HKD_CompStr = _OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Select(p => p.wCapitalSMS_HKD_CompStr).FirstOrDefault();
                                            _OperateCustShareStatus.wOpenAmountSMSStr = _OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Select(p => p.wOpenAmountSMSStr).FirstOrDefault();
                                            _OperateCustShareStatus.wOpenAmountSMS_HKDStr = _OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Select(p => p.wOpenAmountSMS_HKDStr).FirstOrDefault();
                                            _OperateCustShareStatus.wOpenAmountSMS_HKD_CompStr = _OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Select(p => p.wOpenAmountSMS_HKD_CompStr).FirstOrDefault();
                                            _OperateCustShareStatus.wSeqNo = _OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Select(p => p.wCompSeqNo ?? 0).FirstOrDefault();
                                            _OperateCustShareStatus.wIsNewOpen = _OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Select(p => p.wIsNewOpen).FirstOrDefault();
                                            _OperateCustShareStatus.wIsNeedSend = _OpSMSShareTotalAmtList.Where(s => s.wOperateTranCompRID == _opTel.wOperateCompRID).Select(p => p.wIsNeedSend ?? false).FirstOrDefault();
                                        }
                                    }
                                    _smsDataObj = _OperateCustShareStatus;
                                    //先Check是否需要發送
                                    if (!_OperateCustShareStatus.wIsNeedSend) {
                                        continue;
                                    }
                                } else {
                                    //來貨人  
                                    _recipientType = RecipientType.INTRODUCER;
                                    _smsDataObj = _OperateCustIntroduceStatus;
                                    //先Check是否需要發送
                                    if (!_OperateCustIntroduceStatus.wIsNeedSend) {
                                        continue;
                                    }
                                }



                                GetSMSLvlTemplate(_smsTemplateType.ToString(), (int)_recipientType, _lang, ref _l1List, ref _l2List, ref _l3List);
                                _se.SetRules(_l1List, _l2List, _l3List);

                                _SMSEbola = new SMSEbola() {
                                    Lang = _lang,//pRt.bLang,
                                    TemplateType = _smsEbolaTemplateType,//(TemplateType)Enum.Parse(typeof(TemplateType), pRt.bTemplateType),
                                    RecipientType = _recipientType//(RecipientType)Enum.Parse(typeof(RecipientType), pRt.bRecipientType.ToString())
                                };

                                //注： 股東S,  SMS_OPERATE_SETTLE_CU不發送.
                                if (pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_OPEN || pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_OPENCONT ||
                                       pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_CLOSE || pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_CLOSECONT ||
                                       pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_ADDCAPITAL || (pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_SETTLE_CU && _telRec.wType == "I")
                                       || pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_UPRATIO) {
                                    (_smsDataObj as SMSOperateCustStatusModel).wWrittenLang = _telRec.wSMSLanguage;
                                    //if (!string.IsNullOrEmpty(_telRec.wRemark) || (_telRec.wType == "S" && _telRec.wIsManagement == "N")) {
                                    //    (_smsDataObj as SMSOperateCustStatusModel).wRemark = _telRec.wRemark;
                                    //}

                                    _SMSEbola.Data.Add("telRec", _telRec);
                                }

                                _SMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);

                                _SMSEbola.Data.Add(_globalKey, _globalModel);

                                //wCageName
                                _SMSEbola = _se.SMSEngineProcess(
                                    _SMSEbola
                                    , null);
                                _checkStep = "8";
                                _rtnStrList = new List<string>();
                                _rtnStrList.Add(_SMSEbola.DebugStageList.Last().Content);

                                //加入訊息到 _smsMessage
                                if (_telRec.wSMSLanguage == "CHN") {
                                    _CHN_Msg = ChineseConverter.Convert(_SMSEbola.DebugStageList.Last().Content, ChineseConversionDirection.TraditionalToSimplified);
                                    _smsMessage.Add(new SMSMessage { wLang = _telRec.wSMSLanguage, wMessage = _CHN_Msg });
                                } else {
                                    _smsMessage.Add(new SMSMessage { wLang = _telRec.wSMSLanguage, wMessage = _SMSEbola.DebugStageList.Last().Content });
                                }

                                //loop上線之戶口
                                _agent = _os.OP_GetAgent_ByKey(new WS_OP.OP_GetAgent_ByKeyRt() { pAgentCodeIn = _telRec.wAgentCodeIn }, ref pMsg).FirstOrDefault();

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


                                    if (pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_OPEN || pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_OPENCONT ||
                                      pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_CLOSE || pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_CLOSECONT ||
                                      pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_ADDCAPITAL || pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_SETTLE_CU ||
                                      pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_UPRATIO) {
                                        _ReturnSMSEbola.Data.Add("telRec", _telRec);
                                        _OperateCustShareStatus.wWrittenLang = __Lang.HKG;
                                    }

                                    _ReturnSMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);
                                    _ReturnSMSEbola.Data.Add(_globalKey, _globalModel);
                                    _ReturnSMSEbola = _se.SMSEngineProcess(
                                       _ReturnSMSEbola
                                       , null);
                                    _checkStep = "9";
                                    _rtnStrList = new List<string>();
                                    _rtnStrList.Add(_ReturnSMSEbola.DebugStageList.Last().Content);
                                }
                                #endregion
                                //股東不發給戶口的電話了,直接發給營運公司股東上填的電話 2017-03-08
                                //_UsrSMSTelList = new List<WS_OP.OP_GetUsrSMSTelResult>();
                                //_telStr = "";
                                //WS_OP.OP_GetUsrSMSTelRt _usrSMSTel = new WS_OP.OP_GetUsrSMSTelRt() {
                                //    pAgentCodeIn = _agent.wAgentCodeIn,
                                //    pCustomerRid = 0,
                                //    pType = __SMSUserType.Agent,
                                //    pUserLineGrp = "",
                                //    pSMSType = _smsType
                                //};
                                //_UsrSMSTelList = _os.OP_GetUsrSMSTel(_usrSMSTel, ref pMsg).ToList();
                                //foreach (WS_OP.OP_GetUsrSMSTelResult _telRecord in _UsrSMSTelList) {
                                //    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = _telRecord.wTel });
                                //    if (!string.IsNullOrEmpty(_telStr))
                                //        _telStr += ", \r\n";
                                //    _telStr += _telRecord.wTel;
                                //}

                                //股東不發給戶口的電話了,直接發給營運公司股東上填的電話 2017-03-08
                                _telStr = "";
                                string[] _operateTelLst = _opTel.wTelSMS.Split(',');
                                foreach (string _operateTel in _operateTelLst) {
                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = _operateTel });
                                    if (!string.IsNullOrEmpty(_telStr))
                                        _telStr += ", \r\n";
                                    _telStr += _operateTel;
                                }

                                #region check send sms
                                bool smsSend = true;

                                #endregion check send sms
                                _checkStep = "10";
                                if (smsSend) {
                                    if (!pIsSMSPreview) {
                                        SetBeforeProcessSMS_Operate(_agent, _rtnStrList[0], _smsMessage, pRt, _SMSTelDtl, _smsType, __SMSUserType.Agent, pRt.pPreviewMode, ref pMsg);
                                    }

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
                                    if (pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_OPEN || pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_OPENCONT ||
                                      pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_CLOSE || pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_CLOSECONT ||
                                      pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_ADDCAPITAL || pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_SETTLE_CU ||
                                      pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_UPRATIO) {
                                        _ReturnSMSEbola.Data.Add("telRec", _telRec);
                                    }
                                    _ReturnSMSEbola.Data.Add(_smsEbolaKey, _smsDataObj);
                                    _ReturnSMSEbola.Data.Add(_globalKey, _globalModel);
                                    _ReturnSMSEbola = _se.SMSEngineProcess(
                                       _ReturnSMSEbola
                                       , null);
                                    _checkStep = "11";
                                    _rtnStrList = new List<string>();
                                    _rtnStrList.Add(_ReturnSMSEbola.DebugStageList.Last().Content);
                                    #endregion 管理層 Template
                                    foreach (string _manageSMSType in ManageSMSTypeList) {
                                        //SEARCH SMS 有管理層
                                        List<WS_OP.OP_GetUsrSMSGroupBySMSTypeResult> _GetUsrSMSGroupBySMSTypeLst = new List<WS_OP.OP_GetUsrSMSGroupBySMSTypeResult>();
                                        WS_OP.OP_GetUsrSMSGroupBySMSTypeRt _usrSMSGroupBySMSTypeRt = new WS_OP.OP_GetUsrSMSGroupBySMSTypeRt() {
                                            pType = __SMSUserType.Management,
                                            pCompNo = 0,
                                            pSMSType = _manageSMSType
                                        };

                                        _GetUsrSMSGroupBySMSTypeLst = _os.OP_GetUsrSMSGroupBySMSType(_usrSMSGroupBySMSTypeRt, ref pMsg).ToList();// _dc.GetUsrSMSGroupBySMSType(__SMSUserType.Management, 0, _manageSMSType).ToList();
                                                                                                                                                 //如有管理層
                                        if (_GetUsrSMSGroupBySMSTypeLst.Count > 0) {
                                            //管理層電話, 如果有2個管理層, 會所以管理層及電話以一個header 生成
                                            _ManageSMSTelList = new List<WS_OP.OP_GetUsrSMSTel_ForManageResult>();
                                            WS_OP.OP_GetUsrSMSTel_ForManageRt _usrSMSTel_ForManage = new WS_OP.OP_GetUsrSMSTel_ForManageRt() {
                                                pUserLineGrp = pRt.pLineGrp,
                                                pSMSType = _manageSMSType,
                                                pLvlAgentCodeIn = _agent.wAgentCodeIn,
                                                pCompNo = pRt.pCompNo
                                            };
                                            _ManageSMSTelList = _os.OP_GetUsrSMSTel_ForManage(_usrSMSTel_ForManage, ref pMsg).ToList();// _dc.GetUsrSMSTel_ForManage(pRt.pLineGrp, _manageSMSType, _agent.wAgentCodeIn, pRt.pCompNo).ToList();
                                            _telStr = "";
                                            _SMSTelDtl = new List<eSMSTelDtl>();
                                            foreach (WS_OP.OP_GetUsrSMSTel_ForManageResult _telRecord in _ManageSMSTelList) {
                                                _SMSTelDtl.Add(new eSMSTelDtl { wLang = __Lang.HKG, wTelNo = _telRecord.wTel });
                                                if (!string.IsNullOrEmpty(_telStr))
                                                    _telStr += ", \r\n";
                                                _telStr += _telRecord.wTel;
                                            }
                                            _smsMessage = new List<SMSMessage>();
                                            _smsMessage.Add(new SMSMessage { wLang = "HKG", wMessage = _rtnStrList[0] });

                                            if (!pIsSMSPreview) {
                                                SetBeforeProcessSMS_Operate(new WS_OP.OP_GetAgent_ByKeyResult(), _rtnStrList[0], _smsMessage, pRt, _SMSTelDtl, _smsType, __SMSUserType.Management, pRt.pPreviewMode, ref pMsg);
                                            } else {
                                                //2017-08-17 預覽需要顯示到
                                                _SMSResultModel = new Share.Models.SMS.SMSResultModel();
                                                _SMSResultModel.wAgentCName = _agent.wCName;
                                                _SMSResultModel.wAgentCodeIn = _agent.wAgentCodeIn;
                                                _SMSResultModel.wAgentCode = _agent.wAgentCode;
                                                _SMSResultModel.wAgentEName = _agent.wEName;
                                                _SMSResultModel.wTelNo = _telStr;
                                                _SMSResultModel.wMessage = _rtnStrList[0];
                                                _rtnSMSList.Add(_SMSResultModel);
                                            }

                                        }
                                    }
                                }
                                _isDirectlyInvolved = false;

                                pMsg = "";


                            } catch (Exception _ex) {
                                //AcsUtils.WriteEvtLog("", _ex);
                                WriteEvtLog("", "SMSInfo", new Exception(pRt.pRowID + " " + pRt.pSMSType.ToString() + " " + _ex.Message + " STEP " + _checkStep), "");
                            } finally {
                                _smsLevel++;
                            }
                        } // End _SMSLineIOUOutstanding foreach


                        //Begin send manage sms for sunpeople opsman   R#39820 營運管理 層訊息發送到OPSMAN
                        if (_OperateCustAdminStatus.wIsNeedSendAdmin) {
                            _OperateCustAdminStatus.wIsNewOpen = "N";
                            _OperateCustAdminStatus.wIsOpsMan = "Y";//2017-11-15 R#39820,營運管理層訊息發送到OpsMAN（營運幫SunPeople）
                            if (_OpsManTel.wIsManagement != "Y") { //表示前面不需要髮給管理層,但是需要髮給OPSMAN,所以需要重新Get管理層的訊息
                                List<GetSMSOperateManageTelLstResult> _manageResultLst = _dc.GetSMSOperateManageTelLst(pRt.pRowID, pRt.pSectionNo).ToList();
                                if (_manageResultLst != null && _manageResultLst.Count > 0) {
                                    //暫時隻有下面的几個Field需要賦值
                                    GetSMSOperateManageTelLstResult _manageResult = _manageResultLst.First();
                                    _OpsManTel.wType = _manageResult.wType;
                                    _OpsManTel.wIsManagement = _manageResult.wIsManagement;
                                    _OpsManTel.wCompPortionStr = _manageResult.wCompPortionStr;
                                    _OpsManTel.wNewSeqNo = _manageResult.wNewSeqNo;
                                }
                            }
                            GetSMSLvlTemplate(_smsTemplateType.ToString(), (int)RecipientType.MANAGEMENT, _lang, ref _l1List, ref _l2List, ref _l3List);
                            _se.SetRules(_l1List, _l2List, _l3List);

                            _SMSEbola = new SMSEbola() {
                                Lang = "zh-TW",
                                TemplateType = _smsEbolaTemplateType,
                                RecipientType = RecipientType.MANAGEMENT,
                            };
                            _SMSEbola.Data.Add("opstatus", _OperateCustAdminStatus);
                            _SMSEbola.Data.Add("telRec", _OpsManTel);
                            _SMSEbola.Data.Add(_globalKey, _globalModel);
                            _SMSEbola = _se.SMSEngineProcess(
                            _SMSEbola
                            , null);
                            _checkStep = "12";
                            _rtnStrList = new List<string>();
                            _rtnStrList.Add(_SMSEbola.DebugStageList.Last().Content);
                            _smsMessage = new List<SMSMessage>();
                            _smsMessage.Add(new SMSMessage { wLang = __Lang.HKG, wMessage = _rtnStrList[0] });
                            //_ManageSMSTelList = new List<GetUsrSMSTel_ForManageResult>();
                            //_ManageSMSTelList = _dc.GetUsrSMSTel_ForManage(pRt.pLineGrp, _smsType, _ForeignCustStatus.wAgentCodeIn, pRt.pCompNo).ToList();
                            _telStr = "";
                            _SMSTelDtl = new List<eSMSTelDtl>();

                            string _OpsManGroupID = string.Empty;
                            WS_OP.OP_GetSysTable_ByItemCodeRt _GetSysTable_ByItemCodeRt = new WS_OP.OP_GetSysTable_ByItemCodeRt() { pItemCode = "SMS_SUNPEOPLE_OPSMAN_GROUPID" };
                            _OpsManGroupID = _os.OP_GetSysTable_ByItemCode(_GetSysTable_ByItemCodeRt, ref pMsg).ToList().Select(s => s.wValue).FirstOrDefault();
                            if (!string.IsNullOrEmpty(_OpsManGroupID)) {
                                string[] _operateTelLst = _OpsManGroupID.Split(',');
                                foreach (string _operateTel in _operateTelLst) {
                                    _SMSTelDtl.Add(new eSMSTelDtl { wLang = _OpsManWrittenLang, wTelNo = _operateTel, wIsSunPeople = 'A' });
                                    if (!string.IsNullOrEmpty(_telStr))
                                        _telStr += ", \r\n";
                                    _telStr += _operateTel;
                                }
                                if (!pIsSMSPreview) {       //Task #35272 營運重發 增加預覽功能 20170816
                                    SetBeforeProcessSMS_Operate(new WS_OP.OP_GetAgent_ByKeyResult(), _rtnStrList[0], _smsMessage, pRt, _SMSTelDtl, _smsType, __SMSUserType.Management, pRt.pPreviewMode, ref pMsg);
                                } else {
                                    //2017-08-17 預覽需要顯示到
                                    _SMSResultModel = new Share.Models.SMS.SMSResultModel();
                                    _SMSResultModel.wAgentCName = string.Empty;//_agent.wCName;
                                    _SMSResultModel.wAgentCodeIn = string.Empty;//_agent.wAgentCodeIn;
                                    _SMSResultModel.wAgentCode = string.Empty;//_agent.wAgentCode;
                                    _SMSResultModel.wAgentEName = string.Empty;//_agent.wEName;
                                    _SMSResultModel.wTelNo = _telStr;
                                    _SMSResultModel.wMessage = _rtnStrList[0];
                                    _rtnSMSList.Add(_SMSResultModel);
                                }
                            }
                        }
                        //End send manage sms for sunpeople opsman


                        //Begin 2018-07-04 OP#20377,營運管理層報數實時用新格式 #19876 發送到group,不需要發加彩
                        string[] _SMSTypeToOpsMan = {SMSTemplateType.SMS_OPERATE_RM_OPEN, SMSTemplateType.SMS_OPERATE_RM_OPENCONT,
                                                     SMSTemplateType.SMS_OPERATE_RM_CLOSE,SMSTemplateType.SMS_OPERATE_RM_CLOSECONT,
                                                     SMSTemplateType.SMS_OPERATE_RM_SETTLE_CU};
                        if (_SMSTypeToOpsMan.Contains(pRt.pSMSType) && (_OperateCustAdminStatus.wIsNeedSendAdmin || pRt.pSMSType == SMSTemplateType.SMS_OPERATE_RM_SETTLE_CU) && !pIsSMSPreview) {
                            _dc.SetProcessOperateSMSToOpsMan(_OperateCustIntroduceStatus.wRefNo, ref pMsg);
                        }
                        //End 2018-07-04 OP#20377

                        #endregion
                        #endregion set sms ebola

                    }
                }

                return _rtnSMSList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                WriteEvtLog("", "SMSInfo", new Exception(pRt.pRowID + " " + pRt.pSMSType.ToString() + " " + _ex.Message + " STEP " + _checkStep), "");
                throw new Exception(_ex.Message);
            }
        }

        public void SetBeforeProcessSMS_Operate(WS_OP.OP_GetAgent_ByKeyResult agentResult, string smsMsg, List<SMSMessage> lstMsg, SetTransferSMSRt pRt, List<eSMSTelDtl> smsTelDtl, string smsType, string pSendType, bool pPreviewMode, ref string pMsg) {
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
                    wShift = pRt.wShift ?? "",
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
                    wSendType = pSendType,
                    wSectionNo = pRt.pSectionNo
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
                SetProcessSMS_Operate(_setRt, ref pErrCode, ref pMsg);
                if (pErrCode == 0) {
                    pMsg = "OK";
                }
            }
        }


        public string SetProcessSMS_Operate(Share.Models.SMS.SetProcessSMSModel pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (SMSOperateDbDataContext _OpDbDc = new SMSOperateDbDataContext(connectionString)) {
                    XElement _XMLSMS = null;
                    XElement _XMLSMSMSg = null;
                    XElement _XMLSMSExtandDtl = null;
                    XElement _XMLKeyValue = null;
                    XElement _XMLSMSDtlKeyValue = null;
                    XElement _XMLKey = null;
                    GetSMSAgentAssistanceRt _bdRt = new GetSMSAgentAssistanceRt();
                    foreach (var item in pRt.pDataSMS) {
                        item.wType = (item.wType ?? "").Replace("SMS_OPERATE_RM_", "SMS_OPERATE_");
                    }
                    List<long> _referRidList = pRt.pDataSMS.Where(s => s.wReferRid != null).Select(s => s.wReferRid ?? 0).ToList();
                    List<int> _wCompNoList = new List<int>();

                    List<OpTableCodeKeyModel> _keyList = new List<OpTableCodeKeyModel>();

                    //获取 CompNo
                    _referRidList.ForEach(s => _keyList.Add(new OpTableCodeKeyModel() { wTableName = "eOperateTranComp", wKey = s.ToString() }));
                    string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(_keyList).InnerXml;
                    var _CompNoList = _OpDbDc.GetOperateCompNo(XElement.Parse(_pXmlStr)).ToList();

                    //根据CompNo获取LocationGrp ,RoomId,SmsStaffCage                           
                    WS_OP.OperateSoapClient _O = new WS_OP.OperateSoapClient();
                    WS_OP.OP_GetValue_SetProcessSMSRt _rt = new WS_OP.OP_GetValue_SetProcessSMSRt();
                    List<WS_OP.OpTableCodeKeyModel> _m = new List<WS_OP.OpTableCodeKeyModel>();
                    _CompNoList.ForEach(r => _m.Add(new WS_OP.OpTableCodeKeyModel() { wTableName = "mComLG", wKey = r.wValue.ToString() }));
                    _CompNoList.ForEach(r => _m.Add(new WS_OP.OpTableCodeKeyModel() { wTableName = "mComRID", wKey = r.wValue.ToString() }));
                    _CompNoList.ForEach(r => _m.Add(new WS_OP.OpTableCodeKeyModel() { wTableName = "mComSSC", wKey = r.wValue.ToString() }));
                    //pRt.pDataSMS.ForEach(r => _m.Add(new WS_OP.OpTableCodeKeyModel() { wTableName = "mAgent", wKey = r.wSendGrp }));
                    _m.Add(new WS_OP.OpTableCodeKeyModel() { wTableName = "mMuti", wKey = string.Empty });//mMuti表示多個表，它來識別

                    string _pKeyXML = Transform.ToXML<WS_OP.OpTableCodeKeyModel>(_m).InnerXml;
                    string _pXMLSMS = Transform.ToXML<Share.Models.SMS.eSMSExten>(pRt.pDataSMS).InnerXml;
                    string _pXMLSMSExtandDtl = Transform.ToXML<Share.Models.SMS.eSMSTelDtl>(pRt.pDataSMSTelDtl ?? new List<eSMSTelDtl>()).InnerXml;

                    _XMLKey = XElement.Parse(_pKeyXML);
                    _XMLSMS = XElement.Parse(_pXMLSMS);
                    _XMLSMSExtandDtl = XElement.Parse(_pXMLSMSExtandDtl);

                    //_rt.pOpTableKeyList = _m.ToArray();
                    _rt.pXML = Transform.ToXmlElement(_XMLKey);
                    _rt.pSmsXML = Transform.ToXmlElement(_XMLSMS);
                    _rt.pSmsTelDtlXML = Transform.ToXmlElement(_XMLSMSExtandDtl);

                    var _locationGrpList = _O.OP_GetValue_SetProcessSMS(_rt, ref pMsg);
                    var _SMSDtlKeyValueList = _O.OP_GetValue_SetSMSDtl(ref pMsg);
                    foreach (var item in pRt.pDataSMS) {
                        int? _compNo = _CompNoList.Where(r => r.wKey == item.wReferRid).Select(r => r.wValue).FirstOrDefault();
                        if (_compNo != null && _compNo > 0) {
                            item.wCompNo = _compNo;
                        }
                        item.wRoomId = Convert.ToInt32(_locationGrpList.Where(r => r.wTableName == "mComRID" && r.wKey == item.wCompNo.ToString()).Select(r => r.wValue1).FirstOrDefault());
                        //1.傳入sp前將SMS_OPERATE_RM_xxxx改為SMS_OPERATE_xxx，因為會從mUsrSMSGroup取數據(裏面只有SMS_OPERATE_xxx),
                        //2.Data 因為SMS_OPERATE_xxx舊版有用到，為了舊版可以正常運行，所以RollsMary data[mSMSLexL1, mSMSLexL2,mSMSLexL3]改為SMS_OPERATE_RM_xxxx
                        item.wLocationGrp = _locationGrpList.Where(r => r.wTableName == "mComLG" && r.wKey == item.wCompNo.ToString()).Select(r => r.wValue).FirstOrDefault();
                        item.wSmsStaffCage = _locationGrpList.Where(r => r.wTableName == "mComSSC" && r.wKey == item.wCompNo.ToString()).Select(r => r.wValue).FirstOrDefault();
                        item.wDefaultMainCompNo = Convert.ToInt32(_locationGrpList.Where(r => r.wTableName == "mComLG" && r.wKey == item.wCompNo.ToString()).Select(r => r.wValue1).FirstOrDefault());
                        item.wCompShiftDate = Convert.ToDateTime(_locationGrpList.Where(r => r.wTableName == "mComLG" && r.wKey == item.wCompNo.ToString()).Select(r => r.wValue2).FirstOrDefault());
                    }

                    string _pXMLSMSMsg = Transform.ToXML<Share.Models.SMS.eSMSMessage>(pRt.pDataSMSMsg).InnerXml;
                    string _pXMLKeyValue = Transform.ToXML<WS_OP.OP_GetValue_SetProcessSMSResult>(_locationGrpList.Where(r => r.wTableName == "mAgent" || r.wTableName == "mCountry" || r.wTableName == "AgentCodeIn_UOStatus" || r.wTableName == "SendType_UOStatus" || r.wTableName == "eUsrSMSTel" || r.wTableName == "mUsr" || r.wTableName == "mSysTable").ToList()).InnerXml;
                    string _pSMSDtlKeyValue = Transform.ToXML<WS_OP.OP_GetValue_SetSMSDtlResult>(_SMSDtlKeyValueList.ToList()).InnerXml;
                    _XMLSMSMSg = XElement.Parse(_pXMLSMSMsg);
                    _XMLKeyValue = XElement.Parse(_pXMLKeyValue);
                    _XMLSMSDtlKeyValue = XElement.Parse(_pSMSDtlKeyValue);
                    _OpDbDc.SetProcessSMS(_XMLSMS, _XMLSMSMSg, _XMLSMSExtandDtl, _XMLKeyValue, _XMLSMSDtlKeyValue, pRt.pActionType, pRt.pMainCompNo, pRt.pNonceToken, ref pErrCode, ref pMsg);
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

        #endregion "SMS Operate 營運"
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



        public List<GetSMSOperateShareTelLstResult> GetSMSOperateShareTelLst(string pTemplateType, long pRowID, int pSectionNo, bool pIsUpdateRatio, List<long> pDelCompRIDLst, ref string pMsg, bool pIsSMSResend = false) {
            GetSMSOperateShareTelLstRt _rt = new GetSMSOperateShareTelLstRt() { RowID = pRowID, pSectionNo = pSectionNo };
            var _rtnList = new List<GetSMSOperateShareTelLstResult>();
            WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
            try {
                using (SMSOperateDbDataContext _dc = new SMSOperateDbDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(_rt);
                    GetSMSOperateCustStatusResult _SMSOp = new GetSMSOperateCustStatusResult();
                    if (pIsSMSResend) {
                        _SMSOp = _dc.GetSMSOperateCustStatus_Resend(pTemplateType, _rt.RowID, _rt.pSectionNo, pIsUpdateRatio).Select(s => s.CastWithPropertyNames<GetSMSOperateCustStatusResult>()).FirstOrDefault();
                    } else {
                        _SMSOp = _dc.GetSMSOperateCustStatus(pTemplateType, _rt.RowID, _rt.pSectionNo, pIsUpdateRatio).FirstOrDefault();

                    }
                    if (_SMSOp != null) {
                        List<OpTableCodeKeyModel> _keyList = new List<OpTableCodeKeyModel>();
                        //mAgent
                        _keyList.Add(new OpTableCodeKeyModel() { wTableName = "mAgent", wKey = _SMSOp.wAgentCodeIn });
                        //mAgent
                        _keyList.Add(new OpTableCodeKeyModel() { wTableName = "mAgent", wKey = _SMSOp.wIntroducerCodeIn });
                        //mCustomer R#32100 轉mCustomer table到RollsMary_Operate @2017-5-25
                        // _keyList.Add(new OpTableCodeKeyModel() { wTableName = "mCustomer", wKey = _SMSOp.wCustomerRID.ToString() });

                        string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(_keyList).InnerXml;
                        XmlElement _pXml = Transform.ToXmlElement(XElement.Parse(_pXmlStr));
                        WS_OP.OP_GetValue_SMSOperateCustStatusRt _sMSOperateCustStatusRt = new WS_OP.OP_GetValue_SMSOperateCustStatusRt() {
                            pXML = _pXml
                        };
                        var _valueList = _os.OP_GetValue_SMSOperateCustStatus(_sMSOperateCustStatusRt, ref pMsg).ToList();
                        if (_valueList != null && _valueList.Count > 0) {
                            string pOperateAgentCode_Display = _valueList.Where(s => s.wKey == _SMSOp.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValue).FirstOrDefault();
                            string pOperateAgentCName = _valueList.Where(s => s.wKey == _SMSOp.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValue2).FirstOrDefault();
                            string pIntroAgentCode_Display = _valueList.Where(s => s.wKey == _SMSOp.wIntroducerCodeIn && s.wTableName == "mAgent").Select(c => c.wValue).FirstOrDefault();
                            string pIntroAgentCName = _valueList.Where(s => s.wKey == _SMSOp.wIntroducerCodeIn && s.wTableName == "mAgent").Select(c => c.wValue2).FirstOrDefault();
                            // string pCustomerCName = _SMSOp.wCustomerCName; // R#32100 轉mCustomer table到RollsMary_Operate @2017-5-25 //_valueList.Where(s => s.wKey == _SMSOp.wCustomerRID.ToString() && s.wTableName == "mCustomer").Select(c => c.wValue).FirstOrDefault();

                            List<GetDelCompRIDLstResult> _delCompRIDLst = new List<GetDelCompRIDLstResult>();
                            XElement _xmlDelCompRIDLst = null;
                            if (pDelCompRIDLst != null && pDelCompRIDLst.Count > 0) {
                                _delCompRIDLst.AddRange(pDelCompRIDLst.Select(s => new GetDelCompRIDLstResult() {
                                    wDelOperateCompRID = s
                                }));
                                string pDelCompRIDLstStr = Transform.ToXML<GetDelCompRIDLstResult>(_delCompRIDLst).InnerXml;
                                _xmlDelCompRIDLst = XElement.Parse(pDelCompRIDLstStr);
                            }

                            _rtnList = _dc.GetSMSOperateShareTelLst(_rt.RowID, _rt.pSectionNo, _xmlDelCompRIDLst).ToList();
                            if (_rtnList != null && _rtnList.Count > 0) {
                                List<OpTableCodeKeyModel> _SMSKeyList = new List<OpTableCodeKeyModel>();
                                //mAgent
                                _SMSKeyList.AddRange(
                                           (from o in _rtnList
                                            group o by o.wAgentCodeIn into g
                                            select new OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList()
                                            );

                                string _pSMSXmlStr = Transform.ToXML<OpTableCodeKeyModel>(_SMSKeyList).InnerXml;
                                XmlElement _pSMSXml = Transform.ToXmlElement(XElement.Parse(_pSMSXmlStr));
                                WS_OP.OP_GetValue_SMSOperateShareTelRt _sMSOperateShareTelRt = new WS_OP.OP_GetValue_SMSOperateShareTelRt() {
                                    pXML = _pSMSXml
                                };
                                var _SMSValueList = _os.OP_GetValue_SMSOperateShareTel(_sMSOperateShareTelRt, ref pMsg).ToList();
                                if (_SMSValueList != null && _SMSValueList.Count > 0) {
                                    foreach (var o in _rtnList) {
                                        if (o.rowID == 999999) continue;//rowID为99999不用替换
                                        string wWrittenLang = _SMSValueList.Where(s => s.wKey == o.wAgentCodeIn.ToString() && s.wTableName == "mAgent").Select(c => c.wValue).FirstOrDefault();
                                        string wCName = _SMSValueList.Where(s => s.wKey == o.wAgentCodeIn.ToString() && s.wTableName == "mAgent").Select(c => c.wValue2).FirstOrDefault();
                                        string wTelSMS = _SMSValueList.Where(s => s.wKey == o.wAgentCodeIn.ToString() && s.wTableName == "mAgent").Select(c => c.wValue3).FirstOrDefault();
                                        if (o.wType == "I") {
                                            o.wShareCName = wCName;
                                            if (!string.IsNullOrEmpty(wTelSMS)) {
                                                o.wTelSMS = wTelSMS.Substring(0, 1) != "+" ? "+" + wTelSMS : wTelSMS;
                                            }
                                            o.wSMSLanguage = string.IsNullOrEmpty(wWrittenLang) ? "HKG" : wWrittenLang;
                                        } else {
                                            if (string.IsNullOrEmpty(o.wAgentCodeIn)) {
                                                o.wSMSLanguage = "HKG";
                                            } else {
                                                o.wSMSLanguage = string.IsNullOrEmpty(wWrittenLang) ? "HKG" : wWrittenLang;
                                            }
                                        }

                                        o.wOperateAgent = o.wOperateAgent.Replace("<wsOperateAgentCode_Display>", pOperateAgentCode_Display);
                                        o.wOperateAgent = o.wOperateAgent.Replace("<wsOperateAgentCName>", pOperateAgentCName);
                                        o.wOperateAgent = o.wOperateAgent.Replace("<wsIntroAgentCode_Display>", pIntroAgentCode_Display);
                                        o.wOperateAgent = o.wOperateAgent.Replace("<wsIntroAgentCName>", pIntroAgentCName);
                                        // o.wCustomerCName = o.wCustomerCName.Replace("<wsCustomerCName>", pCustomerCName);

                                    }
                                }
                            }

                            //}
                        }
                    }
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public void GetSMSLvlTemplate(string SMSTemplateType, int RecipientType, string lang, ref List<SMSStage1Model> lv1List, ref List<SMSStage2Model> lv2List, ref List<SMSStage3Model> lv3List) {
            string _msg = string.Empty;
            WS_OP.OP_GetSMSLvlTemplateRt _rt = new WS_OP.OP_GetSMSLvlTemplateRt() {
                pSMSTemplateType = SMSTemplateType,
                pRecipientType = RecipientType,
                pLang = lang,
                bPageSize = 9999,
                bPageNum = 1
            };
            WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
            lv1List = _os.OP_GetSMSLvl1Template(_rt, ref _msg).Select(s => s.CastWithPropertyNames<SMSStage1Model>()).ToList();
            lv2List = _os.OP_GetSMSLvl2Template(_rt, ref _msg).Select(s => s.CastWithPropertyNames<SMSStage2Model>()).ToList();
            lv3List = _os.OP_GetSMSLvl3Template(_rt, ref _msg).Select(s => s.CastWithPropertyNames<SMSStage3Model>()).ToList();
        }

        /// <summary>
        /// 更新SMSOperateCustStatus在RollsMary的Db
        /// </summary>
        /// <param name="pSMSOp"></param>
        public void UpdateOpValue_SMSOperateCustStatus(ref Share.Models.SMS.SMSOperateCustStatusModel pSMSOp) {
            if (pSMSOp != null) {

                WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
                List<OpTableCodeKeyModel> _list = new List<OpTableCodeKeyModel>();
                //mCurrency
                _list.Add(new OpTableCodeKeyModel() { wKey = pSMSOp.wCapitalCurrCode, wTableName = OpValue_Table_SMSOpCust.mCurrency.ToString() });
                //mCurrency_m2
                _list.Add(new OpTableCodeKeyModel() { wKey = pSMSOp.wCustCurrCode, wTableName = OpValue_Table_SMSOpCust.mCurrency_m2.ToString() });
                //mCurrency_m3
                _list.Add(new OpTableCodeKeyModel() { wKey = pSMSOp.wSettleCurrCode, wTableName = OpValue_Table_SMSOpCust.mCurrency_m3.ToString() });

                //mCustomer  R#32100 轉mCustomer table到RollsMary_Operate 20170531
                // _list.Add(new OpTableCodeKeyModel() { wKey = pSMSOp.wCustomerRID.ToString(), wTableName = OpValue_Table_SMSOpCust.mCustomer.ToString() });

                //mUsr
                _list.Add(new OpTableCodeKeyModel() { wKey = pSMSOp.wUpdByRowID.ToString(), wTableName = OpValue_Table_SMSOpCust.mUsr.ToString() });

                //mUsr_m2
                //_list.Add(new OpTableCodeKeyModel() { wKey = pSMSOp.wFollowStaff, wTableName = OpValue_Table_SMSOpCust.mFollow.ToString() });

                //mLookup 用回RollsMary_Operate裡面的mLookUp
                _list.Add(new OpTableCodeKeyModel() { wKey = pSMSOp.wGameSite, wTableName = OpValue_Table_SMSOpCust.mLookup.ToString() });


                //mLookup 用回RollsMary_Operate裡面的mLookUp
                _list.Add(new OpTableCodeKeyModel() { wKey = pSMSOp.wPlayType, wTableName = OpValue_Table_SMSOpCust.mLookup.ToString() });

                //mAgent
                _list.Add(new OpTableCodeKeyModel() { wKey = pSMSOp.wAgentCodeIn, wTableName = OpValue_Table_SMSOpCust.mAgent.ToString() });
                //mAgent_m2
                _list.Add(new OpTableCodeKeyModel() { wKey = pSMSOp.wIntroducerCodeIn, wTableName = OpValue_Table_SMSOpCust.mAgent_m2.ToString() });
                string _msg = string.Empty;
                string pXMLStr = Transform.ToXML<Share.Models.OpTableCodeKeyModel>(_list).InnerXml;
                XmlElement _pXMLStr = Transform.ToXmlElement(XElement.Parse(pXMLStr));
                List<WS_OP.OP_GetValue_SMSOperateCustStatusResult> _resultList = new List<WS_OP.OP_GetValue_SMSOperateCustStatusResult>();
                WS_OP.OP_GetValue_SMSOperateCustStatusRt _sMSOperateCustStatus = new WS_OP.OP_GetValue_SMSOperateCustStatusRt() {
                    pXML = _pXMLStr
                };
                _resultList = _os.OP_GetValue_SMSOperateCustStatus(_sMSOperateCustStatus, ref _msg).ToList();
                if (_resultList != null) {
                    //mCurrency
                    pSMSOp.wCapitalCurrCodeCName = _resultList.Where(s => s.wTableName == OpValue_Table_SMSOpCust.mCurrency.ToString()).Select(s => s.wValue).FirstOrDefault();

                    //mCurrency_m2
                    pSMSOp.wCustCurrCodeCName = _resultList.Where(s => s.wTableName == OpValue_Table_SMSOpCust.mCurrency_m2.ToString()).Select(s => s.wValue).FirstOrDefault();

                    //mCurrency_m2
                    pSMSOp.wSettleCurrCodeCName = _resultList.Where(s => s.wTableName == OpValue_Table_SMSOpCust.mCurrency_m3.ToString()).Select(s => s.wValue).FirstOrDefault();

                    //mCustomer  R#32100 轉mCustomer table到RollsMary_Operate 20170531
                    //  pSMSOp.wCustCName = _resultList.Where(s => s.wTableName == OpValue_Table_SMSOpCust.mCustomer.ToString()).Select(s => s.wValue).FirstOrDefault();


                    //mUsr
                    pSMSOp.wUpdBy = _resultList.Where(s => s.wTableName == OpValue_Table_SMSOpCust.mUsr.ToString()).Select(s => s.wValue).FirstOrDefault();
                    pSMSOp.wUsrId = _resultList.Where(s => s.wTableName == OpValue_Table_SMSOpCust.mUsr.ToString()).Select(s => s.wValue2).FirstOrDefault();

                    //mUsr_m2
                    //pSMSOp.wFollowStaff = _resultList.Where(s => s.wTableName == OpValue_Table_SMSOpCust.mFollow.ToString()).Select(s => s.wValue).FirstOrDefault();

                    //mLookup 用回RollsMary_Operate裡面的mLookUp
                    pSMSOp.wGameSiteName = _resultList.Where(s => s.wTableName == OpValue_Table_SMSOpCust.mLookup.ToString()).Select(s => s.wValue).FirstOrDefault();


                    //mLookup
                    pSMSOp.wType = _resultList.Where(s => s.wTableName == OpValue_Table_SMSOpCust.mLookup.ToString()).Select(s => s.wValue).FirstOrDefault();

                    //mAgent
                    pSMSOp.wAgentCode_Display = _resultList.Where(s => s.wTableName == OpValue_Table_SMSOpCust.mAgent.ToString()).Select(s => s.wValue).FirstOrDefault();
                    pSMSOp.wAgentCName = _resultList.Where(s => s.wTableName == OpValue_Table_SMSOpCust.mAgent.ToString()).Select(s => s.wValue2).FirstOrDefault();

                    //mAgent_m2
                    pSMSOp.wIntroAgentCode_Display = _resultList.Where(s => s.wTableName == OpValue_Table_SMSOpCust.mAgent_m2.ToString()).Select(s => s.wValue).FirstOrDefault();
                    pSMSOp.wIntroAgentCName = _resultList.Where(s => s.wTableName == OpValue_Table_SMSOpCust.mAgent_m2.ToString()).Select(s => s.wValue2).FirstOrDefault();
                }
            }
        }

        public List<WS_OP.OP_GetValue_SMSOperateCustStatusResult> GetOpValue_SMSOperateCustStatus_ByKeyList(GetOp_ByTableCodeKeyListRt pRt, ref string pMsg) {
            List<WS_OP.OP_GetValue_SMSOperateCustStatusResult> _rtnList = new List<WS_OP.OP_GetValue_SMSOperateCustStatusResult>();
            WS_OP.OperateSoapClient _os = new WS_OP.OperateSoapClient();
            string _msg = string.Empty;
            try {

                string _pXMLStr = Transform.ToXML<Share.Models.OpTableCodeKeyModel>(pRt.pOpTableKeyList).InnerXml;
                XmlElement _pXML = Transform.ToXmlElement(XElement.Parse(_pXMLStr));
                WS_OP.OP_GetValue_SMSOperateCustStatusRt _sMSOperateCustStatus = new WS_OP.OP_GetValue_SMSOperateCustStatusRt() {
                    pXML = _pXML
                };
                _rtnList = _os.OP_GetValue_SMSOperateCustStatus(_sMSOperateCustStatus, ref _msg).ToList();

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

        private void WriteEvtLog(string pType, string pSrc, Exception ex, string pParam, int? bMainCompNo = null, int? pCompNo = null) {
            string _msg = String.Empty;
            int? _return = -1;
            try {
                pSrc = GetPrexString(pSrc, 30);
                pType = pType ?? string.Empty;
                pParam = pParam ?? string.Empty;
                string _exInfo = GetExceptionMsg(ex);
                string _info = pType + "\r\n" + _exInfo + "\r\n" + pParam;
                using (SMSOperateDbDataContext _OpDbDc = new SMSOperateDbDataContext(connectionString)) {
                    _OpDbDc.WriteErrorLog(bMainCompNo ?? -1, pCompNo ?? -1, pSrc ?? string.Empty, _info, ref _return, ref _msg);
                }
            } catch (Exception) {// can not wirte data to database
            }

            try {
                //_Log.Fatal(ex);
            } catch (Exception) {
            }
        }
        private string GetPrexString(string pStr, int pSize) {
            try {
                if (string.IsNullOrEmpty(pStr) || pStr.Trim().Length <= pSize) {
                    return pStr;
                }
                return pStr.Trim().Substring(0, pSize);
            } catch (Exception _ex) {
                //_Log.Fatal(_ex);
            }
            return string.Empty;
        }

        private string GetExceptionMsg(Exception ex) {
            string _errMsg = string.Empty;
            try {
                _errMsg = (ex.Message ?? string.Empty) + Environment.NewLine + "-------" + Environment.NewLine + (ex.StackTrace ?? string.Empty);
                if (ex.InnerException != null) {
                    _errMsg += ex.InnerException.Message ?? string.Empty;
                    if (ex.InnerException.InnerException != null) {
                        _errMsg += ex.InnerException.InnerException.Message ?? string.Empty;
                        if (ex.InnerException.InnerException.InnerException != null) {
                            _errMsg += ex.InnerException.InnerException.InnerException.Message ?? string.Empty;
                        }
                    }
                }
            } catch (Exception subEx) {
                _errMsg = subEx.Message;
            }
            return _errMsg;
        }

    }
}
