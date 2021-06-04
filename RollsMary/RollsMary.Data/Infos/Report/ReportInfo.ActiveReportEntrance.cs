using RollsMary.Data.Infos.Report;
using System;
using System.Web;

namespace RollsMary.Data.Infos {
    public partial class ReportInfo {
        public byte[] GetActiveReport(string bToken) {
            string _msg = "";
            UtilInfo _ui = new UtilInfo();
            byte[] _rtnArr = new byte[0];

            try {
                if (__valCollect == null) {
                    string _param = _ui.UseAccessToken(bToken, true, ref _msg);
                    if (_param != "") {
                        __valCollect = HttpUtility.ParseQueryString(_param);
                    }
                }
                if (__valCollect["pReport"] is string) __reportName = __valCollect["pReport"].ToString();
                _rtnArr = SetActiveReport(__reportName);
            } catch (Exception ex) {
                AcsUtils.WriteEvtLog("error", "ActiveReport-Page_Load", ex);
                throw ex;
            }
            return _rtnArr;
        }

        private byte[] SetActiveReport(string pReportName) {
            byte[] _rtnArr = new byte[0];
            IActiveReport _rpt = null;
            //  string pShowType;
            switch (pReportName) {

                //借貸現況表
                case "RMARKERRPT":
                    _rpt = new AtRptMarkerReport(__valCollect);
                    break;

                //借貸提存表
                case "RMARKERTRANRPT":
                    _rpt = new AtRptMarkerTranReport(__valCollect);
                    break;

                //(營運, 海外)借貸現況表
                case "RSPECIALMARKERRPT":// 營運, 海外Marker借貸表  --ok
                    //報表-->營運, 海外Marker借貸表
                    //ExportAtRptSpecialMarkerReport(__valCollect);
                    _rpt = new AtRptSpecialMarkerReport(__valCollect, "Y");
                    break;
                case "RFORSPECIALMARKERRPT":
                    _rpt = new AtRptSpecialMarkerReport(__valCollect, "F");
                    break;

                //轉碼細數表                             --ok
                case "ROLLING2RPT":
                    //查詢-->存碼狀況查詢-->tab存碼細/總數表->細數表
                    // ExportAtRptRollingDetails();
                    _rpt = new AtRptRollingDetailsReport(__valCollect);
                    break;
                //轉碼細數表-DICJ                             --ok
                case "ROLLING2RPT_DICJ":
                    //查詢-->存碼狀況查詢-->tab存碼細/總數表->細數表
                    _rpt = new AtRptRollingDetailsReport_DICJ(__valCollect);
                    break;

                //存碼報表-->存碼細數表
                case "CHIPSTORE1RPT":
                    _rpt = new AtRptChipStore1Report(__valCollect);
                    //ExportAtRptChipStore1
                    break;
                case "CHIPSTORE1RPT_NOLINEGRP":
                    _rpt = new AtRptChipStore1Report_NoLineGrp(__valCollect);
                    //ExportAtRptChipStore1_NoLineGrp
                    break;
                //欠前消費報表-->下線欠前消費報表          --ok
                case "REXPENSEBFSUMRPT":
                    // ExportAtRptExpenseBF_Sum();
                    _rpt = new AtRptExpenseBF_SumReport(__valCollect);
                    break;

                case "rSalarySummary": //碼佣糧單
                    //ExportAtRptSalarySummary_Select();
                    _rpt = new AtRptSalarySummary_SelectReport(__valCollect);
                    break;

                case "rSalaryComplex": //綜合碼佣糧單
                    _rpt = new AtRptSalaryComplex_SelectReport(__valCollect);
                    break;

                case "rSalaryComplex2": //綜合碼佣糧單
                    _rpt = new AtRptSalaryComplex_SelectReport2(__valCollect);
                    break;

                case "rSalaryStatement": // 201604 新版綜合碼佣糧單
                    _rpt = new AtRptSalaryStatement(__valCollect);
                    break;

                case "RCREDITCONTROL_AGENT_TRACE_RPT": //信貸監控個人報表
                    _rpt = new AtRptCreditControl_Agent_TraceReport(__valCollect);
                    break;

                case "RACCAPPFORM": // 貴賓會申請表 (開戶表)
                    _rpt = new AtRptAccAppFormReport(__valCollect);
                    break;

                case "RACCQUEFORM": // 滿意度及問卷調查表
                    _rpt = new AtRptAccQueFormAllReport(__valCollect);
                    break;

                case "RACCQUEFORMBYDATE": // 滿意度及問卷調查表 BY DATE
                    _rpt = new AtRptAccQueFormReportByDate(__valCollect);
                    break;
                //case "ROVEREPORT":
                //    _rtnArr = new ExRoveReport(__valCollect).ExportExcelReport();
                //    //System.IO.File.WriteAllBytes("D:\\xxx.pdf", _rtnArr);
                //    break;
                //客戶背景資料報告
                case "MDAGENTINFO":
                    _rpt = new RptMDAgentInfo(__valCollect);
                    break;
                // MD - 殺數報表V3 RMDWINLOSSRPTV3
                case "RMDWINLOSSRPTV3":

                    _rpt = new Report.OtherReport.RptMDWinLossV3(__valCollect);
                    break;
                // MD - 殺數報表V4 RMDWINLOSSRPTV4
                case "RMDWINLOSSRPTV4":

                    _rpt = new Report.OtherReport.RptMDWinLossV4(__valCollect);
                    break;
                case "RMDWINLOSSRPTV5":

                    _rpt = new Report.OtherReport.RptMDWinLossV5(__valCollect);
                    break;

                #region NoUse In Report

                case "RIOUPENALTYSTARPT": //M息現況列表    --ok
                    //查詢-->IOU狀況查詢->總數表
                    // ExportAtRptIOU2();
                    _rpt = new AtRptIOU2Report(__valCollect);
                    break;

                case "RTOPVIPROLLTREERPT": //VIP轉賬報表        --ok
                    //ExportAtRptTopVIPRollTree();
                    _rpt = new AtRptTopVIPRollTreeReport(__valCollect);
                    break;

                case "RVIPUSAGERPT":
                    // ExportAtRptHotelRoomReserved();
                    _rpt = new AtRptHotelRoomReservedReport(__valCollect);

                    break;

                case "RCHIPTRANRPT": //存碼出入數表   --ok
                    //報表-->存碼報表
                    //ExportAtRptChipTran();
                    _rpt = new AtRptChipTranReport(__valCollect);
                    break;

                // RSETTTRANINSLSTRPT
                case "rSettleTranInstant": // 即出碼佣糧單  --ok
                    //ExportAtRptSettleTranInstant();
                    _rpt = new AtRptSettleTranInstantReport(__valCollect);
                    break;
                // RSETTTRANINSLSTRPT
                case "rSettleTranInstantV2": // 即出碼佣糧單  V2
                    //ExportAtRptSettleTranInstant();
                    _rpt = new AtRptSettleTranInstantV2Report(__valCollect);
                    break;
                case "rSettleTranInstantV3": // 即出碼佣糧單  V3
                    //ExportAtRptSettleTranInstant();
                    _rpt = new AtRptSettleTranInstantV3Report(__valCollect);
                    break;

                //上下數報表                             --ok
                case "RCUSTWINLOSSRPT":
                    //查詢-->上/下數查詢
                    //ExportAtRptCustWinLoss();
                    _rpt = new AtRptCustWinLossReport(__valCollect);
                    break;

                //轉碼總數表                             --ok
                case "ROLLING1RPT":
                    //查詢-->存碼狀況查詢-->tab存碼細/總數表->總數表
                    // ExportAtRptChipStore2();
                    //_rpt = new AtRptChipStore2Report(__valCollect);
                    _rpt = new AtRptRolling1Report(__valCollect);
                    break;

                case "ROLLRPT":
                    //查詢-->轉碼查詢-->tab轉碼日/月/年數表
                    //ExportAtRptRollRpt();
                    _rpt = new AtRptRollRptReport(__valCollect);
                    break;

                case "Rolling1"://轉碼報表    
                    //查詢-->轉碼查詢-->tab轉碼查詢->列印
                    // ExportAtRptRollingAll("H");
                    //    _rpt = new AtRptRollingAllReport(__valCollect, pShowType);
                    break;

                case "Rolling1a"://轉碼報表 (細數表-level Group)    
                    //查詢-->轉碼查詢-->tab轉碼查詢->列印
                    //ExportAtRptRollingAll("D");
                    //    _rpt = new AtRptRollingAllReport(__valCollect,pShowType);
                    break;

                case "Rolling2": //轉碼細數表    
                    //查詢-->轉碼查詢-->tab轉碼查詢->列印轉碼細數表
                    //ExportAtRptRollingDetails();
                    _rpt = new AtRptRollingDetailsReport(__valCollect);
                    break;

                case "DepositCond":  //存碼狀態查詢  
                    //查詢-->存碼狀況查詢-->tab存碼()小時內...-->列印
                    //ExportAtRptDepositCond();
                    _rpt = new AtRptDepositCondReport(__valCollect);
                    break;

                case "AccTypeUpDn"://會員每月升跌表  
                    //查詢-->會員級別查詢->列印
                    //ExportAtRptAccTypeUpDn();
                    _rpt = new AtRptAccTypeUpDnReport(__valCollect);
                    break;

                case "rExpenseTranReport":    // Expense Tran Report
                    //ExportAtRptExpenseTran(pReportName);
                    _rpt = new AtRptExpenseTranReport(__valCollect);
                    break;

                case "rExpenseTranKioskReport":    // Expense Tran Report
                    //ExportAtRptExpenseTranForKiosk();
                    _rpt = new AtRptExpenseTranForKioskReport(__valCollect);
                    break;

                case "eCounterBal": //櫃數表  
                    //轉碼-->櫃數表-->開啟更數資料-->列印
                    // ExportAtRptCounterBal();
                    _rpt = new AtRptCounterBalReport(__valCollect);
                    break;

                case "eCounterBalV2": //櫃數表  
                    //轉碼-->櫃數表-->開啟更數資料-->列印
                    //ExportAtRptCounterBalV2();
                    _rpt = new AtRptCounterBalV2Report(__valCollect);
                    break;

                case "eCounterBalAllSettle":
                    //ExportAtRptCounterBalSettle();
                    _rpt = new AtRptCounterBalSettleReport(__valCollect);
                    break;

                case "rSettleTranInstant_Foregin": // 即出碼佣糧單 (Foregin Site)
                    //ExportAtRptSettleTranInstant_Foregin();
                    _rpt = new AtRptSettleTranInstant_ForeginReport(__valCollect);
                    break;

                case "rNewAgentCodeLst":
                    // ExportRptNewAgentCodeLst();
                    _rpt = new AtRptNewAgentCodeLstReport(__valCollect);
                    break;

                case "RollingCard": // 轉碼卡 , Testing Only
                    //ExportRollingCardPrintOut();
                    _rpt = new AtRollingCardPrintOutReport(__valCollect);
                    break;

                case "eCounterBalAllSettleV2":
                    // ExportAtRptCounterBalSettleV2();
                    _rpt = new AtRptCounterBalSettleV2Report(__valCollect);
                    break;

                //股東個人交貨月報表
                case "AtRptOperateCapitalTranMonthlyReport":
                    //  ExportAtRptOperateCapitalTranMonthly();
                    _rpt = new AtRptOperateCapitalTranMonthlyReport(__valCollect);
                    break;

                // 營運系統-->上/下數報表
                case "ROPERATECOMPWLRPT":
                    //ExportAtRptOperateCompWLReport();
                    _rpt = new AtRptOperateCompWLReport(__valCollect);
                    break;

                case "ROPERATECUSTWLRPT":
                    //ExportAtRptOperateWLCustReport();
                    _rpt = new AtRptOperateWLCustReport(__valCollect);
                    break;
                case "ROPERATECAPITALTRANMRPT":
                    _rpt = new AtRptOperateCapitalTranMonthlyReport(__valCollect);
                    break;
                //戶口->巨額報表管理
                case "ROVERPT":
                    _rpt = new RptRoveReport(__valCollect);
                    break;
                case "BATCHROVERPT":
                    _rpt = new RptBatchRoveReport(__valCollect);
                    break;
                //[市場部系統]新代理跟進
                case "AtRptMDAgentFollowReport":
                    _rpt = new AtRptMDAgentFollowMovementDtlReport(__valCollect);
                    break;

                default:
                    //PrintTest("Error Param: " + __param + ":" + __token);
                    throw new Exception("Pdf Report Not implement，ReportName: " + pReportName);


                    #endregion GrpReport_Operate
            }

            if (_rpt != null) {
                _rtnArr = _rpt.ExportPDFReport();
            }

            return _rtnArr;
        }
    }
}