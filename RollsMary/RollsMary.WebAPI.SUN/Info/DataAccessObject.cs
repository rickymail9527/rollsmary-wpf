using AcsFabric.Data.Helper;
using RollsMary.Share;
using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.Models.RequestModels.V2;
using RollsMary.WebAPI.SUN.Models.ResponseModels.V2;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.WebAPI.SUN.Info {
    public class DataAccessObject {
        public string __cs = ConfigurationManager.ConnectionStrings["SUNERPConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["SUNERPConnectionString"].ConnectionString;
        public string __csMary = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;


        /// <summary>
        /// 1.Get Agent Profile 個人化設定
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentProfileRp GetAgentProfile(GetAgentProfileRt pRt) {
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            GetAgentProfileRp _rp = new GetAgentProfileRp();

            _rp.code = "0";

            //check param
            if (string.IsNullOrEmpty(pRt.AgentCodeIn)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {

                try {
                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<SUN_GetAgentProfileResult> _lst = new List<SUN_GetAgentProfileResult>();
                        _lst = _dc.SUN_GetAgentProfile(pRt.AgentCodeIn).ToList();

                        if (_lst.Any()) {
                            _rp.Data = _lst.FirstOrDefault().CastWithPropertyNames<GetAgentProfileDataModel>();
                        }
                    }

                } catch (Exception _ex) {
                    _errCode = 999;
                    _errMsg = _ex.Message;
                }

                /*
                //demo data start
                _rp.Data = new GetAgentProfileDataModel() {
                    AgentCodeIn = pRt.AgentCodeIn,
                    CallPeriodCount = 2,
                    CustCreditCount = 10,
                    EnableOverdueApproval = "Y",
                    NotifyBeforeDueDate = 20
                };

                //end demo data
                */


            }

            return _rp;
        }

        /// <summary>
        /// 2. Set Agent Profile 個人化設定(貸款到期前通知)
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetAgentProfileRp SetAgentProfile(SetAgentProfileRt pRt) {

            SetAgentProfileRp _rp = new SetAgentProfileRp();
            _rp.code = "0";
            int? _errCode = 0;
            string _errMsg = string.Empty;
            //Check param
            if (string.IsNullOrEmpty(pRt.AgentCodeIn)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {

                try {
                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.SUN_SetAgentProfile(pRt.AgentCodeIn, pRt.NotifyBeforeDueDate, 0, ref _errCode, ref _errMsg);
                    }
                    _rp.code = (_errCode ?? 0).ToString();
                    _rp.msg = _errMsg;

                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }


            }


            return _rp;


        }

        /// <summary>
        /// 3. Get Agent Profile DefaultSet 下線預設條件
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentProfileDefaultSetRp GetAgentProfileDefaultSet(GetAgentProfileDefaultSetRt pRt) {
            GetAgentProfileDefaultSetRp _rp = new GetAgentProfileDefaultSetRp();
            _rp.code = "0";
            int? _errCode = 0;
            string _errMsg = string.Empty;

            //Check param
            if (string.IsNullOrEmpty(pRt.AgentCodeIn)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        List<SUN_GetAgentProfileDefaultSetResult> _lst = new List<SUN_GetAgentProfileDefaultSetResult>();
                        _lst = _dc.SUN_GetAgentProfileDefaultSet(pRt.AgentCodeIn).ToList();
                        if (_lst.Any()) {
                            _rp.Data = _lst.FirstOrDefault().CastWithPropertyNames<GetAgentProfileDefaultSetDataModel>();
                        }
                    }
                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }

                /*
                //demo data
                _rp.Data =
                    new GetAgentProfileDefaultSetDataModel() {
                        AgentCodeIn = pRt.AgentCodeIn,
                        CallBeforeIOU = "Y",
                        NotifyRollingCash = "Y",
                        ReceivePromoSMS = "Y",
                        AllowChipInvoice = "N",
                        AllowWithdrawWin = "Y"
                    };

                //end demo data
                */

            }
            return _rp;

        }

        /// <summary>
        /// 4. Set Agent Profile DefaultSet 下線預設條件
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetAgentProfileDefaultSetRp SetAgentProfileDefaultSet(SetAgentProfileDefaultSetRt pRt) {
            SetAgentProfileDefaultSetRp _rp = new SetAgentProfileDefaultSetRp();
            _rp.code = "0";

            int? _errCode = 0;
            string _errMsg = string.Empty;
            string _pXMLString = string.Empty;

            //Check param
            if (string.IsNullOrEmpty(pRt.AgentCodeIn)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    List<SetAgentProfileDefaultSetRt> _pList = new List<SetAgentProfileDefaultSetRt>();
                    _pList.Add(pRt);

                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        _pXMLString = Transform.ToXML<SetAgentProfileDefaultSetRt>(_pList).InnerXml;
                        _dc.SUN_SetAgentProfileDefaultSet(XElement.Parse(_pXMLString), 0, 0, 'N', ref _errCode, ref _errMsg);
                    }

                    _rp.code = (_errCode ?? 0).ToString();
                    _rp.msg = _errMsg;

                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }

            }
            return _rp;
        }

        /// <summary>
        /// 5. Get Agent Profile Set List 下線戶口設定列表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentProfileSetListRp GetAgentProfileSetList(GetAgentProfileSetListRt pRt) {
            GetAgentProfileSetListRp _rp = new GetAgentProfileSetListRp();
            _rp.code = "0";

            //Check param
            if (string.IsNullOrEmpty(pRt.LvlAgentCodeIn)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {

                try {
                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<SUN_GetAgentProfileSetListResult> _lst = new List<SUN_GetAgentProfileSetListResult>();
                        _lst = _dc.SUN_GetAgentProfileSetList(pRt.LvlAgentCodeIn).ToList();
                        if (_lst.Any()) {
                            _rp.Data = _lst.Select(s => s.CastWithPropertyNames<GetAgentProfileSetListDataModel>()).ToList();
                        }

                    }
                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }

                /*
                //demo data
                _rp.Data = new System.Collections.Generic.List<GetAgentProfileSetListDataModel>() {
                    new GetAgentProfileSetListDataModel() {
                        AgentCodeIn = "100100333",
                        AgentCode = "AA組 8888",
                        AgentCName = "李小吉",
                        UseDefaultSet = "N"
                    }
                };
                _rp.Data.Add(new GetAgentProfileSetListDataModel() {
                    AgentCodeIn = "10010090",
                    AgentCode = "AA組 6364",
                    AgentCName = "黃大民",
                    UseDefaultSet = "Y"
                });
                _rp.Data.Add(new GetAgentProfileSetListDataModel() {
                    AgentCodeIn = "100100071",
                    AgentCode = "AA組 3986",
                    AgentCName = "葉思思",
                    UseDefaultSet = "Y"
                });
                //end demo data
                */

            }
            return _rp;
        }

        /// <summary>
        /// 6. Get Agent Profile Set 下線戶口設定
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentProfileSetRp GetAgentProfileSet(GetAgentProfileSetRt pRt) {
            GetAgentProfileSetRp _rp = new GetAgentProfileSetRp();
            _rp.code = "0";

            //Check param
            if (string.IsNullOrEmpty(pRt.AgentCodeIn)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<SUN_GetAgentProfileSetResult> _lst = new List<SUN_GetAgentProfileSetResult>();
                        _lst = _dc.SUN_GetAgentProfileSet(pRt.AgentCodeIn).ToList();
                        if (_lst.Any()) {
                            _rp.Data = _lst.FirstOrDefault().CastWithPropertyNames<GetAgentProfileSetDataModel>();
                        }

                    }

                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }

                /*
                //demo data
                _rp.Data =
                    new GetAgentProfileSetDataModel() {
                        AgentCodeIn = "1000010030",
                        UseDefaultSet = "N",
                        CallBeforeIOU = "Y",
                        CreditAmt = 20000,
                        CreditDay = 20,
                        NotifyRollingCash = "Y",
                        ReceivePromoSMS = "Y",
                        AllowChipInvoice = "N",
                        AllowWithdrawWin = "Y"
                    };


                //end demo data
                */

            }
            return _rp;
        }

        /// <summary>
        /// 7. Set Agent Profile Set   下線戶口設定
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetAgentProfileSetRp SetAgentProfileSet(SetAgentProfileSetRt pRt) {
            SetAgentProfileSetRp _rp = new SetAgentProfileSetRp();
            int? _errCode = 0;
            string _errMsg = string.Empty;
            string _pXMLString = string.Empty;

            //Check param
            if (string.IsNullOrEmpty(pRt.AgentCodeIn) || string.IsNullOrEmpty(pRt.UseDefaultSet)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {

                try {
                    List<SetAgentProfileSetRt> _pList = new List<SetAgentProfileSetRt>();
                    _pList.Add(pRt);

                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        _pXMLString = Transform.ToXML<SetAgentProfileSetRt>(_pList).InnerXml;
                        _dc.SUN_SetAgentProfileSet(XElement.Parse(_pXMLString), 0, 0, 'N', ref _errCode, ref _errMsg);
                    }

                    _rp.code = (_errCode ?? 0).ToString();
                    _rp.msg = _errMsg;
                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }

            }
            return _rp;
        }

        /// <summary>
        /// 8. Get Agent Profile Overdue Approval 下線過期貸款批示
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentProfileOverdueApprovalRp GetAgentProfileOverdueApproval(GetAgentProfileOverdueApprovalRt pRt) {
            GetAgentProfileOverdueApprovalRp _rp = new GetAgentProfileOverdueApprovalRp();
            _rp.code = "0";

            //Check param
            if (string.IsNullOrEmpty(pRt.AgentCodeIn)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {

                try {
                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<SUN_GetAgentProfileOverdueApprovalResult> _lst = new List<SUN_GetAgentProfileOverdueApprovalResult>();
                        _lst = _dc.SUN_GetAgentProfileOverdueApproval(pRt.AgentCodeIn).ToList();
                        if (_lst.Any()) {
                            _rp.Data = _lst.FirstOrDefault().CastWithPropertyNames<GetAgentProfileOverdueApprovalDataModel>();
                        }


                    }

                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }
                /*
                //demo data
                _rp.Data = new GetAgentProfileOverdueApprovalDataModel() {
                    AgentCodeIn = "10000100180",
                    EnableOverdueApproval = "Y",
                    ConditionOverdueDay = 10,
                    ConditionOverAmout = 20000,
                    ApproveRolling = "Y",
                    ApproveWithdrawal = "Y"
                };

                //end demo data
                */

            }
            return _rp;
        }

        /// <summary>
        /// 9. Set Agent Profile Overdue Approval 下線過期借款批示
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetAgentProfileOverdueApprovalRp SetAgentProfileOverdueApproval(SetAgentProfileOverdueApprovalRt pRt) {
            SetAgentProfileOverdueApprovalRp _rp = new SetAgentProfileOverdueApprovalRp();
            int? _errCode = 0;
            string _errMsg = string.Empty;
            string _pXMLString = string.Empty;

            _rp.code = "0";

            //Check param
            if (string.IsNullOrEmpty(pRt.AgentCodeIn) || string.IsNullOrEmpty(pRt.EnableOverdueApproval)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {

                try {
                    List<SetAgentProfileOverdueApprovalRt> _pList = new List<SetAgentProfileOverdueApprovalRt>();
                    _pList.Add(pRt);

                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        _pXMLString = Transform.ToXML<SetAgentProfileOverdueApprovalRt>(_pList).InnerXml;
                        _dc.SUN_SetAgentProfileOverdueApproval(XElement.Parse(_pXMLString), 'N', ref _errCode, ref _errMsg);
                    }
                    _rp.code = (_errCode ?? 0).ToString();
                    _rp.msg = _errMsg;

                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }

            }

            return _rp;

        }

        /// <summary>
        /// 10. Get Agent Profile Cust Credit List 獨立客人批額列表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentProfileCustCreditListRp GetAgentProfileCustCreditList(GetAgentProfileCustCreditListRt pRt) {
            GetAgentProfileCustCreditListRp _rp = new GetAgentProfileCustCreditListRp();
            _rp.code = "0";
            //Check param
            if (string.IsNullOrEmpty(pRt.AgentCodeIn)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {

                try {
                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<SUN_GetAgentProfileCustCreditListResult> _lst = new List<SUN_GetAgentProfileCustCreditListResult>();
                        _lst = _dc.SUN_GetAgentProfileCustCreditList(pRt.AgentCodeIn, 0).ToList();
                        if (_lst.Any()) {
                            _rp.Data = _lst.Select(s => s.CastWithPropertyNames<GetAgentProfileCustCreditListDataModel>()).ToList();
                        }

                    }
                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }

                /*
                //demo data
                _rp.Data = new System.Collections.Generic.List<GetAgentProfileCustCreditListDataModel>() {
                    new GetAgentProfileCustCreditListDataModel() {
                        AgentCodeIn = pRt.AgentCodeIn,
                        LocationGrp = "All",
                        CustomerRID = 3000010001,
                        CustName = "李小吉(吉少)",
                        CustCreditAmount = 200000,
                        ExpiryDate = DateTime.Now
                    }
                };
                _rp.Data.Add(new GetAgentProfileCustCreditListDataModel() {
                    AgentCodeIn = pRt.AgentCodeIn,
                    LocationGrp = "mac",
                    CustomerRID = 3000010002,
                    CustName = "葉思思(思姐)",
                    CustCreditAmount = 300000,
                    ExpiryDate = DateTime.Now

                });
                //end demo data
                */

            }

            return _rp;

        }

        /// <summary>
        /// 11. Get Agent Profile Cust Credit  獨立客人批額
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentProfileCustCreditRp GetAgentProfileCustCredit(GetAgentProfileCustCreditRt pRt) {
            GetAgentProfileCustCreditRp _rp = new GetAgentProfileCustCreditRp();
            _rp.code = "0";

            //Check param
            if (string.IsNullOrEmpty(pRt.AgentCodeIn) || pRt.CustomerRID <= 0) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {

                try {
                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<SUN_GetAgentProfileCustCreditListResult> _lst = new List<SUN_GetAgentProfileCustCreditListResult>();
                        _lst = _dc.SUN_GetAgentProfileCustCreditList(pRt.AgentCodeIn, pRt.CustomerRID).ToList();
                        if (_lst.Any()) {
                            _rp.Data = _lst.FirstOrDefault().CastWithPropertyNames<GetAgentProfileCustCreditDataModel>();
                        }

                    }
                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }


                /*
                //demo data
                _rp.Data =
                    new GetAgentProfileCustCreditDataModel() {
                        AgentCodeIn = pRt.AgentCodeIn,
                        LocationGrp = "All",
                        CustomerRID = pRt.CustomerRID,
                        CustName = "李小吉(吉少)",
                        CustCreditAmount = 20000,
                        ExpiryDate = DateTime.Now
                    };

                //end demo data
                */

            }

            return _rp;
        }

        /// <summary>
        /// 12. Get Agent Profile Cust List  取得客人名單
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentProfileCustListRp GetAgentProfileCustList(GetAgentProfileCustListRt pRt) {
            GetAgentProfileCustListRp _rp = new GetAgentProfileCustListRp();
            _rp.code = "0";

            //check param
            if (string.IsNullOrEmpty(pRt.AgentCodeIn)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {

                try {
                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<SUN_GetAgentProfileCustListResult> _lst = new List<SUN_GetAgentProfileCustListResult>();
                        _lst = _dc.SUN_GetAgentProfileCustList(pRt.AgentCodeIn).ToList();
                        if (_lst.Any()) {
                            _rp.Data = _lst.Select(s => s.CastWithPropertyNames<GetAgentProfileCustListDataModel>()).ToList();
                        }

                    }
                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }


                /*
                //demo data
                _rp.Data = new System.Collections.Generic.List<GetAgentProfileCustListDataModel>() {
                    new GetAgentProfileCustListDataModel() {
                        AgentCodeIn = pRt.AgentCodeIn,
                        CustomerRID = 3000010001,
                        CustName = "李小吉(吉少)"
                    }
                };
                _rp.Data.Add(new GetAgentProfileCustListDataModel() {
                    AgentCodeIn = pRt.AgentCodeIn,
                    CustomerRID = 3000010002,
                    CustName = "葉思思(思姐)"
                }
                    );
                //end demo data
                */
            }

            return _rp;
        }

        /// <summary>
        /// 13. Set Agent Profile Cust Credit  獨立客人批額 
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetAgentProfileCustCreditRp SetAgentProfileCustCredit(SetAgentProfileCustCreditRt pRt) {
            SetAgentProfileCustCreditRp _rp = new SetAgentProfileCustCreditRp();
            int? _errCode = 0;
            string _errMsg = string.Empty;

            _rp.code = "0";

            //check param
            if (string.IsNullOrEmpty(pRt.AgentCodeIn) || string.IsNullOrEmpty(pRt.LocationGrp) || pRt.CustomerRID <= 0) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {

                try {

                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        _dc.SUN_SetAgentProfileCustCredit(pRt.AgentCodeIn, pRt.LocationGrp, pRt.CustomerRID, pRt.CustCreditAmount, pRt.ExpiryDate, pRt.IsDelete, 0, ref _errCode, ref _errMsg);
                    }
                    _rp.code = (_errCode ?? 0).ToString();
                    _rp.msg = _errMsg;

                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }

            }

            return _rp;

        }

        /// <summary>
        /// 14. Get Agent Profile Call Period 接收電話時段
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentProfileCallPeriodRp GetAgentProfileCallPeriod(GetAgentProfileCallPeriodRt pRt) {

            GetAgentProfileCallPeriodRp _rp = new GetAgentProfileCallPeriodRp();
            _rp.code = "0";
            //check param
            if (string.IsNullOrEmpty(pRt.AgentCodeIn)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {

                try {
                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<SUN_GetAgentProfileCallPeriodResult> _lst = new List<SUN_GetAgentProfileCallPeriodResult>();
                        _lst = _dc.SUN_GetAgentProfileCallPeriod(pRt.AgentCodeIn).ToList();
                        if (_lst.Any()) {
                            _rp.Data = _lst.Select(s => s.CastWithPropertyNames<GetAgentProfileCallPeriodDataModel>()).ToList();
                        }

                    }
                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }

                /*
                //demo data
                _rp.Data = new System.Collections.Generic.List<GetAgentProfileCallPeriodDataModel>() {
                    new GetAgentProfileCallPeriodDataModel() {
                        AgentProfileCallPeriodRID = 100200001,
                        AgentCodeIn = pRt.AgentCodeIn,
                        AuthAgentCodeIn = "1000010130",
                        AuthAgentName = "李小吉",
                        UsrSMSTelRID = 100020,
                        TelStatus = 'A',
                        Tel = "+853 6666 8839",
                        WeekDayList = "1,2,3,4,5",
                        StartTime = "09:00",
                        EndTime  = "18:00"
                    }
                };

                _rp.Data.Add(
                    new GetAgentProfileCallPeriodDataModel() {
                        AgentProfileCallPeriodRID = 100200002,
                        AgentCodeIn = pRt.AgentCodeIn,
                        AuthAgentCodeIn = "1000010150",
                        AuthAgentName = "黃大民",
                        UsrSMSTelRID = 100021,
                        TelStatus = 'T',
                        Tel = "+853 6666 8839",
                        WeekDayList = "1,2,3,4,5",
                        StartTime = "18:00",
                        EndTime = "22:00"
                    }
                    );
                    */
            }

            return _rp;

        }

        /// <summary>
        /// 15. Set Agent Profile Call Period 接收電話時段
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetAgentProfileCallPeriodRp SetAgentProfileCallPeriod(SetAgentProfileCallPeriodRt pRt) {
            SetAgentProfileCallPeriodRp _rp = new SetAgentProfileCallPeriodRp();
            int? _errCode = 0;
            string _errMsg = string.Empty;
            string _pXMLString = string.Empty;

            _rp.code = "0";

            //check param
            if (pRt.Data == null || pRt.Data.Count == 0) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    //List<SetAgentProfileCallPeriodRt> _pList = new List<SetAgentProfileCallPeriodRt>();
                    //_pList.Add(pRt);

                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        _pXMLString = Transform.ToXML<SetAgentProfileCallPeriodDataMode>(pRt.Data).InnerXml;
                        _dc.SUN_SetAgentProfileCallPeriod(XElement.Parse(_pXMLString), 'N', ref _errCode, ref _errMsg);
                    }
                    _rp.code = (_errCode ?? 0).ToString();
                    _rp.msg = _errMsg;

                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }
            }

            return _rp;
        }

        /// <summary>
        /// 16. Get Auth Agent Tel List  授權人電話號碼
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentProfileTelListRp GetAgentProfileTelList(GetAgentProfileTelListRt pRt) {
            GetAgentProfileTelListRp _rp = new GetAgentProfileTelListRp();
            _rp.code = "0";

            //check param
            if (string.IsNullOrEmpty(pRt.AgentCodeIn)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {

                try {
                    using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<SUN_GetAuthAgentTelListResult> _lst = new List<SUN_GetAuthAgentTelListResult>();
                        _lst = _dc.SUN_GetAuthAgentTelList(pRt.AgentCodeIn).ToList();
                        if (_lst.Any()) {
                            _rp.Data = _lst.Select(s => s.CastWithPropertyNames<GetAgentProfileTelListDataModel>()).ToList();
                        }

                    }
                } catch (Exception _ex) {
                    _rp.code = "999";
                    _rp.msg = _ex.Message;
                }

                /*
                _rp.Data = new System.Collections.Generic.List<GetAgentProfileTelListDataModel>() {
                    new GetAgentProfileTelListDataModel() {
                        AgentCodeIn = pRt.AgentCodeIn,
                        AuthAgentCodeIn = "1000010130",
                        UsrSMSTelRID = 100020,
                        Tel = "+853 6666 8839"
                    }
                };
                _rp.Data.Add(new GetAgentProfileTelListDataModel() {
                    AgentCodeIn = pRt.AgentCodeIn,
                    AuthAgentCodeIn = "1000010150",
                    UsrSMSTelRID = 100021,
                    Tel = "+853 6666 8636"
                }
                    );
                    */

            }

            return _rp;
        }

        /// <summary>
        /// 17. Get Agent Profile Location List  地區列表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>

        public GetAgentProfileLocationListRp GetAgentProfileLocationList(GetAgentProfileLocationListRt pRt) {
            GetAgentProfileLocationListRp _rp = new GetAgentProfileLocationListRp();
            _rp.code = "0";

            //check param
            //不用傳Param

            try {
                using (SUN_SUNERPDataContext _dc = new SUN_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;
                    List<SUN_GetAgentProfileLocationListResult> _lst = new List<SUN_GetAgentProfileLocationListResult>();
                    _lst = _dc.SUN_GetAgentProfileLocationList().ToList();
                    if (_lst.Any()) {
                        _rp.Data = _lst.Select(s => s.CastWithPropertyNames<GetAgentProfileLocationListDataModel>()).ToList();
                    }

                }

            } catch (Exception _ex) {
                _rp.code = "999";
                _rp.msg = _ex.Message;
            }

            /*
            //demo data
            _rp.Data = new System.Collections.Generic.List<GetAgentProfileLocationListDataModel>() {
                new GetAgentProfileLocationListDataModel() {
                    LocationGrp = "All",
                    LocationGrpName = "全部"
                }
            };
            _rp.Data.Add(new GetAgentProfileLocationListDataModel() {
                LocationGrp = "mac",
                LocationGrpName = "澳門"
            }
                );

            _rp.Data.Add(new GetAgentProfileLocationListDataModel() {
                LocationGrp = "php",
                LocationGrpName = "菲律賓"
            });

            _rp.Data.Add(new GetAgentProfileLocationListDataModel() {
                LocationGrp = "ovs",
                LocationGrpName = "海外"
            });
            //end demo data
            */
            return _rp;
        }




    }
}