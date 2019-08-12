using AcsFabric.Data.Helper;
using Newtonsoft.Json;
//using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Data.Helpers;
//using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Data.WS_CRM;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.WebAPI.SUN.DataContext.SUNDataContext;
using RollsMary.WebAPI.SUN.Models.RequestModels;
using System;
using System.Collections.Generic;
using System.Configuration;
//using System.DirectoryServices;
//using System.DirectoryServices.AccountManagement;
using System.IO;
using System.Linq;
using System.Net;
using System.Text;
using System.Text.RegularExpressions;
using System.Xml;
using System.Xml.Linq;

namespace RollsMary.WebAPI.SUN.Service
{
    public partial class WebApiInfo
    {
        private string connectionString = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        private string connectionString_rpt = ConfigurationManager.ConnectionStrings["RollsMaryRptConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryRptConnectionString"].ConnectionString;
        private string CRMConnectionString = ConfigurationManager.ConnectionStrings["CRMConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["CRMConnectionString"].ConnectionString;
        private string connectionString_api = ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"].ConnectionString;


        public WebApiInfo()
        {
            InitSysInfo.Instance.Init();
        }
        

        private string UOApiAddress()
        {

            //    = AcsUtils.GetWebConfigValue("UOProtocol") + "://" + AcsUtils.GetWebConfigValue("UOAddress");

            using (SUNDataContext _dc = new SUNDataContext(connectionString_rpt))
            {
                _dc.CommandTimeout = AcsUtils.GetTimeoutTime();

                return _dc.GetSysTable_ByItemCode("UO_URL").Select(s => s.wValue).FirstOrDefault();
            }
        }

        private string UOAppAddress()
        {

            //= AcsUtils.GetWebConfigValue("UOAppProtocol") + "://" + AcsUtils.GetWebConfigValue("UOAppAddress");

            using (SUNDataContext _dc = new SUNDataContext(connectionString_rpt))
            {
                _dc.CommandTimeout = AcsUtils.GetTimeoutTime();

                return _dc.GetSysTable_ByItemCode("UOAPP_URL").Select(s => s.wValue).FirstOrDefault() ?? "";
            }

        }


        private string __Default_LocationGrp = "mac01";


        // 1.1   Get Agent Summary (戶口概況)
        public List<SUN_GetAgentSummaryResult> SUN_GetAgentSummary(SUN_AgentSummaryRt pRt, ref string pMsg)
        {
            List<SUN_GetAgentSummaryResult> _rtnList = new List<SUN_GetAgentSummaryResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    //string _yearMth = "";
                    if (string.IsNullOrEmpty(pRt.yearmth))
                    {
                        GetCompShiftResult _compShift = _dc.GetCompShift(10, "", "", 20, 1).OrderByDescending(q => q.wYear).ThenByDescending(q => q.wMonth).FirstOrDefault();
                        pRt.yearmth = _compShift.wYear + _compShift.wMonth;
                    }
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUN_GetAgentSummary(pRt.agent_codein, pRt.yearmth).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        //1.2.3  Get Agent Rolling Detail (戶口概況- 即出轉碼明細)
        public List<SUN_GetAgentSummaryDetailResult> SUN_GetAgentSummaryDetail(SUN_AgentSummaryDetailRt pRt, ref string pMsg)
        {
            List<SUN_GetAgentSummaryDetailResult> _rtnList = new List<SUN_GetAgentSummaryDetailResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.SUN_GetAgentSummaryDetail(pRt.agent_codein, pRt.currency_code, pRt.show_type, pRt.show_sub, pRt.yearmth).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentSummaryDetail", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUN_GetAgentCardBalResult> SUN_GetAgentCardBal(SUN_AgentCardBalRt pRt, ref string pMsg)
        {
            List<SUN_GetAgentCardBalResult> _rtnList = new List<SUN_GetAgentCardBalResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.SUN_GetAgentCardBal(pRt.agent_codein, pRt.yearmth).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentCardBal", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUN_GetAgentSavingDetailResult> SUN_GetAgentSavingDetail(SUN_AgentSavingDetailRt pRt, ref string pMsg)
        {
            List<SUN_GetAgentSavingDetailResult> _rtnList = new List<SUN_GetAgentSavingDetailResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.SUN_GetAgentSavingDetail(pRt.agent_codein, pRt.currency_code, pRt.yearmth).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentSavingDetail", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<SUN_GetAgentExpenseDetailResult> SUN_GetAgentExpenseDetail(SUN_AgentExpenseDetailRt pRt, ref string pMsg)
        {
            List<SUN_GetAgentExpenseDetailResult> _rtnList = new List<SUN_GetAgentExpenseDetailResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.SUN_GetAgentExpenseDetail(pRt.agent_codein, pRt.currency_code, pRt.yearmth, pRt.exp_type).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentExpenseDetail", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUN_GetAgentPointDtlByMthResult> SUN_GetAgentPointDtlByMth(SUN_AgentPointDtlByMthRt pRt, ref string pMsg)
        {
            List<SUN_GetAgentPointDtlByMthResult> _rtnList = new List<SUN_GetAgentPointDtlByMthResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString))
                {

                    //Call Month end sp to calculate

                    int? ErrCode = 0;
                    //string _yearMth = "";
                    if (string.IsNullOrEmpty(pRt.yearmth))
                    {
                        GetCompShiftResult _compShift = _dc.GetCompShift(10, "", "", 20, 1).OrderByDescending(q => q.wYear).ThenByDescending(q => q.wMonth).FirstOrDefault();
                        //_yearMth = _compShift.wYear + _compShift.wMonth;
                        pRt.yearmth = _compShift.wYear + _compShift.wMonth;
                    }

                    MthEndInfoGenerate(pRt.yearmth, pRt.agent_codein, 1000000000, ref ErrCode, ref pMsg);
                    if (pMsg == "OK")
                    {
                        using (SUNDataContext _dc_rpt = new SUNDataContext(connectionString_rpt))
                        {
                            pMsg = "";
                            _rtnList = _dc_rpt.SUN_GetAgentPointDtlByMth(pRt.agent_codein, pRt.yearmth, pRt.currency_code, pRt.points_type).ToList();
                            pMsg = "OK";
                        }
                    }
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentPointDtlByMth", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // 1.8   Get Agent B/F Detail Summary (本積分明細)
        // 1.9  Get Agent B/F Expense Detail Summary 欠前消費明細
        public List<SUN_GetAgentBFSummaryResult> SUN_GetAgentBFSummary(SUN_AgentBFSummaryRt pRt, ref string pMsg)
        {
            List<SUN_GetAgentBFSummaryResult> _rtnList = new List<SUN_GetAgentBFSummaryResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.SUN_GetAgentBFSummary(pRt.agent_codein, pRt.item_type, pRt.currency_code, pRt.points_type, pRt.expiry_type, pRt.yearmth, pRt.exp_type).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentBFSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 1.10   Get Agent Current Month Point Summary (本月積分)
        public List<SUN_GetAgentPointResult> SUN_GetAgentPoint(SUN_AgentPointRt pRt, ref string pMsg)
        {
            List<SUN_GetAgentPointResult> _rtnList = new List<SUN_GetAgentPointResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString))
                {

                    //string _yearMth = "";
                    if (string.IsNullOrEmpty(pRt.yearmth))
                    {
                        GetCompShiftResult _compShift = _dc.GetCompShift(10, "", "", 20, 1).OrderByDescending(q => q.wYear).ThenByDescending(q => q.wMonth).FirstOrDefault();
                        //_yearMth = _compShift.wYear + _compShift.wMonth;
                        pRt.yearmth = _compShift.wYear + _compShift.wMonth;
                    }

                    using (SUNDataContext _dc_rpt = new SUNDataContext(connectionString_rpt))
                    {
                        _rtnList = _dc_rpt.SUN_GetAgentPoint(pRt.agent_codein, pRt.yearmth).ToList();
                        pMsg = "OK";
                    }

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentPoint", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 1.11   Get Freeze IOU Detail 凍結貸款明細
        public List<SUN_GetFreezeDepositDtlResult> SUN_GetFreezeDepositDtl(SUN_GetFreezeDepositDtlRt pRt, ref string pMsg)
        {
            List<SUN_GetFreezeDepositDtlResult> _rtnList = new List<SUN_GetFreezeDepositDtlResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.SUN_GetFreezeDepositDtl(pRt.agent_codein, pRt.currency_code ?? "").ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetFreezeDepositDtl", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 1.12   Get Agent Commission (戶口個人佣金)
        public List<SUN_GetAgentCommissionResult> SUN_GetAgentCommission(SUN_AgentCommissionRt pRt, ref string pMsg)
        {
            List<SUN_GetAgentCommissionResult> _rtnList = new List<SUN_GetAgentCommissionResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString))
                {
                    int? ErrCode = 0;
                    //string _yearMth = "";
                    if (string.IsNullOrEmpty(pRt.yearmth))
                    {
                        GetCompShiftResult _compShift = _dc.GetCompShift(10, "", "", 20, 1).OrderByDescending(q => q.wYear).ThenByDescending(q => q.wMonth).FirstOrDefault();
                        pRt.yearmth = _compShift.wYear + _compShift.wMonth;
                    }

                    MthEndInfoGenerate(pRt.yearmth, pRt.agent_codein, 1000000000, ref ErrCode, ref pMsg);
                    if (pMsg == "OK")
                    {
                        using (SUNDataContext _dc_rpt = new SUNDataContext(connectionString_rpt))
                        {
                            pMsg = "";
                            _rtnList = _dc_rpt.SUN_GetAgentCommission(pRt.agent_codein, pRt.yearmth).ToList();
                            pMsg = "OK";
                        }
                    }
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentCommission", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 1.13   Get Agent Summary In HKD (戶口概況-折算成HKD)
        public List<SUN_GetAgentSummaryInHKDResult> SUN_GetAgentSummaryInHKD(SUN_GetAgentSummaryInHKDRt pRt, ref string pMsg)
        {
            List<SUN_GetAgentSummaryInHKDResult> _rtnList = new List<SUN_GetAgentSummaryInHKDResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    //string _yearMth = "";
                    if (string.IsNullOrEmpty(pRt.yearmth))
                    {
                        GetCompShiftResult _compShift = _dc.GetCompShift(10, "", "", 20, 1).OrderByDescending(q => q.wYear).ThenByDescending(q => q.wMonth).FirstOrDefault();
                        pRt.yearmth = _compShift.wYear + _compShift.wMonth;
                    }
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUN_GetAgentSummaryInHKD(pRt.agent_codein, pRt.yearmth).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentSummaryInHKD", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 1.14   Get Agent Marker In HKD (戶口總貸款-折算成HKD)
        public List<SUN_GetAgentMarkerInHKDResult> SUN_GetAgentMarkerInHKD(SUN_GetAgentMarkerInHKDRt pRt, ref string pMsg)
        {
            List<SUN_GetAgentMarkerInHKDResult> _rtnList = new List<SUN_GetAgentMarkerInHKDResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    //string _yearMth = "";
                    if (string.IsNullOrEmpty(pRt.yearmth))
                    {
                        GetCompShiftResult _compShift = _dc.GetCompShift(10, "", "", 20, 1).OrderByDescending(q => q.wYear).ThenByDescending(q => q.wMonth).FirstOrDefault();
                        pRt.yearmth = _compShift.wYear + _compShift.wMonth;
                    }
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUN_GetAgentMarkerInHKD(pRt.agent_codein, pRt.yearmth).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentMarkerInHKD", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 1.15   Get Agent Net Point In HKD (戶口積分餘額-折算成HKD)
        public List<SUN_GetAgentNetPointInHKDResult> SUN_GetAgentNetPointInHKD(SUN_GetAgentNetPointInHKDRt pRt, ref string pMsg)
        {
            List<SUN_GetAgentNetPointInHKDResult> _rtnList = new List<SUN_GetAgentNetPointInHKDResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    //string _yearMth = "";
                    if (string.IsNullOrEmpty(pRt.yearmth))
                    {
                        GetCompShiftResult _compShift = _dc.GetCompShift(10, "", "", 20, 1).OrderByDescending(q => q.wYear).ThenByDescending(q => q.wMonth).FirstOrDefault();
                        pRt.yearmth = _compShift.wYear + _compShift.wMonth;
                    }

                    _dc.CommandTimeout = 180;

                    _rtnList = _dc.SUN_GetAgentNetPointInHKD(pRt.agent_codein, pRt.yearmth).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentSummaryInHKD", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 2.1   Get Share Dashboard Top10 Rolling (戶口簡報-十大股東組轉碼)
        public List<SUN_GetShareRollingRankResult> SUN_GetShareRollingRank(SUN_ShareRollingRankRt pRt, ref string pMsg)
        {
            List<SUN_GetShareRollingRankResult> _rtnList = new List<SUN_GetShareRollingRankResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.SUN_GetShareRollingRank(pRt.agent_codein, pRt.period, pRt.recordNo).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetShareRollingRank", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 2.2   Get Agent Dashboard Top5 Rolling (戶口簡報-五大下線轉碼)
        public List<SUN_GetAgentRollingRankResult> SUN_GetAgentRollingRank(SUN_AgentRollingRankRt pRt, ref string pMsg)
        {
            List<SUN_GetAgentRollingRankResult> _rtnList = new List<SUN_GetAgentRollingRankResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.SUN_GetAgentRollingRank(pRt.agent_codein, pRt.period, pRt.recordNo).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentRollingRank", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 2.3   Get Agent Dashboard Top5 Active (戶口簡報-五大最活躍戶口)
        public List<SUN_GetAgentActiveRankResult> SUN_GetAgentActiveRank(SUN_AgentActiveRankRt pRt, ref string pMsg)
        {
            List<SUN_GetAgentActiveRankResult> _rtnList = new List<SUN_GetAgentActiveRankResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.SUN_GetAgentActiveRank(pRt.agent_codein, pRt.period, pRt.recordNo).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentActiveRank", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 2.4   Get Agent Dashboard Top5 Win / Loss (戶口簡報-五大下線贏/輸)
        public List<SUN_GetAgentWinLossRankResult> SUN_GetAgentWinLossRank(SUN_AgentWinLossRankRt pRt, ref string pMsg)
        {
            List<SUN_GetAgentWinLossRankResult> _rtnList = new List<SUN_GetAgentWinLossRankResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.SUN_GetAgentWinLossRank(pRt.agent_codein, pRt.period, pRt.show_type, pRt.recordNo).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentWinLossRank", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 2.5   Get Agent Dashboard Top5 Marker (戶口簡報-五大下線貸款)
        public List<SUN_GetAgentMarkerRankResult> SUN_GetAgentMarkerRank(SUN_AgentMarkerRankRt pRt, ref string pMsg)
        {
            List<SUN_GetAgentMarkerRankResult> _rtnList = new List<SUN_GetAgentMarkerRankResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.SUN_GetAgentMarkerRank(pRt.agent_codein, pRt.period, pRt.recordNo).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentMarkerRank", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 3.1   Get Agent In House Summary (戶口動態)
        public List<SUN_GetAgentInHouseSummaryResult> SUN_GetAgentInHouseSummary(SUN_AgentInHouseSummaryRt pRt, ref string pMsg)
        {
            List<SUN_GetAgentInHouseSummaryResult> _rtnList = new List<SUN_GetAgentInHouseSummaryResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.SUN_GetAgentInHouseSummary(pRt.agent_codein, pRt.date, pRt.company_no, pRt.cage_codein, 0, 10000).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentInHouseSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        // 3.1a Get WinLoss Remark Detail
        public List<SUN_GetAgentInHouseSummaryRemarkResult> SUN_GetAgentInHouseSummaryRemark(long? pRowID, DateTime? pDate, ref string pMsg)
        {
            List<SUN_GetAgentInHouseSummaryRemarkResult> _rtnList = new List<SUN_GetAgentInHouseSummaryRemarkResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.SUN_GetAgentInHouseSummaryRemark(pRowID, pDate).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentInHouseSummaryRemark", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 3.2   Get Agent In House Summary (戶口動態 - ALL)
        public List<SUN_GetAgentInHouseSummaryByCageResult> SUN_GetAgentInHouseSummaryByCage(SUN_AgentInHouseSummaryByCageRt pRt, ref string pMsg)
        {
            List<SUN_GetAgentInHouseSummaryByCageResult> _rtnList = new List<SUN_GetAgentInHouseSummaryByCageResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.SUN_GetAgentInHouseSummaryByCage(pRt.agent_codein, "", "").ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentInHouseSummaryByCage", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 4.1   Get Agent Marker Summary (貸款批額)
        public List<SUN_GetAgentMarkerSummaryResult> SUN_GetAgentMarkerSummary(SUN_AgentMarkerSummaryRt pRt, ref string pMsg)
        {
            List<SUN_GetAgentMarkerSummaryResult> _rtnList = new List<SUN_GetAgentMarkerSummaryResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.SUN_GetAgentMarkerSummary(pRt.agent_codein).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentMarkerSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 4.2   Get Agent Marker Detail by Type (貸款批額-Marker明細)
        public List<SUN_GetAgentMarkerDetailByTypeResult> SUN_GetAgentMarkerDetailByType(SUN_AgentMarkerDetailByTypeRt pRt, ref string pMsg)
        {
            List<SUN_GetAgentMarkerDetailByTypeResult> _rtnList = new List<SUN_GetAgentMarkerDetailByTypeResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.SUN_GetAgentMarkerDetailByType(pRt.agent_codein, pRt.currency_code, pRt.show_type, 0, 10000).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentMarkerDetailByType", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 4.3  Get Agent Credit Interest Calc  (貸款批額-計算利息小工具)
        public SUN_GetAgentInterestCalcResult SUN_GetAgentInterestCalc(SUN_AgentInterestCalcRt pRt, ref string pMsg)
        {
            SUN_GetAgentInterestCalcResult _rtn = new SUN_GetAgentInterestCalcResult();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtn = _dc.SUN_GetAgentInterestCalc(pRt.agent_codein, pRt.credit_date, pRt.return_date, pRt.currency_code, pRt.credit_amount).FirstOrDefault();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentInterestCalc", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        // 4.4   Get Agent Penalty Detail (貸款批額--罰息明細)
        public List<SUN_GetPenaltySummaryResult> SUN_GetPenaltySummary(SUN_GetPenaltySummaryRt pRt, ref string pMsg)
        {
            List<SUN_GetPenaltySummaryResult> _rtnList = new List<SUN_GetPenaltySummaryResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.SUN_GetPenaltySummary(pRt.agent_codein, pRt.currency_code, pRt.show_type).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetPenaltySummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 4.5 Get Freeze Marker Detail 凍結貸款明細
        public List<SUN_GetFreezeMarkerDtlResult> SUN_GetFreezeMarkerDtl(SUN_GetFreezeMarkerDtlRt pRt, ref string pMsg)
        {
            List<SUN_GetFreezeMarkerDtlResult> _rtnList = new List<SUN_GetFreezeMarkerDtlResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.SUN_GetFreezeMarkerDtl(pRt.agent_codein, pRt.currency_code ?? "", pRt.show_subsidiary).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetFreezeMarkerDtl", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        // 4.6 新API - 凍結罰息明細  (參考4.4)
        public List<SUN_GetFreezePenaltySummaryResult> SUN_GetFreezePenaltySummary(SUN_GetFreezePenaltySummaryRt pRt, ref string pMsg)
        {
            List<SUN_GetFreezePenaltySummaryResult> _rtnList = new List<SUN_GetFreezePenaltySummaryResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.SUN_GetFreezePenaltySummary(pRt.agent_codein, pRt.currency_code ?? "", pRt.show_type).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetFreezePenaltySummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

      

        public string GetCompLst(string pCompLst)
        {
            string _rtn = "";
            using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
            {
                _rtn = (pCompLst == "0" || pCompLst == "") ? string.Join(",", _dc.GetCompany("", 999, 1, null).Where(q => q.wStatus == 'A' && q.wNotForRolling == 0).Select(q => q.wCompNo).ToArray<int>()).ToString()
                    : pCompLst;
            }
            return _rtn;
        }

        public List<GetSettleTranByAgentCodeInYearMthResult> GetSettleTranByAgentCodeInYearMth(string pAgentCodeIn, string pYearMth)
        {
            List<GetSettleTranByAgentCodeInYearMthResult> _rtn = new List<GetSettleTranByAgentCodeInYearMthResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtn = _dc.GetSettleTranByAgentCodeInYearMth(pAgentCodeIn, pYearMth).ToList();
                }
            }
            catch (Exception _ex)
            {
                AcsUtils.WriteEvtLog("GetSettleTranByAgentCodeInYearMth", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        private void MthEndInfoGenerate(string pYearMth, string pAgentCodeIn, long pUpdBy, ref int? pErrCode, ref string pMsg)
        {
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString))
                {
                    _dc.CommandTimeout = 180;
                    for (int i = 0; i < 10; i++)
                    {
                        _dc.SetMthEndInfo(10, pYearMth, pAgentCodeIn, "", "H", "Y", "Y", "1", "ALL", 1, 0, null, pUpdBy, ref pErrCode, ref pMsg);
                        if (pMsg == "OK")
                        {
                            break;
                        }
                        else
                        {
                            System.Threading.Thread.Sleep(5000);
                        }
                    }
                }
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("MthEndInfoGenerate", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public string GenToken(string param)
        {
            string _token = ToGenAccessToken(param);
            return _token;
        }

        //UtilInfo _utilInfo = new UtilInfo();

        private string ToGenAccessToken(string pParam)
        {
            string __errMsg_wcf = "";
            GenAccessTokenRt _rt = new GenAccessTokenRt() { pParam = pParam };
            string _token = GenAccessToken(_rt, ref __errMsg_wcf);
            //Run_ActiveReport("token=" + _token);
            return _token;
        }

        public string GenAccessToken(GenAccessTokenRt pRt, ref string pMsg)
        {
            try
            {
                string _token = System.Guid.NewGuid().ToString();
                string _msg = string.Empty;
                DateTime _dtCur = DateTime.UtcNow.AddHours(8);
                string _valid = "Y";
                using (SUNDataContext _spDbCtx = new SUNDataContext(connectionString))
                {
                    _spDbCtx.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _spDbCtx.SetTokenInsert(_token, _dtCur, _valid, pRt.bUsrId, pRt.pParam, pRt.bIp, ref _msg);
                }
                //pMsg = _msg;
                pMsg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                return _token;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("UtilInfo.GenAccessToken", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUN_GetAgentSMSByPhoneNoBySequenceResult> SUN_GetAgentSMSByPhoneNoBySequence(SUN_GetAgentSMSByPhoneNoBySequenceRt pRt, ref string pMsg)
        {
            List<SUN_GetAgentSMSByPhoneNoBySequenceResult> _rtnList = new List<SUN_GetAgentSMSByPhoneNoBySequenceResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.SUN_GetAgentSMSByPhoneNoBySequence(pRt.dial_code, pRt.phone_no, pRt.datetime_from, pRt.datetime_to, pRt.top, pRt.sms_type, pRt.sms_grp, pRt.company_no, pRt.message_contain).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentSMSByPhoneNoBySequence", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public GetAgentByCodeInResult SUN_GetAgentByCodeIn(string pAgentCodeIn, ref string pMsg)
        {
            GetAgentByCodeInResult _rtn = new GetAgentByCodeInResult();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtn = _dc.GetAgentByCodeIn(pAgentCodeIn).FirstOrDefault();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentByCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<SUN_GetSubAgentInfoByTypeResult> SUN_GetSubAgentInfoByType(SUN_AgentInfoByTypeRt pRt, ref string pMsg)
        {
            List<SUN_GetSubAgentInfoByTypeResult> _rtnList = new List<SUN_GetSubAgentInfoByTypeResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;
                    _rtnList = _dc.SUN_GetSubAgentInfoByType(pRt.agent_codein, pRt.currency_code, pRt.show_type, "", pRt.agent_name).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetSubAgentInfoByType", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public SUN_GetAgentInfoResult SUN_GetAgentInfo(string pAgentCodeIn, ref string pMsg)
        {
            SUN_GetAgentInfoResult _rtn = new SUN_GetAgentInfoResult();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtn = _dc.SUN_GetAgentInfo(pAgentCodeIn).FirstOrDefault();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        public List<SUN_GetAgentLevelInfoResult> SUN_GetAgentLevelInfo(SUN_AgentLevelInfoRt pRt, ref string pMsg)
        {
            List<SUN_GetAgentLevelInfoResult> _rtnList = new List<SUN_GetAgentLevelInfoResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.SUN_GetAgentLevelInfo(pRt.agent_codein).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentLevelInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<SUN_GetSubAgentCreditResult> SUN_GetSubAgentCredit(SUN_AgentCreditRt pRt, ref string pMsg)
        {
            List<SUN_GetSubAgentCreditResult> _rtnList = new List<SUN_GetSubAgentCreditResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.SUN_GetSubAgentCredit(pRt.agent_codein, pRt.currency_code, "").ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetSubAgentCredit", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<SUN_GetAgentRollingByMonthsResult> SUN_GetSubAgentRollingByMonths(SUN_AgentRollingByMonthRt pRt, ref string pMsg)
        {
            List<SUN_GetAgentRollingByMonthsResult> _rtnList = new List<SUN_GetAgentRollingByMonthsResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.SUN_GetAgentRollingByMonths(pRt.agent_codein, pRt.show_months).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetSubAgentRollingByMonths", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<GetAgentByCodeInResult> GetAgentByCodeIn(string pAgentCodeIn)
        {
            List<GetAgentByCodeInResult> _rtn = new List<GetAgentByCodeInResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtn = _dc.GetAgentByCodeIn(pAgentCodeIn).ToList();
                }
            }
            catch (Exception _ex)
            {
                AcsUtils.WriteEvtLog("GetAgentByCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        public List<SUN_GetSubAgentLevelInfoResult> SUN_GetSubAgentLevelInfo(SUN_GetSubAgentLevelInfoRt pRt, ref string pMsg)
        {
            List<SUN_GetSubAgentLevelInfoResult> _rtnList = new List<SUN_GetSubAgentLevelInfoResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.SUN_GetSubAgentLevelInfo(pRt.agent_codein, 0, 200).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetSubAgentLevelInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
    
        public List<SUN_GetSubAgentMarkerResult> SUN_GetSubAgentMarker(SUN_AgentMarkerRt pRt, ref string pMsg)
        {
            List<SUN_GetSubAgentMarkerResult> _rtnList = new List<SUN_GetSubAgentMarkerResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.SUN_GetSubAgentMarker(pRt.agent_codein, pRt.currency_code, pRt.iou_type, pRt.include_under).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetSubAgentMarker", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<SUN_GetCompCommDrinkDtlByAgentResult> SUN_GetCompCommDrinkDtlByAgent(SUN_GetCompCommDrinkDtlByAgentRt pRt, ref string pMsg)
        {
            List<SUN_GetCompCommDrinkDtlByAgentResult> _rtnList = new List<SUN_GetCompCommDrinkDtlByAgentResult>();
            try
            {

                using (SUNDataContext _dc = new SUNDataContext(connectionString))
                {

                    //Call Month end sp to calculate

                    int? ErrCode = 0;
                    //string _yearMth = "";
                    if (string.IsNullOrEmpty(pRt.yearmth))
                    {
                        GetCompShiftResult _compShift = _dc.GetCompShift(10, "", "", 20, 1).OrderByDescending(q => q.wYear).ThenByDescending(q => q.wMonth).FirstOrDefault();
                        //_yearMth = _compShift.wYear + _compShift.wMonth;
                        pRt.yearmth = _compShift.wYear + _compShift.wMonth;
                    }

                    MthEndInfoGenerate(pRt.yearmth, pRt.agent_codein, 1000000000, ref ErrCode, ref pMsg);
                    if (pMsg == "OK")
                    {
                        _dc.CommandTimeout = 180;
                        pMsg = "";
                        _rtnList = _dc.SUN_GetCompCommDrinkDtlByAgent(pRt.company_no, pRt.yearmth, pRt.agent_codein, pRt.dnagent_codein, pRt.select_type, pRt.currency_code, pRt.locationgrp).ToList();
                        pMsg = "OK";
                    }
                }

            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetCompCommDrinkDtlByAgent", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<SUN_GetCodeDictResult> SUN_GetCodeDict(SUN_GetCodeDictRt pRt, ref string pMsg)
        {
            List<SUN_GetCodeDictResult> _rtnList = new List<SUN_GetCodeDictResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.SUN_GetCodeDict(pRt.key, pRt.lang).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetCodeDict", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        //10.1  MD Win Loss      MD  殺數報表  (Data Set Winloss Info)
        public List<GetRptMDWinLossInfoResult> SUN_GetRptMDWinLossInfo(SUN_GetAgentMDWinLossRt pRt, ref string pMsg)
        {
            List<GetRptMDWinLossInfoResult> _rtnList = new List<GetRptMDWinLossInfoResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.GetRptMDWinLossInfo(pRt.agent_codein, pRt.showsublevel).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetRptMDWinLossInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

     

        public List<GetAgentCredit_AgentCodeInResult> SUN_GetAgentCredit(SUN_GetAgentMDWinLossRt pRt, ref string pMsg)
        {
            List<GetAgentCredit_AgentCodeInResult> _rtnList = new List<GetAgentCredit_AgentCodeInResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.GetAgentCredit_AgentCodeIn(pRt.agent_codein, "", "MD").ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentCredit", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUN_GetAgentMDWinLossMthDtlResult> SUN_GetAgentMDWinLossMthDtl(SUN_GetAgentMDWinLossRt pRt, ref string pMsg)
        {
            List<SUN_GetAgentMDWinLossMthDtlResult> _rtnList = new List<SUN_GetAgentMDWinLossMthDtlResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;
                    _rtnList = _dc.SUN_GetAgentMDWinLossMthDtl(pRt.agent_codein, pRt.showsublevel).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentMDWinLossMthDtl", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptMDWinLossInfoV2Result> SUN_GetRptMDWinLossInfoV2(SUN_GetAgentMDWinLossRt pRt, ref string pMsg)
        {
            List<GetRptMDWinLossInfoV2Result> _rtnList = new List<GetRptMDWinLossInfoV2Result>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.GetRptMDWinLossInfoV2(pRt.agent_codein, pRt.showsublevel).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRptMDWinLossInfoV2", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentRelationResult> GetAgentRelation(GetAgentRelationRt pRt, ref string pMsg)
        {
            List<GetAgentRelationResult> _rtnList = new List<GetAgentRelationResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.GetAgentRelation(pRt.pAgentCodeIn, pRt.pOtherAgent).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentRelation", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<GetAgentCredit_AgentCodeIn_V2Result> SUN_GetAgentCreditV2(SUN_GetAgentMDWinLossRt pRt, ref string pMsg)
        {
            List<GetAgentCredit_AgentCodeIn_V2Result> _rtnList = new List<GetAgentCredit_AgentCodeIn_V2Result>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.GetAgentCredit_AgentCodeIn_V2(pRt.agent_codein, "", "MD").ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentCredit_AgentCodeIn_V2", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
     
        public List<GetAgentContactDtlResult> GetAgentContactDtl(string pAgentCodeIn, int pRecordCnt, string pLang)
        {
            List<GetAgentContactDtlResult> _rtnList = new List<GetAgentContactDtlResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.GetAgentContactDtl(pAgentCodeIn, pRecordCnt, pLang).ToList();
                }
            }
            catch (Exception _ex)
            {
                AcsUtils.WriteEvtLog("GetAgentContactDtl", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<GetRptMDLastCheckInResult> GetRptMDLastCheckIn(string pAgentCodeIn)
        {
            List<GetRptMDLastCheckInResult> _rtnList = new List<GetRptMDLastCheckInResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_rpt))
                {
                    _rtnList = _dc.GetRptMDLastCheckIn(pAgentCodeIn).ToList();
                }
            }
            catch (Exception _ex)
            {
                AcsUtils.WriteEvtLog("GetRptMDLastCheckIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<GetRptMDWinLossRateResult> GetRptMDWinLossRate(string pAgentCodeIn)
        {
            List<GetRptMDWinLossRateResult> _rtnList = new List<GetRptMDWinLossRateResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_rpt))
                {
                    _rtnList = _dc.GetRptMDWinLossRate(pAgentCodeIn).ToList();
                }
            }
            catch (Exception _ex)
            {
                AcsUtils.WriteEvtLog("GetRptMDWinLossRate", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<GetRptMDLastCheckInRemarkResult> GetRptMDLastCheckInRemark(string pAgentCodeIn)
        {
            List<GetRptMDLastCheckInRemarkResult> _rtnList = new List<GetRptMDLastCheckInRemarkResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_rpt))
                {
                    _rtnList = _dc.GetRptMDLastCheckInRemark(pAgentCodeIn).ToList();
                }
            }
            catch (Exception _ex)
            {
                AcsUtils.WriteEvtLog("GetRptMDLastCheckInRemark", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<SUNCRM_GetAgentLastEntryGiftResult> SUNCRM_GetAgentLastEntryGift(string pAgentCodeIn)
        {
            List<SUNCRM_GetAgentLastEntryGiftResult> _rtnList = new List<SUNCRM_GetAgentLastEntryGiftResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_rpt))
                {
                    _rtnList = _dc.SUNCRM_GetAgentLastEntryGift(pAgentCodeIn).ToList();
                }
            }
            catch (Exception _ex)
            {
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentLastEntryGift", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<GetAgentCreditPreset_AgentCodeInResult> GetAgentCreditPreset_AgentCodeIn(SUN_GetAgentMDWinLossRt pRt, ref string pMsg)
        {
            List<GetAgentCreditPreset_AgentCodeInResult> _rtnList = new List<GetAgentCreditPreset_AgentCodeInResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.GetAgentCreditPreset_AgentCodeIn(pRt.agent_codein).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentCreditPreset_AgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<GetRptMDLabelResult> GetRptMDLabel(SUN_GetAgentMDWinLossRt pRt, ref string pMsg)
        {
            List<GetRptMDLabelResult> _rtnList = new List<GetRptMDLabelResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.GetRptMDLabel(pRt.agent_codein).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRptMDLabel", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<GetAgentContactCountResult> GetAgentContactCount(string pAgentCodeIn, string pLang)
        {
            List<GetAgentContactCountResult> _rtnList = new List<GetAgentContactCountResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.GetAgentContactCount(pAgentCodeIn, pLang).ToList();
                }
            }
            catch (Exception _ex)
            {
                AcsUtils.WriteEvtLog("GetAgentContactCount", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<GetDocumentByCategoryTypeResult> GetDocumentByCategoryType(GetDocumentByCategoryTypeRt pRt, ref string pMsg)
        {
            List<GetDocumentByCategoryTypeResult> _rtnList = null;
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.GetDocumentByCategoryType(pRt.pRefRID, pRt.pCategory, pRt.pType, pRt.pSizeType,pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetDocumentByCategoryType", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentSummary_ForAgentDataRptResult> SUN_GetAgentSummary_ForAgentDataRpt(SUN_GetAgentMDDataRt pRt, ref string pMsg)
        {
            List<GetAgentSummary_ForAgentDataRptResult> _rtnList = new List<GetAgentSummary_ForAgentDataRptResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.GetAgentSummary_ForAgentDataRpt("", "", "", "", pRt.agent_codein, "").ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentSummary_ForAgentDataRpt", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        //11.1  MD Agent Data    MD 客人數報表  (Data Set Credit Tran)
        public List<GetCreditTran_ForAgentDataRptResult> SUN_GetCreditTran_ForAgentDataRpt(SUN_GetAgentMDDataRt pRt, ref string pMsg)
        {
            List<GetCreditTran_ForAgentDataRptResult> _rtnList = new List<GetCreditTran_ForAgentDataRptResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.GetCreditTran_ForAgentDataRpt(pRt.agent_codein).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetCreditTran_ForAgentDataRpt", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<GetAgentYearMonthResult> SUN_GetAgentYearMonth(SUN_GetAgentMDDataRt pRt, ref string pMsg)
        {
            List<GetAgentYearMonthResult> _rtnList = new List<GetAgentYearMonthResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.GetAgentYearMonth(pRt.agent_codein).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgentYearMonth", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<GetRptAgentDataResult> SUN_GetRptAgentData(SUN_GetAgentMDDataRt pRt, ref string pMsg)
        {
            List<GetRptAgentDataResult> _rtnList = new List<GetRptAgentDataResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;
                    _rtnList = _dc.GetRptAgentData(pRt.agent_codein).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetRptAgentData", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUN_GetChipiDtlResult> SUN_GetChipiDtl(SUN_GetCHIPIDetailRt pRt, ref string pMsg)
        {
            List<SUN_GetChipiDtlResult> _rtnList = new List<SUN_GetChipiDtlResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {

                    _dc.CommandTimeout = 180;

                    _rtnList = _dc.SUN_GetChipiDtl(pRt.agent_codein, pRt.currency_code, pRt.yearmth).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetChipiDtl", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUN_GetAgentResult> SUN_GetAgent(SUN_GetAgentRt pRt, ref string pMsg)
        {
            List<SUN_GetAgentResult> _rtnList = null;
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.SUN_GetAgent(pRt.agentcodein, pRt.agentcode, pRt.StartDatetime).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAgent", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUN_SetBindingSunAppTelResult> SUN_SetBindingSunAppTel(string pAgentCodeIn, string pBindingSunAppTel, ref int? pErrCode, ref string pMsg)
        {
            List<SUN_SetBindingSunAppTelResult> _rtnLst = new List<SUN_SetBindingSunAppTelResult>();

            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnLst = _dc.SUN_SetBindingSunAppTel(pAgentCodeIn, pBindingSunAppTel, ref pErrCode, ref pMsg).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            }
            catch (Exception ex)
            {
                pMsg = ex.Message;
                AcsUtils.WriteEvtLog("SUN_SetBindingSunAppTel", ex);
                throw new Exception(ex.Message);
            }
        }

        public List<SUN_GetSubAgentRollingResult> SUN_GetSubAgentRolling(SUN_AgentRollingRt pRt, ref string pMsg)
        {
            List<SUN_GetSubAgentRollingResult> _rtnList = new List<SUN_GetSubAgentRollingResult>();
            try
            {
                using (SUNDataContext _dc = new SUNDataContext(connectionString_api))
                {
                    _rtnList = _dc.SUN_GetSubAgentRolling(pRt.agent_codein, pRt.currency_code, pRt.include_under).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetSubAgentRolling", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
    }
}
