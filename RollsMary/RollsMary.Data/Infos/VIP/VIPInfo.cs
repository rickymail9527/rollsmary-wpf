using AcsFabric.Data.Helper;
using Newtonsoft.Json;
using RollsMary.Data.DataContext.VIPContext;
using RollsMary.Data.RequestModels.VIP;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Web;
using System.Windows;
using System.Xml;
using System.Xml.Linq;


namespace RollsMary.Data.Infos.VIP {

    public class VIPInfo {
        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string connectionString_rpt = RollsMary.Data.Properties.Settings.Default.RollsMaryRptConnectionString;

        public List<GetTipsTranFilterResult> GetTipsTranFilter(GetTipsTranFilterRt pRt, ref string pMsg) {
            List<GetTipsTranFilterResult> _rtnList = new List<GetTipsTranFilterResult>();
            
            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTipsTranFilter(pRt.wYearMth,pRt.wRefNo,pRt.wRegion,pRt.wTipsTranUsrID,pRt.wTipsTranAgentID,pRt.wStatus,pRt.bPageNum,pRt.bPageSize).ToList();

                    foreach (GetTipsTranFilterResult rtnData in _rtnList) {
                        rtnData.wVisibleToolTipsAgentLst = Visibility.Collapsed;
                        rtnData.wVisibleToolTipsUsrLst = Visibility.Collapsed;

                        if (!string.IsNullOrEmpty(rtnData.wAgentLst)) {
                            List<string> AgentLst = rtnData.wAgentLst.Split(',').ToList();
                            rtnData.wAgentLstData = new List<GetTipsTranFilterAgentLst>();
                            rtnData.wAgentLst_Display = new List<string>();
                            foreach (string agentCodeIn in AgentLst) {
                                GetAgent_ByKeyResult agentdata = _dc.GetAgent_ByKey(agentCodeIn).FirstOrDefault();
                                if (agentdata != null) {
                                    rtnData.wAgentLstData.Add(new GetTipsTranFilterAgentLst() {
                                        wAgentCodeIn = agentdata.wAgentCodeIn,
                                        wAgentCode = agentdata.wAgentCode,
                                        wCName = agentdata.wCName
                                    });

                                    rtnData.wAgentLst_Display.Add(agentdata.wAgentCode + " | " + agentdata.wCName);
                                }
                            }
                        }
                        if (rtnData.wAgentLst_Display.Count() > 1) {
                            foreach (string AgentLstString in rtnData.wAgentLst_Display.Skip(1)) {
                                rtnData.wAgentLst_Display_ToolTips += AgentLstString + Environment.NewLine;
                            }
                            rtnData.wVisibleToolTipsAgentLst = Visibility.Visible;
                        }
                        else rtnData.wVisibleToolTipsAgentLst = Visibility.Collapsed;



                        if (!string.IsNullOrEmpty(rtnData.wUserLst)) {
                            List<string> usrLst = rtnData.wUserLst.Split(',').ToList();
                            rtnData.wUsrLstData = new List<GetTipsTranFilterUsrLst>();
                            rtnData.wUsrLst_Display = new List<string>();
                            foreach (string usrRowID in usrLst) {
                                GetUsr_ByRowIDResult usrData = _dc.GetUsr_ByRowID(Int32.Parse(usrRowID)).FirstOrDefault();
                                if (usrData != null) {
                                    rtnData.wUsrLstData.Add(new GetTipsTranFilterUsrLst() {
                                        wRowID = usrData.RowID,
                                        wTitle = usrData.wTitle,
                                        wCName = usrData.wCName
                                    });
                                    rtnData.wUsrLst_Display.Add(usrData.wCName + " | " + usrData.wTitle);
                                }
                            }
                            if (rtnData.wUsrLst_Display.Count() > 1) {
                                foreach (string UsrLstString in rtnData.wUsrLst_Display.Skip(1)) {
                                    rtnData.wUsrLst_Display_ToolTips += UsrLstString + Environment.NewLine;
                                }
                                rtnData.wVisibleToolTipsUsrLst = Visibility.Visible;
                            }
                            else rtnData.wVisibleToolTipsUsrLst = Visibility.Collapsed;
                        }
                    }

                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTipsTranFilter", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgent_ByKeyResult> GetAgent_ByKey(GetAgent_ByKeyRt pRt, ref string pMsg) {
            List<GetAgent_ByKeyResult> _rtnList = new List<GetAgent_ByKeyResult>();

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgent_ByKey", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetUsr_ByRowIDResult> GetUsr_ByRowID(GetUsr_ByRowIDRt pRt, ref string pMsg) {
            List<GetUsr_ByRowIDResult> _rtnList = new List<GetUsr_ByRowIDResult>();

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetUsr_ByRowID(pRt.pRowID).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUsr_ByRowID", _ex);
                throw new Exception(_ex.Message);
            }
        }



    }
}