using AcsFabric.Data.Helper;
using RollsMary.Data.DataContext.VIPContext;
using RollsMary.Data.RequestModels.VIP;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Transactions;
using System.Windows;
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
                    _rtnList = _dc.GetTipsTranFilter(pRt.wYearMth, pRt.wRefNo, pRt.wRegion, pRt.wTipsTranUsrID, pRt.wTipsTranAgentID, pRt.wStatus, pRt.bPageNum, pRt.bPageSize).ToList();

                    foreach (GetTipsTranFilterResult rtnData in _rtnList) {
                        rtnData.wVisibleToolTipsAgentLst = Visibility.Collapsed;
                        rtnData.wVisibleToolTipsUsrLst = Visibility.Collapsed;

                        // rtnData.wStatus_display = TipsTranOptLst.OptionsAll.Where(a => a.Key == rtnData.wStatus).Select(a => a.Title).FirstOrDefault();
                        //  rtnData.wPaymentMethod_display = PaymentMethodOptLst.OptionsAll.Where(a => a.Key == rtnData.wPaymentMethod).Select(a => a.Title).FirstOrDefault();



                        //handle agent list
                        if (!string.IsNullOrEmpty(rtnData.wAgentLst)) {
                            List<string> AgentLst = rtnData.wAgentLst.Split(',').ToList();
                            rtnData.wAgentLstData = new List<GetTipsTranFilterAgentLst>();
                            rtnData.wAgentLst_Display = new List<string>();
                            rtnData.wAgentLst_Display_ToolTips_Count = AgentLst.Count - 1;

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
                            if (rtnData.wAgentLst_Display.Count() > 1) {
                                foreach (string AgentLstString in rtnData.wAgentLst_Display.Skip(1)) {
                                    rtnData.wAgentLst_Display_ToolTips += AgentLstString + Environment.NewLine;
                                }
                                rtnData.wVisibleToolTipsAgentLst = Visibility.Visible;
                            } else rtnData.wVisibleToolTipsAgentLst = Visibility.Collapsed;
                        }

                        //handle user list
                        if (!string.IsNullOrEmpty(rtnData.wUserLst)) {
                            List<string> usrLst = rtnData.wUserLst.Split(',').ToList();
                            rtnData.wUsrLstData = new List<GetTipsTranFilterUsrLst>();
                            rtnData.wUsrLst_Display = new List<string>();
                            rtnData.wUsrLst_Display_ToolTips_Count = usrLst.Count - 1;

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
                            } else rtnData.wVisibleToolTipsUsrLst = Visibility.Collapsed;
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


        public SetTipsTranResult SetTipsTran(SetTipsTranRt pRt, bool DepositMode, ref string pMsg) {

            List<SetTipsTranResult> _rtnList = new List<SetTipsTranResult>();

            SetTipsTranResult _rtn_TipsTran = null;
            SetTipsTranDtlResult _rtn_TipsTranDtl = null;
            XElement pXML = null;
            string _pXMLStr = "";
            char InsertUpdate_Mode = 'I';
            int? errorCode = 0;
            string errorMsg = "";

            try {
                List<GetTipsTranResult> TipsTranLst = new List<GetTipsTranResult>();

                //agentList
                List<GetTipsTranDtlResult> AgentList = new List<GetTipsTranDtlResult>();
                foreach (AgentLstDataModel AgentCodeIn in pRt.pAgentList) {
                    GetTipsTranDtlResult TipsTranDtl = new GetTipsTranDtlResult() {
                        RowID = 0,
                        // wTipsTranRowID = pRt.pRowID,
                        wType = "AGENT",
                        wAgentCodeIn = AgentCodeIn.wAgentCodeIn.ToString(),
                    };
                    AgentList.Add(TipsTranDtl);
                }

                //Staff List
                List<GetTipsTranDtlResult> StaffList = new List<GetTipsTranDtlResult>();
                foreach (StaffLstDataModel StaffAgentCodeIn in pRt.pStaffList) {
                    GetTipsTranDtlResult TipsTranDtl = new GetTipsTranDtlResult() {
                        RowID = 0,
                        // wTipsTranRowID = pRt.pRowID,
                        wType = "STAFF",
                        wUsrRID = StaffAgentCodeIn.wUsrID
                    };
                    StaffList.Add(TipsTranDtl);
                }

                using (TransactionScope trans = new TransactionScope()) {
                    using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                        if (pRt.pRowID != null) {
                            //update
                            InsertUpdate_Mode = 'U';

                            //update data
                            GetTipsTranResult TipsTran = _dc.GetTipsTran(pRt.pRowID, 0, null, null, 'A').FirstOrDefault();

                            if (TipsTran == null) {
                                throw new Exception("Row ID not found");
                            }


                            TipsTran.wRegion = pRt.pLocation;
                            TipsTran.wCurrCode_Org = pRt.pCurrencyCode;
                            TipsTran.wAmount_Org = pRt.pAmount;
                            TipsTran.wPayMethod = pRt.pPaymentMethod;
                            TipsTran.wRemark_Org = pRt.pManagerRemark;
                            TipsTran.wUpdBy = pRt.pUpdUsrId;
                            TipsTran.wUpdDt = DateTime.Now;
                            TipsTran.wStatus = pRt.pStatus;
                            if (DepositMode) {
                                TipsTran.wRefNo = pRt.pRefInvoiceNo;
                                TipsTran.wCurrCode = pRt.pRefCurrencyCode;
                                TipsTran.wAmount = pRt.pRefAmount;
                                TipsTran.wRemark = pRt.pDepositorRemark;
                                TipsTran.wTranDateTime = DateTime.Now;
                                TipsTran.wTranBy = pRt.pDepositorUsrId;
                                TipsTran.wUpdBy = pRt.pUpdUsrId;
                                TipsTran.wUpdDt = DateTime.Now;
                                TipsTran.wStatus = pRt.pStatus;
                            }

                            //Update TipsTran table
                            TipsTranLst.Add(TipsTran);
                            _pXMLStr = Transform.ToXML(TipsTranLst).InnerXml;
                            pXML = XElement.Parse(_pXMLStr);
                            _rtn_TipsTran = _dc.SetTipsTran(pXML, InsertUpdate_Mode, ref errorCode, ref errorMsg).FirstOrDefault();
                            if (errorCode != 0) throw new Exception(errorMsg);

                            //Update TipsTranDtl table -  Agent
                            if (AgentList != null) {
                                if (AgentList.Count > 0) {
                                    foreach (GetTipsTranDtlResult agent in AgentList) {
                                        agent.wTipsTranRowID = pRt.pRowID;
                                    }
                                    _pXMLStr = Transform.ToXML(AgentList).InnerXml;
                                    pXML = XElement.Parse(_pXMLStr);
                                    _rtn_TipsTranDtl = _dc.SetTipsTranDtl(pXML, InsertUpdate_Mode, ref errorCode, ref errorMsg).FirstOrDefault();
                                } else {
                                    //clear agent list
                                    AgentList.Add(new GetTipsTranDtlResult() {
                                        wTipsTranRowID = pRt.pRowID
                                    });
                                    _pXMLStr = Transform.ToXML(AgentList).InnerXml;
                                    pXML = XElement.Parse(_pXMLStr);
                                    _rtn_TipsTranDtl = _dc.SetTipsTranDtl(pXML, 'D', ref errorCode, ref errorMsg).FirstOrDefault();
                                }
                                if (errorCode != 0) throw new Exception(errorMsg);
                            }

                            //Update TipsTranDtl table -  Staff
                            if (StaffList != null) {
                                if (StaffList.Count > 0) {
                                    foreach (GetTipsTranDtlResult staff in StaffList) {
                                        staff.wTipsTranRowID = pRt.pRowID;
                                    }
                                    _pXMLStr = Transform.ToXML(StaffList).InnerXml;
                                    pXML = XElement.Parse(_pXMLStr);
                                    _rtn_TipsTranDtl = _dc.SetTipsTranDtl(pXML, InsertUpdate_Mode, ref errorCode, ref errorMsg).FirstOrDefault();
                                } else {
                                    StaffList.Add(new GetTipsTranDtlResult() {
                                        wTipsTranRowID = pRt.pRowID
                                    });
                                    _pXMLStr = Transform.ToXML(StaffList).InnerXml;
                                    pXML = XElement.Parse(_pXMLStr);
                                    _rtn_TipsTranDtl = _dc.SetTipsTranDtl(pXML, 'D', ref errorCode, ref errorMsg).FirstOrDefault();
                                }
                                if (errorCode != 0) throw new Exception(errorMsg);
                            }
                            // _rp.wResult.wRowid = _rtn_TipsTran.RowID.GetValueOrDefault();
                            trans.Complete();
                            return _rtn_TipsTran;
                        } else {
                            //insert
                            InsertUpdate_Mode = 'I';

                            //insert data
                            GetTipsTranResult TipsTran = new GetTipsTranResult() {
                                RowID = 0,
                                wRegion = pRt.pLocation,
                                wCompNo = 0, //no use empty
                                wCageCodeIn = "", //no use empty
                                wDate = DateTime.Now,
                                wShift = ' ', //no use empty
                                wCurDateTime = DateTime.Now,
                                wCrtBy = pRt.pManagerUsrId,
                                wCurrCode_Org = pRt.pCurrencyCode,
                                wAmount_Org = pRt.pAmount,
                                wPayMethod = pRt.pPaymentMethod,
                                wRemark_Org = pRt.pManagerRemark,
                                wRefNo = string.Empty,
                                wCurrCode = string.Empty,
                                wAmount = 0,
                                wRemark = string.Empty,
                                wTranDateTime = null,
                                wTranBy = null,
                                wUpdBy = pRt.pUpdUsrId,
                                wUpdDt = DateTime.Now,
                                wStatus = pRt.pStatus
                            };

                            //insert TipsTran table
                            TipsTranLst.Add(TipsTran);
                            _pXMLStr = Transform.ToXML(TipsTranLst).InnerXml;
                            pXML = XElement.Parse(_pXMLStr);
                            _rtn_TipsTran = _dc.SetTipsTran(pXML, InsertUpdate_Mode, ref errorCode, ref errorMsg).FirstOrDefault();
                            if (errorCode != 0) throw new Exception(errorMsg);

                            //agentList
                            if (AgentList != null) {
                                foreach (GetTipsTranDtlResult agent in AgentList) {
                                    agent.wTipsTranRowID = _rtn_TipsTran.RowID;
                                }
                                _pXMLStr = Transform.ToXML(AgentList).InnerXml;
                                pXML = XElement.Parse(_pXMLStr);
                                _rtn_TipsTranDtl = _dc.SetTipsTranDtl(pXML, InsertUpdate_Mode, ref errorCode, ref errorMsg).FirstOrDefault();
                                if (errorCode != 0) throw new Exception(errorMsg);
                            }

                            //Staff List
                            if (StaffList != null) {
                                foreach (GetTipsTranDtlResult staff in StaffList) {
                                    staff.wTipsTranRowID = _rtn_TipsTran.RowID;
                                }
                                _pXMLStr = Transform.ToXML(StaffList).InnerXml;
                                pXML = XElement.Parse(_pXMLStr);
                                _rtn_TipsTranDtl = _dc.SetTipsTranDtl(pXML, InsertUpdate_Mode, ref errorCode, ref errorMsg).FirstOrDefault();
                                if (errorCode != 0) throw new Exception(errorMsg);
                            }

                            // _rp.wResult.wRowid = _rtn_TipsTran.RowID.GetValueOrDefault();
                            trans.Complete();
                            return _rtn_TipsTran;
                        }
                    }
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetTipsTran", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetVIPRollTranInTouchResult GetVIPRollTranInTouch(GetVIPRollTranInTouchRt pRt, ref string pMsg) {
            //search by RowID
            GetVIPRollTranInTouchResult _rtn = new GetVIPRollTranInTouchResult();

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetVIPRollTranInTouch(pRt.pRowID).FirstOrDefault();
                    pMsg = "OK";
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVIPRollTranInTouch", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<GetVIPInTouchAgentIdentityResult> GetVIPInTouchAgentIdentity(GetVIPInTouchAgentIdentityRt pRt, ref string pMsg) {
            List<GetVIPInTouchAgentIdentityResult> _rtn = new List<GetVIPInTouchAgentIdentityResult>();

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetVIPInTouchAgentIdentity(pRt.pRowID, pRt.pTableRID, pRt.pTableName).ToList();
                    pMsg = "OK";
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVIPInTouchAgentIdentity", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVIPServiceStaffResult> GetVIPServiceStaff(GetVIPServiceStaffRt pRt, ref string pMsg) {
            List<GetVIPServiceStaffResult> _rtn = new List<GetVIPServiceStaffResult>();

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetVIPServiceStaff(pRt.pRowID, pRt.pTableRID, pRt.pTableName).ToList();
                    pMsg = "OK";
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVIPServiceStaff", _ex);
                throw new Exception(_ex.Message);
            }
        }





        //public SetVIPRollTranInTouchResult SetVIPRollTranInTouch(SetVIPRollTranInTouchRt pRt, ref string pMsg) {
        //    SetVIPRollTranInTouchResult _rtn = new SetVIPRollTranInTouchResult();
        //    XElement pXML = null;
        //    XElement pStaffXML = null;
        //    XElement pAgentXML = null;

        //    string _pXMLStr = "";

        //    int? errorCode = 0;
        //    string errorMsg = "";

        //    try {
        //        using (TransactionScope scope = new TransactionScope())
        //        using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {

        //            _pXMLStr = Transform.ToXML(pRt.RollTranInTouchData).InnerXml;
        //            pXML = XElement.Parse(_pXMLStr);


        //            SetVIPRollTranInTouchResult _rtn_Intouch = _dc.SetVIPRollTranInTouch(pXML, pRt.InsertUpdate_Mode, ref errorCode, ref errorMsg).FirstOrDefault();

        //            if (errorCode != 0) throw new Exception(errorMsg);

        //            if (pRt.InsertUpdate_Mode == 'I') {
        //                long InTouchRowID = _rtn_Intouch.RowID.GetValueOrDefault();
        //                foreach (GetVIPServiceStaffResult data in pRt.StaffData) {
        //                    data.wTableRid = InTouchRowID;
        //                }
        //                foreach (GetVIPInTouchAgentIdentityResult data in pRt.AgentIdentityData) {
        //                    data.wTableRid = InTouchRowID;
        //                }
        //            }

        //            _pXMLStr = Transform.ToXML(pRt.AgentIdentityData).InnerXml;
        //            pAgentXML = XElement.Parse(_pXMLStr);

        //            _pXMLStr = Transform.ToXML(pRt.StaffData).InnerXml;
        //            pStaffXML = XElement.Parse(_pXMLStr);


        //            SetVIPInTouchAgentIdentityResult _rtn_AgentIdentity = _dc.SetVIPInTouchAgentIdentity(pAgentXML, pRt.InsertUpdate_Mode, ref errorCode, ref errorMsg).FirstOrDefault();
        //            if (errorCode != 0) throw new Exception(errorMsg);
        //            SetVIPServiceStaffResult _rtn_Staff = _dc.SetVIPServiceStaff(pStaffXML, pRt.InsertUpdate_Mode, ref errorCode, ref errorMsg).FirstOrDefault();
        //            if (errorCode != 0) throw new Exception(errorMsg);

        //            scope.Complete();
        //            return _rtn_Intouch;
        //        }

        //    } catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("SetVIPRollTranInTouch", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        public SetVIPRollTranInTouchRecordResult SetVIPRollTranInTouch(SetVIPRollTranInTouchRt pRt, ref string pMsg) {
            SetVIPRollTranInTouchRecordResult _rtn = new SetVIPRollTranInTouchRecordResult();
            XElement pXML = null;
            XElement pStaffXML = null;
            XElement pAgentXML = null;

            string _pXMLStr = "";

            int? errorCode = 0;
            string errorMsg = "";


            int pCompNo = pRt.CompNo;

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {

                    _pXMLStr = Transform.ToXML(pRt.RollTranInTouchData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _pXMLStr = Transform.ToXML(pRt.AgentIdentityData).InnerXml;
                    pAgentXML = XElement.Parse(_pXMLStr);

                    _pXMLStr = Transform.ToXML(pRt.StaffData).InnerXml;
                    pStaffXML = XElement.Parse(_pXMLStr);

                    _rtn = _dc.SetVIPRollTranInTouchRecord(pXML, pAgentXML, pStaffXML, pCompNo, pRt.InsertUpdate_Mode, ref errorCode, ref errorMsg).FirstOrDefault();

                    return _rtn;
                }

            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetVIPRollTranInTouch", _ex);
                throw new Exception(_ex.Message);
            }
        }





        public List<GetVIPServiceListResult> GetVIPServiceList(GetVIPServiceListRt pRt, ref string pMsg) {
            List<GetVIPServiceListResult> _rtnList = new List<GetVIPServiceListResult>();

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVIPServiceList(pRt.pRowID, pRt.pFromDate, pRt.pToDate, pRt.pAgentCodeIn,
                        pRt.pUsrId, pRt.pStatus).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVIPServiceList", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetVIPServiceStaffListResult> GetVIPServiceStaffList(GetVIPServiceStaffListRt pRt, ref string pMsg) {
            List<GetVIPServiceStaffListResult> _rtnList = new List<GetVIPServiceStaffListResult>();

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVIPServiceStaffList(pRt.pTableRowId, pRt.pTableName).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVIPServiceStaffList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVIPRollTranResult> GetVIPRollTran(GetVIPRollTranRt pRt, ref string pMsg) {
            List<GetVIPRollTranResult> _rtnList = new List<GetVIPRollTranResult>();

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVIPRollTran(pRt.pAgendCodeIn, pRt.pPageNum, pRt.pPageSize).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVIPRollTran", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVIPServiceDtlResult> GetVIPServiceDtl(GetVIPServiceDtlRt pRt, ref string pMsg) {
            List<GetVIPServiceDtlResult> _rtnList = new List<GetVIPServiceDtlResult>();

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVIPServiceDtl(pRt.pRowID, pRt.pVIPServiceRid, pRt.pStatus).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVIPServiceDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetVIPServiceDtlByLstFilterResult> GetVIPServiceDtlByLstFilter(GetVIPServiceListRt pRt, ref string pMsg) {
            List<GetVIPServiceDtlByLstFilterResult> _rtnList = new List<GetVIPServiceDtlByLstFilterResult>();

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVIPServiceDtlByLstFilter(pRt.pRowID, pRt.pFromDate, pRt.pToDate, pRt.pAgentCodeIn, pRt.pUsrId).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVIPServiceDtlByLstFilter", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVIPServiceResult> GetVIPService(GetVIPServiceRt pRt, ref string pMsg) {
            List<GetVIPServiceResult> _rtnList = new List<GetVIPServiceResult>();

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVIPService(pRt.pRowID).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVIPService", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public SUNVIP_SetVIPServiceRecordResult SUNVIP_SetVIPServiceRecord(SUNVIP_SetVIPServiceRecordRt pRt, ref string pMsg) {
            SUNVIP_SetVIPServiceRecordResult _rtn = new SUNVIP_SetVIPServiceRecordResult();
            XElement pXML = null;
            XElement pXMLDtl = null;
            XElement pStaffXML = null;
            XElement pAgentXML = null;

            string _pXMLStr = "";

            int? errorCode = 0;
            string errorMsg = "";


            int pCompNo = pRt.CompNo;

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {

                    _pXMLStr = Transform.ToXML(pRt.GetVIPServiceData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _pXMLStr = Transform.ToXML(pRt.GetVIPServiceDtlData).InnerXml;
                    pXMLDtl = XElement.Parse(_pXMLStr);

                    _pXMLStr = Transform.ToXML(pRt.AgentIdentityData).InnerXml;
                    pAgentXML = XElement.Parse(_pXMLStr);

                    _pXMLStr = Transform.ToXML(pRt.StaffData).InnerXml;
                    pStaffXML = XElement.Parse(_pXMLStr);

                    _rtn = _dc.SUNVIP_SetVIPServiceRecord(pXML, pXMLDtl, pAgentXML, pStaffXML, pCompNo, pRt.InsertUpdate_Mode, ref errorCode, ref errorMsg).FirstOrDefault();

                    return _rtn;
                }

            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNVIP_SetVIPServiceRecord", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRollTranInTouchLstResult> GetRollTranInTouchLst(GetRollTranInTouchLstRt pRt, ref string pMsg) {
            List<GetRollTranInTouchLstResult> _rtnList = new List<GetRollTranInTouchLstResult>();

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRollTranInTouchLst(pRt.pCompNo, pRt.pAgentCodeIn, pRt.pInDate, pRt.pStatus).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRollTranInTouchLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRollTranInTouchLst_HistoryResult> GetRollTranInTouchLst_History(GetRollTranInTouchLst_HistoryRt pRt, ref string pMsg) {
            List<GetRollTranInTouchLst_HistoryResult> _rtnList = new List<GetRollTranInTouchLst_HistoryResult>();

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRollTranInTouchLst_History(pRt.pRollTranNo).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRollTranInTouchLst_History", _ex);
                throw new Exception(_ex.Message);
            }
        }



    }
}