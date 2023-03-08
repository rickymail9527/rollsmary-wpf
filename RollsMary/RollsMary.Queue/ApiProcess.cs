using Newtonsoft.Json;
using RollsMary.Data.Infos.Report;
using RollsMary.Queue.DataContext;
using RollsMary.Queue.Helper;
using RollsMary.Queue.Model;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void CallApi(GetApiLogQueueResult pData) {
            //先Check一下QueueInfo裏面是否已經Done,如果是，則不執行

            try {
                //考慮修改為從New Table裏面Check.

                /*GetApiLog_ByRowIDResult _dbData = __info.GetApiLog_ByRowID(pData.RowID);
                if (_dbData == null || _dbData.wStatus != "O") {
                    LogUtil.Log(LogType.Fatal, pData);
                    return;
                }*/

                if (QueueInfo.ApiLogDoneList.ContainsKey(pData.RowID)) {
                    LogUtil.Log(LogType.Fatal, pData, "ApiLogDoneList.ContainsKey");
                    pData.wStatus = "R";
                    pData.wResponse = QueueInfo.ApiLogDoneList[pData.RowID];
                    __info.UpdateApiLog(pData);
                    return;
                }
            }
            catch (System.Exception _ex) {
                LogUtil.Log(LogType.Error, _ex, pData, "Error To CallApi");
            }
            //首先會到各自的keyType function找ApiName，如果找到，則run
            //去掉這個Log，因為在之前已經加了一次,  LogUtil.Log(LogType.Debug, pData);
            bool _isFind = false;
            if (pData.wQueueType == QueueType.Sms_Internal) {
                CallApi_Sms_Internal(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.Sms_SunPeople) {
                CallApi_Sms_SunPeople(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.Sms_SunSMS || pData.wQueueType == QueueType.SMS_SUN_MTHINT) {
                CallApi_Sms_SunSMS(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.Sms_UO || pData.wQueueType == QueueType.SMS_MTHINT) {
                System.Threading.Thread.Sleep(ApiUtil.GetSms_UODelayTimeOut());
                CallApi_Sms_UO(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.CRM) {
                CallApi_CRM(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.MD_Trip_SMS) {
                CallApi_MD_Trip_SMS(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.CRM_TRIP) {
                CallApi_CRM_Trip(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.UOApp) {
                CallApi_UOApp(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.SUNApp) {
                CallApi_SUNApp(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.BTM) {
                CallApi_BTM(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.BNU_VISA) {
                CallApi_BNU(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.ApiLog_DBJob) {
                CallApi_ApiLogDbJob(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.CaliApi) {
                CallApi_CaliApi(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.SmartApi) {
                CallApi_SmartApi(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.Suncity) {
                CallApi_Suncity(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.Centroid) {
                CallApi_Centroid(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.SYNCOPSETTLE || pData.wApiName == "SyncOperateSettle") {
                CallApi_SyncOpSettle(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.Other && pData.wApiName != ENUM_API_NAME.sms_TelbRequest.ToString()) {
                CallApi_Other(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.TG) {
                CallApi_TG(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.SOFITEL_FXRATE) {
                CallApi_Sofitel_FxRate(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.LUCKY_DRAW) {
                CallApi_Lucky_Draw(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.SMS_OPSMAN) {
                CallApi_OpsMan(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.SMS_V2ARTICLE) {
                CallApi_V2Article(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.Telebet) {
                CallApi_Telebet(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.SUNPBX) {
                CallApi_SUNPBX(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.SUN_POKER) {
                CallApi_SUN_POKER(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.SUNERP_API) {
                CallApi_SUNERP_API(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.SMS_SC) {
                CallApi_SMS_SC(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.SUNFACE) {
                CallApi_SunFace(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.NOTIFYURL) {
                CallApi_NotifyUrl(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.MaryOther) {
                CallApi_MaryOther(pData, ref _isFind);
            }
            else if (pData.wQueueType == QueueType.SMS_SFAPPS) {
                CallApi_SMS_SFApps(pData, ref _isFind);
            }

            //如果沒找到，再從所有的function 找.
            //if (!_isFind) {
            //    CallAllApi(pData, ref _isFind);
            //    //如果都沒找到，則Call RestApi
            //    if (!_isFind) {
            //        ProcessRestApi(pData);
            //    }
            //}
        }

        public void CallExeProcs(GetQueProcsResult pData) {
            if (QueueInfo.QueProcsDoneList.Contains(pData.RowID)) {
                LogUtil.Log(LogType.Fatal, pData, "QueProcsDoneList.Contains");
                return;
            }
            string[] spParamLst;
            string pProcsType = "";
            string pRtnBatchNo = "";
            long pRowID = 0;
            string pLangCd = "";
            DateTime pDate = DateTime.Now;
            string _yearMth = string.Empty;
            string _agentCodeIn = string.Empty;
            long pBookingRid = 0;
            string pGuid = "";
            string pAgentCodeIn = "";
            string pRefNo = "";
            string pCompNo = "";
            string pMsg = "";

            //2018-07-11 OP#20440,READYTO_OPSTOTALWINLOSSROLLINGBYDATESMS这个wProcsType要不斷call，真正完成的時候才AddQueProcsDone
            if (pData.wProcsType != "READYTO_OPSTOTALWINLOSSROLLINGBYDATESMS") {
                QueueInfo.AddQueProcsDone(pData.RowID);
            }

            //有一些先要執行成功才sp才算OK的，並且ProcessQueProcs不處理其它內容，e.g.Get Report，
            //為了避免下面的執行有錯，還Update Status，所以ProcessQueProcs放到後面才執行
            string[] _runExtFirstProcsType = { "ACCAPPFORM", "SALARYPDF", "DAILYEASYBETSMS", "OPERATETABLEHISSMS", "OPSTOTALWINLOSSROLLINGBYDATESMS", "TELEBET_WALLET_AGENT_ASSIGN_POINT_SMS", "TELEBET_WALLET_CUST_FUND_OUT_SMS", "READYTO_OPSTOTALWINLOSSROLLINGBYDATESMS",
            "MDMONITORLSTSMS","OP_TELEBET_MONITORING_SMS", "BDREMINDERFOLLOWSMS","AGENTSPECIALCREATESMS", "AGENTSPECIALCREATEREMINDSMS","SCMV3_OP_TELEBET_MONITORING_SMS","SCMV3_START_TELEBETTING_SMS","SCMV3_TELB_NEWCUSTOMER_SMS","SCMV3_TELB_RESENDPW_SMS","SCMV3_TELB_RESETPW_SMS",
            "SCMV3_TELB_AGENT_WEBPW_SMS","SCMV3_TELB_EXIT_SMS","SCMV3_TELB_WALLET_AGENT_ASSIGN_POINT_SMS","SCMV3_TELB_WALLET_CUST_FUND_OUT_SMS","SCMV3_TELB_FUND_IN_FROM_EASYBET_SMS","SCMV3_TELEBET_EXCHANGE", "MTB_TELEBET_EXCHANGE","SCMV3_TELB_AGENT_DAILY_SUM_SMS","SCMV3_EASYBET_AGENT_DAILY_SMS","SCMV3_TELB_DATA_MONITORING_SMS","SCMV3_EASYBET_SUNPEOPLE_DAILY_SMS",
            "SCMV3_SUNPEOPLE_EASYBET_ASSIGN_POINT_SMS","SCMV3_SUNPEOPLE_EASYBET_FUND_OUT_SMS","SCMV3_TELEBET_CHANGE_ZONE_SMS","ZONEDAYCUTOFF","SCMV3_MORE_THAN_EIGHT_MILLION_DAILY_SMS","OPERATERMSMS","AGENTPROFILECREDITSET_SMS","POKER_ACTIONSHIFTCUT_PROCESS","SCMV3_TELB_AGENT_RESET_WEBPW_SMS","AGENTPROFILECONDITIONSET_MARKERRETURNDAY_SMS",
            "SMSIOUFOROVEROUTSTANDINGHALF","AGENTACCOUNTTYPE_G_SMS", "SMSPITTRAN_10MLOSS","CHECK_IF_NEED_CHECKIN_REMIND_COMP","RECAL_CHIPTRAN_FOR_INT","OPERATE_CUST_WIN_DOUBLE_SMS","PREFERENCE_AGENTPREFERENCEDTL_PROCESS", "CF_AGENT_UPDATE", "CF_AGENT_CHIPINT", "SF_LOGOUT", "LDAP_AD_CHECK",
            "FCM"};

            //因為有些類似call api的需要多次Retry,就需要加到_retryProcsType裡面
            //注意：如果是call多次sp,不建議retry,因為暫時沒做RollBack處理
            string[] _retryProcsType = { "ZONEDAYCUTOFF", "RECAL_CHIPTRAN_FOR_INT" };//重試ProcsType
            int _retryCount = 5;//重試次數
            int _retryIndex = 1;
            int _delayTime = 5000;//重試間隔,單位是毫秒


            if (!_runExtFirstProcsType.Contains(pData.wProcsType)) {
                ProcessQueProcs(pData.RowID, ref pRtnBatchNo);
            }

            if (!_retryProcsType.Contains(pData.wProcsType)) {
                switch (pData.wProcsType) {
                    case "OPERATERMSMS":
                        try {
                            //OP#27076, 營運SMS
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            string sRowID = "";
                            string sSeqNo = "";
                            string sAgentCodeIn = "";
                            string sIntroducer = "";
                            string sLastSectionNo = "";
                            string sStatusOperate = "";
                            string sSetStatusPlace = "";
                            string sValue = "";
                            foreach (string spParam in spParamLst) {
                                sValue = spParam.Substring(spParam.IndexOf("=") + 1, spParam.Length - spParam.IndexOf("=") - 1);
                                if (spParam.StartsWith("@RowID")) {
                                    sRowID = sValue;
                                }
                                else if (spParam.StartsWith("@pSeqNo")) {
                                    sSeqNo = sValue;
                                }
                                else if (spParam.StartsWith("@pAgentCodeIn")) {
                                    sAgentCodeIn = sValue;
                                }
                                else if (spParam.StartsWith("@pIntroducer")) {
                                    sIntroducer = sValue;
                                }
                                else if (spParam.StartsWith("@pLastSectionNo")) {
                                    sLastSectionNo = sValue;
                                }
                                else if (spParam.StartsWith("@pStatusOperate")) {
                                    sStatusOperate = sValue;
                                }
                                else if (spParam.StartsWith("@pSetStatusPlace")) {
                                    sSetStatusPlace = sValue;
                                }
                            }
                            ProcessOperateRmSMS(pData.wCompNo.Value, Convert.ToInt64(sRowID), sAgentCodeIn, Convert.ToInt32(sSeqNo), sIntroducer, Convert.ToInt32(sLastSectionNo), sStatusOperate, sSetStatusPlace);
                            ProcessQueProcs(pData.RowID, ref pRtnBatchNo);

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "CHIPINTGRP":
                        if (pData.wSpName == "spq.GetChipIntTmpBatchNo" || pData.wSpName == "spq.GetChipIntTmpBatchNo_App") {
                            ProcessChipTranIntSMS(pRtnBatchNo);
                            //else if (pData.wSpName == "spq.GetChipIntTmpRowID") {
                            //    pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            //    spParamLst = pData.wSpParam.Split(',');
                            //    string pChipIntTmpRowIDStr = "" ;
                            //    long pChipIntTmpRowID;
                            //    foreach (string spParam in spParamLst) {
                            //        if (spParam.StartsWith("@pRowID")) {
                            //            pChipIntTmpRowIDStr = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            //        }
                            //    }
                            //    pChipIntTmpRowID = Convert.ToInt64(pChipIntTmpRowIDStr);
                            //    ProcessAgentTranLogSMS(pChipIntTmpRowID);
                        }
                        else if (!string.IsNullOrEmpty(pRtnBatchNo)) {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            string pYear = "";
                            string pMonth = "";
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pYear")) {
                                    pYear = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                                else if (spParam.StartsWith("@pMonth")) {
                                    pMonth = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            SetChipTranIntSMSRequest(pYear, pMonth);
                        }
                        break;
                    case "IOUWARNSMS":
                        pData.wSpParam = pData.wSpParam.Replace(" ", "");
                        spParamLst = pData.wSpParam.Split(',');
                        string pDateStr = "";
                        string pMType = "";
                        string pTel = "";
                        DateTime pIOUWarnDate = DateTime.MinValue;
                        foreach (string spParam in spParamLst) {
                            if (spParam.StartsWith("@pDate")) {
                                pDateStr = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                            else if (spParam.StartsWith("@pMType")) {
                                pMType = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                            else if (spParam.StartsWith("@pTel")) {
                                pTel = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                        }
                        pIOUWarnDate = Convert.ToDateTime(pDateStr);
                        ProcessIOUWarnSMS(pIOUWarnDate, pMType, pTel);
                        break;
                    case "DAILYEASYBETSMS":
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            pAgentCodeIn = "";
                            DateTime pSMSDate = DateTime.MinValue;
                            string pSMSDateStr = "";
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pDate")) {
                                    pSMSDateStr = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                                else if (spParam.StartsWith("@pAgentCodeIn")) {
                                    pAgentCodeIn = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            pSMSDate = Convert.ToDateTime(pSMSDateStr);
                            ProcessEasyBetAgentDailySMS(pAgentCodeIn, pSMSDate);
                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }

                        __info.UpdateQueProcs(pData.RowID, "Success", "C");
                        break;
                    case "AGENTTRANLOGSMS":
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            string pAgentTranLogRowIDStr = "";
                            long pAgentTranLogRowID;
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pRowID")) {
                                    pAgentTranLogRowIDStr = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            pAgentTranLogRowID = Convert.ToInt64(pAgentTranLogRowIDStr);
                            ProcessAgentTranLogSMS(pAgentTranLogRowID);
                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        __info.UpdateQueProcs(pData.RowID, "Success", "C");
                        break;
                    case "DOCTHUMBNAIL":
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            pGuid = "";

                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pGuid")) {
                                    pGuid = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            ProcessThumbnailPhoto(pGuid);
                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        __info.UpdateQueProcs(pData.RowID, "Success", "C");
                        break;
                    case "DAILYEXPSMS":
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            string pSettleYearMth = "";
                            pAgentCodeIn = string.Empty;

                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pDate")) {
                                    pDate = DateTime.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                }
                                else if (spParam.StartsWith("@pAgentCodeIn")) {
                                    pAgentCodeIn = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                                else if (spParam.StartsWith("@pSettleYearMth")) {
                                    pSettleYearMth = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }

                            ProcessExpDaily(pDate, pSettleYearMth, pAgentCodeIn);
                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "DAILYEXPSMS_V3":
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            string pSettleYearMth = "";
                            pAgentCodeIn = string.Empty;

                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pDate")) {
                                    pDate = DateTime.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                }
                                else if (spParam.StartsWith("@pAgentCodeIn")) {
                                    pAgentCodeIn = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                                else if (spParam.StartsWith("@pSettleYearMth")) {
                                    pSettleYearMth = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }

                            ProcessExpDailyV3(pDate, pSettleYearMth, pAgentCodeIn);
                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;

                    case "ACCAPPFORM":
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');

                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pAgentCodeIn")) {
                                    _agentCodeIn = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }

                            if (!string.IsNullOrEmpty(_agentCodeIn)) {
                                AtRptAccAppFormReport _rpt = new AtRptAccAppFormReport(_agentCodeIn);
                                _rpt.SavePDFReport();
                            }
                            else {
                                WriteEventLog("Record Not Found");
                                __info.UpdateQueProcs(pData.RowID, "Record Not Found");
                            }
                            ProcessQueProcs(pData.RowID, ref pRtnBatchNo);
                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "TELBAGENTDAILYSUMSMS":
                        pData.wSpParam = pData.wSpParam.Replace(" ", "");
                        spParamLst = pData.wSpParam.Split(',');

                        foreach (string spParam in spParamLst) {
                            if (spParam.StartsWith("@pDate")) {
                                pDate = DateTime.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                            }
                            else if (spParam.StartsWith("@pAgentCodeIn")) {
                                _agentCodeIn = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                        }

                        ProcessTelbAgentDailySum(_agentCodeIn, pDate);

                        break;

                    case "FOLLOWTIPS":
                        ExRptCreditControlDailyFollowTipsList _exRpt = new ExRptCreditControlDailyFollowTipsList();
                        List<Model.DailyFollowTipModel> _lst = new List<Model.DailyFollowTipModel>();

                        Model.DailyFollowTipModel _resp = new Model.DailyFollowTipModel();
                        _resp.wExcelName = "跟進日期戶口.xlsx";
                        _resp.wReportData = _exRpt.GenFollowTipsEx("F");
                        _lst.Add(_resp);


                        _exRpt = new ExRptCreditControlDailyFollowTipsList();
                        Model.DailyFollowTipModel _sol = new Model.DailyFollowTipModel();
                        _sol.wExcelName = "方案到期日期戶口.xlsx";
                        _sol.wReportData = _exRpt.GenFollowTipsEx("S");
                        _lst.Add(_sol);

                        this.sendEmailWithAttach(_lst);
                        break;
                    case "MONTHLYINT":
                    case "MTHENDBPOINTPAY":
                        ProcessMonthlyInterestSMS(pRtnBatchNo);
                        break;
                    case "ROOMBOOKINGSMSCRM":
                        string pRoomApprovalAgentCodeIn = "";
                        string pBookingRoomRidXML = "";
                        pData.wSpParam = pData.wSpParam.Replace(" ", "");
                        spParamLst = pData.wSpParam.Split(',');

                        foreach (string spParam in spParamLst) {
                            if (spParam.StartsWith("@pAgentCodeIn")) {
                                pRoomApprovalAgentCodeIn = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                            else if (spParam.StartsWith("@pBookingRoomRidXML")) {
                                string _spParam = "";
                                _spParam = spParam.Replace("wRoomBookingRid", " wRoomBookingRid ");
                                _spParam = _spParam.Replace("wCheckInDate", " wCheckInDate ");
                                _spParam = _spParam.Replace("@pBookingRoomRidXML=N'<DataSet>", "<DataSet>");
                                _spParam = _spParam.Replace("</DataSet>'", "</DataSet>");
                                pBookingRoomRidXML = _spParam;
                            }
                            else if (spParam.StartsWith("@pGuid")) {
                                pGuid = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                            else if (spParam.StartsWith("@pLangCd")) {
                                pLangCd = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                        }
                        ProcessRoomBooking_ReminderSMSCRM(pRoomApprovalAgentCodeIn, pBookingRoomRidXML, pGuid, pLangCd);
                        break;
                    case "ROOMBOOKINGAGENCYSMSCRM":
                        string pAgRoomApprovalAgentCodeIn = "";
                        string pAgBookingRoomRidXML = "";
                        pData.wSpParam = pData.wSpParam.Replace(" ", "");
                        spParamLst = pData.wSpParam.Split(',');

                        foreach (string spParam in spParamLst) {
                            if (spParam.StartsWith("@pAgentCodeIn")) {
                                pAgRoomApprovalAgentCodeIn = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                            else if (spParam.StartsWith("@pBookingRoomRidXML")) {
                                string _spParam = spParam.Replace("Record", "Record ");
                                _spParam = spParam.Replace("wRoomBookingRid", " wRoomBookingRid ");
                                _spParam = _spParam.Replace("wCheckInDate", " wCheckInDate ");
                                _spParam = _spParam.Replace("@pBookingRoomRidXML=N'<DataSet>", "<DataSet>");
                                _spParam = _spParam.Replace("</DataSet>'", "</DataSet>");
                                @pAgBookingRoomRidXML = _spParam;
                            }
                            else if (spParam.StartsWith("@pGuid")) {
                                pGuid = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                            else if (spParam.StartsWith("@pLangCd")) {
                                pLangCd = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                        }
                        ProcessRoomBookingAgency_ReminderSMSCRM(pAgRoomApprovalAgentCodeIn, @pAgBookingRoomRidXML, pGuid, pLangCd);
                        break;
                    case "CHECKINBOOKINGSMSCRM":
                        pData.wSpParam = pData.wSpParam.Replace(" ", "");
                        spParamLst = pData.wSpParam.Split(',');

                        foreach (string spParam in spParamLst) {
                            if (spParam.StartsWith("@pBookingRid")) {
                                pBookingRid = long.Parse(spParam.Substring(spParam.Replace("'", "").IndexOf("=") + 1));
                            }
                            else if (spParam.StartsWith("@pGuid")) {
                                pGuid = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                            else if (spParam.StartsWith("@pLangCd")) {
                                pLangCd = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                        }
                        ProcessCheckInReminder(pBookingRid, pGuid, pLangCd);
                        break;
                    case "AIRTICKETBOOKINGSMSCRM":
                        string pApprovalAgentCodeIn = "";
                        string pPDRidXML = "";
                        pData.wSpParam = pData.wSpParam.Replace(" ", "");
                        spParamLst = pData.wSpParam.Split(',');

                        foreach (string spParam in spParamLst) {
                            if (spParam.StartsWith("@pAgentCodeIn")) {
                                pApprovalAgentCodeIn = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                            else if (spParam.StartsWith("@pPassengerRidXML")) {
                                string _spParam = spParam.Replace("Record", "Record ");
                                _spParam = _spParam.Replace("wPassengerName", " wPassengerName ");
                                _spParam = _spParam.Replace("wIsWait", " wIsWait ");
                                _spParam = _spParam.Replace("@pPassengerRidXML=N'<DataSet>", "<DataSet>");
                                _spParam = _spParam.Replace("</DataSet>'", "</DataSet>");
                                pPDRidXML = _spParam;
                            }
                            else if (spParam.StartsWith("@pGuid")) {
                                pGuid = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                            else if (spParam.StartsWith("@pLangCd")) {
                                pLangCd = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                        }
                        ProcessAirTicketBooking_ReminderSMSCRM(pApprovalAgentCodeIn, pPDRidXML, pGuid, pLangCd);
                        break;
                    case "AIRTICKETBOOKINGWAITSMSCRM":
                        string pApprovAgentCodeIn = "";
                        string pRidXML = "";
                        pData.wSpParam = pData.wSpParam.Replace(" ", "");
                        spParamLst = pData.wSpParam.Split(',');

                        foreach (string spParam in spParamLst) {
                            if (spParam.StartsWith("@pAgentCodeIn")) {
                                pApprovAgentCodeIn = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                            else if (spParam.StartsWith("@pPassengerRidXML")) {
                                string _spParam = spParam.Replace("Record", "Record ");
                                _spParam = _spParam.Replace("wPassengerName", " wPassengerName ");
                                _spParam = _spParam.Replace("wIsWait", " wIsWait ");
                                _spParam = _spParam.Replace("@pPassengerRidXML=N'<DataSet>", "<DataSet>");
                                _spParam = _spParam.Replace("</DataSet>'", "</DataSet>");
                                pRidXML = _spParam;
                            }
                            else if (spParam.StartsWith("@pGuid")) {
                                pGuid = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                            else if (spParam.StartsWith("@pLangCd")) {
                                pLangCd = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                        }
                        ProcessAirTicketBookingWait_ReminderSMSCRM(pApprovAgentCodeIn, pRidXML, pGuid, pLangCd);
                        break;
                    case "HELIBOOKINGSMSCRM":
                        pData.wSpParam = pData.wSpParam.Replace(" ", "");
                        spParamLst = pData.wSpParam.Split(',');

                        foreach (string spParam in spParamLst) {
                            if (spParam.StartsWith("@pBookingRid")) {
                                pBookingRid = long.Parse(spParam.Substring(spParam.Replace("'", "").IndexOf("=") + 1));
                            }
                            else if (spParam.StartsWith("@pGuid")) {
                                pGuid = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                            else if (spParam.StartsWith("@pLangCd")) {
                                pLangCd = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                        }
                        ProcessHeliBookingSMSCRM(pBookingRid, pGuid, pLangCd);
                        break;
                    case "SHOWBOOKINGSMSCRM":
                        pData.wSpParam = pData.wSpParam.Replace(" ", "");
                        spParamLst = pData.wSpParam.Split(',');

                        foreach (string spParam in spParamLst) {
                            if (spParam.StartsWith("@pBookingRid")) {
                                pBookingRid = long.Parse(spParam.Substring(spParam.Replace("'", "").IndexOf("=") + 1));
                            }
                            else if (spParam.StartsWith("@pGuid")) {
                                pGuid = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                            else if (spParam.StartsWith("@pLangCd")) {
                                pLangCd = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                        }
                        ProcessShowBookingSMSCRM(pBookingRid, pGuid, pLangCd);
                        break;
                    case "PRIVATEPLANEBOOKINGSMSCRM":
                        string pPrivatePlaneAgentCodeIn = "";
                        string pPrivatePlaneBkRidXML = "";
                        pData.wSpParam = pData.wSpParam.Replace(" ", "");
                        spParamLst = pData.wSpParam.Split(',');

                        foreach (string spParam in spParamLst) {
                            if (spParam.StartsWith("@pAgentCodeIn")) {
                                pPrivatePlaneAgentCodeIn = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                            else if (spParam.StartsWith("@pBookingRidXML")) {
                                string _spParam = spParam.Replace("Record", "Record ");
                                _spParam = _spParam.Replace("@pBookingRidXML=N'<DataSet>", "<DataSet>");
                                _spParam = _spParam.Replace("</DataSet>'", "</DataSet>");
                                pPrivatePlaneBkRidXML = _spParam;
                            }
                            else if (spParam.StartsWith("@pGuid")) {
                                pGuid = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                            else if (spParam.StartsWith("@pLangCd")) {
                                pLangCd = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                        }
                        ProcessPrivatePlaneBooking_ReminderSMSCRM(pPrivatePlaneAgentCodeIn, pPrivatePlaneBkRidXML, pGuid, pLangCd);
                        break;
                    case "FERRYBOOKINGSMSCRM":
                        pData.wSpParam = pData.wSpParam.Replace(" ", "");
                        spParamLst = pData.wSpParam.Split(',');

                        foreach (string spParam in spParamLst) {
                            if (spParam.StartsWith("@pBookingRid")) {
                                pBookingRid = long.Parse(spParam.Substring(spParam.Replace("'", "").IndexOf("=") + 1));
                            }
                            else if (spParam.StartsWith("@pGuid")) {
                                pGuid = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                            else if (spParam.StartsWith("@pLangCd")) {
                                pLangCd = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                        }
                        ProcessFerryBookingSMSCRM(pBookingRid, pGuid, pLangCd);
                        break;
                    case "LEADINGBOOKINGSMSCRM":
                        pData.wSpParam = pData.wSpParam.Replace(" ", "");
                        spParamLst = pData.wSpParam.Split(',');

                        foreach (string spParam in spParamLst) {
                            if (spParam.StartsWith("@pBookingRid")) {
                                pBookingRid = long.Parse(spParam.Substring(spParam.Replace("'", "").IndexOf("=") + 1));
                            }
                            else if (spParam.StartsWith("@pGuid")) {
                                pGuid = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                            else if (spParam.StartsWith("@pLangCd")) {
                                pLangCd = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                        }
                        ProcessLeadingBookingSMSCRM(pBookingRid, pGuid, pLangCd);
                        break;
                    case "PICKUPDROPOFFBOOKINGSMSCRM":
                        pData.wSpParam = pData.wSpParam.Replace(" ", "");
                        spParamLst = pData.wSpParam.Split(',');

                        foreach (string spParam in spParamLst) {
                            if (spParam.StartsWith("@pBookingRid")) {
                                pBookingRid = long.Parse(spParam.Substring(spParam.Replace("'", "").IndexOf("=") + 1));
                            }
                            else if (spParam.StartsWith("@pGuid")) {
                                pGuid = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                            else if (spParam.StartsWith("@pLangCd")) {
                                pLangCd = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                        }
                        ProcessPickupDropOffBookingSMSCRM(pBookingRid, pGuid, pLangCd);
                        break;

                    case "TRAVELPACKAGEBOOKINGSMSCRM":
                        pData.wSpParam = pData.wSpParam.Replace(" ", "");
                        spParamLst = pData.wSpParam.Split(',');

                        foreach (string spParam in spParamLst) {
                            if (spParam.StartsWith("@pBookingRid")) {
                                pBookingRid = long.Parse(spParam.Substring(spParam.Replace("'", "").IndexOf("=") + 1));
                            }
                            else if (spParam.StartsWith("@pGuid")) {
                                pGuid = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                            else if (spParam.StartsWith("@pLangCd")) {
                                pLangCd = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                        }
                        ProcessTravelPackageBookingSMSCRM(pBookingRid, pGuid, pLangCd);
                        break;

                    case "TOURGUIDEBOOKINGSMSCRM":
                        pData.wSpParam = pData.wSpParam.Replace(" ", "");
                        spParamLst = pData.wSpParam.Split(',');

                        foreach (string spParam in spParamLst) {
                            if (spParam.StartsWith("@pBookingRid")) {
                                pBookingRid = long.Parse(spParam.Substring(spParam.Replace("'", "").IndexOf("=") + 1));
                            }
                            else if (spParam.StartsWith("@pGuid")) {
                                pGuid = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                            else if (spParam.StartsWith("@pLangCd")) {
                                pLangCd = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                        }
                        ProcessTourGuideBookingSMSCRM(pBookingRid, pGuid, pLangCd);
                        break;

                    case "SETMTHENDINFO":
                        pData.wSpParam = pData.wSpParam.Replace(" ", "");
                        spParamLst = pData.wSpParam.Split(',');

                        foreach (string spParam in spParamLst) {
                            if (spParam.StartsWith("@pYearMth")) {
                                _yearMth = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                        }

                        __info.SetQueProcsSalaryPDF(_yearMth, "");
                        break;
                    case "SALARYPDF":
                        pData.wSpParam = pData.wSpParam.Replace(" ", "");
                        spParamLst = pData.wSpParam.Split(',');

                        foreach (string spParam in spParamLst) {
                            if (spParam.StartsWith("@pYearMth")) {
                                _yearMth = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                            else if (spParam.StartsWith("@pAgentCodeIn")) {
                                _agentCodeIn = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                        }

                        LogUtil.Log(LogType.Info, "IN SALARYPDF CASE");

                        var _rtn = GenAgentSalaryPDF(_yearMth, _agentCodeIn);

                        if (_rtn) {
                            LogUtil.Log(LogType.Info, "SALARYPDF SUCCESS");

                            ProcessQueProcs(pData.RowID, ref pRtnBatchNo);
                        }
                        else {
                            LogUtil.Log(LogType.Fatal, "SALARYPDF SUCCESS");

                            __info.UpdateQueProcs(pData.RowID, "Generate Salary Statement Fail", "F");
                        }

                        break;
                    case "INACTIVEAGENTMDFOLLOW":
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            pAgentCodeIn = "";
                            DateTime pSMSDate = DateTime.MinValue;
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pAgentCodeIn")) {
                                    pAgentCodeIn = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            ProcessInactiveAgentMDFollowSMS(pAgentCodeIn);
                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }

                        __info.UpdateQueProcs(pData.RowID, "Success", "C");
                        break;
                    case "MDAGENTMDFOLLOWMOVEMENT":
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            pAgentCodeIn = "";
                            DateTime pSMSDate = DateTime.MinValue;
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pRowID")) {
                                    pRowID = Convert.ToInt64(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                }
                            }
                            ProcessMDAgentFollowMovementSMS(pRowID);
                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }

                        __info.UpdateQueProcs(pData.RowID, "Success", "C");
                        break;
                    case "MDAGENTIDENTITYBATCHUPDATE":
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            pAgentCodeIn = "";
                            DateTime pSMSDate = DateTime.MinValue;
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pRowID")) {
                                    pRowID = Convert.ToInt64(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                }
                            }
                            MDAGENTIDENTITYBATCHUPDATESMS(pRowID);
                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }

                        __info.UpdateQueProcs(pData.RowID, "Success", "C");
                        break;
                    case "IOUWARN_ONEDAYTOOVERDUESMS":
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            pRefNo = "";
                            DateTime pSMSDate = DateTime.MinValue;
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pRefNo")) {
                                    pRefNo = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            ProcessIOUWarnOneDayToOverdueSMS(pRefNo);
                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }

                        __info.UpdateQueProcs(pData.RowID, "Success", "C");
                        break;
                    case "ACCOUNTTYPE_UPV2SMS":
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            long pAgentAccountTypeTranV2Rid = 0;
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pAgentAccountTypeTranV2Rid")) {
                                    pAgentAccountTypeTranV2Rid = long.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                }
                            }
                            ProcessAccountTypeUpV2SMS(pAgentAccountTypeTranV2Rid, "ACCOUNTTYPE_UPV2SMS");
                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }

                        __info.UpdateQueProcs(pData.RowID, "Success", "C");
                        break;
                    case "ACCOUNTTYPE_NEARLYDOWNV2SMS":
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            long pAgentAccountTypeTranV2Rid = 0;
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pAgentAccountTypeTranV2Rid")) {
                                    pAgentAccountTypeTranV2Rid = long.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                }
                            }
                            ProcessAccountTypeNearlyDownV2SMS(pAgentAccountTypeTranV2Rid, "ACCOUNTTYPE_NEARLYDOWNV2SMS");
                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }

                        __info.UpdateQueProcs(pData.RowID, "Success", "C");
                        break;
                    case "INTRODUCEFOLLOWSTAFFSMS":
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            pAgentCodeIn = "";
                            string pTemplateType = "";
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pAgentCodeIn")) {
                                    pAgentCodeIn = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                                else if (spParam.StartsWith("@pTemplateType")) {
                                    pTemplateType = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            ProcessIntroduceFollowStaffSMS(pAgentCodeIn, pTemplateType);
                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }

                        __info.UpdateQueProcs(pData.RowID, "Success", "C");
                        break;
                    case "BIRTHDAY_REMIND_BOSSSMS":
                    case "BIRTHDAY_REMIND_MANAGESMS":
                    case "BIRTHDAY_REMIND_CLIENTSMS":
                        try {
                            //因為日期有空格 ,所以不能Replace pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            pData.wSpParam = pData.wSpParam.Trim();
                            spParamLst = pData.wSpParam.Split(',');
                            pAgentCodeIn = "";
                            DateTime _sendDateTime = DateTime.MinValue;
                            string _sendDateTimeStr = "";
                            string _procsType = pData.wProcsType;

                            foreach (string _spParam in spParamLst) {
                                if (_spParam.StartsWith("@pSendDateTime")) {
                                    _sendDateTimeStr = _spParam.Substring(_spParam.IndexOf("\'") + 1, _spParam.LastIndexOf("\'") - 1 - _spParam.IndexOf("\'"));
                                }
                                else if (_spParam.StartsWith("@pAgentCodeIn")) {
                                    pAgentCodeIn = _spParam.Substring(_spParam.IndexOf("\'") + 1, _spParam.LastIndexOf("\'") - 1 - _spParam.IndexOf("\'"));
                                }
                            }
                            _sendDateTime = Convert.ToDateTime(_sendDateTimeStr);
                            ProcessBirthDayRemindSMS(pAgentCodeIn, _sendDateTime, _procsType);

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        __info.UpdateQueProcs(pData.RowID, "Success", "C");
                        break;
                    case "CUSTWINLOSSOPENSMSCRM":
                        pData.wSpParam = pData.wSpParam.Replace(" ", "");
                        spParamLst = pData.wSpParam.Split(',');

                        foreach (string spParam in spParamLst) {
                            if (spParam.StartsWith("@pAgentCodeIn")) {
                                pAgentCodeIn = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                            else if (spParam.StartsWith("@pCompNo")) {
                                pCompNo = spParam.Substring(spParam.IndexOf("=") + 1);
                            }
                        }
                        ProcessCustwinlossOpenSMSCRM(pAgentCodeIn, pCompNo, pGuid, pLangCd);
                        break;
                    case "ROLLEX_WELCOMESMS":
                        pData.wSpParam = pData.wSpParam.Replace(" ", "");
                        spParamLst = pData.wSpParam.Split(',');

                        foreach (string spParam in spParamLst) {
                            if (spParam.StartsWith("@pAgentCodeIn")) {
                                pAgentCodeIn = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                        }
                        ProcessRollexWelcomeSMS(pAgentCodeIn);
                        break;
                    case "OPERATETABLEHISSMS":
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            pRefNo = "";
                            string _pIsShift = "";
                            DateTime pSMSDate = DateTime.MinValue;
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pRefNo")) {
                                    pRefNo = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                                else if (spParam.StartsWith("@pIsShift")) {
                                    _pIsShift = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            ProcessOperateTableHisSMS(pRefNo, _pIsShift);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "OPSTOTALWINLOSSROLLINGBYDATESMS":
                        try {
                            //因為日期有空格 ,所以不能Replace pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            pData.wSpParam = pData.wSpParam.Trim();
                            spParamLst = pData.wSpParam.Split(',');
                            OpsTotalWinLossRollingDateParamModel _param = new OpsTotalWinLossRollingDateParamModel();
                            string _type = "";
                            string _thisDayStartDateTimeStr = "";
                            string _thisDayEndDateTimeStr = "";

                            //@pThisDayStartDateTime = '2018-07-03', @pThisDayEndDateTime = '2018-07-04', @pType = 'ByDate'
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pThisDayStartDateTime")) {
                                    _thisDayStartDateTimeStr = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                                else if (spParam.StartsWith("@pThisDayEndDateTime")) {
                                    _thisDayEndDateTimeStr = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                                else if (spParam.StartsWith("@pType")) {
                                    _type = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            if (!string.IsNullOrEmpty(_thisDayStartDateTimeStr)) {
                                _param.wThisDayStartDateTime = Convert.ToDateTime(_thisDayStartDateTimeStr);
                            }
                            if (!string.IsNullOrEmpty(_thisDayEndDateTimeStr)) {
                                _param.wThisDayEndDateTime = Convert.ToDateTime(_thisDayEndDateTimeStr);
                            }

                            _param.wType = _type;
                            ProcessOpsTotalWinLossRollingByDateSMS(_param);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }

                        break;
                    case "TELEBET_WALLET_AGENT_ASSIGN_POINT_SMS"://2018-07-09 OP#20113 好E投錢包SMS  -> 電投戶口錢包  買點
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            string _RowIDStr = "";
                            long _RowID;
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pRowID")) {
                                    _RowIDStr = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            _RowID = Convert.ToInt64(_RowIDStr);
                            ProcessTelebetWalletAgentAssignPointSMS(_RowID);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "TELEBET_WALLET_CUST_FUND_OUT_SMS": //2018-07-09 OP#20113 好E投錢包SMS  -> 電投戶口錢包  客人退點
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            string _RowIDStr = "";
                            long _RowID;
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pRowID")) {
                                    _RowIDStr = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            _RowID = Convert.ToInt64(_RowIDStr);
                            ProcessTelebetWalletCustFundOutSMS(_RowID);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "SUNPEOPLEDAILYEASYBETSMS":
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            pAgentCodeIn = "";
                            DateTime pSMSDate = DateTime.MinValue;
                            string pSMSDateStr = "";
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pDate")) {
                                    pSMSDateStr = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            pSMSDate = Convert.ToDateTime(pSMSDateStr);
                            ProcessEasyBetDailySMS(pSMSDate);
                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }

                        __info.UpdateQueProcs(pData.RowID, "Success", "C");
                        break;
                    case "READYTO_OPSTOTALWINLOSSROLLINGBYDATESMS":
                        string _isBeginSMS = string.Empty;
                        ProcessReadyTo_OpsTotalWinLossRollingByDateSMS(pData.RowID, ref _isBeginSMS);
                        if (_isBeginSMS == "Y") {
                            QueueInfo.AddQueProcsDone(pData.RowID);//這裡才算真正的完成，才Add進去
                        }
                        break;
                    case "AGENTSPECIALCREATESMS":
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pAgentCodeIn")) {
                                    pAgentCodeIn = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            ProcessAgentSpecialCreateSMS(pAgentCodeIn);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");
                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "AGENTSPECIALCREATEREMINDSMS":
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            string pRemindAgentType = string.Empty;
                            string pRemindType = string.Empty;
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pAgentCodeIn")) {
                                    pAgentCodeIn = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                                else if (spParam.StartsWith("@pRemindAgentType")) {
                                    pRemindAgentType = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                                else if (spParam.StartsWith("@pRemindType")) {
                                    pRemindType = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            ProcessAgentSpecialCreateRemindSMS(pAgentCodeIn, pRemindAgentType, pRemindType);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");
                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;

                    case "MDMONITORLSTSMS":
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            pAgentCodeIn = "";
                            DateTime pSMSDate = DateTime.MinValue;
                            string pSMSDateStr = "";
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pDateTime")) {
                                    pSMSDateStr = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            pSMSDate = Convert.ToDateTime(pSMSDateStr);
                            ProcessMDMonitorLstSMS(pSMSDate);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");
                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "VIP_BIRTHDAY_BOSSSMS":
                    case "VIP_BIRTHDAY_MANAGESMS":
                    case "VIP_BIRTHDAY_CLIENTSMS":
                        try {
                            //因為日期有空格 ,所以不能Replace pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            pData.wSpParam = pData.wSpParam.Trim();
                            spParamLst = pData.wSpParam.Split(',');
                            DateTime _sendDateTime = DateTime.MinValue;
                            DateTime _birthDateTime = DateTime.MinValue;
                            string __birthDateStr = "";
                            string _sendDateTimeStr = "";
                            string _procsType = pData.wProcsType;

                            foreach (string _spParam in spParamLst) {
                                if (_spParam.StartsWith("@pBirthDate")) {
                                    __birthDateStr = _spParam.Substring(_spParam.IndexOf("\'") + 1, _spParam.LastIndexOf("\'") - 1 - _spParam.IndexOf("\'"));
                                }
                                else if (_spParam.StartsWith("@pSendDateTime")) {
                                    _sendDateTimeStr = _spParam.Substring(_spParam.IndexOf("\'") + 1, _spParam.LastIndexOf("\'") - 1 - _spParam.IndexOf("\'"));
                                }
                            }
                            _sendDateTime = Convert.ToDateTime(_sendDateTimeStr);
                            _birthDateTime = Convert.ToDateTime(__birthDateStr);

                            ProcessVIPBirthDayRemindSMS(_birthDateTime, _sendDateTime, _procsType);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "OP_TELEBET_MONITORING_SMS":
                        try {

                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            string _pOpStatus = string.Empty;
                            string _pOpRefNo = string.Empty;
                            string _pTelbCustomerID = string.Empty;
                            string _pTableName = string.Empty;
                            string _pSeatIDStr = string.Empty;
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pOpStatus")) {
                                    _pOpStatus = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                                else if (spParam.StartsWith("@pOpRefNo")) {
                                    _pOpRefNo = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                                else if (spParam.StartsWith("@pTelbCustomerID")) {
                                    _pTelbCustomerID = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                                else if (spParam.StartsWith("@pTableName")) {
                                    _pTableName = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                                else if (spParam.StartsWith("@pSeatID")) {
                                    _pSeatIDStr = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            ProcessOpTeleBetMonitoringSMS(_pOpStatus, _pOpRefNo, _pTelbCustomerID, _pTableName, Convert.ToInt32(_pSeatIDStr));
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "SCMV3_OP_TELEBET_MONITORING_SMS":
                        try {

                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            string _pOpStatus = string.Empty;
                            string _pOpRefNo = string.Empty;
                            string _pTelbCustomerID = string.Empty;
                            string _pTableName = string.Empty;
                            string _pSeatIDStr = string.Empty;
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pOpStatus")) {
                                    _pOpStatus = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                                else if (spParam.StartsWith("@pOpRefNo")) {
                                    _pOpRefNo = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                                else if (spParam.StartsWith("@pTelbCustomerID")) {
                                    _pTelbCustomerID = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                                else if (spParam.StartsWith("@pTableName")) {
                                    _pTableName = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                                else if (spParam.StartsWith("@pSeatID")) {
                                    _pSeatIDStr = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            ProcessOpTeleBetMonitoringSMS(_pOpStatus, _pOpRefNo, _pTelbCustomerID, _pTableName, Convert.ToInt32(_pSeatIDStr));
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "BDREMINDERFOLLOWSMS":
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            pAgentCodeIn = "";
                            DateTime pSMSDate = DateTime.MinValue;
                            int pDaysBeforeBD = 0;
                            string pSMSDateStr = "";
                            string pDaysBeforeBDStr = "";
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pCurDateTime")) {
                                    pSMSDateStr = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                                else if (spParam.StartsWith("@pDaysBeforeBD")) {
                                    pDaysBeforeBDStr = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            pSMSDate = Convert.ToDateTime(pSMSDateStr);
                            pDaysBeforeBD = Convert.ToInt32(pDaysBeforeBDStr);
                            ProcessBirthdayReminderFollowSMS(pSMSDate, pDaysBeforeBD);

                            __info.UpdateQueProcs(pData.RowID, "Success", "C");
                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "PURCHASEREMINDERSMSCRM":
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');

                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pRowID")) {
                                    pRowID = long.Parse(spParam.Substring(spParam.Replace("'", "").IndexOf("=") + 1));
                                }
                                else if (spParam.StartsWith("@pGuid")) {
                                    pGuid = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                                else if (spParam.StartsWith("@pLangCd")) {
                                    pLangCd = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            ProcessPurchaseReminderSMSCRM(pRowID, pGuid, pLangCd);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");
                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "HOLDSMS":
                        pData.wSpParam = pData.wSpParam.Replace(" ", "");
                        spParamLst = pData.wSpParam.Split(',');
                        string pHoldExpired = "N";
                        foreach (string spParam in spParamLst) {
                            if (spParam.StartsWith("@pTableRowID")) {
                                pRowID = long.Parse(spParam.Substring(spParam.Replace("'", "").IndexOf("=") + 1));
                            }
                            else if (spParam.StartsWith("@pIsExpired")) {
                                pHoldExpired = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                            }
                        }
                        if (pHoldExpired == "Y") {
                            ProcessExpiredHoldSMS(pRowID);
                        }
                        break;
                    case "SCMV3_START_TELEBETTING_SMS":
                        try {

                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            long _pCustomerRID = 0;
                            decimal _pCapitalAmt = 0;
                            string _pGunner = string.Empty;
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pCustomerRID")) {
                                    _pCustomerRID = long.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                }
                                else if (spParam.StartsWith("@pCapitalAmt")) {
                                    _pCapitalAmt = decimal.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                }
                                else if (spParam.StartsWith("@pGunner")) {
                                    _pGunner = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            ProcessSCMv3StartTeleBettingSMS(_pCustomerRID, _pCapitalAmt, _pGunner);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "SCMV3_TELB_NEWCUSTOMER_SMS":
                        try {

                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            long _pCustomerRID = 0;
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pCustomerRID")) {
                                    _pCustomerRID = long.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                }
                            }
                            ProcessSCMv3TelbNewCustomerSMS(_pCustomerRID);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "SCMV3_TELB_RESENDPW_SMS":
                        try {

                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            long _pCustomerRID = 0;
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pCustomerRID")) {
                                    _pCustomerRID = long.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                }
                            }
                            ProcessSCMv3TelbResendPasswordSMS(_pCustomerRID);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "SCMV3_TELB_RESETPW_SMS":
                        try {

                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            long _pCustomerRID = 0;
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pCustomerRID")) {
                                    _pCustomerRID = long.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                }
                            }
                            ProcessSCMv3TelbResetPasswordSMS(_pCustomerRID);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "SCMV3_TELB_AGENT_WEBPW_SMS":
                        try {

                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            pAgentCodeIn = "";
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pAgentCodeIn")) {
                                    pAgentCodeIn = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            ProcessSCMv3TelbAgentWebPasswordSMS(pAgentCodeIn);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "SCMV3_TELB_AGENT_RESET_WEBPW_SMS":
                        try {

                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            pAgentCodeIn = "";
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pAgentCodeIn")) {
                                    pAgentCodeIn = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            ProcessSCMv3TelbAgentResetWebPasswordSMS(pAgentCodeIn);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "SCMV3_TELB_EXIT_SMS":
                        try {

                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            long _pAdmissionID = 0;
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pAdmissionID")) {
                                    _pAdmissionID = long.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                }
                            }
                            ProcessSCMv3TelbExitSMS(_pAdmissionID);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "SCMV3_TELB_WALLET_AGENT_ASSIGN_POINT_SMS"://R#54742, OP#23490, [API+SP] 電投戶口錢包(好E投買點) 
                        try {

                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            long _RowID = 0;
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pRowID")) {
                                    _RowID = long.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                }
                            }
                            ProcessSCMv3TelebetWalletAgentAssignPointSMS(_RowID);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "SCMV3_TELB_WALLET_CUST_FUND_OUT_SMS"://R#54743, OP#23490, [API+SP] 電投戶口至代理錢包
                        try {

                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            long _RowID = 0;
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pRowID")) {
                                    _RowID = long.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                }
                            }
                            ProcessSCMv3TelebetWalletCustFundOutSMS(_RowID);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "SCMV3_TELB_FUND_IN_FROM_EASYBET_SMS"://R#54744, OP#23490, [API+SP] 好E投錢包至電投賬戶（E城）
                        try {

                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            long _RowID = 0;
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pRowID")) {
                                    _RowID = long.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                }
                            }
                            ProcessSCMv3TelebetFundInFromEasyBetSMS(_RowID);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "SCMV3_TELB_AGENT_DAILY_SUM_SMS"://R#52773, OP#23490, 每日電投總結(代理戶口)（E城）
                        try {

                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pDate")) {
                                    pDate = DateTime.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                }
                                else if (spParam.StartsWith("@pAgentCodeIn")) {
                                    _agentCodeIn = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            ProcessSCMv3TelbAgentDailySumSMS(_agentCodeIn, pDate);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "SCMV3_TELEBET_EXCHANGE": // R#55392, OP#19874  ExchangeData加上Queue處理發SMS    
                        try {
                            ProcessQueProcs(pData.RowID, ref pRtnBatchNo);
                            ProcessSendExchangeSMS(pRtnBatchNo);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "MTB_TELEBET_EXCHANGE":
                        try {
                            ProcessQueProcs(pData.RowID, ref pRtnBatchNo);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "SCMV3_EASYBET_AGENT_DAILY_SMS"://R#54663,OP#23490, 好E投戶口日結(代理戶口)（E城）
                        try {

                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pDate")) {
                                    pDate = DateTime.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                }
                                else if (spParam.StartsWith("@pAgentCodeIn")) {
                                    _agentCodeIn = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            ProcessSCMv3EasyBetAgentDailySMS(_agentCodeIn, pDate);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "SCMV3_TELB_DATA_MONITORING_SMS":
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            long _RowID = 0;
                            string _location = "";
                            string _isAddCapital = "N";
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pCustWinLossTranRID")) {
                                    _RowID = long.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                }
                                else if (spParam.StartsWith("@pLocation")) {
                                    _location = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                                else if (spParam.StartsWith("@pIsAddCapital")) {
                                    _isAddCapital = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            ProcessSCMV3CustWinLossSMS(_RowID, _location, _isAddCapital, ref pMsg);
                            if (pMsg == "OK")
                                __info.UpdateQueProcs(pData.RowID, "Success", "C");
                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "DEPTRESPROOM_CL2SMS":
                    case "DEPTRESPROOM_CL3SMS":
                    case "DEPTRESPROOM_CSAHCSMS":
                        try {
                            //因為日期有空格 ,所以不能Replace pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            pData.wSpParam = pData.wSpParam.Trim();
                            spParamLst = pData.wSpParam.Split(',');
                            DateTime _sendDateTime = DateTime.MinValue;
                            string _sendDateTimeStr = "";
                            string _procsType = pData.wProcsType;

                            foreach (string _spParam in spParamLst) {
                                if (_spParam.StartsWith("@pDeptRespRoomRid")) {
                                    pRowID = long.Parse(_spParam.Substring(_spParam.Replace("'", "").IndexOf("=") + 1));
                                }
                                else if (_spParam.StartsWith("@pSendDateTime")) {
                                    _sendDateTimeStr = _spParam.Substring(_spParam.IndexOf("\'") + 1, _spParam.LastIndexOf("\'") - 1 - _spParam.IndexOf("\'"));
                                }
                            }
                            _sendDateTime = Convert.ToDateTime(_sendDateTimeStr);

                            ProcessDeptrespRoomSMSCRM(pRowID, _sendDateTime, _procsType);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "SCMV3_EASYBET_SUNPEOPLE_DAILY_SMS"://R#55694,OP#23490,[SP] 好E投戶口日結 SMS (SUNPEOPLE)（E城）
                        try {

                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pDate")) {
                                    pDate = DateTime.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                }
                            }
                            ProcessSCMv3EasyBetSunPeopleDailySMS(pDate);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "AGENT_ACCOUNT_UPDATE"://
                        try {

                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pAgentCodeIn")) {
                                    _agentCodeIn = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            ProcessAgentAccountUpdateSMS(_agentCodeIn, ref pMsg);
                            if (pMsg == "OK")
                                __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "SCMV3_SUNPEOPLE_EASYBET_ASSIGN_POINT_SMS"://R#54742, OP#23490, [API+SP] 電投戶口錢包(好E投買點) 
                        try {

                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            long _RowID = 0;
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pRowID")) {
                                    _RowID = long.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                }
                            }
                            ProcessSCMv3SunPeopleEasyBetAssignPointSMS(_RowID);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "SCMV3_SUNPEOPLE_EASYBET_FUND_OUT_SMS"://R#54742, OP#23490, [API+SP] 電投戶口錢包(好E投退點) 
                        try {

                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            long _RowID = 0;
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pRowID")) {
                                    _RowID = long.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                }
                            }
                            ProcessSCMv3SunPeopleEasyBetFundOutSMS(_RowID);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "SCMV3_TELEBET_CHANGE_ZONE_SMS"://R#55695, OP#23490, 轉場的入場/離場SMS
                        try {

                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');

                            string _pStatus = string.Empty;
                            string _pTableName = string.Empty;
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pRowID")) {
                                    pRowID = long.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                }
                                else if (spParam.StartsWith("@pStatus")) {
                                    _pStatus = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                                else if (spParam.StartsWith("@pTableName")) {
                                    _pTableName = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            ProcessSCMv3TelebetChangeZoneSMS(pRowID, _pStatus, _pTableName);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "SCMV3_MORE_THAN_EIGHT_MILLION_DAILY_SMS"://R#57609,OP#27408,聯盟E城客上大於800萬日結SMS
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            string _pTranType = string.Empty;
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pDate")) {
                                    pDate = DateTime.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                }
                                else if (spParam.StartsWith("@pTranType")) {
                                    _pTranType = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            ProcessSCMv3MoreThanEightMillionDailySMS(pDate, _pTranType);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "POKER_ACTIONSHIFTCUT_PROCESS"://Poker Shiftcut
                        try {

                            string pCageCodeIn = "";
                            int pMainCompNo = 10;
                            int? pErrorCode = 0;

                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pPokerShiftDate")) {
                                    pDate = DateTime.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                }
                                if (spParam.StartsWith("@pMainCompNo")) {
                                    pMainCompNo = Convert.ToInt32(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                }
                                if (spParam.StartsWith("@pCageCodeIn")) {
                                    pCageCodeIn = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            ProcessProcessPokerShiftCut(pDate, pMainCompNo, pCageCodeIn, ref pErrorCode, ref pMsg);
                            if (pMsg == "OK")
                                __info.UpdateQueProcs(pData.RowID, "Success", "C"); ;
                            //    __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "AGENTPROFILECREDITSET_SMS"://R#57609,OP#27408,聯盟E城客上大於800萬日結SMS
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');

                            string _pCreditStatus = string.Empty;
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pRowID")) {
                                    pRowID = long.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                }
                                else if (spParam.StartsWith("@pCreditStatus")) {
                                    _pCreditStatus = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            ProcessAgentProfileCreditSetSMS(pRowID, _pCreditStatus);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "AGENTPROFILECONDITIONSET_MARKERRETURNDAY_SMS"://R#57609,OP#27408,聯盟E城客上大於800萬日結SMS
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');

                            int _pFromMarkerReturnDay = 0;
                            int _pToMarkerReturnDay = 0;
                            string _pYearMth = string.Empty;
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pRowID")) {
                                    pRowID = long.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                }
                                else if (spParam.StartsWith("@pFromMarkerReturnDay")) {
                                    _pFromMarkerReturnDay = int.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                }
                                else if (spParam.StartsWith("@pToMarkerReturnDay")) {
                                    _pToMarkerReturnDay = int.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                }
                                else if (spParam.StartsWith("@pYearMth")) {
                                    _pYearMth = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            ProcessAgentProfileConditionSetMarkerReturnDaySMS(pRowID, _pFromMarkerReturnDay, _pToMarkerReturnDay, _pYearMth);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "SMSIOUFOROVEROUTSTANDINGHALF":
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            int beginIndex;
                            string pGuidStr = null;
                            string pIsSpecialStr = null;
                            foreach (string spParam in spParamLst) {
                                beginIndex = spParam.IndexOf("\'");
                                if (spParam.StartsWith("@pGuid")) {
                                    pGuidStr = spParam.Substring(beginIndex + 1, spParam.LastIndexOf("\'") - 1 - beginIndex);
                                }
                                else if (spParam.StartsWith("@pIsSpecial")) {
                                    pIsSpecialStr = spParam.Substring(beginIndex + 1, spParam.LastIndexOf("\'") - 1 - beginIndex);
                                }
                            }
                            int? errCode = 0;
                            string errMsg = string.Empty;
                            __info.SetSMSQueProcsIOUForOverOutstandingHalf(pGuidStr, pIsSpecialStr == null ? (bool?)null : (pIsSpecialStr.Equals("1") ? true : false), ref errCode, ref errMsg);
                            if (errCode != 0) {
                                throw new Exception(string.Format("{0}: {1}", errCode, errMsg));
                            }
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");
                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "AGENTACCOUNTTYPE_G_SMS"://R#63450,OP#31167,[新會籍] 尊悅客戶升級/降級時需發SMS
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');

                            string _pIsSendVIPFollow = string.Empty;
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pRowID")) {
                                    pRowID = long.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                }
                                else if (spParam.StartsWith("@pIsSendVIPFollow")) {
                                    _pIsSendVIPFollow = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            ProcessAgentAccountType_GSMS(pRowID, _pIsSendVIPFollow);
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "CHECK_IF_NEED_CHECKIN_REMIND_COMP":
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            pAgentCodeIn = string.Empty;
                            string _pRollTranNo = string.Empty;
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pAgentCodeIn")) {
                                    pAgentCodeIn = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                                else if (spParam.StartsWith("@pRollTranNo")) {
                                    _pRollTranNo = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            int? _errCode = 0;
                            string _errMsg = string.Empty;
                            __info.CheckIfNeedCheckInRemindComp(pAgentCodeIn, _pRollTranNo, ref _errCode, ref _errMsg);
                            if (_errCode != 0) {
                                throw new Exception(string.Format("{0}: {1}", _errCode, _errMsg));
                            }
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");
                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;


                    case "SMSPITTRAN_10MLOSS":
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            int beginIndex;
                            string pRowIDStr = null;
                            string pUUIDStr = null;
                            foreach (string spParam in spParamLst) {
                                beginIndex = spParam.IndexOf("\'");
                                if (spParam.StartsWith("@pRowID")) {
                                    pRowIDStr = spParam.Substring(beginIndex + 1, spParam.LastIndexOf("\'") - 1 - beginIndex);
                                }
                                else if (spParam.StartsWith("@pUUID")) {
                                    pUUIDStr = spParam.Substring(beginIndex + 1, spParam.LastIndexOf("\'") - 1 - beginIndex);
                                }
                            }
                            int? errCode = 0;
                            string errMsg = string.Empty;
                            long rowID;
                            if (!string.IsNullOrEmpty(pRowIDStr)) {
                                long.TryParse(pRowIDStr, out rowID);
                            }
                            else {
                                rowID = 0;
                            }
                            __info.SetSMSQueProcsPitTran10MLoss(rowID, pUUIDStr, ref errCode, ref errMsg);
                            if (errCode != 0) {
                                throw new Exception(string.Format("{0}: {1}", errCode, errMsg));
                            }
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");
                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "OPERATE_CUST_WIN_DOUBLE_SMS":
                        try {
                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');
                            pRefNo = "";
                            DateTime pSMSDate = DateTime.MinValue;
                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pRefNo")) {
                                    pRefNo = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }
                            int? _errCode = 0;
                            string _errMsg = string.Empty;
                            __info.SetOperateCustWinDoubleSMS(pRefNo, ref _errCode, ref _errMsg);
                            if (_errCode != 0) {
                                throw new Exception(string.Format("{0}: {1}", _errCode, _errMsg));
                            }
                            __info.UpdateQueProcs(pData.RowID, "Success", "C");

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "PREFERENCE_AGENTPREFERENCEDTL_PROCESS"://PREFERENCE AGENTPREFERENCEDTL
                        try {


                            string pProcessCode = "";

                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');

                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pAgentCodeIn")) {
                                    pAgentCodeIn = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                                if (spParam.StartsWith("@pProcessCode")) {
                                    pProcessCode = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }


                            int? _errCode = 0;
                            ProcessAgentPreferenceDtl(pAgentCodeIn, pProcessCode, ref _errCode, ref pMsg);
                            if (pMsg == "OK")
                                __info.UpdateQueProcs(pData.RowID, "Success", "C"); ;

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "CF_AGENT_UPDATE":
                        try {
                            int? _errCode = 0;
                            string _errMsg = "";
                            long _AccountInfoApplicationRid = 0;

                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');

                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pAccountInfoApplicationRid")) {
                                    _AccountInfoApplicationRid = long.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));

                                    ProcessCFAgent(_AccountInfoApplicationRid, ref _errCode, ref _errMsg);
                                }
                            }

                            if (_errMsg == "") {
                                __info.UpdateQueProcs(pData.RowID, "Success", "C"); ;
                            }
                            else {
                                __info.UpdateQueProcs(pData.RowID, pMsg, "F"); ;
                            }

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "CF_AGENT_CHIPINT":
                        try {
                            int? _errCode = 0;
                            string _errMsg = "";
                            long _rebateApplicationRid = 0;

                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');

                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pRebateApplicationRid")) {
                                    _rebateApplicationRid = long.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));

                                    ProcessCFAgentChipInt(_rebateApplicationRid, ref _errCode, ref _errMsg);
                                }
                            }

                            if (_errMsg == "") {
                                __info.UpdateQueProcs(pData.RowID, "Success", "C");
                            }
                            else {
                                __info.UpdateQueProcs(pData.RowID, pMsg, "F");
                            }

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "SF_LOGOUT":
                        try {
                            int? _errCode = 0;
                            string _errMsg = "";
                            string _DialCode = "";
                            string _Tel = "";
                            string _AppType = "";

                            pData.wSpParam = pData.wSpParam.Replace(" ", "");
                            spParamLst = pData.wSpParam.Split(',');

                            foreach (string spParam in spParamLst) {
                                if (spParam.StartsWith("@pDialCode")) {
                                    _DialCode = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                                if (spParam.StartsWith("@pTel")) {
                                    _Tel = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                                if (spParam.StartsWith("@pAppType")) {
                                    _AppType = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                }
                            }

                            ProcessSFLogout(_DialCode, _Tel, _AppType, ref _errCode, ref _errMsg);
                            if (_errMsg == "") {
                                __info.UpdateQueProcs(pData.RowID, "Success", "C"); ;
                            }
                            else {
                                __info.UpdateQueProcs(pData.RowID, pMsg, "F");
                            }

                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "LDAP_AD_CHECK":
                        try {
                            int? _errCode = 0;
                            string _errMsg = "";
                            ProcessLDAP_ADCheck(ref _errCode, ref _errMsg);
                            if (_errMsg == "" || _errMsg == "OK") {
                                ProcessLimoLDAP_ADCheck(ref _errCode, ref _errMsg);
                                if (_errMsg == "" || _errMsg == "OK") {
                                    __info.UpdateQueProcs(pData.RowID, "Success", "C");
                                }
                                else {
                                    __info.UpdateQueProcs(pData.RowID, _errMsg, "F");
                                }
                            }
                            else {
                                __info.UpdateQueProcs(pData.RowID, _errMsg, "F");
                            }
                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                    case "FCM":
                        try {
                            int? _errCode = 0;
                            string _errMsg = "";
                            string _response = "";
                            FCMModel fcmData = JsonConvert.DeserializeObject<FCMModel>(pData.wSpParam);

                            ProcessFCM(fcmData, ref _errCode, ref _errMsg, ref _response);
                            if (_errMsg == "" || _errMsg == "OK") {
                                if (_errMsg == "" || _errMsg == "OK") {
                                    __info.UpdateQueProcs(pData.RowID, _response, "C");
                                }
                                else {
                                    __info.UpdateQueProcs(pData.RowID, _errMsg, "F");
                                }
                            }
                            else {
                                __info.UpdateQueProcs(pData.RowID, _errMsg, "F");
                            }
                        }
                        catch (Exception _ex) {
                            __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_ex), "F");
                        }
                        break;
                }
            }
            else {
                bool _isSuccess = false;
                bool _isNeedUpdateQueProcs = true;//默認需要update eQueProcs
                Exception _errorException = null;

                while (_retryIndex <= _retryCount && _isSuccess == false) {
                    if (_retryIndex > 1) {
                        Thread.Sleep(_delayTime);
                    }

                    switch (pData.wProcsType) {
                        case "ZONEDAYCUTOFF":
                            try {
                                //因為日期有空格 ,所以不能Replace pData.wSpParam = pData.wSpParam.Replace(" ", "");
                                pData.wSpParam = pData.wSpParam.Trim();
                                spParamLst = pData.wSpParam.Split(',');
                                string pZoneCd = string.Empty;
                                string pSettleMonth = string.Empty;
                                string pSettleDay = string.Empty;
                                DateTime pCageStartTime = DateTime.MinValue;

                                foreach (string spParam in spParamLst) {
                                    if (spParam.StartsWith("@pZoneCd")) {
                                        pZoneCd = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                    }
                                    else if (spParam.StartsWith("@pSettleMonth")) {
                                        pSettleMonth = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                    }
                                    else if (spParam.StartsWith("@pSettleDay")) {
                                        pSettleDay = spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'"));
                                    }
                                    else if (spParam.StartsWith("@pCageStartTime")) {
                                        pCageStartTime = DateTime.Parse(spParam.Substring(spParam.IndexOf("\'") + 1, spParam.LastIndexOf("\'") - 1 - spParam.IndexOf("\'")));
                                    }
                                }

                                ProcessZoneDayCutOff(pZoneCd, pSettleMonth, pSettleDay, pCageStartTime);
                                _isSuccess = true;
                            }
                            catch (Exception _ex) {
                                _errorException = _ex;
                            }
                            break;
                        case "RECAL_CHIPTRAN_FOR_INT"://OP#38520,凍結存款現金回贈處理
                            _isNeedUpdateQueProcs = false; //這個不需要update QueProcs，因為ProcessQueProcs這個Function裡面已經有處理了
                            try {
                                ProcessQueProcs(pData.RowID, ref pRtnBatchNo);
                                _isSuccess = true;
                            }
                            catch (Exception _ex) {
                                _errorException = _ex;
                            }
                            break;
                    }

                    _retryIndex++;
                }

                if (_isNeedUpdateQueProcs) {
                    if (_isSuccess) {
                        __info.UpdateQueProcs(pData.RowID, "Success", "C");
                    }
                    else if (_errorException != null) {//沒error就不update了
                        __info.UpdateQueProcs(pData.RowID, LogUtil.GetExceptionMsg(_errorException));
                    }
                }
            }
        }

        private void CallAllApi(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pIsFind) return;

            CallApi_Sms_Internal(pData, ref pIsFind);
            if (pIsFind) return;

            CallApi_Sms_UO(pData, ref pIsFind);
            if (pIsFind) return;

            CallApi_Sms_SunPeople(pData, ref pIsFind);
            if (pIsFind) return;

            CallApi_Sms_SunSMS(pData, ref pIsFind);
            if (pIsFind) return;

            CallApi_CRM(pData, ref pIsFind);
            if (pIsFind) return;

            CallApi_MD_Trip_SMS(pData, ref pIsFind);
            if (pIsFind) return;

            CallApi_ApiLogDbJob(pData, ref pIsFind);
            if (pIsFind) return;

            CallApi_CaliApi(pData, ref pIsFind);
            if (pIsFind) return;

            CallApi_UOApp(pData, ref pIsFind);
            if (pIsFind) return;

            CallApi_BTM(pData, ref pIsFind);
            if (pIsFind) return;

            CallApi_BNU(pData, ref pIsFind);
            if (pIsFind) return;

            CallApi_SmartApi(pData, ref pIsFind);
            if (pIsFind) return;

            CallApi_Suncity(pData, ref pIsFind);
            if (pIsFind) return;

            CallApi_Other(pData, ref pIsFind);
            if (pIsFind) return;

            CallApi_Sofitel_FxRate(pData, ref pIsFind);
            if (pIsFind) return;
        }

        private void CallApi_Sms_UO(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pData.wApiName == ENUM_API_NAME.sms.ToString()) {
                pIsFind = true;
                ProcessSMS(pData);
            }
        }

        private void CallApi_Sms_Internal(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pData.wApiName == ENUM_API_NAME.sms_internal.ToString()) {
                pIsFind = true;
                ProcessInternalSMS(pData);
            }
        }

        private void CallApi_Sms_SunPeople(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pData.wApiName == ENUM_API_NAME.sms_sunpeople.ToString()) {
                pIsFind = true;
                ProcessSunPeopleSMS(pData);
            }
            else if (pData.wApiName == ENUM_API_NAME.OpsTotalWinLossRollingToOpsMan.ToString() || pData.wApiName == ENUM_API_NAME.AgentStatusChangeSMS.ToString() ||
                       pData.wApiName == ENUM_API_NAME.OpTeleBetMonitoringSMSToOpsMan.ToString() || pData.wApiName == ENUM_API_NAME.OperateCustWinDoubleSMSToOpsMan.ToString()) {
                pIsFind = true;
                ProcessSunPeopleSMSWithOutSMSDtl(pData);
            }
        }


        private void CallApi_Sms_SunSMS(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pData.wApiName == ENUM_API_NAME.sms_sunsms.ToString()) {
                pIsFind = true;
                ProcessSunSMS(pData);
            }
        }

        private void CallApi_CRM(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pData.wSrc == "MARY") {
                pIsFind = true;
                ProcessCRM(pData);
            }
        }

        private void CallApi_MD_Trip_SMS(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pData.wSrc == "MARY") {
                pIsFind = true;
                ProcessSunPeopleSMS(pData);
            }
        }

        private void CallApi_CRM_Trip(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pData.wQueueType == "CRM_TRIP") {
                pIsFind = true;
                ProcessCRMTrip(pData);
            }
        }

        private void CallApi_UOApp(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pData.wSrc.StartsWith("UOApps") || pData.wApiName.StartsWith("UOApp")) {
                pIsFind = true;
                ProcessUOApp(pData);
            }
        }

        private void CallApi_SUNApp(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pData.wSrc.StartsWith("SUNApps") || pData.wApiName.StartsWith("SUNApp")) {
                pIsFind = true;
                ProcessSUNApp(pData);
            }
        }

        private void CallApi_BTM(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pData.wApiName.StartsWith("BTM")) {
                pIsFind = true;
                ProcessBTM(pData);
            }
        }

        private void CallApi_BNU(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pData.wApiName.StartsWith("BNU")) {
                pIsFind = true;
                ProcessBNU(pData);
            }
        }

        private void CallApi_SmartApi(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pData.wApiName.StartsWith("SMART_API_")) {
                pIsFind = true;
                ProcessSmartApi(pData);
            }
        }

        private void CallApi_Suncity(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pData.wApiName == "SunCity") {
                pIsFind = true;
                ProcessSuncity(pData);
            }
        }

        private void CallApi_Centroid(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pData.wSrc == "MARY" || pData.wSrc == "SUNCITY") {
                pIsFind = true;
                ProcessCentroidApi(pData);
            }
        }
        private void CallApi_TG(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pData.wSrc == "MARY") {
                pIsFind = true;
                ProcessTG(pData);
            }
        }

        private void CallApi_Sofitel_FxRate(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pData.wApiName.StartsWith("SOFITEL_FXRATE")) {
                pIsFind = true;
                ProcessSofitelFxRate(pData);
            }
        }

        private void CallApi_Lucky_Draw(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pData.wApiName.StartsWith("LUCKY_DRAW")) {
                pIsFind = true;
                ProcessLuckyDraw(pData);
            }
        }

        private void CallApi_SyncOpSettle(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pData.wSrc == "SYNC") {
                pIsFind = true;
                ProcessSyncOpSettle(pData);
            }
        }

        private void CallApi_SUNPBX(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pData.wApiName.StartsWith("SUNPBX")) {
                pIsFind = true;
                ProcessSUNPBX(pData);
            }
        }

        private void CallApi_NotifyUrl(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pData.wApiName.StartsWith("NotifyUrl")) {
                pIsFind = true;
                ProcessNotifyUrl(pData);
            }
        }

        private void CallApi_SMS_SC(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pData.wApiName.StartsWith("SMS_SC")) {
                pIsFind = true;
                ProcessSMS_SC(pData);
            }
        }

        private void CallApi_SUN_POKER(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pData.wApiName.StartsWith("SUN_POKER")) {
                pIsFind = true;
                ProcessSUN_POKER(pData);
            }
        }

        private void CallApi_Other(GetApiLogQueueResult pData, ref bool pIsFind) {
            //var excludeApi = new string[] { ENUM_API_NAME.sms_internal.ToString(), ENUM_API_NAME.sms.ToString() };
            //var excludeSrc = new string[] { "CRM", "DBJOB", "SunCity" };
            //if (!excludeApi.Contains(pData.wApiName) && !excludeSrc.Contains(pData.wSrc) && !pData.wSrc.StartsWith("UOApps") && !pData.wApiName.StartsWith("UOApp")
            //    && !pData.wApiName.StartsWith("BTM") && !pData.wApiName.StartsWith("SMART_API_") && !pData.wApiName.StartsWith("CALI_API_")) {
            //    pIsFind = true;
            //    ProcessOther(pData);
            //}
            if (pData.wApiName == ENUM_API_NAME.insertMAgent.ToString()) {
                pIsFind = true;
                ProcessOtherInsertMAgent(pData);
            }
            else if (pData.wApiName == ENUM_API_NAME.updateMAgent.ToString()) {
                pIsFind = true;
                ProcessOtherUpdateMAgent(pData);
            }
            // update Agent Acount Type (CRM)
            else if (pData.wApiName == ENUM_API_NAME.updateAccountType.ToString()) {
                pIsFind = true;
                ProcessOtherUpdateAccountType(pData);
            }
            // update Agent Photo (CRM)
            else if (pData.wApiName == ENUM_API_NAME.insertAgentPhoto.ToString() || pData.wApiName == ENUM_API_NAME.updateAgentPhoto.ToString()) {
                pIsFind = true;
                ProcessOtherAgentPhoto(pData);
            }
            // update Credit (CRM)
            else if (pData.wApiName == ENUM_API_NAME.updateCreditTranShare.ToString()) {
                pIsFind = true;
                ProcessOtherUpdateCreditTranShare(pData);
            }
            // Update Expense (CRM) (即出)
            else if (pData.wApiName == ENUM_API_NAME.updateExpense.ToString()) {
                pIsFind = true;
                ProcessOtherUpdateExpense(pData);
            }
            // update Member Card (CRM)
            else if (pData.wApiName == ENUM_API_NAME.updateMemberCard.ToString()) {
                pIsFind = true;
                ProcessOtherUpdateMemberCard(pData);
            }
            // Rolling For Potential Agent (CRM)
            else if (pData.wApiName == ENUM_API_NAME.rollPotentialAgent.ToString()) {
                pIsFind = true;
                ProcessOtherRollPotentialAgent(pData);
            }
            // update Rollex - Foreign Expense Type (Get From CRM)
            else if (pData.wApiName == ENUM_API_NAME.updateForeignExpType_FromCRM.ToString()) {
                pIsFind = true;
                ProcessOtherUpdateForeignExpType_FromCRM(pData);
            }
            else if (pData.wApiName == ENUM_API_NAME.member_cash_deposit.ToString()) {
                pIsFind = true;
                ProcessOtherMemberCashDeposit(pData);
            }
            else if (pData.wApiName == ENUM_API_NAME.OP_PUSH_NOTIFICATION.ToString()) {
                pIsFind = true;
                ProcessOtherOPPUSHNOTIFICATION(pData);
            }
            else {
                pIsFind = true;
                ProcessRestApi(pData);
            }
        }

        private void CallApi_MaryOther(GetApiLogQueueResult pData, ref bool pIsFind) {
            pIsFind = true;
            ProcessMaryOtherApi(pData);
        }

        private void CallApi_ApiLogDbJob(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pData.wApiName == ENUM_API_NAME.RollTranInOut.ToString() || pData.wApiName == ENUM_API_NAME.RollTranInOut_Assist.ToString()) {
                pIsFind = true;
                ProcessRollTranInOut(pData);
            }
        }

        private void CallApi_CaliApi(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pData.wApiName.Contains(ENUM_API_NAME.CALI_API_Agent.ToString())) {
                pIsFind = true;
                ProcessCaliApiAgent(pData);
            }
            else if (pData.wApiName.Contains(ENUM_API_NAME.CALI_API_CustomerPhoto.ToString())) {
                //sync customerPhoto
                pIsFind = true;
                ProcessCaliApiCustomerPhoto(pData);
            }
            else if (pData.wApiName.Contains(ENUM_API_NAME.CALI_API_Customer.ToString())) {//CALI_API_Customer_SPA
                //sync Customer
                pIsFind = true;
                ProcessCaliApiCustomer(pData);
                //end sync customer
            }
            else if (pData.wApiName.Contains(ENUM_API_NAME.CALI_API_CapitalTran.ToString())) {
                //CapitalTran
                pIsFind = true;
                ProcessCaliApiCapitalTran(pData);
            }
            else if (pData.wApiName.Contains(ENUM_API_NAME.CALI_API_ChipTran.ToString())) {
                //ChipTran
                pIsFind = true;
                ProcessCaliApiChipTran(pData);
            }
            else if (pData.wApiName.Contains(ENUM_API_NAME.CALI_API_CustWinLossTran.ToString())) {
                //CustWinLossTran
                pIsFind = true;
                ProcessCaliApiCustWinLossTran(pData);
            }
            else if (pData.wApiName.Contains(ENUM_API_NAME.CALI_API_CompShift.ToString())) {
                //CompShift
                pIsFind = true;
                ProcessCaliApiCompShift(pData);
            }
            else if (pData.wApiName.Contains(ENUM_API_NAME.CALI_API_SettlePeriod.ToString())) {
                //SettlePeriod
                pIsFind = true;
                ProcessCaliApiSettlePeriod(pData);
            }
            else if (pData.wApiName.Contains(ENUM_API_NAME.CALI_API_Expense.ToString())) {
                //Expense
                pIsFind = true;
                ProcessCaliApiExpense(pData);
            }
            else if (pData.wApiName.Contains(ENUM_API_NAME.CALI_API_ExpTran.ToString())) {
                //ExpTran
                pIsFind = true;
                ProcessCaliApiExpTran(pData);
            }
            else if (pData.wApiName.Contains(ENUM_API_NAME.CALI_API_RollTranDtl.ToString())) {
                //RollTranDtl
                pIsFind = true;
                ProcessCaliApiRollTranDtl(pData);
            }
            else if (pData.wApiName.Contains(ENUM_API_NAME.CALI_API_PlaceShift.ToString())) {
                //PlaceShift
                pIsFind = true;
                ProcessCaliApiPlaceShift(pData);
            }
            else if (pData.wApiName.Contains(ENUM_API_NAME.CALI_API_RollTran.ToString())) {
                //RollTran
                pIsFind = true;
                ProcessCaliApiRollTran(pData);
            }
            else if (pData.wApiName.Contains(ENUM_API_NAME.CALI_API_IOUTran.ToString())) {
                //IOUTran
                pIsFind = true;
                ProcessCaliApiIOUTran(pData);
            }
            else if (pData.wApiName.Contains(ENUM_API_NAME.CALI_API_SpecialIOUTran.ToString())) {
                //SpecialIOUTran
                pIsFind = true;
                ProcessCaliApiSpecialIOUTran(pData);
            }
        }

        private void CallApi_SUNERP_API(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pData.wApiName.Contains(ENUM_API_NAME.SUNERP_API_FundInBPlayInfo.ToString())) {
                pIsFind = true;
                ProcssFundInBPlayInfo(pData);
            }
            else if (pData.wApiName.Contains(ENUM_API_NAME.SUNERP_API_SCMv3_ResetPassword.ToString())) {
                pIsFind = true;
                ProcessApiSUNERPSCMv3ResetPassword(pData);
            }
        }


        private void CallApi_OpsMan(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pData.wSrc == "MARY") {
                pIsFind = true;
                ProcessOpsManSMS(pData);
            }
        }

        private void CallApi_V2Article(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pData.wSrc == "MARY") {
                pIsFind = true;
                ProcessV2ArticleSMS(pData);
            }
        }

        private void CallApi_Telebet(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pData.wApiName == ENUM_API_NAME.sms_TelbRequest.ToString()) {
                pIsFind = true;
                ProcessRestApi(pData);
            }
        }

        private void CallApi_SunFace(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pData.wApiName.StartsWith("SunFace")) {
                pIsFind = true;
                ProcessSunFace(pData);
            }
        }

        private void CallApi_SMS_SFApps(GetApiLogQueueResult pData, ref bool pIsFind) {
            if (pData.wApiName.Contains(ENUM_API_NAME.SFAPPS_API_AgentMessage.ToString())) {
                pIsFind = true;
                ProcessApiSFAppsAgentMessage(pData);
            }
        }

    }
}
