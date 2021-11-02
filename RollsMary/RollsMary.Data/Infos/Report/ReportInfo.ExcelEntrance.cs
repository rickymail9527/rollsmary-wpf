using System;
using System.Web;
using GemBox.Spreadsheet;
using RollsMary.Data.Infos.Report;
using RollsMary.Data.Infos.Report.CounterReport;
using RollsMary.Data.Infos.Report.MarketingReport;
using RollsMary.Data.Infos.Report.OtherReport;
using RollsMary.Data.Infos.Report.Rolling;
using RollsMary.Data.Infos.Report.Store;
using RollsMary.Data.Infos.Report.VIPReport;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos {

    public partial class ReportInfo {
        #region "Excel Entrance"

        public byte[] GetExcelReport(string bToken) {
            string _msg = "";
            UtilInfo _ui = new UtilInfo();
            byte[] _rtnArr = new byte[0];

            //Get Update: http://www.gemboxsoftware.com/Spreadsheet/downloads/BugFixes.htm
            //SpreadsheetInfo.SetLicense("E3JO-RSCT-88B0-LGZ6");  3.7
            SpreadsheetInfo.SetLicense("E43Z-JVGL-CTRJ-1YHT");

            try {
                if (__valCollect == null) {
                    string _param = _ui.UseAccessToken(bToken, true, ref _msg);
                    if (_param != "") {
                        __valCollect = HttpUtility.ParseQueryString(_param);
                    }
                }
                if (__valCollect["pReport"] is string) __reportName = __valCollect["pReport"].ToString();
                _rtnArr = SetExport(__reportName);
            } catch (Exception ex) {
                AcsUtils.WriteEvtLog("error", "ExcelReport-Page_Load", ex);
                throw ex;
            }

            return _rtnArr;
        }

        public byte[] SetExport(string pReportName) {
            byte[] _rtnArr = new byte[0];
            IExcelReport _rpt = null;
            //switch (Utils.ParseEnum<RptEnum>(pReportName)) {
            switch (pReportName) {
                #region 借貸現況表
                // 借貸現況表         --ok
                case "RMARKERRPT":
                    _rpt = new ExRptMarkerReport(__valCollect);
                    //  _rtnArr = ExportRptMarkerReport(pIsReturnStream);
                    break;

                case "RMARKERRPT_DICJ":
                    _rpt = new ExRptMarkerReport_DICJ(__valCollect);
                    //  _rtnArr = ExportRptMarkerReport(pIsReturnStream);
                    break;

                // 借貸提存表 (rpt link)     --ok
                case "RMARKERTRANRPT":
                    _rpt = new ExRptMarkerTran(__valCollect);
                    //  _rtnArr = ExportRptMarkerTran(pIsReturnStream);
                    break;

                case "RMARKERTRANRPT_DICJ":
                    _rpt = new ExRptMarkerTran_DICJ(__valCollect);
                    //  _rtnArr = ExportRptMarkerTran(pIsReturnStream);
                    break;

                // 借貸現況列表 (rpt link)    --ok
                case "RMARKERLSTRPT":
                    _rpt = new ExRptMarkerLst(__valCollect);
                    //  _rtnArr = ExportRptMarkerLstReport(pIsReturnStream);
                    break;

                // 借貸還款列表 (rpt link)    --ok
                case "RMARKERLSTTRANRPT":
                case "RCOMMARKERLSTTRANRPT":     //2018-07-23,OP#18515,新增綜合借貸現況報表
                    _rpt = new ExRptMarkerLstTran(__valCollect);
                    //  _rtnArr = ExportRptMarkerLstTranReport(pIsReturnStream);
                    break;

                // 借貸歸還類別表 (rpt link)   --ok
                case "RMARKRETTYLSTRPT":
                case "RMARKRETTYOLSTRPT":
                case "RMARKRETTYFLSTRPT":
                    _rpt = new ExRptMarkerReturnTypeList(__valCollect);
                    //   _rtnArr = ExportRptMarkerReturnTypeList(pIsReturnStream);
                    break;
                #endregion

                #region 營運借貸報表
                // 借貸現況表 (rpt link)         --ok
                case "RSPECIALMARKERRPT":
                    _rpt = new ExRptSpecialMarkerReport(__valCollect, "Y");
                    //   _rtnArr = ExportRptSpecialMarkerReport(pIsReturnStream);
                    break;

                // 借貸提存表                --ok
                case "RSPECMARKTRANRPT":
                    _rpt = new ExRptSpecialMarkerTran(__valCollect, "Y");
                    //  _rtnArr = ExportRptSpecialMarkerTran(pIsReturnStream);
                    break;

                // 借貸現況列表               --ok
                case "RSPECMARKLSTRPT":
                    _rpt = new ExRptSpecialMarkerLstReport(__valCollect, "Y");
                    //  _rtnArr = ExportRptSpecialMarkerLstReport(pIsReturnStream);
                    break;
                #endregion

                #region 海外借貸報表
                //海外借貸報表
                case "RFORSPECIALMARKERRPT":
                    _rpt = new ExRptSpecialMarkerReport(__valCollect, "F");
                    // _rtnArr = ExportRptIOUPenaltyStatus(pIsReturnStream);
                    break;

                //借貸提存表
                case "RFORSPECMARKTRANRPT":
                    _rpt = new ExRptSpecialMarkerTran(__valCollect, "F");
                    // _rtnArr = ExportRptIOUPenaltyStatus(pIsReturnStream);
                    break;

                //借貸現況列表
                case "RFORSPECMARKLSTRPT":
                    _rpt = new ExRptSpecialMarkerLstReport(__valCollect, "F");
                    // _rtnArr = ExportRptIOUPenaltyStatus(pIsReturnStream);
                    break;
                #endregion

                #region 綜合借貸現況報表   2018-07-23 OP#18515,新增綜合借貸現況報表
                //借貸現況報表
                case "RCOMMARKERRPT":
                    _rpt = new ExRptComMarkerReport(__valCollect);
                    break;

                //借貸提存表
                case "RCOMMARKERTRANRPT":
                    _rpt = new ExRptComMarkerTran(__valCollect);
                    break;
                //借貸現況列表
                case "RCOMMARKERLSTRPT":
                    _rpt = new ExRptComMarkerLst(__valCollect);
                    break;
                //借貸還款列表
                //case "RCOMMARKERLSTTRANRPT":
                //    _rpt = new ExRptMarkerLstTran(__valCollect);
                //    break;
                //借貸歸還類別報表
                case "RCOMMARKRETTYLSTRPT":
                    _rpt = new ExRptComMarkerReturnTypeList(__valCollect);
                    break;
                #endregion

                #region 截息現況列表 OP#36775,借貸截息列表
                //借貸截息現況列表
                case "RMARKERCUTPENALTYLSTRPT":
                    _rpt = new ExRptMarkerCutPenaltyLstReport(__valCollect);
                    break;
                //營運截息現況列表
                case "ROPSPECMARKERCUTPENALTYLSTRPT":
                    _rpt = new ExRptSpecialMarkerCutPenaltyLstReport(__valCollect, "Y");
                    break;
                //海外截息現況列表
                case "RFORSPECMARKERCUTPENALTYLSTRPT":
                    _rpt = new ExRptSpecialMarkerCutPenaltyLstReport(__valCollect, "F");
                    break;
                //綜合截息現況列表
                case "RCOMMARKERCUTPENALTYLSTRPT":
                    _rpt = new ExRptComMarkerCutPenaltyLstReport(__valCollect);
                    break;
                #endregion

                //2020-01-17 OP#36164,拆息明細現況報表
                #region 拆息明細現況報表(RSPLITIOUPENALTYSTATUS)
                // 轉碼系統->罰息現況報表->拆息明細現況報表     
                case "RSPLITIOUPENALTYSTATUS":
                    _rpt = new ExRptSplitIOUPenaltyStatus(__valCollect);
                    break;
                #endregion

                #region M息現況報表(RIOUPENALTYSTARPT)
                // M息現況報表 (罰息餘數記錄, 罰息歸還記錄)      --ok
                case "RIOUPENALTYSTARPT":
                    _rpt = new ExRptIOUPenaltyStatus(__valCollect);
                    // _rtnArr = ExportRptIOUPenaltyStatus(pIsReturnStream);
                    break;
                #endregion

                #region M息歸還報表(RIOUPENASETTLERPT)
                // M息歸還報表                           --ok
                case "RIOUPENASETTLERPT":
                    _rpt = new ExRptIOUPenaltySettle(__valCollect);
                    //  _rtnArr = ExportRptIOUPenaltySettle(pIsReturnStream);
                    break;
                #endregion

                #region 凍M現況報表(RIOUPENALTYSTARPT)
                // 凍M現況報表 (罰息餘數記錄, 罰息歸還記錄)      --ok
                case "RFREEZESTATUSRPT":
                    _rpt = new ExRptFreezeStatus(__valCollect);
                    // _rtnArr = ExportRptIOUPenaltyStatus(pIsReturnStream);
                    break;
                #endregion

                #region 凍M歸還報表(RIOUPENASETTLERPT)
                // 凍M歸還報表                           --ok
                case "RFREEZESETTLERPT":
                    _rpt = new ExRptFreezeSettle(__valCollect);
                    //  _rtnArr = ExportRptIOUPenaltySettle(pIsReturnStream);
                    break;
                #endregion

                #region 欠前消費報表(缺下線欠前消費列表)
                // 欠前消費報表               --ok
                case "REXPENSEBFRPT":
                    _rpt = new ExRptExpenseBF(__valCollect);
                    // _rtnArr = ExportRptExpenseBF(pIsReturnStream);
                    break;

                //下線欠前消費報表
                case "REXPENSEBFSUMRPT":
                    _rpt = new ExRptExpenseBF(__valCollect);
                    // _rtnArr = ExportRptExpenseBF(pIsReturnStream);
                    break;
                #endregion

                #region 食津累數報表(RFOODDRINKBFRPT)
                // 食津累數報表               --ok
                case "RFOODDRINKBFRPT":
                    _rpt = new ExRptFoodDrinkBF(__valCollect);
                    //_rtnArr = ExportRptFoodDrinkBF(pIsReturnStream);
                    break;
                #endregion

                #region 行程積分報表(TRIPPOINTRPT)
                // 2020-01-22 OP#42165 [新會籍] 行程積分  Add 報表:食津累數報表->行程積分報表
                case "TRIPPOINTRPT":
                    _rpt = new ExRptTripPoint(__valCollect);
                    break;
                #endregion

                #region 會籍部綜合報表(RMEMBERSHIPCOMPLEXRPT)
                // 會籍部綜合報表        
                case "RMEMBERSHIPCOMPLEXRPT":
                    _rpt = new ExRptMembershipComplex(__valCollect);
                    break;
                #endregion

                #region 會籍部報表(RMEMBERSHIPRPT)
                // 2019-10-08 OP#28419 Add 報表: 食津累數報表->會籍部報表  
                case "RMEMBERSHIPRPT":
                    _rpt = new ExRptMembership(__valCollect);
                    break;
                #endregion

                #region 月結總積分報表(RMONTHTOTALPOINTRPT)
                // 2019-11-07 OP#34731 Add 報表: 食津累數報表->月結總積分報表  
                case "RMONTHTOTALPOINTRPT":
                    _rpt = new ExRptMonthTotalPoint(__valCollect);
                    break;
                #endregion

                #region 轉碼報表
                // 轉碼總數表 (rpt link)          --ok
                case "ROLLING1RPT":
                    _rpt = new ExRptRolling1(__valCollect);
                    // _rtnArr = ExportAtRptRolling1(pIsReturnStream);
                    break;

                case "RROLLINGSHARERPT":
                    _rpt = new ExRptRollingShare(__valCollect);
                    break;

                // 轉碼細數表  (rpt link)        --ok
                case "ROLLING2RPT":
                    _rpt = new ExRptRolling2(__valCollect);
                    //  _rtnArr = ExportAtRptRolling2(pIsReturnStream);
                    break;

                // 轉碼細數列表 (rpt link)        --ok
                case "RROLLINGLISTDTLRPT":
                    _rpt = new ExRptRollingListDtl(__valCollect);
                    //  _rtnArr = ExportRollingListDtl(pIsReturnStream);
                    break;

                // 轉碼日報表 (rpt link)         --ok
                case "RROLLINGDAILYRPT":
                    _rpt = new ExRptRollingDaily(__valCollect);
                    //    _rtnArr = ExportAtRptRollingDaily(pIsReturnStream);
                    break;

                //2018-07-19 OP#19665, 開戶地點轉碼報表
                case "ROLLINGOPENPLACERPT":
                    _rpt = new ExRptRollingOpenPlace(__valCollect);
                    break;
                #endregion

                #region VIP轉碼報表(RTOPVIPROLLTREERPT)
                // VIP轉碼報表 (rpt link)               --ok
                case "RTOPVIPROLLTREERPT":
                    _rpt = new ExRptTopVIPRollTree(__valCollect);
                    //  _rtnArr = ExportAtRptTopVIPRollTree(pIsReturnStream);
                    break;

                case "RBUSINESSRPT":
                    // 業績報表
                    _rpt = new ExRptBusinessRolling(__valCollect);
                    break;
                #endregion

                #region VIP進出時間報表(RVIPINOUTTIMERPT)
                // VIP進出時間報表 (rpt link)         --ok
                case "RVIPINOUTTIMERPT":
                    _rpt = new ExRptVIPInOutTime(__valCollect);
                    // _rtnArr = ExportRptVIPInOutTime(pIsReturnStream);
                    break;
                #endregion

                #region 上下數月結總表(RAGWLYEARMTHRPT)
                // 上下數月結總表                           --ok
                case "RAGWLYEARMTHRPT":
                    _rpt = new ExRptAgWLYearMth(__valCollect);
                    //   _rtnArr = ExportAtRptAgWLYearMth(pIsReturnStream);
                    break;
                #endregion

                #region 上下數報表(RCUSTWINLOSSRPT)
                // 上下數報表                           --ok
                case "RCUSTWINLOSSRPT":
                    _rpt = new ExRptCustWinLoss(__valCollect);
                    //   _rtnArr = ExportRptCustWinLoss(pIsReturnStream);
                    break;
                //B數股東B分出入報表
                case "RBPLAYDRINKINOUTRPT":
                    _rpt = new ExRptBPlaySHRSettleDrinkInOut(__valCollect);
                    break;

                // 查數易 -> 最近輸贏數
                case "rLatestWinLoss":
                    _rpt = new ExRptLatestWinLoss(__valCollect);
                    break;

                #endregion

                #region 存碼報表
                // 存碼現況總數列表 (rpt link)      --ok
                case "CHIPSTORE2RPT":
                    string _pSearchType = string.Empty;
                    if (__valCollect["pSearchType"] is string) _pSearchType = __valCollect["pSearchType"].ToString();
                    if (_pSearchType == "FI")
                        _rpt = new ExRptChipStore2F(__valCollect);
                    else if (_pSearchType == "FY")
                        _rpt = new ExRptChipStore2F(__valCollect);
                    else if (_pSearchType == "FF")
                        _rpt = new ExRptChipStore2F(__valCollect);
                    else {
                        _rpt = new ExRptChipStore2(__valCollect);
                    }
                    //  _rtnArr = ExportChipStore2(pIsReturnStream);
                    break;

                // 存碼現況總數列表 (rpt link)      --ok
                case "CHIPSTORE2RPT_DICJ":
                    _rpt = new ExRptChipStore2_DICJ(__valCollect);
                    break;

                // 存碼細報表 (rpt link)
                case "CHIPSTORE1RPT":
                    _rpt = new ExRptChipStore1(__valCollect);
                    //  _rtnArr = ExportAtRptChipStore1(pIsReturnStream);
                    break;

                // 存碼出入數表                        --ok
                case "RCHIPTRANRPT":
                    string _type = String.Empty;
                    if (__valCollect["pType"] is string) _type = __valCollect["pType"].ToString();
                    if (_type.Equals(DepCondSearchType.I.ToString()))
                        _rpt = new ExRptChipTranReport(__valCollect);
                    else if (_type.Equals(DepCondSearchType.B.ToString()))
                        _rpt = new ExRptChipTranBReport(__valCollect);
                    else if (_type.Equals(DepCondSearchType.M.ToString()))
                        _rpt = new ExRptCapitalTranReport(__valCollect);
                    else if (_type.Equals(DepCondSearchType.TB.ToString()))
                        _rpt = new ExRptCustChipTranTBReport(__valCollect);
                    else
                        _rpt = new ExRptCapitalTranBReport(__valCollect);
                    break;

                // 存碼出入數表                        --ok
                case "RCHIPTRANRPT_DICJ":
                    string _type_dicj = String.Empty;
                    if (__valCollect["pType"] is string) _type_dicj = __valCollect["pType"].ToString();
                    if (_type_dicj.Equals(DepCondSearchType.I.ToString()))
                        _rpt = new ExRptChipTranReport_DICJ(__valCollect);
                    else if (_type_dicj.Equals(DepCondSearchType.B.ToString()))
                        _rpt = new ExRptChipTranBReport_DICJ(__valCollect);
                    break;

                //已派月息報表         --ok
                case "RRPTMTHINTERESTRPT":
                    _rpt = new ExRptMthInterest(__valCollect);
                    //  _rtnArr = ExportRptMonthlyInterest(pIsReturnStream);
                    break;

                //存卡類轉換報表       --ok
                case "STORETYPETRANLSTRPT":
                    _rpt = new ExRptStoreTypeTranLstReport(__valCollect);
                    break;


                // 交易碼明細報表
                case "RECHIPTRANDISCOUNTCHIPRPT":
                    _rpt = new ExRptChipTranDiscountChip(__valCollect);
                    break;


                #endregion

                #region 消費(沒有轉碼)戶口報表(RAGEXWITHOUTROLLSTRPT)
                //消費(沒有轉碼)戶口報表
                case "RAGEXWITHOUTROLLSTRPT":
                    _rpt = new ExRptAgentExpWithoutRollingList(__valCollect);
                    //   _rtnArr = ExportRptCustWinLoss(pIsReturnStream);
                    break;
                // 消費信用額報表
                case "RAGENCARDCREDITAMTRPT":
                    _rpt = new ExRptAgentCardCreditAmt(__valCollect);
                    break;
                // 消費明細報表
                case "REXPTRANDTLRPT":
                    _rpt = new ExRptExpTranDtl(__valCollect);
                    break;
                //月息&即出積分調配報表
                case "POINTTRANSFERRPT":
                    _rpt = new ExRptPointTransferReport(__valCollect);
                    break;
                #endregion

                #region 貴賓房使用率報表(RVIPUSAGERPT)
                // 貴賓房使用率報表 (rpt link)              --ok
                case "RVIPUSAGERPT":
                    _rpt = new ExRptVIPUsage(__valCollect);
                    // _rtnArr = ExportRptVIPUsage(pIsReturnStream);
                    break;
                #endregion

                #region 信用監控列表(RCREDITCONTROLRPT)

                // 信用監控列表                           --ok
                case "RCREDITCONTROLRPT":
                    _rpt = new ExRptCreditControl(__valCollect);
                    // _rtnArr = ExportRptCreditControl(pIsReturnStream);
                    break;

                #endregion GrpReport_CreditControl

                #region 信貨監控個人報表(RCREDITCONTROL_AGENT_TRACE_RPT)
                case "RCREDITCONTROL_AGENT_TRACE_RPT": //信貸監控個人報表
                    _rpt = new ExRptCreditControl_Agent_TraceReport(__valCollect);
                    break;
                #endregion

                #region 戶口層級樹列表(RAGENTLEVELLSTRPT)
                // 戶口層級樹列表 (rpt link)               --ok
                case "RAGENTLEVELLSTRPT":
                    _rpt = new ExRptAgentLevelLst(__valCollect);
                    //  _rtnArr = ExportRptAgentLevelLst(pIsReturnStream);
                    break;
                #endregion

                #region J11及J12博彩佣金報表(RGAMINGCOMMISRPT)

                // J11及J12博彩佣金報表      --ok
                case "RGAMINGCOMMISRPT":
                    _rpt = new ExRptGamingCommissionReort(__valCollect);
                    // _rtnArr = ExportRptGamingCommission(pIsReturnStream);
                    break;

                //2020-04-23 Op#31884,J11及J12博彩佣金報表V2      --ok
                case "RGAMINGCOMMISRPTV2":
                    _rpt = new ExRptGamingCommissionReortV2(__valCollect);
                    // _rtnArr = ExRptGamingCommissionReortV2(pIsReturnStream);
                    break;
                #endregion

                #region 戶口留檯時間報表(RCUSTSTAYINFORPT)
                // 戶口留檯時間報表                     --ok
                case "RCUSTSTAYINFORPT":
                    _rpt = new ExRptCustStayInfo(__valCollect);
                    //  _rtnArr = ExportCustStayInfo(pIsReturnStream);
                    break;
                #endregion

                #region 戶口資料表(RAGENTINFORPT)
                // 戶口資料表                              --ok
                case "RAGENTINFORPT":
                    _rpt = new ExRptAgentInfo(__valCollect);
                    // _rtnArr = ExportRptAgentInfo(pIsReturnStream);
                    break;
                case "RAGENTNAGSTORERPT":
                    _rpt = new ExRptAgentNegativeStore(__valCollect);
                    break;
                #endregion
                #region 戶口狀態變動報表(AGENTSTATUSRPT)
                case "AGENTSTATUSRPT":
                    _rpt = new ExRptAgentStatus(__valCollect);
                    // _rtnArr = ExportRptAgentInfo(pIsReturnStream);
                    break;


                #endregion

                #region 戶口身份級別報表(RAGENTLEVELINFORPT)
                case "RAGENTLEVELINFORPT":
                    _rpt = new ExRptAgentLevelInfo(__valCollect);
                    break;
                #endregion

                #region 戶口SMS類型表(RSMSTYPERPT)
                // 戶口SMS類型表             --ok
                case "RSMSTYPERPT":
                    _rpt = new ExRptSMSType(__valCollect);
                    //  _rtnArr = ExportSMSType(pIsReturnStream);
                    break;
                #endregion

                #region 戶口身份變動報表(RAGENTTYPELOGRPT)
                case "RAGENTTYPELOGRPT":
                    _rpt = new ExRptAgentTypeLog(__valCollect);
                    break;
                #endregion

                #region 開戶問卷調查結果報表(RACCQUEFORMSUM)
                case "RACCQUEFORMSUM":
                    _rpt = new ExRptAccQueFormDataSum(__valCollect);
                    break;
                #endregion

                #region 戶口身份判定報表(RAGENTTYPERPT)
                case "RAGENTTYPERPT":
                    _rpt = new ExRptAgentType(__valCollect);
                    break;
                #endregion

                #region 

                // 身份重計報表                           --ok
                case "CALAGENTTYPERPT":
                    _rpt = new ExRptCalAgentType(__valCollect);
                    break;
                // 客戶備註報表
                case "AGENTREMARKHIS":
                    _rpt = new ExRptAgentRemarkHis(__valCollect);
                    break;

                #endregion

                #region 操作日誌報表(RAGENT_AGENTPROFILELOG_RPT)
                // 2019-07-12 OP#31598 Add 報表: 股東下線設定->操作日誌報表  
                case "RAGENT_AGENTPROFILELOG_RPT":
                    _rpt = new ExRptAgentProfileLog(__valCollect);
                    break;
                #endregion

                #region 賬房銀頭報表(RCOUNTERBALAUDITRPT)
                //賬房銀頭報表
                case "RCOUNTERBALAUDITRPT":
                    _rpt = new ExRptCounterBalAudit(__valCollect);
                    //  _rtnArr = ExportSMSType(pIsReturnStream);
                    break;
                #endregion

                #region 用戶監察表(RUSERENQUIRYLOGRPT)
                // 用戶監察表-->User Enquiry Record Log (enquiry which agent)
                case "RUSERENQUIRYLOGRPT":
                    _rpt = new ExRptUserEnquiryLog(__valCollect);
                    break;

                case "RROLLTRANNATIONLOGRPT":
                    _rpt = new ExRptRollTranNationLog(__valCollect);
                    break;
                #endregion Grp_Record_Log

                #region 借貸批額報表(RPTCREDITTRANRPT)
                // 借貸批額報表
                case "RPTCREDITTRANRPT":

                    _rpt = new ExRptCreditTran(__valCollect);
                    break;
                #endregion

                #region 信貸額況列表(RAGENTSUMMARYCREDITINFORPT)
                // 信貸額況列表
                case "RAGENTSUMMARYCREDITINFORPT":

                    _rpt = new ExRptAgentSummaryCredit(__valCollect);
                    break;
                #endregion

                #region 代理臨時批額報表
                case "AGENTCREDITPRESET":
                    _rpt = new ExRptAgentCreditPreset(__valCollect);
                    break;
                #endregion


                #region 客人特徵及部門備註統計表(RSUGTRANSTATRPT)
                //客人特徵及部門備註統計表      --ok
                case "RSUGTRANSTATRPT":
                    _rpt = new ExRptSuggestTranStatistic(__valCollect);
                    //  _rtnArr = ExportRptSuggestTranStatistic(pIsReturnStream);
                    break;
                #endregion

                #region 巨額報表(RROVETRANRPT)

                //巨額報表Rove                  --ok
                case "RROVETRANRPT":
                    _rpt = new ExRptRoveTran(__valCollect);
                    //  _rtnArr = ExportRptRoveTranReport(pIsReturnStream);
                    break;

                #endregion GrpReport_RoveTranReprt

                //2019-10-14 Add OP#34160, FEATURE 巨額交易報告書()
                #region 巨額交易資料報表Rove(RROVETRANDETAILRPT)
                //巨額交易資料報表Rove                 
                case "RROVETRANDETAILRPT":
                    _rpt = new ExRptRoveTranDetail(__valCollect);
                    break;
                #endregion 

                #region 私營報表(ROPERATEEXTERNALRPT)

                //私營報表                  --ok
                case "ROPERATEEXTERNALRPT":
                    _rpt = new ExRptOperateExternal(__valCollect);
                    //  _rtnArr = ExportRptOperateExternal(pIsReturnStream);
                    break;

                #endregion "GrpReport_OperateExternalReport"

                #region 私營報表V2(ROPERATEEXTERNALRPT)

                //私營報表                  --ok
                case "ROPERATEEXTERNALV2RPT":
                    _rpt = new ExRptOperateExternalV2(__valCollect);
                    //  _rtnArr = ExportRptOperateExternal(pIsReturnStream);
                    break;


                #endregion "GrpReport_OperateExternalReport"

                #region 即出報表(RSETTTRANINSLSTRPT)

                // 即出報表                         --ok
                case "RSETTTRANINSLSTRPT":
                    _rpt = new ExRptSettleTranInstantLst(__valCollect);
                    // _rtnArr = ExportRptSettleTranInstantLst(pIsReturnStream);
                    break;

                // 實時回贈即出佣金報表                        
                case "RCHECKOUTSETTLEINSTANTRPT":
                    _rpt = new ExRptCheckOutSettleInstant(__valCollect);
                    // _rtnArr = ExRptCheckOutSettleInstant(pIsReturnStream);
                    break;

                #endregion GrpReport_SettleTranInstant

                #region 市場部報表

                // 輸贏排名                         --ok
                case "RRANKTWINLOSSRPT":
                    _rpt = new ExRptAgentWinLossTop20(__valCollect);
                    // _rtnArr = ExportRptAgentWinLossTop20(pIsReturnStream);
                    break;

                // 有額超過1個月無用名單              --ok
                case "RDISPLAYOV1MRPT":
                    _rpt = new ExRptSubstandardAgentCreditOver1M(__valCollect);
                    // _rtnArr = ExportRptSubstandardAgentCreditOver1M(pIsReturnStream);
                    break;

                // 批額1千不達標                      --ok
                case "RAGCREOV1KROLUNRPT":
                    _rpt = new ExRptAgentCreditOver100KRollUnder1M(__valCollect);
                    //  _rtnArr = ExportRptAgentCreditOver100KRollUnder1M(pIsReturnStream);
                    break;

                // 業務進步約見名單                    --ok
                case "RAGBOOKINGPRORPT":
                    _rpt = new ExRptAgentBookingProgressive(__valCollect);
                    //  _rtnArr = ExportRptAgentBookingProgressive(pIsReturnStream);
                    break;

                // 停M名單                             --ok
                case "RNOMARKERLSTRPT":
                    _rpt = new ExRptNoMarkerList(__valCollect);
                    // _rtnArr = ExportRptNoMarkerList(pIsReturnStream);
                    break;

                // 批M首月轉碼                       --ok
                case "RLA30DFIRMARKRACCRPT":
                    _rpt = new ExRptrLatest30DaysFirstMarkerAccount(__valCollect);
                    // _rtnArr = ExportRptLatest30DaysFirstMarkerAccount(pIsReturnStream);
                    break;

                // 已批額玩家戶口及轉碼               --ok
                case "RCREDANDROLLSTRPT":
                    _rpt = new ExRptCreditAndRollingList(__valCollect);
                    // _rtnArr = ExportRptCreditAndRollingList(pIsReturnStream);
                    break;

                // ZZS/OT/OF/OK分析                   --ok
                case "RFOLZZSACCRPT":
                    _rpt = new ExRptFollowZZSAccount(__valCollect);
                    // _rtnArr = ExportRptFollowZZSAccount(pIsReturnStream);
                    break;

                // 批碼金額及戶口                      --ok
                case "RAGECREDAMOURPT":
                    _rpt = new ExRptAgentCreditAmount(__valCollect);
                    //  _rtnArr = ExportRptAgentCreditAmount(pIsReturnStream);
                    break;

                // 新批玩家戶口及轉碼                   --ok
                case "RNEWAGECREDROLRPT":
                    _rpt = new ExRptNewAgentCreditRolling(__valCollect);
                    // _rtnArr = ExportRptNewAgentCreditRolling(pIsReturnStream);
                    break;
                // 每月存款大於過期Marker               --ok
                case "RAGECHIBOMTHMARRPT":
                    _rpt = new ExRptAgentChipBookMoreThanMarker(__valCollect);
                    //  _rtnArr = ExportRptAgentChipBookMoreThanMarker(pIsReturnStream);
                    break;

                #endregion GrpReport_CRMAgentReport

                #region 戶口開場資料查詢報表(RAGFIRCHECKININRPT)
                //戶口開場資料查詢報表                --ok
                case "RAGFIRCHECKININRPT":
                    _rpt = new ExRptAgentFirstCheckInInfo(__valCollect);
                    //  _rtnArr = ExportAgentFirstCheckInInfo(pIsReturnStream);
                    break;
                #endregion

                #region 遙距指令報表(RREMOTEOPERATIONRPT)
                // 遙距指令報表                       --ok
                case "RREMOTEOPERATIONRPT":
                    _rpt = new ExRptRemoteOperation(__valCollect);
                    // _rtnArr = ExportRptRemoteOperation(pIsReturnStream);
                    break;
                #endregion

                #region 匯款報表(RREMITTANCERPT)

                //匯款報表                  --ok
                case "RREMITTANCERPT":
                    _rpt = new ExRptRemittanceReport(__valCollect);
                    //_rtnArr = ExportRptRemittance(pIsReturnStream);
                    break;
                case "RREMITTANCERPTV2":
                    _rpt = new ExRptRemittanceReportV2(__valCollect);
                    //_rtnArr = ExportRptRemittance(pIsReturnStream);
                    break;
                case "RREMITTANCERPTV2Cage":
                    _rpt = new ExRptRemittanceReportV2_Cage(__valCollect);
                    //_rtnArr = ExportRptRemittance(pIsReturnStream);
                    break;

                #endregion GrpReport_Remittance

                #region 罰息設定報表(RIOUPENALTYSET)

                //罰息設定報表
                case "RIOUPENALTYSET":
                    _rpt = new ExRptIOUPenaltySet(__valCollect);
                    break;

                #endregion


                #region 二次授權報表(RAGENTLOCKRPT)

                //二次授權報表                    --ok
                case "RAGENTLOCKRPT":
                    _rpt = new ExRptAgentLock(__valCollect);
                    // _rtnArr = ExportRptAgentLock(pIsReturnStream);
                    break;

                #endregion Agent Lock

                #region 跟單人報表(RIOUPENASETTLERPT)
                // 跟單人報表
                case "RFOLLOWERRPT":
                    _rpt = new ExRptFollower(__valCollect);
                    //  _rtnArr = ExportRptFollower(pIsReturnStream);
                    break;
                #endregion

                #region 枱號跟單人報表(RTABLEFOLLOWERRPT)
                // 枱號跟單人報表
                case "RTABLEFOLLOWERRPT":
                    _rpt = new ExRptTableFollower(__valCollect);
                    //  _rtnArr = ExportRptFollower(pIsReturnStream);
                    break;
                #endregion

                #region 場面預約功能報表(RIOUPENASETTLERPT)
                // 場面預約功能報表
                case "RPITTRANREQUESTAPIRPT":
                    _rpt = new ExRptPitTranRequestApi(__valCollect);
                    //  _rtnArr = ExRptPitContact(pIsReturnStream);
                    break;
                #endregion


                #region 埸面跟單人報表(RIOUPENASETTLERPT)
                // 埸面跟單人報表
                case "RPITTRANFOLLOWERRPT":
                    _rpt = new ExRptPitFollower(__valCollect);
                    //  _rtnArr = ExportRptFollower(pIsReturnStream);
                    break;
                #endregion

                #region 埸面接觸報表(RIOUPENASETTLERPT)
                // 埸面接觸報表
                case "RPITCONTACTRPT":
                    _rpt = new ExRptPitContact(__valCollect);
                    //  _rtnArr = ExRptPitContact(pIsReturnStream);
                    break;
                #endregion

                #region 現金確認資料報表(RIOUPENASETTLERPT)
                // 現金確認資料報表
                case "RPLACENOTIFYRPT":
                    _rpt = new ExRptPlaceNotifyTran(__valCollect);
                    break;
                #endregion

                #region 送禮報表(RBONUSGIFTRPT)

                //送禮報表                      --ok
                case "RBONUSGIFTRPT":
                    _rpt = new ExRptBonusGift(__valCollect);
                    // _rtnArr = ExportRptBonusGift(pIsReturnStream);
                    break;

                #endregion Bonus Gift

                #region 信貸監控報表(RCREDITCONTROL_STATUS_LIST_RPT)

                //信貸監控報表                      --ok
                case "RCREDITCONTROL_STATUS_LIST_RPT":
                    _rpt = new ExRptCCStatusList(__valCollect);
                    break;

                #endregion Credit Control Status List

                #region 信貸監控標籤報表(RCREDITCONTROLLABELRPT)
                case "RCREDITCONTROLLABELRPT":
                    _rpt = new ExRptCreditControlLabel(__valCollect);
                    break;
                #endregion

                // 月結派息總報表              --cancel
                case "RINTERESTRATERPT":
                    _rpt = new ExRptInterestRate(__valCollect);
                    //  _rtnArr = ExportRptInterestRate(pIsReturnStream);
                    break;

                // 直接授信批額過期表
                case "CREDITISDIRECTACCEXPIRERPT":
                    _rpt = new ExRptCreditIsDirectAccExpire(__valCollect);
                    break;

                #region 會計總表 RptAccountingSummary(RACCOUNTINGSUMMARYRPT)
                //會計總表 RptAccountingSummary
                case "RACCOUNTINGSUMMARYRPT":
                    _rpt = new ExRptAccountingSummary(__valCollect);
                    break;
                #endregion

                #region MD - 殺數報表 
                // MD - 殺數報表 RMDWINLOSSRPT
                case "RMDWINLOSSRPT":
                    _rpt = new ExRptMDWinLoss(__valCollect);
                    break;
                // MD - 殺數報表V2 RMDWINLOSSRPTV2
                case "RMDWINLOSSRPTV2":
                    _rpt = new ExRptMDWinLossV2(__valCollect);
                    break;
                // MD - 殺數報表V3 RMDWINLOSSRPTV3
                case "RMDWINLOSSRPTV3":
                    _rpt = new ExRptMDWinLossV3(__valCollect, "EXCEL");
                    break;
                // MD - 殺數報表V4 RMDWINLOSSRPTV4
                case "RMDWINLOSSRPTV4":
                    _rpt = new ExRptMDWinLossV4(__valCollect, "EXCEL");
                    break;
                // MD - 客戶報表V2 RMDWINLOSSRPTV5
                case "RMDWINLOSSRPTV5":
                    _rpt = new ExRptMDWinLossV5(__valCollect, "EXCEL");
                    break;
                // MD - 客戶數據表 
                case "RAGENTDATARPT":
                    _rpt = new ExRptAgentData(__valCollect);
                    break;
                #endregion

                #region MD - 殺數報表 
                // MD - 殺數報表 RMDWINLOSSRPT
                case "RMDBUSINESSRPT":
                    _rpt = new ExRptMDBusiness(__valCollect);
                    break;
                #endregion

                #region MD 助理業績報表

                case "RMDASSISTRPT":
                    _rpt = new ExRptMDAssist(__valCollect);
                    break;

                #endregion

                #region MD Member KPI
                case "RMDKPIRPT":
                    _rpt = new ExRptMDMemberKpi(__valCollect);
                    break;
                #endregion
                #region 每期客人總轉碼
                case "RROLLINGGIFTRATINGBYPERIOD":
                    _rpt = new ExRptRollingGiftRatingByPeriod(__valCollect);
                    break;
                #endregion
                #region 每場轉碼明細
                case "RROLLINGGIFTRATINGDTLBYPERIOD":
                    _rpt = new ExRptRollingGiftRatingDtlByPeriod(__valCollect);
                    break;
                #endregion

                #region MD戶口接觸報表

                case "RMDCONTACTNOTESRPT":
                    _rpt = new ExRptMDContactNotes(__valCollect);
                    break;

                #endregion 
                #region MD Manage/Leader KPI
                case "RMDMANAGEKPIRPT":
                    _rpt = new ExRptMDManageKpi(__valCollect);
                    break;
                #endregion

                #region 最高本金開場報表
                case "RMAXROLLINGKETRPT":
                    _rpt = new ExRptMaxRollingKey(__valCollect);
                    break;
                #endregion

                #region 個人表現獎報表
                case "PERSONALPERFORMRPT":
                    _rpt = new RptPersonalPerformance(__valCollect);
                    break;
                #endregion

                #region 單場單次明細報表 (PROGRAMCENTRESETTLERPT)
                case "PROGRAMCENTRESETTLERPT":
                    _rpt = new RptProgramCentreSettle(__valCollect);
                    break;
                #endregion


                #region EMI
                case "EMIDEPOSITWITHDRAWRPT":
                    _rpt = new ExRptEMIDepositWithdraw(__valCollect);
                    //  _rtnArr = ExportRptInterestRate(pIsReturnStream);
                    break;
                #endregion

                #region 外團報表
                // 外團系統會計對數報表
                case "GRPMARKERACCTRPT":
                    string _rptType = String.Empty;
                    if (__valCollect["pType"] is string) _rptType = __valCollect["pType"].ToString();
                    if (_rptType == "DAY")
                        _rpt = new ExRptGroupMarker_Day(__valCollect);

                    break;
                #endregion 外團報表

                #region 電投報表
                // 客人電投確認報表 TELBCONFIRMRPT
                case "TELBCONFIRMRPT":
                    _rpt = new ExRptTelbetConfirm(__valCollect);
                    break;

                #endregion

                #region 好E投報表
                case "RETELEBTRPT":
                    _rpt = new ExRptEasyBet(__valCollect);
                    break;
                case "RETELEBTMTHRPT":
                    _rpt = new ExRptEasyBetMth(__valCollect);
                    break;
                case "TELEBWALLETTRAN_SCMRPT":
                    _rpt = new ExRptTelebWalletTran_SCM(__valCollect);
                    break;
                case "RETELEBTDAILYRPT":
                    _rpt = new ExRptEasyBetDaily(__valCollect);
                    break;
                case "RTELEBWALLETTRAN_REMAINAMOUNT_RPT":
                    _rpt = new ExRtpTelebWalletTranRemainAmount(__valCollect);
                    break;
                #endregion

                #region e城
                //日結報表(e城)
                case "RETELEBTDAILYRPTSCMV3":
                    _rpt = new ExRptTelebetDailySCMv3(__valCollect);
                    break;
                //太陽城錢包出入數 (e城) 報表
                case "TELEBWALLETTRAN_SCMV3_RPT":
                    _rpt = new ExRptTelebWalletTran_SCMv3(__valCollect);
                    break;

                //e城點數轉移 報表
                case "TELEBETTRANTRANSFERFUND_SCMV3_RPT":
                    _rpt = new ExRptTelebetTranTransferFundSCMV3(__valCollect);
                    break;
                //E城報表
                case "RETELEBTSCMV3RPT":
                    _rpt = new ExRptTelebetSCMv3(__valCollect);
                    break;
                //E城轉碼月結報表
                case "RETELEBETROLLINGSUMSCMV3RPT":
                    _rpt = new ExRptTelebetRollingSumSCMv3(__valCollect);
                    break;
                //E城好E投結餘點報表
                case "RTELEBWALLETTRAN_REMAINAMOUNT_SCMV3_RPT":
                    _rpt = new ExRTelebWalletTranRemainAmountSCMv3(__valCollect);
                    break;
                //水錢(e城) 報表
                case "RTELEBETTIPSSCMV3RPT":
                    _rpt = new ExRptTelebetTipsSCMv3(__valCollect);
                    break;

                #endregion
                case "RAGENTPOINTDTL":
                    _rpt = new Report.ExpenseReport.ExRptAgentPointDtl(__valCollect);
                    break;

                //case "ROVEREPORT":
                //    _rpt = new ExRoveReport(__valCollect);
                //    break;

                #region NoUse

                #region GrpReport_Store

                // 存碼現況總數列表 (凍M卡)
                case "ChipStore2_F":
                    _rpt = new ExRptChipStore2F(__valCollect);
                    //_rtnArr = ExportChipStore2_F(pIsReturnStream);
                    break;

                // 存卡報表
                case "rChipTranBReport":
                    _rpt = new ExRptChipTranBReportNoInterest(__valCollect);
                    // _rtnArr = ExportChipTranBReport(pIsReturnStream);
                    break;

                // 存卡報表 (凍M) (保證金卡,營運卡)
                case "rCapitalTranBReport":
                    _rpt = new ExRptCapitalTranBReport(__valCollect);
                    //  _rtnArr = ExportCapitalTranBReport(pIsReturnStream);
                    break;

                #endregion GrpReport_Store

                #region GrpReport_MonthEnd

                // 月結->佣金設定表->報表
                case "rSettleItemSet":
                    _rpt = new ExRptSettleItemSet(__valCollect);
                    // _rtnArr = ExportAtRptSettleItemSet(pIsReturnStream);
                    break;
                case "rSettleItemSetV2":
                    _rpt = new ExRptSettleItemSetV2(__valCollect);
                    // _rtnArr = ExportAtRptSettleItemSet(pIsReturnStream);
                    break;
                // 月結出糧總表            --ok
                case "RSALARYSETTLELSTRPT":
                    _rpt = new ExRptSalarySettlementLst(__valCollect);
                    // _rtnArr = ExportAtRptSalarySettlementLst(pIsReturnStream);
                    break;
                // 出糧下線細數表
                case "rMthEndRptDetail":
                    _rpt = new ExRptMthEndRptDetail(__valCollect);
                    //_rtnArr = ExportMthEndRptDetail(pIsReturnStream);
                    break;
                // 未出糧報表
                case "ROUTSTANDINGCOMMISSIONRPT":
                    _rpt = new ExRptOutstandingCommission(__valCollect);
                    break;
                // M特批佣金報表
                case "REXTRACOMMISSIONBYIOURPT":
                    _rpt = new ExRptExtraCommissionByIOU(__valCollect);
                    break;
                // 月結->出糧管理->碼佣糧單
                case "rSalarySummary":
                    _rpt = new ExRptSalarySummary(__valCollect);
                    // _rtnArr = ExportAtRptSalarySummary(pIsReturnStream);
                    break;

                #endregion GrpReport_MonthEnd

                // 貸款管理Entry - 借貸報表
                case "rVwIOUTranByCage":
                    _rpt = new ExRptVwIOUTranByCage(__valCollect);
                    //  _rtnArr = ExportVwIOUTranByCage(pIsReturnStream);
                    break;

                // 查詢-->IOU狀況查詢->細數表
                case "IOU1":
                    _rpt = new ExRptIOU1(__valCollect);
                    //  _rtnArr = ExportAtRptIOU1(pIsReturnStream);
                    break;

                // 查詢-->IOU狀況查詢->總數表
                case "IOU2":
                    _rpt = new ExRptIOU2(__valCollect);
                    // _rtnArr = ExportAtRptIOU2(pIsReturnStream);
                    break;

                // 存單()小時內没有取記錄表
                case "rRptChipNoMove":
                    _rpt = new ExRptChipNoMove(__valCollect);
                    //  _rtnArr = ExportRptChipNoMove(pIsReturnStream);
                    break;

                // 存單管理Entry->報表
                case "rChipTranReport":
                    _rpt = new ExRptChipTranReport(__valCollect);
                    // _rtnArr = ExportChipTranReport(pIsReturnStream);
                    break;

                // 月息單管理 OR 凍結存款單Entry->報表
                case "rCapitalTranReport":
                    _rpt = new ExRptCapitalTranReport(__valCollect);
                    //  _rtnArr = ExportCapitalTranReport(pIsReturnStream);
                    break;

                // 轉碼細數列表 (rpt link)        
                case "rRollingListDtlV2":
                    _rpt = new ExRptRollingListDtlV2(__valCollect);
                    // _rtnArr = ExportRollingListDtlV2(pIsReturnStream);
                    break;

                // 查數易 -> 轉碼 -> 報表        
                case "rRollChkSum":
                    _rpt = new ExRptRollChkSum(__valCollect);
                    //  _rtnArr = ExportRptRollChkSum(pIsReturnStream);
                    break;


                #region GrpReport_Expense

                // 消費管理->報表
                case "rExpenseTranReport":
                    _rpt = new ExRptExpenseTranReport(__valCollect);
                    // _rtnArr = ExportRptExpenseTran(pIsReturnStream);
                    break;
                // 卡消費管理->報表
                case "rCardExpenseTranReport":
                    _rpt = new ExRptCardExpenseTranReport(__valCollect);
                    //  _rtnArr = ExportRptCardExpenseTran(pIsReturnStream);
                    break;
                // SUNPOS消費管理->報表
                case "RSUNPOSEXPTRANRPT":
                    _rpt = new ExRptSunPosExpTranReport(__valCollect);
                    break;
                // 票單查詢
                case "rVouDtlLst":
                    _rpt = new ExRptVouDtlLst(__valCollect);
                    // _rtnArr = ExportRptVouDtlLst(pIsReturnStream);
                    break;
                // 查數易 -> 會員卡消費 -> 報表
                case "rCardExpense":
                    _rpt = new ExRptCardExpense(__valCollect);
                    // _rtnArr = ExportRptCardExpense(pIsReturnStream);
                    break;
                // 查數易 -> 消費 -> 報表
                case "rRptVwExpTranByAgentCage":
                    _rpt = new ExRptRptVwExpTranByAgentCage(__valCollect);
                    //  _rtnArr = ExportRptVwExpTranByAgentCage(pIsReturnStream);
                    break;

                #endregion GrpReport_Expense

                // 轉碼-->櫃數表-->列印
                case "eCounterBal":
                    _rpt = new ExRptCounterBal(__valCollect);
                    //  _rtnArr = ExportAtRptCounterBal(pIsReturnStream);
                    break;

                // 轉碼-->櫃數表-->三更結算表
                case "eCounterBalAllSettle":
                    _rpt = new ExRptCounterBalAllSettle(__valCollect);
                    //  _rtnArr = ExportAtPrtCounterBalSettle(pIsReturnStream);
                    break;

                // 賬房銀頭報表
                case "rCounterBalAudit":
                    _rpt = new ExRptCounterBalAudit(__valCollect);
                    // _rtnArr = ExportCounterBalAudit(pIsReturnStream);
                    break;

                // M息現況報表 (預視此月份罰息)
                case "rIOUPenaltyPreview":
                    _rpt = new ExRptIOUPenaltyPreview(__valCollect);
                    //  _rtnArr = ExportRptIOUPenaltyPreview(pIsReturnStream);
                    break;

                // M息現況報表 (預視此月份罰息) 海外及營運
                case "rSpecialIOUPenaltyPreview":
                    _rpt = new ExRptSpecialIOUPenaltyPreview(__valCollect);
                    // _rtnArr = ExportRptSpecialIOUPenaltyPreview(pIsReturnStream);
                    break;

                // IOU提示表 (rpt link)
                case "rIOUWarnList":
                    _rpt = new ExRptIOUWarnList(__valCollect);
                    //  _rtnArr = ExportRptIOUWarnList(pIsReturnStream);
                    break;

                // 食津累數跟進報表
                case "rDrinkBFControl":
                    _rpt = new ExRptDrinkBFControl(__valCollect);
                    //  _rtnArr = ExportRptBFControl(pIsReturnStream);
                    break;

                // 查詢-->會員每月升跌表 ->列印
                case "AccTypeUpDn":
                case "RACCTYPEUPDNRPT":
                    _rpt = new ExRptAccTypeUpDn(__valCollect);
                    // _rtnArr = ExportRptAccTypeUpDn(pIsReturnStream);
                    break;
                //2019-12-25,OP#35293,尊華會將升級&維持身份報表 
                case "RACCTYPEWILLUPDNRPT":
                    _rpt = new ExRptAccTypeWillUpDn(__valCollect);
                    // _rtnArr = ExportRptAccTypeUpDn(pIsReturnStream);
                    break;
                //2019-10-24 OP#34547 查詢-->大額名單報表 ->列印
                case "RHIGHDEPOSITAGENTLSTRPT":
                    _rpt = new ExRptHighDepositAgent(__valCollect);
                    break;

                // 有消費沒轉碼戶口列表
                case "rAgentExpWithoutRollingList":
                    _rpt = new ExRptAgentExpWithoutRollingList(__valCollect);
                    //  _rtnArr = ExportAgentExpenseWithoutRollingList(pIsReturnStream);
                    break;

                // 上/下數 > 場面管理
                case "rAgentWinLoss":
                    _rpt = new ExRptAgentWinLoss(__valCollect);
                    //   _rtnArr = ExportRptAgentWinLoss(pIsReturnStream);
                    break;

                //場面客人報表
                case "rPlaceCust":
                    _rpt = new ExRptPlaceCust(__valCollect);
                    break;

                // 上/下數 > 場面管理 > 獎勵
                case "rReward":
                    _rpt = new ExRptReward(__valCollect);
                    //  _rtnArr = ExportRptReward(pIsReturnStream);
                    break;

                // 查詢-->轉碼查詢-->tab轉碼日/月/年數表
                case "ROLLRPT":
                    _rpt = new ExRptROLLRPT(__valCollect);
                    // ExportAtRptRollRpt(pIsReturnStream);
                    break;
                // 查詢-->存碼狀況查詢-->tab存碼()小時內...-->列印
                case "DepositCond":
                    _rpt = new ExRptDepositCond(__valCollect);
                    // _rtnArr = ExportAtRptDepositCond(pIsReturnStream);
                    break;
                // 場面管理 (輸嬴數)
                case "rEntranceCounterReport":
                    _rpt = new ExRptEntranceCounterReport(__valCollect);
                    // _rtnArr = ExportEntranceCounterReport(pIsReturnStream);
                    break;
                // Hotel Room Printout
                case "rPrintHotelRoomDetails":
                    //       _rpt = new ExRptPrintHotelRoomDetails(__valCollect);
                    // PrintHotelRoomDetails(pIsReturnStream);
                    break;
                // HotelRoomReserved
                case "rRptHotelRoomReserved":
                    _rpt = new ExRptRptHotelRoomReserved(__valCollect);
                    // _rtnArr = ExportAtRptHotelRoomReserved(pIsReturnStream);
                    break;

                #region MthEndAdjustReport

                case "rMthEndAdjustReportForIT":
                    _rpt = new ExRptMthEndAdjustReportForIT(__valCollect);
                    //ExportRptMthEndAdjustReportForIT();
                    break;

                //月結出前調整報表                      --cancel
                case "RMTEADJREPFORACRPT":
                    _rpt = new ExRptMthEndAdjustReportForAccount(__valCollect);
                    //ExportRptMthEndAdjustReportForAccount();
                    //  _rtnArr = ExportRptMthEndAdjustReportForAccount_Simple(pIsReturnStream);
                    break;

                case "rMthEndAdjustReportForMembership":
                    _rpt = new ExRptMthEndAdjustReportForMembership(__valCollect);
                    //ExportRptMthEndAdjustReportForMembership();
                    break;

                #endregion MthEndAdjustReport

                #region GrpReport_RoveReprt

                //巨額報表Rove
                case "rRove":
                    _rpt = new ExRptRove(__valCollect);
                    // _rtnArr = ExportRptRoveReport(pIsReturnStream);
                    break;

                #endregion GrpReport_RoveReprt

                #region Accounting Report

                //什支表
                case "RPROFITANDLOSSREPORT":
                    _rpt = new ExRptProfitAndLossReport(__valCollect);
                    //  _rtnArr = ExportRptProfitAndLossReport(pIsReturnStream);
                    break;

                //損益表
                case "RPROFITANDLOSSREPORTSTANDARDREPORT":
                    _rpt = new ExRptProfitAndLossReport_Standard(__valCollect);
                    //  _rtnArr = ExportRptProfitAndLossReport_Standard(pIsReturnStream);
                    break;

                //資產負責表
                case "RBALANCESHEETSTANDARDREPORT":
                    _rpt = new ExRptBalanceSheet_Standard(__valCollect);
                    //  _rtnArr = ExportRptBalanceSheet_Standard(pIsReturnStream);
                    break;

                //理應匯差表
                case "RACCOUNTRATEDIFFREPORT":
                    _rpt = new ExRptGAccountRateDiff(__valCollect);
                    break;

                //各項攤分
                case "RACCOUNTINGSHAREDITEM":
                    _rpt = new ExRptSharedItem(__valCollect);
                    break;

                //薪金調整表
                case "RINCOMEREPORT":
                    _rpt = new ExRptIncomeReport(__valCollect);
                    break;

                //會計各館薪金表
                case "RCOMPSALARYREPORT":
                    _rpt = new ExRptCompSalaryReport(__valCollect);
                    break;

                //業績分紅表
                case "RINCOMEDIVIDENDREPORT":
                    _rpt = new ExRptIncomeDividendReport(__valCollect);
                    break;

                //支援各館分配表
                case "RACCOUNTINGSUPPORTCOMP":
                    _rpt = new ExRptSupportComp(__valCollect);
                    break;

                //股東盈虧報表
                case "RSHAREHOLDERPROFITANDLOSSREPORT":
                    _rpt = new ExRptShareholderProfitAndLossReport(__valCollect);
                    break;

                //各線轉碼報表
                case "RLINEGRPROLLINGREPORT":
                    _rpt = new ExRptLineGrpRollingReport(__valCollect);
                    break;

                case "RREMITTANCETRANLISTREPORT":
                    _rpt = new ExRptRemittanceTranListReport(__valCollect);
                    break;
                #endregion Accounting Report

                #region GrpReport_Operate

                //營運系統
                // 營運系統-->客人上/下數報表
                case "ROPERATECUSTWLRPT":
                    _rpt = new ExRptOperateCustWLReport(__valCollect);
                    break;

                // 營運系統-->股東上/下數報表 & 營運系統-->公司上/下數報表
                case "ROPERATECOMPWLRPT":
                    _rpt = new ExRptOperateCompWLReport(__valCollect);
                    break;

                // 營運客人前5場分析
                case "OPERATETRANCUSTENQUIRYRPT":
                    _rpt = new ExRptOperateTranCustEnquiryReport(__valCollect);
                    break;

                //股東個人交貨月報表
                //case "rOperateCapitalTranMonthlyReport":
                case "ROPERATECAPITALTRANMRPT":
                    if (__valCollect["pIsSummary"].ToString() == "Y") {
                        _rpt = new ExRptOperateCapitalTranMonthlyReportSummary(__valCollect);
                    } else {
                        _rpt = new ExRptOperateCapitalTranMonthlyReport(__valCollect);
                    }
                    break;

                // 營運系統-->營運報表
                case "ROPERATERPT":
                    _rpt = new ExRptOperateReport(__valCollect);
                    break;
                #endregion GrpReport_Operate

                #region GrpReport_Foreign

                //海外系統
                // 海外系統-->客人上/下數報表
                case "RFOREIGNCUSTWLRPT":
                    if (__valCollect["pForeignV2"].ToString() == "Y") {
                        _rpt = new ExRptForeignCustWLReportV2(__valCollect);
                    } else {
                        _rpt = new ExRptForeignCustWLReport(__valCollect);
                    }
                    // _rtnArr = ExportRptForeignCustWLReport(pIsReturnStream);
                    break;
                // 海外系統-->公司上/下數報表
                case "RFOREIGNCOMPWLRPT":
                    if (__valCollect["pForeignV2"].ToString() == "Y") {
                        _rpt = new ExRptForeignCompWLReportV2(__valCollect);
                    } else {
                        _rpt = new ExRptForeignCompWLReport(__valCollect);
                    }
                    // _rtnArr = ExportRptForeignCustWLReport(pIsReturnStream, true);
                    //_rtnArr = ExportRptForeignCompWLReport(pIsReturnStream);
                    break;

                #endregion GrpReport_Foreign

                #region GrpReport_BPlay

                //上下數報表
                // 上下數報表 --> B數上/下數報表
                case "RBPLAYCUSTWLRPT":
                    _rpt = new ExRptBPlayCustWLReport(__valCollect);
                    // _rtnArr = ExportRptBPlayCustWLReport(pIsReturnStream);
                    break;
                // 海外系統-->公司上/下數報表
                case "rBPlayCompWLReport":
                    _rpt = new ExRptBPlayCompWLReport(__valCollect);
                    // _rtnArr = ExportRptBPlayCustWLReport(pIsReturnStream, true);
                    //_rtnArr = ExportRptBPlayCompWLReport(pIsReturnStream);
                    break;

                #endregion GrpReport_BPlay

                #region Bonus Points Log

                case "rBonusPointsLog":
                    _rpt = new ExRptBonusPointsLog(__valCollect);
                    // _rtnArr = ExportRptBonusPointsLog(pIsReturnStream);
                    break;

                #endregion Bonus Points Log

                #region BPlay Confirm Sheet

                case "rBPlayConfirmSheet":
                    _rpt = new ExRptBPlayConfirmSheet(__valCollect);
                    //  _rtnArr = ExportRptBPlayConfirmSheet(pIsReturnStream);
                    break;

                #endregion BPlay Confirm Sheet

                #region GrpReport_BPlay

                // 海外佔成-->公司上/下數報表
                case "rFBPlayCompWLReport":
                    _rpt = new ExRptFBPlayCompWLReport(__valCollect);
                    //  _rtnArr = ExportRptFBPlayCompWLReport(pIsReturnStream, true);
                    break;

                #endregion GrpReport_BPlay

                #region FBPlay Confirm Sheet

                case "rFBPlayConfirmSheet":
                    _rpt = new ExRptFBPlayConfirmSheet(__valCollect);
                    // _rtnArr = ExportRptFBPlayConfirmSheet(pIsReturnStream);
                    break;

                #endregion FBPlay Confirm Sheet

                #region 賭場上下數報表
                // 賭場上下數報表
                case "RCOMPWINLOSSRPT":
                    _rpt = new ExRptCompWinLoss(__valCollect);
                    break;
                #endregion
                #endregion NoUse                

                #region B數->B數佣金設定表
                case "rBPlaySettleItemSet":
                    _rpt = new ExRptBPlaySettleItemSet(__valCollect);
                    // _rtnArr = ExportAtRptSettleItemSet(pIsReturnStream);
                    break;
                #endregion

                case "ExMDShiftUsrTemplate":
                    _rpt = new ExMDShiftUsrTemplate(__valCollect);
                    break;

                #region 博彩信貸日誌
                case "RRPTGAMBLINGIOU":
                    _rpt = new ExRptGamblingIOU(__valCollect);
                    break;
                #endregion

                #region 場面數修改明細報表(PLACEDTLCHGRPT)
                // 場面數修改明細報表

                case "PLACEDTLCHGRPT":
                    _rpt = new ExRptPlaceDtlChange(__valCollect);
                    //  _rtnArr = ExportRptFollower(pIsReturnStream);
                    break;
                #endregion


                #region 集團上下數報表
                // 集團上下數報表
                case "RCOMPWINLOSSROLLINGRPT":
                    _rpt = new ExRptCompWinLossRolling(__valCollect);
                    break;
                #endregion


                case "RMARKERIOULOANDAYRPT":
                    _rpt = new ExRptDirectCreditMarkerIOULoanDay(__valCollect);
                    break;

                #region 原跟進入場拍卡/行動碼記錄報表
                //原跟進入場拍卡/行動碼記錄報表
                case "AGENTMDCONTACTNOTERPT":
                    _rpt = new AgentMDContactNoteRPT(__valCollect);
                    break;
                #endregion

                #region 客戶背景資料報告
                //MDAGENTINFO
                case "MDAGENTINFO":
                    _rpt = new ExRptMDAgentInfo(__valCollect);
                    break;
                #endregion

                #region 客戶背景資料報告查詢報表(記錄查詢過的員工)
                case "MDAGENTINFOENQUIRYHISTORYRPT":
                    _rpt = new ExRptMDAgentInfoEnquiryHistory(__valCollect);
                    break;
                #endregion

                #region MD戶口批量編輯Sample
                //MDAGENTINFO
                case "ExMDAGENTFOLLOWMOVEMENTDTL_Template":
                case "ExVIPAGENTFOLLOWMOVEMENTDTL_Template":
                case "ExMEMAGENTFOLLOWMOVEMENTDTL_Template":
                    _rpt = new ExMDAgentFollowMovementDtlTemplate(__valCollect);
                    break;
                #endregion
                #region 戶口身份批量管理 Template
                // 戶口身份批量管理 Template
                case "ExAGENTTYPEIMPORTDTL_Template":
                    _rpt = new ExAgentTypeImportDtl_Template(__valCollect);

                    break;

                #endregion

                #region 會籍導入 Template
                case "EXAGENTACCOUNTTYPEIMPORTDTL_Template":
                    _rpt = new ExAgentAccountTypeImportDtl_Template(__valCollect);

                    break;

                #endregion

                #region KPI 業績佣金設置 Template / KPI 職級佣金佔成設定 Template / KPI回M及開發目標設定
                case "ExKPICommSet_Template": // KPI 業績佣金設置
                case "ExKPIRoleCommSet_Template": // KPI 職級佣金佔成設定
                case "ExKPITeamTargetCommSet_Template": // KPI回M及開發目標設定
                    _rpt = new ExAllKPICommSetTemplate(__valCollect);
                    break;
                #endregion

                #region 回M佣金報表
                case "RETURNMCOMMSETRPT":
                    _rpt = new ReturnMCommSetRPT(__valCollect);

                    break;

                #endregion

                #region MD戶口歷史跟進人
                case "RAGENTFOLLOWHISTORYRPT":
                    _rpt = new ExRptAgentFollowHistory(__valCollect);
                    break;
                #endregion

                #region MD戶口週期跟進
                case "MDPERIODFOLLOW":
                    _rpt = new ExRptMDPeriodFollow(__valCollect);
                    break;
                #endregion

                #region MD約會/接觸報表
                case "RMDCONTACTTRANLSTRPT":
                    _rpt = new ExRptMDContactTranList(__valCollect);
                    break;
                #endregion

                #region VIP水錢/服務/見客/工作 記錄報表
                case "ROLLTRANINTOUCHRPT": //見客
                    _rpt = new ExRptRollTranInTouch(__valCollect);
                    break;

                case "VIPSERVICERECORDRPT": //VIP服務記錄報表
                    _rpt = new ExRptServiceRecord(__valCollect);
                    break;

                case "VIPREALTIMEWORKRPT": //VIP工作記錄報表
                    _rpt = new ExRptRealTimeWorkRecord(__valCollect);
                    break;

                case "VIPTIPSTRANRPT": //水錢
                    _rpt = new ExRptTipsTranReport(__valCollect);
                    break;

                #endregion

                #region KPI報表
                case "KPIMDACHIEVEMENTDTLRPT": //MD 業績明細報表
                    _rpt = new KPIMDACHIEVEMENTDTLRPT(__valCollect);
                    break;


                case "KPIMDMARKERDTLRPT": //MD MARKER 明細報表
                    _rpt = new KPIMDMARKERDTLRPT(__valCollect, "");
                    break;
                case "KPIMDMARKERDTLRPT_OP": //MD MARKER 明細報表
                    _rpt = new KPIMDMARKERDTLRPT(__valCollect, "Y");
                    break;

                case "KPIMDCOMMISSIONDTLRPT": //MD佣金明細報表
                    _rpt = new KPIMDCOMMISSIONDTLRPT(__valCollect, "");
                    break;
                case "KPIMDCOMMISSIONDTLRPT_OP": //MD佣金明細報表(營運)
                    _rpt = new KPIMDCOMMISSIONDTLRPT(__valCollect, "Y");
                    break;
                case "KPIMDCOMMISSIONSUMMARYRPT": //MD佣金總表
                    _rpt = new KPIMDCOMMISSIONSUMMARYRPT(__valCollect);
                    break;

                case "KPIMDAGENTYEARMTHRETURNLOSTRPT": //KPI 週期回頭及流失戶口報表
                    _rpt = new ExRptAgentYearMthReturnLostRpt(__valCollect);
                    break;

                #endregion

                #region 尊悅會升降級報表(AGENTACCTYPEGUPDOWNLEVELRPT)
                // 2019-10-10 OP#31166 Add 報表: MD報表->尊悅會升降級報表  
                case "AGENTACCTYPEGUPDOWNLEVELRPT":
                    _rpt = new ExRptAgentAccTypeGUpDownLevel(__valCollect);
                    break;
                #endregion

                #region 尊悅卡（內部條件）報表(RAGENTACCTYPEGINTERNALCONDRPT)
                // 2019-11-18 OP#34955 Add 報表: MD報表->尊悅卡（內部條件）報表  
                case "RAGENTACCTYPEGINTERNALCONDRPT":
                    _rpt = new ExRptAgentAccTypeGInternalCond(__valCollect);
                    break;
                #endregion

                #region 特批開戶報表
                case "RAGENTSPECIALCREATERPT": //特批開戶報表
                    _rpt = new ExRptAgentSpecialCreate(__valCollect);
                    break;
                #endregion
                #region 業績歸屬報表
                case "MDCOMMFOLLOWRPT": //業績歸屬報表
                    _rpt = new ExRptMDCOMMRpt(__valCollect);
                    break;
                #endregion

                #region MD 批額轉碼倍數報表
                case "KPIMDCREDITROLLINGRATIORPT": //MD 批額轉碼倍數報表
                    _rpt = new ExRptCreditRollingRatioRpt(__valCollect);
                    break;
                #endregion

                #region MD 組別管理業績數據報表
                case "MDTEAMACHIEVEDATARPT": //MD 組別管理業績數據報表
                    _rpt = new ExRptTeamAchieveData(__valCollect);
                    break;
                #endregion

                #region MD戶口資料完善報表
                case "MDAGENTDETAILINFO": //MD戶口資料完善報表
                    _rpt = new ExRptMDAgentDetailInfo(__valCollect);
                    break;
                #endregion

                #region VIP飯局/約會/應酬報表
                case "VIPCONTACTTRANRPT":
                    _rpt = new ExRptCRMContactTran(__valCollect);
                    break;
                #endregion

                #region VIP見客管理報表
                case "VIPROllTRANINTOUCHMANAGEMENTRPT":
                    _rpt = new ExRptRollTranInTouchManagement(__valCollect);
                    break;
                #endregion

                #region Poker 玩家出碼及上下數報表
                case "POKERAGENTROLLANDWINLOSSRPT":
                    _rpt = new ExRptPokerAgentRollAndWinLoss(__valCollect);
                    break;
                #endregion

                #region Poker 上下數月結總表
                case "POKERMTHWINLOSSRPT":
                    _rpt = new ExRptPokerMthWinLoss(__valCollect);
                    break;
                #endregion

                #region Poker 出碼總數表
                case "POKERAGENTTOTALROLLING":
                    _rpt = new ExRptRptPokerTotalRolling(__valCollect);
                    break;
                #endregion

                #region Poker 簽碼戶口及上線佣金報表
                case "POKERAGENTANDUPLVLAGENTCOMMAMT":
                    _rpt = new ExRptPokerAgentAndUpLvlAgentCommAmt(__valCollect);
                    break;
                #endregion

                #region 
                case "POKERCOUNTERBAL":
                    _rpt = new ExRptRptPokerCounterBal(__valCollect);
                    break;
                #endregion

                #region 一條龍服務管理
                case "rRollingCenterListReport":
                    _rpt = new ExRptRollingCenterListReport(__valCollect);
                    break;
                #endregion

                #region 黑名單報表 
                //OP#26107,2019-08-26 黑名單報表
                case "RCUSTBLACKLISTTRANLOGRPT":
                    _rpt = new ExRptBlackListTranLog(__valCollect);
                    break;
                //2020-02-19 OP#36299 FEATURE 黑名單管理優化 黑名單報表
                case "rBlackListReport":
                    _rpt = new ExRptBlackListReport(__valCollect);
                    break;

                // 2020-04-26 OP#35169,新增黑名單匯入功能 FEATURE
                case "EXBLACKLISTIMPORTDTL_Template":
                    _rpt = new ExBlackListImportDtl_Template(__valCollect);

                    break;
                #endregion

                #region MD戶口復甦報表
                case "MDAGENTLOSSRECOVER":
                    _rpt = new ExRptMDAgentLossRecover(__valCollect);
                    break;
                #endregion

                #region 禮遇兌換報表(RIOUPENASETTLERPT)
                // 禮遇兌換報表
                case "GIFTTRANRPT":
                    _rpt = new ExRptGiftTran(__valCollect);
                    //  _rtnArr = ExRptPitContact(pIsReturnStream);
                    break;
                #endregion

                #region 戶口禮遇卷報表(RIOUPENASETTLERPT)
                // 禮遇兌換報表
                case "GIFTSUMMARYRPT":
                    _rpt = new ExRptGiftSummary(__valCollect);
                    //  _rtnArr = ExRptPitContact(pIsReturnStream);
                    break;
                #endregion

                #region 禮遇特批記錄報表(RIOUPENASETTLERPT)
                // 禮遇兌換報表
                case "GIFTAPPROVALRPT":
                    _rpt = new ExRptGiftApprovalRecord(__valCollect);
                    //  _rtnArr = ExRptPitContact(pIsReturnStream);
                    break;
                #endregion

                #region 新舊存款報表(RIOUPENASETTLERPT)
                // 新舊存款報表
                case "RCHIPTRANON":
                    _rpt = new ExRptChipTranONReport(__valCollect);
                    break;
                #endregion



                #region 權根管理
                // 權根管理
                case "rRoleFunctionListReport":
                    _rpt = new ExRptRoleFunctionList(__valCollect);
                    break;
                #endregion

                default:
                    //PrintTest("Error Param");
                    throw new Exception("Excel Report Not implement，ReportName: " + pReportName);

            }
            if (_rpt != null) {
                _rtnArr = _rpt.ExportExcelReport();
            }

            return _rtnArr;
        }

        #endregion "Excel Entrance"
    }


}
